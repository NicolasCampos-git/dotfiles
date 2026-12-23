#!/usr/bin/env python3
"""Indicadores de la barra de Sway en formato i3bar."""

import json
import os
from pathlib import Path
import re
import signal
import subprocess
import time
from datetime import datetime, timedelta, timezone
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

WHITE, MUTED, GREEN = "#D5EDF7", "#A4A5B5", "#B6DC62"
HIGHLIGHT, YELLOW, RED = "#ECFFCD", "#DCC65C", "#BD6955"
SYS = Path("/sys/class")
try:
    ARGENTINA = ZoneInfo("America/Argentina/Cordoba")
except ZoneInfoNotFoundError:
    ARGENTINA = timezone(timedelta(hours=-3))


def read(path):
    try:
        return Path(path).read_text(errors="replace").strip()
    except OSError:
        return ""


def command(*args):
    try:
        return subprocess.check_output(
            args, timeout=0.6, text=True, errors="replace", stderr=subprocess.DEVNULL,
            env={**os.environ, "LC_ALL": "C"},
        ).strip()
    except (OSError, subprocess.SubprocessError):
        return ""


ICONS = bool(command("fc-list", ":charset=f240", "family"))


def block(name, text, color=WHITE, icon=""):
    if ICONS and icon:
        text = f"{icon} {text}"
    return {"name": name, "full_text": text, "color": color,
            "separator": False, "separator_block_width": 16}


def volume():
    output = command("wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@")
    if "[MUTED]" in output:
        return block("volume", "Silencio", MUTED, "")
    match = re.search(r"Volume:\s*(\d+(?:\.\d+)?)", output)
    if match:
        level = round(float(match[1]) * 100)
    else:
        sink = "@DEFAULT_SINK@"
        if "yes" in command("pactl", "get-sink-mute", sink):
            return block("volume", "Silencio", MUTED, "")
        match = re.search(r"(\d+)%", command("pactl", "get-sink-volume", sink))
        if not match:
            return block("volume", "Vol —", MUTED)
        level = int(match[1])
    return block("volume", f"Vol {level}%", HIGHLIGHT, "")


def network():
    routes = (line.split() for line in read("/proc/net/route").splitlines())
    default = next((r[0] for r in routes if len(r) > 1 and r[1] == "00000000"), "")
    devices = sorted((SYS / "net").glob("*"), key=lambda d: (d.name != default, d.name))
    for dev in devices:
        if not (dev / "device").exists() or read(dev / "operstate") != "up":
            continue
        if (dev / "wireless").exists() or (dev / "phy80211").exists():
            data = command("nmcli", "-t", "-f", "IN-USE,SIGNAL", "device", "wifi",
                           "list", "ifname", dev.name, "--rescan", "no")
            active = re.search(r"^\*:(\d{1,3})$", data, re.MULTILINE)
            label = "Wi-Fi"
            if active and int(active[1]) <= 100:
                label += f" {active[1]}%"
            return block("network", label, WHITE, "")
        if read(dev / "type") == "1":
            return block("network", "Ethernet", WHITE, "")
    return block("network", "Sin red", YELLOW)


def cpu_sample():
    # Excluir guest y guest_nice, ya contados en user y nice.
    fields = read("/proc/stat").partition("\n")[0].split()
    if len(fields) < 6 or fields[0] != "cpu" or not all(v.isdecimal() for v in fields[1:9]):
        return None
    values = list(map(int, fields[1:9]))
    return sum(values), values[3] + values[4]


def cpu(previous, current):
    if previous is None or current is None:
        return block("cpu", "CPU —", MUTED)
    elapsed = current[0] - previous[0]
    if elapsed <= 0:
        return block("cpu", "CPU —", MUTED)
    busy = 1 - (current[1] - previous[1]) / elapsed
    return block("cpu", f"CPU {max(0, min(1, busy)):.0%}", GREEN, "")


def memory():
    fields = {k: int(v) for k, v in re.findall(r"(MemTotal|MemAvailable):\s*(\d+)", read("/proc/meminfo"))}
    if not fields.get("MemTotal") or "MemAvailable" not in fields:
        return block("memory", "RAM —", MUTED)
    used = 1 - fields["MemAvailable"] / fields["MemTotal"]
    return block("memory", f"RAM {used:.0%}", WHITE, "")


def temperature():
    paths = []
    for sensor in (SYS / "hwmon").glob("hwmon*"):
        if read(sensor / "name") in {"coretemp", "k10temp", "zenpower", "cpu_thermal"}:
            paths.extend(sensor.glob("temp*_input"))
    for zone in (SYS / "thermal").glob("thermal_zone*"):
        kind = read(zone / "type").lower()
        if "cpu" in kind or kind == "x86_pkg_temp":
            paths.append(zone / "temp")
    values = [int(raw) for path in paths if (raw := read(path)).isdecimal()]
    if not values:
        return block("temperature", "Temp —", MUTED)
    degrees = max(values) // 1000
    return block("temperature", f"{degrees} °C", RED if degrees >= 80 else YELLOW, "")


def battery():
    for device in sorted((SYS / "power_supply").glob("*")):
        if read(device / "type") != "Battery" or read(device / "scope") == "Device":
            continue
        raw = read(device / "capacity")
        if read(device / "present") == "0" or not raw.isdecimal() or int(raw) > 100:
            continue
        level = int(raw)
        status = read(device / "status")
        icon = ""[min(4, level // 20)]
        label = "Bat"
        if status in {"Charging", "Full"}:
            color = GREEN
            if status == "Charging":
                label, icon = "Cargando", ""
        else:
            color = RED if level <= 15 else YELLOW if level <= 30 else WHITE
        return block("battery", f"{label} {level}%", color, icon)
    return None


def main():
    signal.signal(signal.SIGPIPE, signal.SIG_DFL)
    print('{"version":1}\n[', flush=True)
    previous = cpu_sample()
    time.sleep(0.2)
    prefix = ""
    while True:
        current = cpu_sample()
        clock = block("clock", datetime.now(ARGENTINA).strftime("%H:%M"), HIGHLIGHT, "")
        blocks = [volume(), network(), cpu(previous, current), memory(), temperature(), battery(), clock]
        print(prefix + json.dumps([item for item in blocks if item]), flush=True)
        prefix = ","
        previous = current
        time.sleep(2)


if __name__ == "__main__":
    main()

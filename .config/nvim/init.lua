-- General settings
-- Set the leader before plugins register their mappings.
vim.g.mapleader = " "
vim.opt.undofile = true -- Keep undo history across sessions.
vim.opt.ignorecase = true
vim.opt.smartcase = true -- Uppercase letters make a search case-sensitive.

-- Replace our autocommands when reloading the configuration.
local group = vim.api.nvim_create_augroup("UserConfig", { clear = true })

-- Plugin management
-- Disable netrw before nvim-tree loads to avoid competing directory views.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.pack.add({
  "https://github.com/folke/which-key.nvim",
  "https://github.com/Shatur/neovim-ayu",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-tree/nvim-tree.lua",
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-telescope/telescope.nvim",
  "https://github.com/esmuellert/codediff.nvim",
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/stevearc/conform.nvim",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
})

-- Appearance
vim.opt.termguicolors = true
vim.cmd.colorscheme("ayu-dark")
vim.opt.number = true
vim.opt.relativenumber = true -- Show distances for motions and the current line number.
vim.opt.cursorline = true
vim.opt.signcolumn = "yes" -- Keep text aligned when diagnostics appear.

-- File explorer
-- Keep the default file operations and open the sidebar only on request.
require("nvim-tree").setup({
  hijack_netrw = false, -- netrw is already disabled above.
  hijack_directories = { enable = false },
  git = { enable = true },
})

-- Fuzzy finder
-- Use ripgrep for file names as well as text so both respect ignore files.
require("telescope").setup({
  pickers = { find_files = { find_command = { "rg", "--files" } } },
})
local find = require("telescope.builtin")

-- Language servers
-- Keep rbenv shims and tools from the active shell ahead of Mason.
require("mason").setup({ PATH = "append" })
-- Ruby LSP detects RuboCop in the project bundle. A second server would duplicate reports.
vim.lsp.enable({ "ruby_lsp", "ts_ls", "eslint", "bashls" })

-- Diagnostics
-- Read details on demand without adding text at the end of each line.
vim.diagnostic.config({ signs = true, underline = true, virtual_text = false })

-- Completion
-- Offer native suggestions on server trigger characters without preselecting a match.
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method("textDocument/completion", event.buf) then
      vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
    end
  end,
})

-- Formatting
-- Conform finds project-local Prettier first. Formatting runs only on demand.
local conform = require("conform")
conform.setup({
  formatters_by_ft = {
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    json = { "prettier" },
    html = { "prettier" },
    css = { "prettier" },
    yaml = { "prettier" },
    sh = { "shfmt" },
    bash = { "shfmt" },
    ruby = { lsp_format = "prefer", name = "ruby_lsp" },
  },
})

-- Treesitter
-- Use the filetype-to-parser mapping for JSX, TSX and shell scripts.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = {
    "ruby", "javascript", "javascriptreact", "typescript", "typescriptreact",
    "sh", "bash", "html", "css", "json", "yaml", "lua", "markdown",
  },
  callback = function(event)
    -- Keep files editable while parsers are missing.
    local lang = vim.treesitter.language.get_lang(vim.bo[event.buf].filetype)
    local available, err = vim.treesitter.language.add(lang)
    if not available then
      vim.notify_once(err, vim.log.levels.WARN)
      return
    end
    vim.treesitter.start(event.buf, lang)
  end,
})

-- Git integration
require("codediff").setup({ diff = { layout = "side-by-side" } })
-- Reload clean files changed by external tools. Keep local edits on conflicts.
vim.opt.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  group = group,
  callback = function()
    if vim.fn.getcmdwintype() == "" then
      vim.cmd.checktime()
    end
  end,
})

-- Keybindings
-- Which-key reads the descriptions from the mappings below.
local wk = require("which-key")
wk.setup({ preset = "modern", delay = 200 })
wk.add({
  { "<leader>f", group = "Find" },
  { "<leader>g", group = "Git" },
  { "<leader>c", group = "Code" },
  { "<leader>d", group = "Diagnostics" },
})

local map = vim.keymap.set
map("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file explorer" })
map("n", "<leader>s", "<cmd>write<cr>", { desc = "Save file" })
map("n", "<leader>ff", find.find_files, { desc = "Find files" })
map("n", "<leader>fg", find.live_grep, { desc = "Find text" })
map("n", "<leader>fb", find.buffers, { desc = "Find buffers" })
map("n", "<leader>fr", find.oldfiles, { desc = "Recent files" })
map("n", "<leader>gd", "<cmd>CodeDiff<cr>", { desc = "Review Git changes" })
map("n", "<leader>cf", function()
  conform.format({ timeout_ms = 5000 })
end, { desc = "Format code" })
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code actions" })
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>cd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "<leader>dd", vim.diagnostic.open_float, { desc = "Show diagnostic" })
map("n", "<leader>dl", find.diagnostics, { desc = "List diagnostics" })

-- Move between the explorer, editor and terminal.
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  map({ "n", "t" }, "<C-" .. key .. ">", function()
    vim.cmd.wincmd(key)
    if vim.bo.buftype == "terminal" then
      vim.cmd.startinsert()
    end
  end, { desc = "Move " .. direction })
end

-- Keep one shell per tab. Hiding its window leaves the job running.
local function toggle_terminal()
  local buf = vim.t.shell_buf
  if vim.bo.filetype == "NvimTree" then
    vim.cmd.wincmd("l")
  end
  local job = buf and vim.api.nvim_buf_is_loaded(buf) and vim.b[buf].terminal_job_id
  if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
    local win = vim.fn.bufwinid(buf)
    if win ~= -1 then
      if vim.fn.winnr("$") == 1 then
        vim.cmd("hide enew")
      else
        vim.api.nvim_win_hide(win)
      end
      return
    end
    vim.cmd("belowright sbuffer " .. buf)
  else
    vim.cmd("belowright new")
    vim.cmd.terminal()
    vim.t.shell_buf = vim.api.nvim_get_current_buf()
  end
  vim.cmd.startinsert()
end

-- Some terminals encode Ctrl-/ as Ctrl-_.
for _, key in ipairs({ "<C-/>", "<C-_>" }) do
  map({ "n", "t" }, key, toggle_terminal, { desc = "Toggle terminal" })
end

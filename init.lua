-- Arch-specific paths
vim.env.PATH = vim.fn.expand("~/.local/share/nvim/mason/bin") .. ":" .. vim.env.PATH
vim.g.nvim_cheatsheet = vim.fn.stdpath("config") .. "/cheatsheet.md"
vim.g.codelldb_path = vim.fn.expand("~/.local/share/nvim/mason/bin/codelldb")

-- lazy.nvim bootstrap
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
  install = { missing = true },
  checker = { enabled = false },
  change_detection = { notify = false },
})

-- =========================
-- Basics
-- =========================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.termguicolors = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.smartindent = true
vim.opt.wrap = false
vim.opt.clipboard = "unnamedplus"
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 200
vim.opt.timeoutlen = 400
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.undofile = true
vim.opt.swapfile = false

-- Better diagnostic UI (Error Lens-like feel)
vim.diagnostic.config({
  virtual_text = { spacing = 2, prefix = "●" },
  signs = true,
  underline = true,
  update_in_insert = true,
  severity_sort = true,
  float = { border = "rounded", source = "if_many" },
})

local signs = { Error = " ", Warn = " ", Hint = " ", Info = " " }
for type, icon in pairs(signs) do
  local hl = "DiagnosticSign" .. type
  vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
end

-- =========================
-- Theme / UI
-- =========================
vim.g.gruvbox_material_background = "medium"
vim.g.gruvbox_material_foreground = "material"
vim.g.gruvbox_material_enable_italic = true
vim.g.gruvbox_material_transparent_background = 1

vim.g.transparent_bg = true
vim.g.ibl_enabled = true

local indent_colors = {
  "#b8bb26", "#8ec07c", "#83a598", "#d3869b",
  "#fabd2f", "#fe8019",
}

-- Blur behind floating windows (collaboration with kitty background_opacity/blur)
local blur_enabled = true
local blur_groups = {
  "NormalFloat", "FloatBorder", "WhichKeyFloat", "TelescopeNormal",
  "TelescopeBorder", "TelescopePromptNormal", "TelescopePromptBorder",
  "TelescopeResultsNormal", "TelescopePreviewNormal", "NoicePopup",
}

local function apply_blur()
  for _, g in ipairs(blur_groups) do
    if blur_enabled then
      local hl = vim.api.nvim_get_hl(0, { name = g })
      hl.bg = nil
      -- nvim_set_hl rejects string keys like 'fg'/'bg' left over by
      -- synIDattr-based inherit helpers (nvim-cmp), so strip invalid entries
      for k, v in pairs(hl) do
        if type(v) == "string" and (k == "fg" or k == "bg" or k == "sp") and not v:match("^#") then
          hl[k] = nil
        end
      end
      if next(hl) then
        pcall(vim.api.nvim_set_hl, 0, g, hl)
      end
    end
  end
end

local theme_file = vim.fn.stdpath("state") .. "/last_colorscheme.txt"

local function save_colorscheme(name)
  if not name or name == "" then return end
  pcall(vim.fn.writefile, { name }, theme_file)
end

local function load_colorscheme()
  local ok, lines = pcall(vim.fn.readfile, theme_file)
  if ok and lines and lines[1] and lines[1] ~= "" then
    return lines[1]
  end
  return "gruvbox-material"
end

local function apply_ui_highlights()
  -- Keep important code diagnostics vivid (not comment-like)
  vim.api.nvim_set_hl(0, "DiagnosticError", { fg = "#ff6b6b", bold = true })
  vim.api.nvim_set_hl(0, "DiagnosticWarn", { fg = "#f7c66a", bold = true })
  vim.api.nvim_set_hl(0, "DiagnosticInfo", { fg = "#7dcfff", bold = true })
  vim.api.nvim_set_hl(0, "DiagnosticHint", { fg = "#9ece6a", bold = true })
  vim.api.nvim_set_hl(0, "DiagnosticVirtualTextError", { fg = "#ff6b6b", bold = true })
  vim.api.nvim_set_hl(0, "DiagnosticVirtualTextWarn", { fg = "#f7c66a", bold = true })
  vim.api.nvim_set_hl(0, "DiagnosticVirtualTextInfo", { fg = "#7dcfff" })
  vim.api.nvim_set_hl(0, "DiagnosticVirtualTextHint", { fg = "#9ece6a" })
  vim.api.nvim_set_hl(0, "DiagnosticUnderlineError", { undercurl = true, sp = "#ff6b6b" })
  vim.api.nvim_set_hl(0, "DiagnosticUnderlineWarn", { undercurl = true, sp = "#f7c66a" })
  vim.api.nvim_set_hl(0, "DiagnosticUnderlineInfo", { undercurl = true, sp = "#7dcfff" })
  vim.api.nvim_set_hl(0, "DiagnosticUnderlineHint", { undercurl = true, sp = "#9ece6a" })
end

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function(args)
    -- optional transparent background for blur terminals
    if vim.g.transparent_bg then
      local groups = { "Normal", "NormalNC", "SignColumn", "NormalFloat", "FloatBorder", "MsgArea", "EndOfBuffer" }
      for _, g in ipairs(groups) do
        vim.api.nvim_set_hl(0, g, { bg = "none" })
      end
    end
    apply_ui_highlights()
    apply_blur()
    -- ibl v3 re-reads its highlight groups on ColorScheme; define them again
    for i, color in ipairs(indent_colors) do
      vim.api.nvim_set_hl(0, "IndentBlanklineIndent" .. i, { fg = color, nocombine = true })
    end
    save_colorscheme(args.match)
  end,
})

local ok_theme = pcall(vim.cmd.colorscheme, load_colorscheme())
if not ok_theme then
  pcall(vim.cmd.colorscheme, "gruvbox-material")
end

-- =========================
-- Keymaps
-- =========================
local map = vim.keymap.set
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })
map("n", "<leader>h", "<cmd>nohlsearch<cr>", { desc = "Clear search" })
map("n", "<leader>e", "<cmd>Neotree toggle left<cr>", { desc = "File tree" })
map("n", "<leader>o", "<cmd>Oil<cr>", { desc = "Oil file explorer" })
map("n", "<leader>ff", "<cmd>Telescope find_files<cr>", { desc = "Find files" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", { desc = "Live grep" })
map("n", "<leader>fb", "<cmd>Telescope buffers<cr>", { desc = "Buffers" })
map("n", "<leader>fh", "<cmd>Telescope help_tags<cr>", { desc = "Help" })
map("n", "<leader>fd", "<cmd>Telescope diagnostics<cr>", { desc = "Diagnostics" })
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics (Trouble)" })
map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Buffer diagnostics" })
map("n", "[d", vim.diagnostic.goto_prev, { desc = "Prev diagnostic" })
map("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
map("n", "<leader>ld", vim.diagnostic.open_float, { desc = "Line diagnostic" })

-- Theme/UI
-- Theme picker (only themes we actually have, avoids "cannot find colorscheme" errors)
local theme_names = {
  "gruvbox-material", "tokyonight", "catppuccin", "kanagawa",
  "rose-pine", "material", "cyberdream", "nord", "sonokai",
  "tokyodark", "evergarden",
}
local function pick_theme()
  local preview = function(name)
    if vim.tbl_contains(theme_names, name) then
      pcall(vim.cmd.colorscheme, name)
    end
  end
  require("telescope.builtin").colorscheme({
    enable_preview = true,
    colorscheme = theme_names,
  })
end
map("n", "<leader>ut", pick_theme, { desc = "Theme picker" })
map("n", "<leader>ub", function()
  vim.g.transparent_bg = not vim.g.transparent_bg
  vim.g.gruvbox_material_transparent_background = vim.g.transparent_bg and 1 or 0
  vim.cmd.colorscheme(vim.g.colors_name or "gruvbox-material")
end, { desc = "Toggle transparency" })
map("n", "<leader>uf", function()
  blur_enabled = not blur_enabled
  vim.cmd.colorscheme(vim.g.colors_name or "gruvbox-material")
end, { desc = "Toggle floating blur" })
map("n", "<leader>ui", function()
  vim.g.ibl_enabled = not vim.g.ibl_enabled
  require("ibl").setup({ enabled = vim.g.ibl_enabled })
end, { desc = "Toggle indent guides" })

-- Buffers (bufferline)
map("n", "<Tab>", "<cmd>BufferLineCycleNext<cr>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Prev buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })
map("n", "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", { desc = "Close other buffers" })

-- Windows / splits
map("n", "<leader>Ws", "<cmd>split<cr>", { desc = "Horizontal split" })
map("n", "<leader>Wv", "<cmd>vsplit<cr>", { desc = "Vertical split" })
map("n", "<leader>Wc", "<cmd>close<cr>", { desc = "Close window" })
map("n", "<leader>Wo", "<cmd>only<cr>", { desc = "Close other windows" })
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Cheatsheet
local function open_cheatsheet()
  local path = vim.g.nvim_cheatsheet
  if not path or vim.fn.filereadable(path) == 0 then
    vim.notify("Cheatsheet not found: " .. tostring(path), vim.log.levels.WARN)
    return
  end

  local lines = vim.fn.readfile(path)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].filetype = "markdown"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].modifiable = false

  local width = math.floor(vim.o.columns * 0.7)
  local height = math.floor(vim.o.lines * 0.75)
  local row = math.floor((vim.o.lines - height) / 2 - 1)
  local col = math.floor((vim.o.columns - width) / 2)

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " Neovim Cheatsheet ",
    title_pos = "center",
  })

  vim.wo[win].wrap = false
  vim.wo[win].cursorline = true
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
  vim.keymap.set("n", "<Esc>", "<cmd>close<cr>", { buffer = buf, silent = true })
end
map("n", "<leader>?", open_cheatsheet, { desc = "Cheatsheet" })

-- =========================
-- Telescope
-- =========================
local telescope = require("telescope")
telescope.setup({
  defaults = {
    layout_strategy = "horizontal",
    layout_config = { prompt_position = "top" },
    sorting_strategy = "ascending",
  },
})
pcall(telescope.load_extension, "fzf")

-- =========================
-- Flash (jump navigation)
-- =========================
require("flash").setup({})

map("n", "s", function() require("flash").jump() end, { desc = "Flash" })
map("n", "S", function() require("flash").treesitter() end, { desc = "Flash treesitter" })
map("o", "r", function() require("flash").remote() end, { desc = "Remote flash" })
map("o", "R", function() require("flash").treesitter_search() end, { desc = "Treesitter flash search" })
map("c", "<c-s>", function() require("flash").toggle() end, { desc = "Toggle flash search" })

-- =========================
-- Treesitter
-- =========================
local ts_ok, ts_configs = pcall(require, "nvim-treesitter.configs")
if ts_ok then
  ts_configs.setup({
    highlight = { enable = true },
    indent = { enable = true },
  })
else
  -- Newer nvim-treesitter API (no .configs module)
  local ts = require("nvim-treesitter")
  if ts.setup then
    ts.setup({})
  end
  vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
      pcall(vim.treesitter.start, args.buf)
    end,
  })
end

-- Treesitter textobjects (select/move by function, class, parameter)
pcall(function()
  require("nvim-treesitter-textobjects").setup({
    select = {
      enable = true,
      lookahead = true,
      keymaps = {
        ["af"] = "@function.outer",
        ["if"] = "@function.inner",
        ["ac"] = "@class.outer",
        ["ic"] = "@class.inner",
        ["aa"] = "@parameter.outer",
        ["ia"] = "@parameter.inner",
      },
    },
    move = {
      enable = true,
      set_jumps = true,
      keymaps = {
        ["]f"] = { query = "@function.outer", desc = "Next function" },
        ["[f"] = { query = "@function.outer", desc = "Prev function" },
        ["]c"] = { query = "@class.outer", desc = "Next class" },
        ["[c"] = { query = "@class.outer", desc = "Prev class" },
        ["]a"] = { query = "@parameter.inner", desc = "Next parameter" },
        ["[a"] = { query = "@parameter.inner", desc = "Prev parameter" },
      },
    },
  })
end)

-- =========================
-- Completion (nvim-cmp + LuaSnip)
-- =========================
local cmp = require("cmp")
local luasnip = require("luasnip")
require("luasnip.loaders.from_vscode").lazy_load()

cmp.setup({
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<CR>"] = cmp.mapping.confirm({ select = false }),
    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      else
        fallback()
      end
    end, { "i", "s" }),
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { "i", "s" }),
    ["<C-e>"] = cmp.mapping.abort(),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "path" },
  }, {
    { name = "buffer" },
  }),
  window = {
    completion = cmp.config.window.bordered(),
    documentation = cmp.config.window.bordered(),
  },
})

-- =========================
-- LSP
-- =========================
local capabilities = require("cmp_nvim_lsp").default_capabilities()
vim.lsp.config("*", { capabilities = capabilities })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    local bufnr = args.buf
    local nmap = function(keys, func, desc)
      vim.keymap.set("n", keys, func, { buffer = bufnr, desc = desc })
    end

    nmap("gd", vim.lsp.buf.definition, "Go to definition")
    nmap("gD", vim.lsp.buf.declaration, "Go to declaration")
    nmap("gr", "<cmd>Telescope lsp_references<cr>", "References")
    nmap("gi", vim.lsp.buf.implementation, "Implementation")
    nmap("K", vim.lsp.buf.hover, "Hover")
    nmap("<leader>rn", vim.lsp.buf.rename, "Rename")
    nmap("<leader>ca", vim.lsp.buf.code_action, "Code action")
    nmap("<leader>lf", function() vim.lsp.buf.format({ async = true }) end, "Format")
    nmap("<leader>ls", "<cmd>Telescope lsp_document_symbols<cr>", "Document symbols")
    nmap("<leader>lS", "<cmd>Telescope lsp_workspace_symbols<cr>", "Workspace symbols")

    if client and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
    end
  end,
})

-- Go
vim.lsp.config("gopls", {
  settings = {
    gopls = {
      gofumpt = true,
      staticcheck = true,
      usePlaceholders = true,
      completeUnimported = true,
      analyses = {
        unusedparams = true,
        unreachable = true,
        nilness = true,
        shadow = true,
      },
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        compositeLiteralTypes = true,
        constantValues = true,
        functionTypeParameters = true,
        parameterNames = true,
        rangeVariableTypes = true,
      },
    },
  },
})

-- Rust
vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      cargo = { allFeatures = true },
      checkOnSave = true,
      check = { command = "clippy" },
      inlayHints = {
        bindingModeHints = { enable = true },
        closureReturnTypeHints = { enable = "always" },
        lifetimeElisionHints = { enable = "always", useParameterNames = true },
        parameterHints = { enable = true },
        typeHints = { enable = true },
      },
    },
  },
})

-- Zig
vim.lsp.config("zls", {})

vim.lsp.enable({ "gopls", "rust_analyzer", "zls" })

-- =========================
-- Formatting (conform.nvim)
-- =========================
require("conform").setup({
  formatters_by_ft = {
    go = { "goimports", "gofmt" },
    rust = { "rustfmt" },
    zig = { "zigfmt" },
    nix = { "nixfmt" },
  },
  format_on_save = function(bufnr)
    -- avoid slow formatters blocking too long
    return { timeout_ms = 2000, lsp_fallback = true }
  end,
})

-- =========================
-- Mini / QoL
-- =========================
require("mini.pairs").setup()
require("mini.comment").setup()
require("mini.surround").setup()
require("mini.statusline").setup()
require("mini.icons").setup()
require("mini.ai").setup({})

-- Indent guides (rainbow-ish levels, v3 API)
local ibl_highlights = {
  "IndentBlanklineIndent1", "IndentBlanklineIndent2",
  "IndentBlanklineIndent3", "IndentBlanklineIndent4",
  "IndentBlanklineIndent5", "IndentBlanklineIndent6",
}
for i, color in ipairs(indent_colors) do
  vim.api.nvim_set_hl(0, "IndentBlanklineIndent" .. i, { fg = color, nocombine = true })
end

require("ibl").setup({
  indent = { char = "│", highlight = ibl_highlights },
  scope = { enabled = true, highlight = "IndentBlanklineIndent1" },
  exclude = { filetypes = { "dashboard", "neo-tree", "toggleterm", "help", "Trouble" } },
})

-- Start screen (nvim with no file argument)
require("mini.starter").setup({
  evaluate_single = true,
  header = table.concat({
    "",
    "  ❄   N I X O S   ·   N E O V I M   ❄",
    "",
  }, "\n"),
  items = {
    { name = " Find File", action = "Telescope find_files", section = "Open" },
    { name = " Recent Files", action = "Telescope oldfiles", section = "Open" },
    { name = " Grep", action = "Telescope live_grep", section = "Open" },
    { name = " Config", action = "edit ~/Developer/nixos/home/nvim/init.lua", section = "Config" },
    { name = " Cheatsheet", action = open_cheatsheet, section = "Config" },
    { name = " Quit", action = "qa", section = "Session" },
  },
  footer = "  Space is leader · q to quit",
})

-- =========================
-- Gitsigns
-- =========================
require("gitsigns").setup({
  signs = {
    add = { text = "+" },
    change = { text = "~" },
    delete = { text = "_" },
    topdelete = { text = "‾" },
    changedelete = { text = "~" },
  },
})

-- =========================
-- Which-key
-- =========================
local wk = require("which-key")
wk.setup({})
wk.add({
  { "<leader>f", group = "Find" },
  { "<leader>l", group = "LSP" },
  { "<leader>x", group = "Diagnostics" },
  { "<leader>u", group = "UI" },
})

-- =========================
-- Trouble / Fidget / Oil
-- =========================
require("trouble").setup({})
require("fidget").setup({})
require("oil").setup({
  view_options = { show_hidden = true },
})

-- =========================
-- Noice (cmdline / messages UI)
-- =========================
require("noice").setup({
  presets = {
    bottom_search = true,
    command_palette = false,
    long_message_to_split = true,
  },
})

-- =========================
-- Bufferline
-- =========================
require("bufferline").setup({
  options = {
    diagnostics = "nvim_lsp",
    offsets = {
      {
        filetype = "neo-tree",
        text = "File Explorer",
        highlight = "Directory",
        text_align = "left",
      },
    },
  },
})

-- =========================
-- File tree / Terminal
-- =========================
require("neo-tree").setup({
  close_if_last_window = true,
  filesystem = {
    follow_current_file = { enabled = true },
    hijack_netrw_behavior = "open_default",
    filtered_items = { visible = true, hide_dotfiles = false, hide_gitignored = false },
  },
  window = { width = 32 },
})

require("toggleterm").setup({
  direction = "float",
  float_opts = { border = "rounded" },
  shade_terminals = false,
})

map("n", "<leader>tt", "<cmd>ToggleTerm<cr>", { desc = "Terminal" })
map("t", "<Esc>", [[<C-\><C-n>]], { desc = "Terminal normal mode" })

-- =========================
-- Debugging (DAP)
-- =========================
local dap = require("dap")
local dapui = require("dapui")

dapui.setup()
require("nvim-dap-virtual-text").setup({})

dap.listeners.after.event_initialized["dapui_config"] = function()
  dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
  dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
  dapui.close()
end

-- Go (delve)
require("dap-go").setup()

-- Rust / C / C++ (codelldb)
local codelldb_path = vim.g.codelldb_path or "codelldb"
dap.adapters.codelldb = {
  type = "server",
  port = "${port}",
  executable = {
    command = codelldb_path,
    args = { "--port", "${port}" },
  },
}

local codelldb_config = {
  {
    name = "Launch file",
    type = "codelldb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
  },
}

dap.configurations.rust = codelldb_config
dap.configurations.c = codelldb_config
dap.configurations.cpp = codelldb_config

-- DAP keymaps
map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
map("n", "<leader>dB", function()
  dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, { desc = "Conditional breakpoint" })
map("n", "<leader>dc", dap.continue, { desc = "Continue/Start debug" })
map("n", "<leader>di", dap.step_into, { desc = "Step into" })
map("n", "<leader>do", dap.step_over, { desc = "Step over" })
map("n", "<leader>dO", dap.step_out, { desc = "Step out" })
map("n", "<leader>dr", dap.repl.toggle, { desc = "DAP REPL" })
map("n", "<leader>du", dapui.toggle, { desc = "DAP UI" })
map("n", "<leader>dt", function() require("dap-go").debug_test() end, { desc = "Debug Go test" })

-- =========================
-- Tests (neotest)
-- =========================
local neotest = require("neotest")
neotest.setup({
  adapters = {
    require("neotest-golang")({
      go_test_args = { "-count=1", "-timeout=60s" },
    }),
  },
})

map("n", "<leader>tn", function() neotest.run.run() end, { desc = "Test nearest" })
map("n", "<leader>tf", function() neotest.run.run(vim.fn.expand("%")) end, { desc = "Test file" })
map("n", "<leader>ts", function() neotest.summary.toggle() end, { desc = "Test summary" })
map("n", "<leader>to", function() neotest.output.open({ enter = true }) end, { desc = "Test output" })

-- =========================
-- Rust crates (Cargo.toml)
-- =========================
require("crates").setup({})

-- Extend which-key groups
wk.add({
  { "<leader>d", group = "Debug" },
  { "<leader>t", group = "Tests" },
})

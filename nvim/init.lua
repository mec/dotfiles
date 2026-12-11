-- Neovim config

-- leader is space; set before any mappings
vim.g.mapleader = " "

-- use nvim-tree instead of the built-in netrw file browser
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- editor
-- (encoding, backspace, hlsearch, wildmenu, autoindent and ruler are
-- already on by default in Neovim)
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.swapfile = false
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.equalalways = true
vim.opt.lazyredraw = true
vim.opt.confirm = true
vim.opt.cmdheight = 1

-- indenting and whitespace
vim.opt.smartindent = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.shiftround = true
vim.opt.expandtab = true

-- gutter and guides
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.signcolumn = "yes"
vim.opt.colorcolumn = "81,101"

-- spelling
vim.opt.spelllang = "en_gb"

-- completion: current buffer, included files, buffer list, unloaded buffers,
-- windows, tags and spelling (when spelling is on)
vim.opt.wildmode = "list:longest,full"
vim.opt.complete = ".,i,b,w,u,t,kspell"

-- language servers first: "o" uses omnifunc, which Neovim points at the
-- language server when one attaches
vim.opt.complete:prepend("o")
vim.opt.completeopt = { "menuone", "popup" }

-- Tab completes after a word and indents otherwise (like VimCompletesMe)
local function tab_complete(next_key)
  return function()
    if vim.fn.pumvisible() == 1 then return next_key end
    local col = vim.fn.col(".") - 1
    if col == 0 or vim.fn.getline("."):sub(col, col):match("%s") then
      return next_key == "<C-n>" and "<Tab>" or "<S-Tab>"
    end
    return next_key
  end
end
vim.keymap.set("i", "<Tab>", tab_complete("<C-n>"), { expr = true })
vim.keymap.set("i", "<S-Tab>", tab_complete("<C-p>"), { expr = true })

-- file types: .tf is Terraform (not TinyFugue). (.env files get Neovim's own
-- "env" file type, with its own highlighting.)
vim.filetype.add({ extension = { tf = "terraform" } })

-- reload this config
vim.api.nvim_create_user_command("Src", "source $MYVIMRC", {})

-- vim-plug: install it on first run
local data_dir = vim.fn.stdpath("data")
local plug_path = data_dir .. "/site/autoload/plug.vim"
if vim.fn.empty(vim.fn.glob(plug_path)) == 1 then
  vim.fn.system({
    "curl", "-fLo", plug_path, "--create-dirs",
    "https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim",
  })
  vim.cmd.source(plug_path)
  vim.api.nvim_create_autocmd("VimEnter", {
    command = "PlugInstall --sync | source $MYVIMRC",
  })
end

-- plugins
local Plug = vim.fn["plug#"]
vim.call("plug#begin", data_dir .. "/plugged")
  Plug("RRethy/base16-nvim")
  Plug("rawnly/rex-themes")
  Plug("dense-analysis/ale")
  Plug("janko/vim-test")
  Plug("airblade/vim-gitgutter")
  Plug("nvim-tree/nvim-tree.lua")
  Plug("ibhagwan/fzf-lua")
  Plug("tpope/vim-endwise")
  Plug("tpope/vim-rails")
  Plug("alvan/vim-closetag")
  Plug("nvim-lualine/lualine.nvim")
  Plug("ludovicchabant/vim-gutentags") -- keeps tags files up to date (used by completion and Ctrl-])
vim.call("plug#end")

-- colours
vim.o.termguicolors = true

-- column guides and cursor line: just off the background (see lua/subtle_highlights.lua)
require("subtle_highlights").setup({ amount = 0.06 })

vim.cmd.colorscheme("rex-merino-dark")

-- LSP: language servers configured in lsp/<name>.lua
vim.lsp.enable({ "ruby_lsp", "herb_ls", "stylelint_lsp", "tflint" })

-- ALE: linters without a language server
-- only run the linters listed here
vim.g.ale_linters_explicit = 1
-- tools with a language server run through Neovim's LSP instead (see lsp/)
vim.g.ale_linters = {
  ["*"] = { "cspell" },
  ruby = { "cspell" },
  eruby = { "cspell" }, -- plus erblint where the project has it (after/ftplugin/eruby.lua)
  gitcommit = { "gitlint", "cspell" },
  javascript = { "eslint", "cspell" },
  typescript = { "eslint", "cspell" },
}
vim.g.ale_fixers = {
  ["*"] = { "remove_trailing_lines", "trim_whitespace" },
  markdown = { "prettier" },
}
vim.g.ale_fix_on_save = 1

-- run Ruby tools through bundler so they use the project's versions
vim.g.ale_eruby_erblint_executable = "bundle"

-- spell checking with the shared cspell config
vim.g.ale_cspell_options = "--config ~/cspell.config.yml"
vim.g.ale_cspell_use_global = 1

-- ALE and LSP both report through Neovim's diagnostics; signs and messages are set here
vim.diagnostic.config({
  virtual_text = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = ">>",
      [vim.diagnostic.severity.WARN] = "--",
    },
  },
})

-- vim-test
vim.g["test#custom_strategies"] = { rex = require("rex_test") }
vim.g["test#strategy"] = "rex"
vim.g["test#neovim#term_position"] = "botright 30"
vim.g["test#enabled_runners"] = { "ruby#rspec", "ruby#minitest", "javascript#jest" }
vim.g["test#ruby#rspec#executable"] = "NO_COVERAGE=true bin/rspec"
vim.g["test#ruby#use_binstubs"] = 1

vim.api.nvim_create_user_command("TestLastFailures", "TestLast --only-failures", {})

local map = function(lhs, rhs) vim.keymap.set("n", lhs, rhs, { silent = true }) end
map("<leader>t", "<cmd>TestFile<cr>")
map("<leader>s", "<cmd>TestNearest<cr>")
map("<leader>l", "<cmd>TestLast<cr>")
map("<leader>a", "<cmd>TestSuite<cr>")
map("<leader>gt", "<cmd>TestVisit<cr>")
map("<leader>L", "<cmd>TestLastFailures<cr>")

-- gitgutter
-- list hunks in the quickfix window (current file, or all files)
map("<leader>gs", "<cmd>GitGutterQuickFixCurrentFile | copen 20<cr>")
map("<leader>gsa", "<cmd>GitGutterQuickFix | copen 20<cr>")
-- stage the hunk under the cursor
map("<leader>gg", "<cmd>GitGutterStageHunk<cr>")

-- nvim-tree: file tree on the right, toggled with -
-- (no icon font: file icons and git marks are off, folder arrows are plain characters)
local ok, nvim_tree = pcall(require, "nvim-tree")
if ok then
  nvim_tree.setup({
    view = { side = "right", width = 80 },
    filters = { dotfiles = false },
    actions = { open_file = { quit_on_open = true } },
    renderer = {
      root_folder_label = false,
      icons = {
        show = { file = false, folder = false, folder_arrow = true, git = false },
        glyphs = {
          folder = { arrow_closed = "▸", arrow_open = "▾" },
        },
      },
    },
  })
  map("-", "<cmd>NvimTreeToggle<cr>")
end

-- fzf-lua: fuzzy finding with fzf; buffers, and files/content search outside Rex
local ok, fzf = pcall(require, "fzf-lua")
if ok then
  fzf.setup({
    winopts = { height = 0.5, width = 1, row = 1, col = 0, border = "none" },
    defaults = { file_icons = false, git_icons = false },
    grep = { rg_opts = "--with-filename --line-number --no-heading --color=always --smart-case" },
  })
  -- files and content search run fzf in a Rex pane (see lua/rex_fzf.lua)
  local rex_fzf = require("rex_fzf")
  map("<leader>f", rex_fzf.files)
  map("<leader>b", "<cmd>FzfLua buffers<cr>")
  -- every line in the project, filtered as you type (like the old :Find)
  map("<leader>F", rex_fzf.grep)
end

-- closetag: close HTML tags as you type them
vim.g.closetag_filenames = "*.html,*.erb"

-- lualine: status line with plain ASCII separators and no icons
local ok, lualine = pcall(require, "lualine")
if ok then
  lualine.setup({
    options = {
      theme = "auto",
      icons_enabled = false,
      section_separators = "",
      component_separators = "|",
    },
  })
end

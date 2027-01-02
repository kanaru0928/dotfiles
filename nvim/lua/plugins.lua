local jetpackfile = vim.fn.stdpath("data") .. "/site/pack/jetpack/opt/vim-jetpack/plugin/jetpack.vim"
local jetpackurl = "https://raw.githubusercontent.com/tani/vim-jetpack/master/plugin/jetpack.vim"
if vim.fn.filereadable(jetpackfile) == 0 then
	vim.fn.system(string.format("curl -fsSLo %s --create-dirs %s", jetpackfile, jetpackurl))
end

vim.cmd("packadd vim-jetpack")

require("jetpack.packer").add({
	{ "tani/vim-jetpack" },
	{ "catppuccin/nvim", as = "catppuccin" },
	{ "nvim-lualine/lualine.nvim" },
	{ "zbirenbaum/copilot.lua", lazy = false },
  { "nvim-tree/nvim-web-devicons", lazy = false },
  { "stevearc/oil.nvim", lazy = false },
  { "malewicz1337/oil-git.nvim", lazy = false },
  { "sindrets/diffview.nvim" },
  { "lewis6991/gitsigns.nvim" },
  { "okuuva/auto-save.nvim" },
  { "nvim-treesitter/nvim-treesitter", lazy = false, run = ":TSUpdate" },
  { "MeanderingProgrammer/render-markdown.nvim" },
  { "HakonHarnes/img-clip.nvim" },
  { "3rd/image.nvim" },
  { "lervag/vimtex", lazy = false },
  { "neovim/nvim-lspconfig" },
  { "mason-org/mason.nvim" },
  { "mason-org/mason-lspconfig.nvim" },
  { "rafamadriz/friendly-snippets" },
  { "fang2hou/blink-copilot" },
  { "saghen/blink.cmp", tag = "v1.10.2" },
  { "windwp/nvim-autopairs" },
  { "nvim-lua/plenary.nvim" },
  { "nvim-telescope/telescope.nvim" },
  { "nvim-telescope/telescope-fzf-native.nvim", run = "make" },
  { "pwntester/octo.nvim" },
  { "coder/claudecode.nvim" },
  { "emela-lang/emela", rtp = "editors/nvim" },
  { "vim-denops/denops.vim" },
  { "vim-skk/skkeleton" }
})

local jetpack = require("jetpack")

-- jetpack は runtimepath の末尾に追加するため、標準の ftplugin/tex.vim が先に読まれて vimtex が無効になる。先頭に移して防ぐ
local vimtex_path = vim.fn.stdpath("data") .. "/site/pack/jetpack/opt/vimtex/"
vim.opt.runtimepath:remove(vimtex_path)
vim.opt.runtimepath:prepend(vimtex_path)

-- 既定は ~/.latexmkrc の uplatex + dvipdfmx。`%! TEX program = lualatex` を書いたファイルだけ lualatex でビルドする
vim.g.vimtex_compiler_latexmk_engines = {
	_ = "-pdfdvi",
	lualatex = "-lualatex",
}
vim.g.vimtex_view_method = "skim"

for _, name in ipairs(jetpack.names()) do
	if not jetpack.tap(name) then
		jetpack.sync()
		break
	end
end

require("catppuccin").setup({
	flavour = "mocha",
})

vim.cmd.colorscheme("catppuccin-mocha")

vim.cmd([[
  highlight Normal guibg=none
  highlight NonText guibg=none
  highlight Normal ctermbg=none
  highlight NonText ctermbg=none
  highlight NormalNC guibg=none
  highlight NormalSB guibg=none
]])

require("lualine").setup({ options = { theme = "catppuccin-mocha" } })

local oil = require("oil")

local function with_entry_path(cmd)
	return function()
		local entry = oil.get_cursor_entry()
		local dir = oil.get_current_dir()
		if entry and dir then
			vim.cmd(cmd .. " " .. vim.fn.fnameescape(dir .. entry.name))
		end
	end
end

oil.setup({
	view_options = {
		show_hidden = true,
	},
	float = {
		border = "rounded",
		max_width = 0.8,
		max_height = 0.9,
	},
	keymaps = {
		["gd"] = { with_entry_path("DiffviewOpen --"), mode = "n", desc = "Diffview Open" },
		["gh"] = { with_entry_path("DiffviewFileHistory"), mode = "n", desc = "Diffview File History" },
		["gp"] = { "actions.paste_from_system_clipboard", mode = "n" },
		["<Leader>as"] = { "<cmd>ClaudeCodeTreeAdd<CR>", mode = "n", desc = "Add file to Claude" },
	},
})

require("oil-git").setup()

require("gitsigns").setup()

require("copilot").setup({
	suggestion = { enabled = false },
	panel = { enabled = false },
})

require("claudecode").setup()

-- octo.nvim のバッファ（buftype=acwrite）は保存すると GitHub に送信されるため、通常のファイルだけを保存する
require("auto-save").setup({
	condition = function(buf)
		return vim.bo[buf].buftype == ""
	end,
})

require("nvim-treesitter").install({ "html", "latex", "yaml", "astro", "typescript", "css" })

require("render-markdown").setup()

require("img-clip").setup({
	default = {
		relative_to_current_file = true,
	},
})

-- Ghostty は kitty graphics protocol に対応している。luarock の magick を避け、ImageMagick の CLI で画像を変換する
require("image").setup({
	backend = "kitty",
	processor = "magick_cli",
})

require("mason").setup()

require("mason-lspconfig").setup({
	ensure_installed = { "lua_ls", "texlab", "gopls" },
})

-- npm を使わないため、以下のサーバーは mason ではなく pnpm でグローバルに導入する
-- pnpm add -g typescript vscode-langservers-extracted @olrtg/emmet-language-server @astrojs/language-server
vim.lsp.enable({ "tsc", "html", "cssls", "emmet_language_server", "astro" })

-- vize はプロジェクトの devDependencies に入れる前提。モノレポに備えて上の階層の node_modules/.bin まで探し、なければ PATH を使う
local function find_vize(root)
	local dirs = { root }
	for dir in vim.fs.parents(root) do
		table.insert(dirs, dir)
	end
	for _, dir in ipairs(dirs) do
		local path = dir .. "/node_modules/.bin/vize"
		if vim.fn.executable(path) == 1 then
			return path
		end
	end
	return "vize"
end

vim.lsp.config("vize", {
	cmd = function(dispatchers, config)
		local vize = find_vize(config.root_dir or vim.fn.getcwd())
		return vim.lsp.rpc.start({ vize, "lsp" }, dispatchers)
	end,
	filetypes = { "vue" },
	root_markers = { "package.json", ".git" },
})
vim.lsp.enable({ "vize" })

vim.lsp.config("emela", {
	cmd = { "emela", "lsp" },
	filetypes = { "emela" },
	root_markers = { "Pome.toml", ".git" },
})
vim.lsp.enable({ "emela" })

require("python-lsp")

require("blink.cmp").setup({
	keymap = { preset = "default" },
	sources = {
		default = { "lsp", "path", "snippets", "buffer", "copilot" },
		providers = {
			copilot = {
				name = "copilot",
				module = "blink-copilot",
				score_offset = 100,
				async = true,
			},
		},
	},
	fuzzy = { implementation = "prefer_rust_with_warning" },
})

require("nvim-autopairs").setup()

-- LaTeX の数式は $ ではなく \( \) と \[ \] を使う
local Rule = require("nvim-autopairs.rule")
require("nvim-autopairs").add_rules({
	Rule("\\(", "\\)", "tex"),
	Rule("\\[", "\\]", "tex"),
})

require("telescope").load_extension("fzf")

-- skkeleton は denops 経由で動くため deno が必要。辞書は ~/.skk/SKK-JISYO.L に手動で置く
vim.api.nvim_create_autocmd("User", {
	pattern = "skkeleton-initialize-pre",
	callback = function()
		vim.fn["skkeleton#config"]({
			globalDictionaries = { vim.fn.expand("~/.skk/SKK-JISYO.L") },
		})
	end,
})

require("octo").setup({
	picker_config = {
		-- <C-b> は herdr と被るため変更する
		mappings = { open_in_browser = { lhs = "<C-g>" } },
	},
})

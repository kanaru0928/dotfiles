vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local opt = vim.opt

opt.number = true
opt.relativenumber = true

opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true

opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.showmatch = true

opt.showmode = false
opt.cursorline = true
opt.virtualedit = block
opt.display = lastline

opt.backup = false
opt.writebackup = true
opt.swapfile = false

opt.clipboard = "unnamedplus"

opt.termguicolors = true

-- インサートモードを抜けたら英数入力に戻す（macism が必要）
if vim.fn.executable("macism") == 1 then
	vim.api.nvim_create_autocmd("InsertLeave", {
		callback = function()
			vim.fn.jobstart({ "macism", "com.apple.inputmethod.Kotoeri.RomajiTyping.Roman" })
		end,
	})
end

-- Neovim は .mdx を検出せず conf 扱いになるため、markdown として開く
vim.filetype.add({ extension = { mdx = "markdown" } })

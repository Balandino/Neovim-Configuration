vim.opt.termguicolors = true
vim.opt.bg = "dark"

vim.diagnostic.config({ virtual_lines = true })

vim.opt.wildmenu = true
vim.opt.wildmode = "full"
vim.opt.hlsearch = true

vim.opt.signcolumn = "yes"
vim.opt.undofile = true
vim.opt.autoread = true

vim.opt.showtabline = 0
vim.opt.laststatus = 3
vim.opt.relativenumber = true
vim.opt.number = true
vim.opt.tabstop = 3
vim.opt.shiftwidth = 3
vim.opt.expandtab = true
vim.opt.textwidth = 0
vim.opt.wrap = true
-- vim.opt.fileformat = 'unix' -- Prevents ^M appearing at end of lines on formatting (^M = \r sign on Windows?, use %s/\r//g to remove manually)
vim.opt.hidden = true
vim.opt.undodir = vim.fn.stdpath("config") .. "/history" -- '/' Should function on Windows as as well
vim.opt.splitright = true

-- This hides the cursorline, despite the colour being configured below
-- This shows it on neominimap, but not in the editor itself
-- vim.opt.cursorline = true

-- Set cursorline as red
vim.api.nvim_create_autocmd("ColorScheme", {
	callback = function()
		vim.api.nvim_set_hl(0, "CursorLine", {
			ctermbg = "darkred",
			ctermfg = "white",
			bg = "darkred",
			fg = "white",
		})

		-- Swap with above command for Grubbox Grey
		-- 		vim.api.nvim_set_hl(0, "CursorLine", { bg = "#3c3836" })
	end,
})

vim.opt.foldmethod = "expr"
-- vim.opt.foldnestmax = 1
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.cmd("set nofoldenable")

-- Prevent code folding upon file open
vim.api.nvim_create_augroup("folding", { clear = true })

vim.api.nvim_create_autocmd({ "BufReadPost", "FileReadPost" }, {
	group = "folding",
	pattern = "*",
	callback = function()
		vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("zR", true, false, true), "n", true)
	end,
})

-- Remove whitespace at the end of lines before saving
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
	pattern = { "*" },
	callback = function()
		local save_cursor = vim.fn.getpos(".")
		vim.cmd([[%s/\s\+$//e]])
		vim.fn.setpos(".", save_cursor)
	end,
})

-- Automatically reload files modified outside of Neovim
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
	pattern = "*",
	callback = function()
		if vim.fn.getcmdwintype() == "" then
			vim.cmd("checktime")
		end
	end,
})

-- Required Atuocommand for jsonpath.nvim
vim.api.nvim_create_autocmd("FileType", {
	pattern = "json",
	callback = function(args)
		vim.opt_local.winbar = "%{%v:lua.require'jsonpath'.get()%}"
		vim.keymap.set("n", "y<C-p>", function()
			vim.fn.setreg("+", require("jsonpath").get())
		end, { desc = "Copy json path", buffer = args.buf })
	end,
})

-- Helm Filetype Detection
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	pattern = { "Chart.yaml", "values.yaml", "*/templates/*.yaml", "*/templates/*.tpl" },
	callback = function()
		vim.opt_local.filetype = "helm"
	end,
})

-- Docker Compose Filetype Detection
vim.filetype.add({
	filename = {
		["docker-compose.yml"] = "yaml.docker-compose",
		["docker-compose.yaml"] = "yaml.docker-compose",
		["compose.yml"] = "yaml.docker-compose",
		["compose.yaml"] = "yaml.docker-compose",
	},
})

-- Display startup time
vim.api.nvim_create_autocmd("VimEnter", {
	callback = function()
		local stats = require("lazy").stats()
		vim.schedule(function()
			print(string.format("Neovim loaded in %.2fms", stats.startuptime))
		end)
	end,
})

vim.api.nvim_create_autocmd({ "BufEnter" }, {
	pattern = "JenkinsFile*",
	callback = function()
		vim.bo.filetype = "groovy"
	end,
})

vim.api.nvim_create_autocmd({ "BufEnter" }, {
	pattern = "Jenkins*",
	callback = function()
		vim.bo.filetype = "groovy"
	end,
})

vim.api.nvim_create_augroup("comment_symbol", { clear = true })

-- Changes the default comment when using gcc from /* */ to // for C, C++, and Java
vim.api.nvim_create_autocmd("FileType", {
	group = "comment_symbol",
	pattern = { "c", "cpp", "java" },
	callback = function()
		vim.api.nvim_set_option_value("commentstring", "// %s", { buf = 0 })
	end,
})

-- Sets the comment string to # for terraform-vars and terraform files
vim.api.nvim_create_autocmd("FileType", {
	group = "comment_symbol",
	pattern = { "terraform-vars", "terraform" },
	callback = function()
		vim.api.nvim_set_option_value("commentstring", "# %s", { buf = 0 })
	end,
})

-- nginx formatting defaults to 4
vim.api.nvim_create_autocmd("FileType", {
	pattern = "nginx",
	callback = function()
		vim.opt_local.tabstop = 4
		vim.opt_local.shiftwidth = 4
	end,
})

---@diagnostic disable-next-line: undefined-field
if vim.loop.os_uname().sysname == "Windows" then
	print("PowerShell!")
	local powershell_options = {
		shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell",
		shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;",
		shellredir = "-RedirectStandardOutput %s -NoNewWindow -Wait",
		shellpipe = "2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode",
		shellquote = "",
		shellxquote = "",
	}

	for option, value in pairs(powershell_options) do
		vim.opt[option] = value
	end
end

-- Places yanks in system clipboard for pasting into other programs
-- Should still work with P in nvim
-- vim.opt.clipboard = 'unnamedplus'

-- vim.cmd("highlight Normal guibg=none") -- Makes the background transparent
-- if vim.fn.has('unix') == 1 then
-- if vim.fn.has("win32") == 1 then

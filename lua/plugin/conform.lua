require("conform").setup({
	formatters_by_ft = {
		css = { "prettierd" },
		javascript = { "prettierd" },
		html = { "prettierd" },
		python = { "ruff_organize_imports", "ruff_format" },
		terraform = { "terraform_fmt" },
		["terraform-vars"] = { "terraform_fmt" },
		lua = { "stylua" },
		yaml = { "yamlfix" },
		go = { "gofumpt" },
		dockerfile = { "lsp_format" },
		nginx = { "nginxfmt" },
	},

	notify_on_error = true,
	format_on_save = false,

	vim.api.nvim_create_autocmd("BufWritePre", {
		pattern = { "*.css", "*.js", "*.html", "*.py", "*.tf", "*.tfvars", "*.lua", "*.yaml", "*.yml", "*.go", "Dockerfile", "*.conf" },
		callback = function(args)
			-- Guard against conf files that aren't nginx
			if vim.fn.expand("%:t"):match("%.conf$") and vim.bo.filetype ~= "nginx" then
				return
			end

			require("conform").format({
				bufnr = args.buf,
				lsp_fallback = false, -- Avoid to prevent cursor jumping
				async = false, -- Avoid to prevent cursor jumping
				timeout_ms = 5000,
			})
		end,
	}),
})

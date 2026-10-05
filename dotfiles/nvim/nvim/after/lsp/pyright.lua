---@type vim.lsp.Config
return {
	settings = {
		pyright = {
			disableOrganizeImports = true, -- Use Ruff's import organizer
		},
		python = {
			analysis = {
				ignore = { "*" }, -- Use Ruff for linting diagnostics
			},
		},
	},
}

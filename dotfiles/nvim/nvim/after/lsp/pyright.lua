---@type vim.lsp.Config
return {
	settings = {
		pyright = {
			disableOrganizeImports = true, -- Use Ruff's import organizer
		},
		-- Pyright keeps type-checking diagnostics; style/lint diagnostics come from Ruff
	},
}

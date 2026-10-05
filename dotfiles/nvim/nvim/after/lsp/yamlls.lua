---@type vim.lsp.Config
return {
	settings = {
		yaml = {
			-- Disable the built-in schema store so SchemaStore.nvim's catalog is used
			schemaStore = { enable = false, url = "" },
			schemas = require("schemastore").yaml.schemas(),
			keyOrdering = false,
		},
	},
}

---@type vim.lsp.Config
return {
	on_attach = function(client)
		client.server_capabilities.hoverProvider = false -- Use Pyright's hover provider
	end,
}

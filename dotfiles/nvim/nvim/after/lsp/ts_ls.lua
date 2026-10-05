-- Vue support through @vue/typescript-plugin shipped with Mason's vue-language-server
---@type vim.lsp.Config
return {
	init_options = {
		plugins = {
			{
				name = "@vue/typescript-plugin",
				location = vim.fs.joinpath(
					vim.fn.stdpath("data") --[[@as string]],
					"mason/packages/vue-language-server/node_modules/@vue/language-server"
				),
				languages = { "vue" },
			},
		},
	},
	filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
}

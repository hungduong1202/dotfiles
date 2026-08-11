return {
	-- 1. Cấu hình blink.cmp (Autocomplete Engine)
	{
		"saghen/blink.cmp",
		event = "InsertEnter",
		version = "1.*", -- Sử dụng bản v1 ổn định
		dependencies = {
			"folke/lazydev.nvim",
			{ "saghen/blink.lib", lazy = true },
		},
		---@module 'blink.cmp'
		---@type blink.cmp.Config
		opts = {
			keymap = {
				preset = "default",
				["<Enter>"] = { "accept", "fallback" },
				["<Tab>"] = { "snippet_forward", "fallback" },
				["<S-Tab>"] = { "snippet_backward", "fallback" },
			},
			appearance = {
				nerd_font_variant = "mono",
			},
			completion = {
				documentation = { auto_show = true, auto_show_delay_ms = 300 },
				ghost_text = { enabled = true },
			},
			sources = {
				default = { "lsp", "path", "snippets", "buffer", "lazydev" },
				providers = {
					lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
				},
			},
			signature = { enabled = true },
		},
	},
}

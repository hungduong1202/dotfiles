return {
	-- Auto close / rename html, jsx, vue, svelte tags
	{
		"windwp/nvim-ts-autotag",
		event = { "BufReadPre", "BufNewFile" },
		opts = {},
	},
}

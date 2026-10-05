return {
	"akinsho/bufferline.nvim",
	event = "VeryLazy",
	dependencies = "nvim-mini/mini.icons",
	config = function()
		require("bufferline").setup({})
	end,
}

return {
	"stevearc/oil.nvim",
	---@module 'oil'
	---@type oil.SetupOpts
	-- not lazy: lets `nvim .` / `:e dir/` open oil instead of netrw
	lazy = false,
	opts = { default_file_explorer = true },
	-- Optional dependencies
	dependencies = { { "nvim-mini/mini.icons", opts = {} } },
	keys = {
		{
			"-",
			function()
				require("oil").open_float()
			end,
			desc = "Open parent directory",
		},
	},
}

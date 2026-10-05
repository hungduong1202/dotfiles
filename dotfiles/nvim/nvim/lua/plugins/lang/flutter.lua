return {
	"nvim-flutter/flutter-tools.nvim",
	ft = "dart",
	dependencies = { "nvim-lua/plenary.nvim" }, -- vim.ui.select/input are provided by snacks.nvim
	keys = {
		{
			"<leader>fp",
			function()
				require("custom.flutter").pick()
			end,
			ft = "dart",
			desc = "Flutter Command Picker",
		},
	},
	opts = function()
		return {
			ui = { border = "rounded" },
			decorations = {
				statusline = { app_version = true, device = true },
			},
			debugger = { enabled = true },
			widget_guides = { enabled = true },
			lsp = {
				-- flutter-tools starts dartls itself (bypasses vim.lsp.config), so pass blink capabilities explicitly
				capabilities = require("blink.cmp").get_lsp_capabilities(),
				color = { enabled = true },
				settings = {
					completeFunctionCalls = true,
					renameFilesWithClasses = "prompt",
					updateImportsOnRename = true,
				},
			},
		}
	end,
	config = function(_, opts)
		require("flutter-tools").setup(opts)
		require("custom.flutter").setup()
	end,
}

return {
	-- File manager as a buffer. Not lazy: lets `nvim .` / `:e dir/` open oil instead of netrw
	{
		"stevearc/oil.nvim",
		lazy = false,
		dependencies = { "nvim-mini/mini.icons" },
		---@module 'oil'
		---@type oil.SetupOpts
		opts = { default_file_explorer = true },
		keys = {
			{
				"-",
				function()
					require("oil").open_float()
				end,
				desc = "Open parent directory",
			},
		},
	},

	{
		"MagicDuck/grug-far.nvim",
		cmd = "GrugFar",
		opts = {},
		keys = {
			{ "<leader>sr", "<cmd>GrugFar<cr>", mode = { "n", "x" }, desc = "Search / replace (GrugFar)" },
		},
	},

	{
		"folke/persistence.nvim",
		event = "BufReadPre",
		opts = {},
		keys = {
			{
				"<leader>qs",
				function()
					require("persistence").load()
				end,
				desc = "Restore Session",
			},
			{
				"<leader>qS",
				function()
					require("persistence").select()
				end,
				desc = "Select Session",
			},
			{
				"<leader>ql",
				function()
					require("persistence").load({ last = true })
				end,
				desc = "Restore Last Session",
			},
			{
				"<leader>qd",
				function()
					require("persistence").stop()
				end,
				desc = "Don't Save Current Session",
			},
		},
	},

	{
		"folke/todo-comments.nvim",
		event = { "BufReadPost", "BufNewFile" },
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {},
		keys = {
			{
				"]t",
				function()
					require("todo-comments").jump_next()
				end,
				desc = "Next Todo Comment",
			},
			{
				"[t",
				function()
					require("todo-comments").jump_prev()
				end,
				desc = "Previous Todo Comment",
			},
			{
				"<leader>st",
				function()
					Snacks.picker.todo_comments()
				end,
				desc = "Search Todo Comments",
			},
		},
	},

	-- <C-h/j/k/l> across nvim splits and tmux panes (pairs with tmux vim-tmux-navigator)
	{
		"alexghergh/nvim-tmux-navigation",
		event = "VeryLazy",
		opts = {
			disable_when_zoomed = true,
			keybindings = {
				left = "<C-h>",
				down = "<C-j>",
				up = "<C-k>",
				right = "<C-l>",
				last_active = "<C-\\>",
				next = "<C-Space>",
			},
		},
	},
}

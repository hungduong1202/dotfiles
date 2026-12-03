return {
	-- Colorscheme (integrations for lazy-installed plugins are auto-detected)
	{
		"catppuccin/nvim",
		name = "catppuccin",
		lazy = false,
		priority = 1000,
		opts = {
			flavour = "mocha",
			transparent_background = true,
			float = { transparent = true },
		},
		config = function(_, opts)
			require("catppuccin").setup(opts)
			vim.cmd.colorscheme("catppuccin")
		end,
	},

	-- Icons: serve plugins that `require("nvim-web-devicons")` from mini.icons
	{
		"nvim-mini/mini.icons",
		lazy = true,
		version = false,
		opts = {},
		init = function()
			package.preload["nvim-web-devicons"] = function()
				require("mini.icons").mock_nvim_web_devicons()
				return package.loaded["nvim-web-devicons"]
			end
		end,
	},

	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-mini/mini.icons" },
		opts = {
			options = {
				theme = "auto",
				globalstatus = true,
				component_separators = { left = "", right = "" },
				section_separators = { left = "", right = "" },
			},
			sections = {
				lualine_x = {
					{
						-- Flutter device / app version (set by flutter-tools decorations)
						function()
							local d = vim.g.flutter_tools_decorations or {}
							return table.concat(
								vim.tbl_filter(function(v)
									return v and v ~= ""
								end, { d.device, d.app_version }),
								" "
							)
						end,
						cond = function()
							return vim.bo.filetype == "dart" and vim.g.flutter_tools_decorations ~= nil
						end,
						icon = "",
					},
					"encoding",
					"fileformat",
					"filetype",
				},
			},
		},
	},

	{
		"akinsho/bufferline.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-mini/mini.icons" },
		keys = {
			{ "<S-h>", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev buffer" },
			{ "<S-l>", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
			{ "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Toggle pin" },
		},
		opts = function()
			return {
				highlights = require("catppuccin.special.bufferline").get_theme(),
				options = {
					close_command = function(n)
						Snacks.bufdelete(n)
					end,
					diagnostics = "nvim_lsp",
					always_show_bufferline = false,
					offsets = {
						{ filetype = "snacks_layout_box" },
					},
				},
			}
		end,
	},

	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			preset = "helix",
			delay = 200,
			spec = {
				{ "<leader>b", group = "Buffer" },
				{ "<leader>c", group = "Code", mode = { "n", "x" } },
				{ "<leader>d", group = "Debug" },
				{ "<leader>f", group = "Flutter" },
				{ "<leader>g", group = "Git" },
				{ "<leader>h", group = "Git Hunk", mode = { "n", "v" } },
				{ "<leader>q", group = "Session" },
				{ "<leader>s", group = "Search" },
				{ "<leader>u", group = "UI / Toggle" },
				{ "<leader>x", group = "Diagnostics" },
				{ "[", group = "Prev" },
				{ "]", group = "Next" },
				{ "g", group = "Goto" },
				{ "gs", group = "Surround" },
			},
		},
		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({ global = false })
				end,
				desc = "Buffer Local Keymaps (which-key)",
			},
		},
	},

	{
		"sphamba/smear-cursor.nvim",
		event = "VeryLazy",
		opts = {
			stiffness = 0.8,
			trailing_stiffness = 0.6,
			stiffness_insert_mode = 0.7,
			trailing_stiffness_insert_mode = 0.7,
			damping = 0.95,
			damping_insert_mode = 0.95,
			distance_stop_animating = 0.5,
			legacy_computing_symbols_support = true,
		},
	},

	{
		"nvzone/showkeys",
		cmd = "ShowkeysToggle",
		opts = { maxkeys = 5 },
	},
}

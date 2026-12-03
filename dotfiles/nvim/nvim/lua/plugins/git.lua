return {
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			signs = {
				add = { text = "+" },
				change = { text = "~" },
				delete = { text = "_" },
				topdelete = { text = "‾" },
				changedelete = { text = "~" },
			},

			on_attach = function(bufnr)
				local gitsigns = require("gitsigns")

				local function map(mode, l, r, desc)
					vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
				end

				-- Navigation
				map("n", "]c", function()
					if vim.wo.diff then
						vim.cmd.normal({ "]c", bang = true })
					else
						gitsigns.nav_hunk("next")
					end
				end, "Next git change")
				map("n", "[c", function()
					if vim.wo.diff then
						vim.cmd.normal({ "[c", bang = true })
					else
						gitsigns.nav_hunk("prev")
					end
				end, "Prev git change")

				-- Actions
				map("v", "<leader>hs", function()
					gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "Stage hunk")
				map("v", "<leader>hr", function()
					gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "Reset hunk")
				map("n", "<leader>hs", gitsigns.stage_hunk, "Stage hunk")
				map("n", "<leader>hr", gitsigns.reset_hunk, "Reset hunk")
				map("n", "<leader>hS", gitsigns.stage_buffer, "Stage buffer")
				map("n", "<leader>hR", gitsigns.reset_buffer, "Reset buffer")
				map("n", "<leader>hp", gitsigns.preview_hunk, "Preview hunk")
				map("n", "<leader>hi", gitsigns.preview_hunk_inline, "Preview hunk inline")
				map("n", "<leader>hb", function()
					gitsigns.blame_line({ full = true })
				end, "Blame line")
				map("n", "<leader>hd", gitsigns.diffthis, "Diff against index")
				map("n", "<leader>hD", function()
					gitsigns.diffthis("@")
				end, "Diff against last commit")

				-- Text object
				map({ "o", "x" }, "ih", gitsigns.select_hunk, "Select hunk")

				Snacks.toggle({
					name = "Git Line Blame",
					get = function()
						return require("gitsigns.config").config.current_line_blame
					end,
					set = function(state)
						gitsigns.toggle_current_line_blame(state)
					end,
				}):map("<leader>ub", { buffer = bufnr })
			end,
		},
	},

	-- Diff / merge-conflict / file-history views (3-way merge layout for conflicts)
	{
		"sindrets/diffview.nvim",
		cmd = { "DiffviewOpen", "DiffviewFileHistory" },
		opts = {
			enhanced_diff_hl = true,
			view = { merge_tool = { layout = "diff3_mixed" } },
		},
		keys = {
			{ "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Diffview (working tree)" },
			{ "<leader>gD", "<cmd>DiffviewOpen origin/HEAD...HEAD<cr>", desc = "Diffview (branch vs origin)" },
			{ "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "File history (Diffview)" },
			{ "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Repo history (Diffview)" },
			{ "<leader>gh", ":DiffviewFileHistory<cr>", mode = "x", desc = "Selection history (Diffview)" },
			{ "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Close Diffview" },
		},
	},
}

return {
	-- Lua LSP types for the Neovim API / plugins (feeds lua_ls + the blink `lazydev` source)
	{
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
				{ path = "snacks.nvim", words = { "Snacks" } },
			},
		},
	},

	-- Completion. On Neovim 0.11+ blink registers its LSP capabilities for every server via vim.lsp.config("*")
	{
		"saghen/blink.cmp",
		event = { "InsertEnter", "CmdlineEnter" },
		version = "1.*",
		---@module 'blink.cmp'
		---@type blink.cmp.Config
		opts = {
			keymap = {
				preset = "default",
				["<CR>"] = { "accept", "fallback" },
				["<Tab>"] = { "snippet_forward", "fallback" },
				["<S-Tab>"] = { "snippet_backward", "fallback" },
			},
			appearance = { nerd_font_variant = "mono" },
			completion = {
				documentation = { auto_show = true, auto_show_delay_ms = 300 },
				ghost_text = { enabled = true },
			},
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
				per_filetype = {
					lua = { inherit_defaults = true, "lazydev" },
				},
				providers = {
					lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
				},
			},
			signature = { enabled = true },
		},
	},

	-- Formatting
	{
		"stevearc/conform.nvim",
		event = "BufWritePre",
		cmd = "ConformInfo",
		keys = {
			{
				"<leader>cf",
				function()
					require("conform").format({ async = true, lsp_format = "fallback" })
				end,
				mode = { "n", "x" },
				desc = "Format buffer",
			},
		},
		opts = function()
			local prettier = { "prettierd", "prettier", stop_after_first = true }
			return {
				notify_on_error = false,
				format_on_save = function(bufnr)
					-- No well standardized style for C/C++: format explicitly with <leader>cf
					local disable_filetypes = { c = true, cpp = true }
					if vim.g.autoformat == false or disable_filetypes[vim.bo[bufnr].filetype] then
						return nil
					end
					return { timeout_ms = 500, lsp_format = "fallback" }
				end,
				formatters_by_ft = {
					lua = { "stylua" },
					javascript = prettier,
					javascriptreact = prettier,
					typescript = prettier,
					typescriptreact = prettier,
					vue = prettier,
					json = prettier,
					jsonc = prettier,
					css = prettier,
					scss = prettier,
					html = prettier,
					markdown = prettier,
					prisma = prettier,
					yaml = { "yamlfmt", "prettierd", "prettier", stop_after_first = true },
					toml = { "taplo" },
					python = { "ruff_organize_imports", "ruff_format" },
					sh = { "shfmt" },
					bash = { "shfmt" },
					zsh = { "shfmt" },
					nix = { "alejandra", "nixfmt", stop_after_first = true },
					c = { "clang-format" },
					cpp = { "clang-format" },
					objc = { "clang-format" },
					objcpp = { "clang-format" },
					cs = { "csharpier" }, -- from mise (home/mise.nix)
					-- dart: formatted by dartls via lsp_format = "fallback"
				},
			}
		end,
		-- <leader>uf toggles vim.g.autoformat (see plugins/snacks.lua)
	},

	-- Detect indent style per file
	{
		"nmac427/guess-indent.nvim",
		event = { "BufReadPost", "BufNewFile" },
		opts = {},
	},

	-- Correct commentstring for embedded languages (tsx, vue, svelte...) with native `gc`
	{
		"folke/ts-comments.nvim",
		event = "VeryLazy",
		opts = {},
	},

	{ "nvim-mini/mini.pairs", event = "InsertEnter", version = false, opts = {} },
	-- Text objects: af/if function, ac/ic class, ao/io block/loop/conditional (treesitter),
	-- au call, a/i argument, at tag, ag whole buffer, ad digits
	{
		"nvim-mini/mini.ai",
		event = "VeryLazy",
		version = false,
		dependencies = { { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" } },
		opts = function()
			local ai = require("mini.ai")
			return {
				n_lines = 500,
				custom_textobjects = {
					o = ai.gen_spec.treesitter({
						a = { "@block.outer", "@conditional.outer", "@loop.outer" },
						i = { "@block.inner", "@conditional.inner", "@loop.inner" },
					}),
					f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
					c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
					t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" },
					d = { "%f[%d]%d+" },
					g = function()
						local from = { line = 1, col = 1 }
						local to = { line = vim.fn.line("$"), col = math.max(vim.fn.getline("$"):len(), 1) }
						return { from = from, to = to }
					end,
					u = ai.gen_spec.function_call(),
				},
			}
		end,
	},

	-- Surround on gs* (gsa add, gsd delete, gsr replace, gsf/gsF find, gsh highlight) — `s` is flash
	{
		"nvim-mini/mini.surround",
		event = "VeryLazy",
		version = false,
		opts = {
			mappings = {
				add = "gsa",
				delete = "gsd",
				find = "gsf",
				find_left = "gsF",
				highlight = "gsh",
				replace = "gsr",
				update_n_lines = "gsn",
			},
		},
	},
}

-- nvim-treesitter `main` branch: setup() only honors install_dir; highlighting / indent / folds are
-- enabled per buffer below. The plugin does not support lazy-loading.
local parsers = {
	-- vim / docs
	"bash",
	"diff",
	"gitcommit",
	"git_rebase",
	"lua",
	"luadoc",
	"markdown",
	"markdown_inline",
	"query",
	"regex",
	"vim",
	"vimdoc",
	-- data / config
	"dockerfile",
	"json",
	"make",
	"nix",
	"sql",
	"toml",
	"yaml",
	-- languages
	"c",
	"cpp",
	"objc",
	"c_sharp",
	"dart",
	"python",
	"rust",
	"php",
	"blade",
	-- web
	"css",
	"graphql",
	"html",
	"javascript",
	"jsdoc",
	"prisma",
	"svelte",
	"tsx",
	"typescript",
	"vue",
}

return {
	-- Sticky header showing the function / class / block the cursor is in
	{
		"nvim-treesitter/nvim-treesitter-context",
		event = { "BufReadPost", "BufNewFile" },
		opts = { max_lines = 3, multiline_threshold = 1, mode = "cursor" },
		keys = {
			{
				"[x",
				function()
					require("treesitter-context").go_to_context(vim.v.count1)
				end,
				desc = "Jump to context",
			},
		},
		config = function(_, opts)
			local tsc = require("treesitter-context")
			tsc.setup(opts)
			Snacks.toggle({
				name = "Treesitter Context",
				get = tsc.enabled,
				set = function(state)
					if state then
						tsc.enable()
					else
						tsc.disable()
					end
				end,
			}):map("<leader>ut")
		end,
	},

	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			local ts = require("nvim-treesitter")
			ts.setup({})

			-- Only install what's missing (install() is async; avoids re-checking on every startup)
			local installed = ts.get_installed()
			local missing = vim.tbl_filter(function(lang)
				return not vim.list_contains(installed, lang)
			end, parsers)
			if #missing > 0 then
				ts.install(missing)
			end

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("user-treesitter", { clear = true }),
				callback = function(ev)
					if not pcall(vim.treesitter.start, ev.buf) then
						return
					end
					local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
					-- Treesitter indent only where the parser ships an indents query; otherwise keep the default
					if lang and vim.treesitter.query.get(lang, "indents") then
						vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
					end
					if lang and vim.treesitter.query.get(lang, "folds") then
						vim.wo.foldmethod = "expr"
						vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
					end
				end,
			})
		end,
	},
}

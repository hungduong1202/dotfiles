-- Linters without an LSP equivalent (installed by mason-tool-installer, see plugins/lsp.lua).
-- JS/TS uses the eslint LSP, shell scripts get shellcheck through bashls, Python uses ruff LSP.
return {
	"mfussenegger/nvim-lint",
	event = { "BufReadPost", "BufNewFile", "BufWritePost" },
	config = function()
		local lint = require("lint")

		lint.linters_by_ft = {
			dockerfile = { "hadolint" },
			markdown = { "markdownlint-cli2" },
			yaml = { "yamllint" },
			css = { "stylelint" },
			scss = { "stylelint" },
		}

		local function try_lint()
			local names = vim.deepcopy(lint.linters_by_ft[vim.bo.filetype] or {})
			-- actionlint only for GitHub workflow files
			if vim.bo.filetype == "yaml" and vim.api.nvim_buf_get_name(0):match("/%.github/workflows/") then
				table.insert(names, "actionlint")
			end
			-- Skip linters whose binary isn't installed yet
			names = vim.tbl_filter(function(name)
				local linter = lint.linters[name]
				local cmd = type(linter) == "table" and linter.cmd or name
				cmd = type(cmd) == "function" and cmd() or cmd
				return vim.fn.executable(cmd) == 1
			end, names)
			if #names > 0 then
				lint.try_lint(names)
			end
		end

		vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
			group = vim.api.nvim_create_augroup("user-lint", { clear = true }),
			callback = function()
				if vim.bo.modifiable then
					try_lint()
				end
			end,
		})
		try_lint()
	end,
}

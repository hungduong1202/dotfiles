-- Per-server overrides live in after/lsp/<server>.lua (merged on top of nvim-lspconfig's lsp/<server>.lua).
-- Completion capabilities come from blink.cmp (vim.lsp.config("*")).

--- Servers to enable (lspconfig names)
local servers = {
	-- web
	"ts_ls",
	"vue_ls",
	"html",
	"cssls",
	"jsonls",
	"eslint",
	"tailwindcss",
	"emmet_language_server",
	"svelte",
	"angularls",
	"graphql",
	"prismals",
	-- systems / scripting
	"clangd", -- from Xcode / Nix clang-tools
	"rust_analyzer",
	"intelephense",
	"pyright",
	"ruff", -- from Nix (home/packages.nix)
	"lua_ls",
	"nil_ls", -- from Nix (home/packages.nix)
	"roslyn_ls", -- C#, from Nix (home/packages.nix); SDK from mise
	"bashls",
	-- config / docs
	"yamlls",
	"taplo",
	"marksman",
	"dockerls",
	"docker_compose_language_service",
}

--- Mason packages. Tools provided by Nix (nil, ruff, alejandra, clangd, clang-format,
--- roslyn-ls, netcoredbg) are intentionally absent.
local ensure_installed = {
	-- LSP
	"typescript-language-server",
	"vue-language-server",
	"html-lsp",
	"css-lsp",
	"json-lsp",
	"eslint-lsp",
	"tailwindcss-language-server",
	"emmet-language-server",
	"svelte-language-server",
	"angular-language-server",
	"graphql-language-service-cli",
	"prisma-language-server",
	"rust-analyzer",
	"intelephense",
	"pyright",
	"lua-language-server",
	"bash-language-server",
	"yaml-language-server",
	"taplo",
	"marksman",
	"dockerfile-language-server",
	"docker-compose-language-service",
	-- Formatters (plugins/coding.lua)
	"prettierd",
	"prettier",
	"stylua",
	"shfmt",
	"yamlfmt",
	-- Linters (plugins/lint.lua; shellcheck is also used by bashls)
	"shellcheck",
	"hadolint",
	"markdownlint-cli2",
	"yamllint",
	"actionlint",
	"stylelint",
	-- Debug adapters (plugins/dap.lua)
	"debugpy",
	"js-debug-adapter",
}

local function on_attach(event)
	local map = function(keys, func, desc, mode)
		vim.keymap.set(mode or "n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
	end

	map("<leader>rn", vim.lsp.buf.rename, "Rename")
	map("<leader>ca", vim.lsp.buf.code_action, "Code Action", { "n", "x" })
	map("<leader>cA", function()
		vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
	end, "Source Action", { "n", "x" })
	map("<leader>cd", vim.lsp.buf.hover, "Hover Documentation")
	map("gd", function()
		Snacks.picker.lsp_definitions()
	end, "Goto Definition")
	map("gD", function()
		Snacks.picker.lsp_declarations()
	end, "Goto Declaration")
	map("grr", function()
		Snacks.picker.lsp_references()
	end, "Goto References")
	map("gri", function()
		Snacks.picker.lsp_implementations()
	end, "Goto Implementation")
	map("gt", function()
		Snacks.picker.lsp_type_definitions()
	end, "Goto Type Definition")
	map("<leader>cs", function()
		Snacks.picker.lsp_symbols()
	end, "Document Symbols")
	map("<leader>cS", function()
		Snacks.picker.lsp_workspace_symbols()
	end, "Workspace Symbols")

	local client = vim.lsp.get_client_by_id(event.data.client_id)
	if not client then
		return
	end

	-- Highlight references of the word under the cursor
	if client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
		local group = vim.api.nvim_create_augroup("user-lsp-highlight", { clear = false })
		vim.api.nvim_clear_autocmds({ group = group, buffer = event.buf })
		vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
			buffer = event.buf,
			group = group,
			callback = vim.lsp.buf.document_highlight,
		})
		vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
			buffer = event.buf,
			group = group,
			callback = vim.lsp.buf.clear_references,
		})
	end

	if client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
		Snacks.toggle.inlay_hints():map("<leader>uh", { buffer = event.buf })
	end
end

return {
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			-- "append": binaries from Nix / mise (clangd, ruff, roslyn, csharpier...) win over Mason's
			{ "mason-org/mason.nvim", cmd = "Mason", opts = { PATH = "append" } },
			"WhoIsSethDaniel/mason-tool-installer.nvim",
			"saghen/blink.cmp", -- registers completion capabilities before servers start
		},
		config = function()
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("user-lsp-attach", { clear = true }),
				callback = on_attach,
			})
			vim.api.nvim_create_autocmd("LspDetach", {
				group = vim.api.nvim_create_augroup("user-lsp-detach", { clear = true }),
				callback = function(event)
					vim.lsp.buf.clear_references()
					vim.api.nvim_clear_autocmds({ group = "user-lsp-highlight", buffer = event.buf })
				end,
			})

			vim.diagnostic.config({
				severity_sort = true,
				float = { border = "rounded", source = "if_many" },
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = "󰅚 ",
						[vim.diagnostic.severity.WARN] = "󰀪 ",
						[vim.diagnostic.severity.INFO] = "󰋽 ",
						[vim.diagnostic.severity.HINT] = "󰌶 ",
					},
				},
				virtual_text = { source = "if_many", spacing = 2 },
			})

			vim.lsp.enable(servers)
			require("mason-tool-installer").setup({ ensure_installed = ensure_installed })
		end,
	},

	-- JSON / YAML schemas (package.json, tsconfig, GitHub workflows, docker-compose...)
	{ "b0o/SchemaStore.nvim", lazy = true, version = false },
}

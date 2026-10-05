return {
	{
		"neovim/nvim-lspconfig",
		event = "VeryLazy",
		dependencies = {
			{
				"mason-org/mason.nvim",
				opts = {
					PATH = "prepend",
					registries = {
						"github:mason-org/mason-registry",
					},
				},
			},
			"mason-org/mason-lspconfig.nvim",
			"WhoIsSethDaniel/mason-tool-installer.nvim",
			{ "j-hui/fidget.nvim", opts = {} },
			"saghen/blink.cmp",
		},
		config = function()
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("user-lsp-attach", { clear = true }),
				callback = function(event)
					local map = function(keys, func, desc, mode)
						mode = mode or "n"
						vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
					end

					map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
					map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction", { "n", "x" })
					map("<leader>cA", function()
						vim.lsp.buf.code_action({
							context = {
								only = {
									"source",
								},
								diagnostics = {},
							},
						})
					end, "[C]ode Source [A]ction", { "n", "x" })
					map("<leader>cd", vim.lsp.buf.hover, "[C]ode [D]ocumentation", { "n", "x" })
					map("grr", function()
						Snacks.picker.lsp_references()
					end, "[G]oto [R]eferences")
					map("gri", function()
						Snacks.picker.lsp_implementations()
					end, "[G]oto [I]mplementation")
					map("gd", function()
						Snacks.picker.lsp_definitions()
					end, "[G]oto [D]efinition")
					map("gD", function()
						Snacks.picker.lsp_declarations()
					end, "[G]oto [D]eclaration")
					map("<leader>cs", function()
						Snacks.picker.lsp_symbols()
					end, "[C]ode Document [S]ymbols")
					map("<leader>cS", function()
						Snacks.picker.lsp_workspace_symbols()
					end, "[C]ode Workspace [S]ymbols")
					map("gt", function()
						Snacks.picker.lsp_type_definitions()
					end, "[G]oto [T]ype Definition")

					---@param client vim.lsp.Client
					local function client_supports_method(client, method, bufnr)
						return client:supports_method(method, bufnr)
					end

					local client = vim.lsp.get_client_by_id(event.data.client_id)
					if
						client
						and client_supports_method(
							client,
							vim.lsp.protocol.Methods.textDocument_documentHighlight,
							event.buf
						)
					then
						local highlight_augroup = vim.api.nvim_create_augroup("user-lsp-highlight", { clear = false })
						vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
							buffer = event.buf,
							group = highlight_augroup,
							callback = vim.lsp.buf.document_highlight,
						})
						vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
							buffer = event.buf,
							group = highlight_augroup,
							callback = vim.lsp.buf.clear_references,
						})
						vim.api.nvim_create_autocmd("LspDetach", {
							group = vim.api.nvim_create_augroup("user-lsp-detach", { clear = true }),
							callback = function(event2)
								vim.lsp.buf.clear_references()
								vim.api.nvim_clear_autocmds({ group = "user-lsp-highlight", buffer = event2.buf })
							end,
						})
					end

					if
						client
						and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf)
					then
						map("<leader>th", function()
							vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
						end, "[T]oggle Inlay [H]ints")
					end
				end,
			})

			vim.diagnostic.config({
				severity_sort = true,
				float = { border = "rounded", source = "if_many" },
				signs = vim.g.have_nerd_font and {
					text = {
						[vim.diagnostic.severity.ERROR] = "󰅚 ",
						[vim.diagnostic.severity.WARN] = "󰀪 ",
						[vim.diagnostic.severity.INFO] = "󰋽 ",
						[vim.diagnostic.severity.HINT] = "󰌶 ",
					},
				} or {},
				virtual_text = {
					source = "if_many",
					spacing = 2,
				},
			})

			local capabilities = require("blink.cmp").get_lsp_capabilities()

			--- Servers with explicit `vim.lsp.config` (overrides / capabilities).
			local servers = {
				clangd = {
					cmd = {
						"clangd",
						"--background-index",
						"--clang-tidy",
						"--header-insertion=iwyu",
						"--completion-style=detailed",
						"--function-arg-placeholders",
						"--fallback-style=llvm",
					},
					init_options = {
						usePlaceholders = true,
						completeUnimported = true,
						clangdFileStatus = true,
					},
				},
				ts_ls = {
					init_options = {
						plugins = {
							{
								name = "@vue/typescript-plugin",
								location = vim.fs.joinpath(
									vim.fn.stdpath("data") --[[@as string]],
									"mason",
									"packages",
									"vue-language-server",
									"node_modules",
									"@vue",
									"language-server"
								),
								languages = { "vue" },
							},
						},
					},
					filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
				},
				rust_analyzer = {},
				intelephense = {},
				nil_ls = {}, -- `nil` binary comes from Nix (home/packages.nix)
				lua_ls = {
					settings = {
						Lua = {
							completion = {
								callSnippet = "Replace",
							},
						},
					},
				},
				pyright = {
					settings = {
						pyright = {
							disableOrganizeImports = true, -- Use Ruff's import organizer
						},
						python = {
							analysis = {
								ignore = { "*" }, -- Use Ruff for linting diagnostics
							},
						},
					},
				},
				ruff = {
					on_attach = function(client, _)
						client.server_capabilities.hoverProvider = false -- Use Pyright's hover provider
					end,
				},
			}

			for name, sconfig in pairs(servers) do
				sconfig.capabilities = vim.tbl_deep_extend("force", {}, capabilities, sconfig.capabilities or {})
				vim.lsp.config(name, sconfig)
			end

			--- Enabled with defaults from nvim-lspconfig (no extra `vim.lsp.config` needed).
			local default_servers = {
				"html",
				"cssls",
				"jsonls",
				"eslint",
				"tailwindcss",
				"emmet_language_server",
				"svelte",
				"vue_ls",
				"angularls",
				"graphql",
				"marksman",
				"yamlls",
				"bashls",
				"dockerls",
				"docker_compose_language_service",
				"prismals",
			}

			vim.lsp.enable(vim.list_extend(vim.tbl_keys(servers), default_servers))

			--- Mason package names. Tools also provided by Nix (nil, ruff, alejandra, clangd,
			--- clang-format — see home/packages.nix) are intentionally NOT installed here.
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
				"marksman",
				"yaml-language-server",
				"bash-language-server",
				"dockerfile-language-server",
				"docker-compose-language-service",
				"prisma-language-server",
				"pyright",
				"lua-language-server",
				"rust-analyzer",
				"intelephense",
				-- Formatters (see conform.lua)
				"prettierd",
				"prettier",
				"stylua",
				"beautysh",
				"yamlfmt",
				-- Linters
				"eslint_d",
				"stylelint",
				"markdownlint",
				"shellcheck",
				"hadolint",
				"yamllint",
				"actionlint",
				-- Misc
				"debugpy",
				"jq",
				"markdown-toc",
			}

			require("mason-tool-installer").setup({ ensure_installed = ensure_installed })
			-- Servers are enabled explicitly above via `vim.lsp.enable`.
			require("mason-lspconfig").setup({ automatic_enable = false })
		end,
	},
}

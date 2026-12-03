-- Debugging. Dart/Flutter adapters are registered by flutter-tools (plugins/lang/flutter.lua).
-- .NET uses netcoredbg from Nix (home/packages.nix); JS/TS uses js-debug-adapter from Mason.
-- A project's .vscode/launch.json is picked up too (nvim-dap reads it on `continue`).
return {
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			{
				"rcarriga/nvim-dap-ui",
				dependencies = { "nvim-neotest/nvim-nio" },
				opts = {},
				config = function(_, opts)
					local dap, dapui = require("dap"), require("dapui")
					dapui.setup(opts)
					dap.listeners.after.event_initialized["dapui_config"] = dapui.open
					dap.listeners.before.event_terminated["dapui_config"] = dapui.close
					dap.listeners.before.event_exited["dapui_config"] = dapui.close
				end,
			},
			-- Variable values inline while stopped
			{ "theHamsta/nvim-dap-virtual-text", opts = {} },
			{
				-- Uses debugpy installed by mason-tool-installer (plugins/lsp.lua)
				"mfussenegger/nvim-dap-python",
				config = function()
					require("dap-python").setup("debugpy-adapter")
				end,
			},
		},
		config = function()
			local dap = require("dap")
			dap.adapters.coreclr = {
				type = "executable",
				command = "netcoredbg",
				args = { "--interpreter=vscode" },
			}
			dap.configurations.cs = {
				{
					type = "coreclr",
					name = "Launch (pick dll)",
					request = "launch",
					program = function()
						-- Build first (`dotnet build`), then pick bin/Debug/<tfm>/<Project>.dll
						return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
					end,
					cwd = "${workspaceFolder}",
					stopAtEntry = false,
				},
				{
					type = "coreclr",
					name = "Attach to process",
					request = "attach",
					processId = require("dap.utils").pick_process,
				},
			}

			-- Node / TypeScript (Node 23.6+ runs .ts directly via type stripping)
			dap.adapters["pwa-node"] = {
				type = "server",
				host = "localhost",
				port = "${port}",
				executable = { command = "js-debug-adapter", args = { "${port}" } },
			}
			dap.adapters.node = dap.adapters["pwa-node"] -- launch.json files written for VS Code use "node"
			local js_configs = {
				{
					type = "pwa-node",
					request = "launch",
					name = "Launch current file",
					program = "${file}",
					cwd = "${workspaceFolder}",
					sourceMaps = true,
				},
				{
					-- e.g. `nest start --debug`, `node --inspect`, `npm run start:debug`
					type = "pwa-node",
					request = "attach",
					name = "Attach to :9229",
					port = 9229,
					cwd = "${workspaceFolder}",
					sourceMaps = true,
					restart = true,
				},
				{
					type = "pwa-node",
					request = "attach",
					name = "Attach (pick process)",
					processId = require("dap.utils").pick_process,
					cwd = "${workspaceFolder}",
					sourceMaps = true,
				},
			}
			for _, ft in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
				dap.configurations[ft] = js_configs
			end
		end,
		-- stylua: ignore
		keys = {
			{ "<leader>dc", function() require("dap").continue() end, desc = "Start / Continue" },
			{ "<leader>do", function() require("dap").step_over() end, desc = "Step Over" },
			{ "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
			{ "<leader>dO", function() require("dap").step_out() end, desc = "Step Out" },
			{ "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
			{ "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, desc = "Conditional Breakpoint" },
			{ "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
			{ "<leader>dl", function() require("dap").run_last() end, desc = "Run Last" },
			{ "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
			{ "<leader>du", function() require("dapui").toggle() end, desc = "Toggle Debug UI" },
			{ "<leader>de", function() require("dapui").eval() end, mode = { "n", "x" }, desc = "Eval" },
			{ "<F5>", function() require("dap").continue() end, desc = "Debug: Start / Continue" },
			{ "<F10>", function() require("dap").step_over() end, desc = "Debug: Step Over" },
			{ "<F11>", function() require("dap").step_into() end, desc = "Debug: Step Into" },
			{ "<F12>", function() require("dap").step_out() end, desc = "Debug: Step Out" },
		},
	},
}

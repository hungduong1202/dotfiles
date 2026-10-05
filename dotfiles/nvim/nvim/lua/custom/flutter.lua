-- Flutter helpers: Clean Architecture feature scaffolding, build_runner, command picker
local M = {}

--- "user_profile" / "user-profile" / "user profile" -> "user_profile"
local function to_snake(name)
	return (name:gsub("%s+", "_"):gsub("-", "_"):gsub("(%l)(%u)", "%1_%2"):lower())
end

--- "user_profile" -> "UserProfile"
local function to_pascal(snake)
	return (snake:gsub("^%l", string.upper):gsub("_(%w)", string.upper))
end

--- "user_profile" -> "userProfile"
local function to_camel(snake)
	return (to_pascal(snake):gsub("^%u", string.lower))
end

local function write(path, content)
	vim.fn.writefile(vim.split(content, "\n"), path)
end

function M.create_feature()
	vim.ui.input({ prompt = "Feature name (snake_case): " }, function(input)
		if not input or vim.trim(input) == "" then
			vim.notify("No feature name provided!", vim.log.levels.WARN)
			return
		end

		local feature = to_snake(vim.trim(input))
		if not feature:match("^[a-z][a-z0-9_]*$") then
			vim.notify("Invalid feature name: " .. feature, vim.log.levels.ERROR)
			return
		end
		local pascal = to_pascal(feature)
		local base_path = vim.fn.getcwd() .. "/lib/features/" .. feature

		if vim.fn.isdirectory(base_path) == 1 then
			vim.notify("Feature already exists!", vim.log.levels.WARN)
			return
		end

		for _, dir in ipairs({
			"data/datasources",
			"data/models",
			"data/repositories",
			"domain/entities",
			"domain/repositories",
			"domain/usecases",
			"presentation/widgets",
		}) do
			vim.fn.mkdir(base_path .. "/" .. dir, "p")
		end

		write(
			base_path .. "/routes.dart",
			string.format(
				[[
import 'package:auto_route/auto_route.dart';
import 'presentation/%s_page.dart';

const %sRoutes = AutoRoute(
  path: '/%s',
  page: %sPage,
);
]],
				feature,
				to_camel(feature),
				feature:gsub("_", "-"),
				pascal
			)
		)

		local page_path = base_path .. "/presentation/" .. feature .. "_page.dart"
		write(
			page_path,
			string.format(
				[[
import 'package:flutter/material.dart';

class %sPage extends StatelessWidget {
  const %sPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('%s')),
      body: const Center(child: Text('%s')),
    );
  }
}
]],
				pascal,
				pascal,
				pascal,
				pascal
			)
		)

		vim.notify("✅ Feature created: " .. feature, vim.log.levels.INFO)
		vim.cmd.edit(vim.fn.fnameescape(page_path))
	end)
end

local build_runner = { "dart", "run", "build_runner" }

function M.build()
	vim.notify("build_runner build started...", vim.log.levels.INFO)
	vim.system(
		vim.list_extend(vim.deepcopy(build_runner), { "build", "--delete-conflicting-outputs" }),
		{ text = true },
		vim.schedule_wrap(function(out)
			local ok = out.code == 0
			local msg = vim.trim(ok and out.stdout or (out.stderr ~= "" and out.stderr or out.stdout))
			vim.notify(msg ~= "" and msg or "build_runner finished", ok and vim.log.levels.INFO or vim.log.levels.ERROR)
		end)
	)
end

--- Runs in a toggleable terminal so the log is visible and the watcher can be stopped (<C-c>)
function M.build_watch()
	Snacks.terminal.toggle(
		vim.list_extend(vim.deepcopy(build_runner), { "watch", "--delete-conflicting-outputs" }),
		{ win = { position = "bottom", height = 0.3 } }
	)
end

local commands = {
	{ label = "Run", cmd = "FlutterRun" },
	{ label = "Run dev", cmd = "FlutterRun --flavor dev" },
	{ label = "Hot Reload", cmd = "FlutterReload" },
	{ label = "Hot Restart", cmd = "FlutterRestart" },
	{ label = "Quit", cmd = "FlutterQuit" },
	{ label = "Devices", cmd = "FlutterDevices" },
	{ label = "Emulators", cmd = "FlutterEmulators" },
	{ label = "Detach", cmd = "FlutterDetach" },
	{ label = "Outline Toggle", cmd = "FlutterOutlineToggle" },
	{ label = "Clear Log", cmd = "FlutterLogClear" },
	{ label = "Log Toggle", cmd = "FlutterLogToggle" },
	{ label = "Build Runner", cmd = M.build },
	{ label = "Build Runner (watch)", cmd = M.build_watch },
	{ label = "Create Feature", cmd = M.create_feature },
}

function M.pick()
	vim.ui.select(commands, {
		prompt = "Flutter Commands",
		format_item = function(item)
			return "🚀 " .. item.label
		end,
	}, function(choice)
		if not choice then
			return
		end
		if type(choice.cmd) == "function" then
			choice.cmd()
		else
			vim.cmd(choice.cmd)
		end
	end)
end

function M.setup()
	vim.api.nvim_create_user_command("FlutterBuild", M.build, { desc = "dart run build_runner build" })
	vim.api.nvim_create_user_command("FlutterBuildWatch", M.build_watch, { desc = "dart run build_runner watch" })
	vim.api.nvim_create_user_command("FlutterCreateFeature", M.create_feature, { desc = "Scaffold a feature" })
end

return M

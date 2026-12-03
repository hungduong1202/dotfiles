local function dashboard_sections()
	local sections = {
		{ section = "header" },
		{ section = "keys", indent = 1, gap = 1, padding = 1 },
		{ section = "recent_files", icon = " ", title = "Recent Files", cwd = true, indent = 3, padding = 2 },
		{ section = "startup" },
		{ pane = 2, padding = 2 },
	}
	local logo = vim.fs.joinpath(vim.fn.stdpath("config"), "img", "logo.jpg")
	if vim.fn.executable("ascii-image-converter") == 1 and vim.uv.fs_stat(logo) then
		sections[#sections + 1] = {
			pane = 2,
			section = "terminal",
			cmd = string.format("ascii-image-converter %s -c -b --dither", vim.fn.shellescape(logo)),
			random = 10,
			indent = 4,
			height = 30,
		}
	end
	return sections
end

return {
	"folke/snacks.nvim",
	-- must load at startup: bigfile/quickfile/dashboard hook into the first buffer
	lazy = false,
	priority = 1000,
	opts = function()
		return {
			bigfile = { enabled = true },
			dashboard = {
				enabled = true,
				preset = {
					header = [[
                                                                     
       ████ ██████           █████      ██                     
      ███████████             █████                             
      █████████ ███████████████████ ███   ███████████   
     █████████  ███    █████████████ █████ ██████████████   
    █████████ ██████████ █████████ █████ █████ ████ █████   
  ███████████ ███    ███ █████████ █████ █████ ████ █████  
 ██████  █████████████████████ ████ █████ █████ ████ ██████ 
      ]],
				},
				sections = dashboard_sections(),
			},
			image = { enabled = true },
			input = { enabled = true },
			indent = { enabled = true },
			lazygit = { enabled = true },
			picker = { enabled = true },
			notifier = { enabled = true },
			quickfile = { enabled = true },
			scratch = { enabled = true },
			scroll = { enabled = false }, -- off: smear-cursor (plugins/ui.lua) already animates jumps
			terminal = { enabled = true },
			words = { enabled = true },
			zen = {
				toggles = { dim = true, git_signs = false, diagnostics = false },
				win = { width = 100 },
			},
		}
	end,
	config = function(_, opts)
		require("snacks").setup(opts)

		-- LSP progress in the notifier (replaces fidget.nvim)
		vim.api.nvim_create_autocmd("LspProgress", {
			group = vim.api.nvim_create_augroup("user-lsp-progress", { clear = true }),
			callback = function(ev)
				local value = ev.data.params.value
				if type(value) ~= "table" or not value.kind then
					return
				end
				local msg = ("[%s] %s"):format(value.title or "", value.message or "")
				vim.notify(vim.trim(msg), vim.log.levels.INFO, {
					id = "lsp_progress_" .. ev.data.client_id,
					title = "LSP",
					timeout = value.kind == "end" and 2000 or false,
					icon = value.kind == "end" and " " or "󰔟 ",
				})
			end,
		})

		-- Toggles (shown in which-key with their state)
		Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
		Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
		Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
		Snacks.toggle.diagnostics():map("<leader>ud")
		Snacks.toggle.treesitter():map("<leader>uT")
		Snacks.toggle.dim():map("<leader>uD")
		Snacks.toggle.zen():map("<leader>z")
		Snacks.toggle({
			name = "Format on Save",
			get = function()
				return vim.g.autoformat ~= false
			end,
			set = function(state)
				vim.g.autoformat = state
			end,
		}):map("<leader>uf")
	end,
	keys = {
		-- Git
		{
			"<leader>gs",
			function()
				Snacks.picker.git_status()
			end,
			desc = "Git Status",
		},
		{
			"<leader>gl",
			function()
				Snacks.picker.git_log()
			end,
			desc = "Git Log",
		},
		{
			"<leader>gf",
			function()
				Snacks.picker.git_log_file()
			end,
			desc = "Git Log (file)",
		},
		{
			"<leader>gb",
			function()
				Snacks.picker.git_branches()
			end,
			desc = "Git Branches",
		},
		{
			"<leader>gB",
			function()
				Snacks.gitbrowse()
			end,
			mode = { "n", "x" },
			desc = "Git Browse (open in browser)",
		},
		{
			"<leader>gg",
			function()
				Snacks.lazygit()
			end,
			desc = "[L]azy[G]it",
		},
		{
			"<leader>bd",
			function()
				Snacks.bufdelete()
			end,
			desc = "Delete Buffer (keep layout)",
		},
		{
			"<leader>un",
			function()
				Snacks.notifier.hide()
			end,
			desc = "Dismiss All Notifications",
		},
		{
			"<c-/>",
			function()
				Snacks.terminal()
			end,
			desc = "Toggle Terminal",
			mode = { "n", "t" },
		},
		{
			"<c-_>",
			function()
				Snacks.terminal()
			end,
			desc = "which_key_ignore",
		},
		{
			"]]",
			function()
				Snacks.words.jump(vim.v.count1)
			end,
			desc = "Next Reference",
		},
		{
			"[[",
			function()
				Snacks.words.jump(-vim.v.count1)
			end,
			desc = "Prev Reference",
		},
		{
			"<leader>e",
			function()
				Snacks.explorer()
			end,
			desc = "File Explorer",
		},
		{
			"<leader><space>",
			function()
				Snacks.picker.smart()
			end,
			desc = "Smart Find Files",
		},
		{
			"<leader>,",
			function()
				Snacks.picker.buffers()
			end,
			desc = "Buffers",
		},
		{
			"<leader>sb",
			function()
				Snacks.picker.buffers()
			end,
			desc = "[S]earch [B]uffers",
		},
		{
			"<leader>sR",
			function()
				Snacks.picker.resume()
			end,
			desc = "[S]earch [R]esume last picker",
		},
		{
			"<leader>su",
			function()
				Snacks.picker.undo()
			end,
			desc = "[S]earch [U]ndo history",
		},
		{
			"<leader>sg",
			function()
				Snacks.picker.grep()
			end,
			desc = "[S]earch by [G]rep",
		},
		{
			"<leader>sn",
			function()
				Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
			end,
			desc = "[S]earch [N]eovim files",
		},
		{
			"<leader>sf",
			function()
				Snacks.picker.files()
			end,
			desc = "[S]earch [F]iles",
		},
		{
			"<leader>sp",
			function()
				Snacks.picker.pickers()
			end,
			desc = "[S]earch [P]ickers",
		},
		{
			"<leader>s.",
			function()
				Snacks.picker.recent()
			end,
			desc = "[S]earch Recent Files ('.' for repeat)",
		},
		{
			"<leader>sk",
			function()
				Snacks.picker.keymaps()
			end,
			desc = "[S]earch [K]eymaps",
		},
		{
			"<leader>sw",
			function()
				Snacks.picker.grep_word()
			end,
			desc = "[S]earch current [W]ord",
			mode = { "n", "x" },
		},
		{
			"<leader>sh",
			function()
				Snacks.picker.help()
			end,
			desc = "[S]earch [H]elp",
		},
		{
			"<leader>sd",
			function()
				Snacks.picker.diagnostics()
			end,
			desc = "[S]earch [D]iagnostics",
		},
		{
			"<leader>s/",
			function()
				Snacks.picker.grep_buffers()
			end,
			desc = "[S]earch [/] in Open Files",
		},
		{
			"<leader>/",
			function()
				Snacks.picker.lines({
					layout = { preset = "select" },
				})
			end,
			desc = "[/] Fuzzily search in current buffer",
		},
	},
}

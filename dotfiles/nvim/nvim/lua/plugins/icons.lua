return {
	"nvim-mini/mini.icons",
	lazy = true,
	version = false,
	opts = {},
	init = function()
		-- Serve plugins that `require("nvim-web-devicons")` (bufferline, lualine) from mini.icons
		package.preload["nvim-web-devicons"] = function()
			require("mini.icons").mock_nvim_web_devicons()
			return package.loaded["nvim-web-devicons"]
		end
	end,
}

local function augroup(name)
	return vim.api.nvim_create_augroup("user-" .. name, { clear = true })
end

-- Highlight when yanking (copying) text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup("highlight-yank"),
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Reload the file when it changed outside of Neovim
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
	group = augroup("checktime"),
	callback = function()
		if vim.o.buftype ~= "nofile" then
			vim.cmd.checktime()
		end
	end,
})

-- Keep splits equal when the terminal / tmux pane is resized
vim.api.nvim_create_autocmd("VimResized", {
	group = augroup("resize-splits"),
	callback = function()
		local current_tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd.tabnext(current_tab)
	end,
})

-- Go to the last cursor position when opening a buffer
vim.api.nvim_create_autocmd("BufReadPost", {
	group = augroup("last-location"),
	callback = function(event)
		local exclude = { gitcommit = true, gitrebase = true }
		local buf = event.buf
		if exclude[vim.bo[buf].filetype] or vim.b[buf].last_loc_restored then
			return
		end
		vim.b[buf].last_loc_restored = true
		local mark = vim.api.nvim_buf_get_mark(buf, '"')
		if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(buf) then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

-- Close utility windows with <q>
vim.api.nvim_create_autocmd("FileType", {
	group = augroup("close-with-q"),
	pattern = { "help", "qf", "lspinfo", "checkhealth", "man", "notify", "grug-far", "dap-float", "gitsigns-blame" },
	callback = function(event)
		vim.bo[event.buf].buflisted = false
		vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true, desc = "Close window" })
	end,
})

-- Create missing parent directories when saving a file
vim.api.nvim_create_autocmd("BufWritePre", {
	group = augroup("auto-mkdir"),
	callback = function(event)
		if event.match:match("^%w%w+:[\\/][\\/]") then
			return -- skip URLs like oil:// or scp://
		end
		local file = vim.uv.fs_realpath(event.match) or event.match
		vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
	end,
})

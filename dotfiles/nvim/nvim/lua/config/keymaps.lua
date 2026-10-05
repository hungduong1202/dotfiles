local map = vim.keymap.set

vim.g.mapleader = " "
vim.g.maplocalleader = " "

map("n", ";", ":", { desc = "CMD enter command mode" })

-- BUFFER
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })

map("n", "<S-h>", "<cmd>bprev<CR>", { desc = "Prev buffer" })

map("n", "<leader>bb", "<C-^>", { desc = "Alternate buffer" })

local function close_other_buffers()
	local current = vim.api.nvim_get_current_buf()

	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= current and vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buflisted then
			vim.api.nvim_buf_delete(buf, { force = false })
		end
	end
end

map("n", "<leader>bo", close_other_buffers, { desc = "Close other buffers" })

map("n", "<leader>uw", "<cmd>set wrap!<cr>", { desc = "Toggle wrap!" })

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

--Diagnostic keymaps
vim.keymap.set("n", "<leader>xq", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- <C-h/j/k/l> window/tmux-pane navigation is handled by nvim-tmux-navigation (plugins/nvim-tmux.lua)

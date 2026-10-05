local map = vim.keymap.set

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- NOTE: this shadows `;` (repeat last f/t motion); `,` still repeats it backwards
map("n", ";", ":", { desc = "CMD enter command mode" })

-- Buffers (<S-h>/<S-l> cycle through bufferline, see plugins/ui.lua)
map("n", "<leader>bb", "<C-^>", { desc = "Alternate buffer" })
map("n", "<leader>bo", function()
	Snacks.bufdelete.other()
end, { desc = "Close other buffers" })

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Diagnostics
map("n", "<leader>xq", vim.diagnostic.setloclist, { desc = "Diagnostics to location list" })
map("n", "<leader>xd", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- Move selection (Alt-based mappings are taken by AeroSpace)
map("v", "J", ":m '>+1<cr>gv=gv", { desc = "Move selection down", silent = true })
map("v", "K", ":m '<-2<cr>gv=gv", { desc = "Move selection up", silent = true })

-- Keep selection when indenting
map("v", "<", "<gv")
map("v", ">", ">gv")

map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- <C-h/j/k/l> window/tmux-pane navigation is handled by nvim-tmux-navigation (plugins/editor.lua)
-- UI toggles (<leader>u*) are defined with Snacks.toggle (plugins/snacks.lua)

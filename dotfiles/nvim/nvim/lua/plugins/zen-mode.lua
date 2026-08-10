return {
  "folke/zen-mode.nvim",
  dependencies = {
    "folke/twilight.nvim", -- Làm mờ các đoạn code không active
  },
  opts = {
    window = {
      backdrop = 0.95, -- Độ mờ của nền xung quanh khi bật Zen Mode
      width = 100, -- Chiều rộng của khu vực hiển thị code (100 cột)
      height = 1, 
      options = {
        signcolumn = "no", -- Ẩn cột git sign/error
        number = false, -- Ẩn số dòng
        relativenumber = false, 
        cursorline = false, -- Tắt dòng highlight
        foldcolumn = "0", -- Ẩn cột gập code
        list = false, -- Ẩn các ký tự tab/space
      },
    },
    plugins = {
      options = {
        enabled = true,
        ruler = false,
        showcmd = false,
      },
      twilight = { enabled = true }, -- Bật làm mờ code xung quanh
      gitsigns = { enabled = false }, -- Tắt gitsigns
      tmux = { enabled = true }, -- Tự động tắt tmux status bar khi bật Zen
    },
  },
  keys = {
    -- Phím tắt để bật tắt chế độ Zen (Leader + z)
    { "<leader>z", "<cmd>ZenMode<cr>", desc = "Toggle Zen Mode" },
  },
}

return {
  "smart-splits-nvim/smart-splits.nvim",
  lazy = false,

  dependencies = {
    "smart-splits-nvim/backend-wezterm",
  },

  opts = {
    ignored_buftypes = {
      "nofile",
      "quickfix",
      "prompt",
    },

    ignored_filetypes = {
      "NvimTree",
    },

    resize = {
      amount = 3,

      ignored_events = {
        "BufEnter",
        "WinEnter",
      },
    },

    move = {
      at_edge = "wrap",
      float = "previous",
      same_row = false,
    },

    swap = {
      move_cursor = false,
    },

    mux = {
      backend = "smart-splits-backend-wezterm",
    },

    log = {
      level = "info",
    },
  },

  keys = {
    {
      "<A-h>",
      function()
        require("smart-splits").resize_left()
      end,
      desc = "Resize split left",
    },

    {
      "<A-j>",
      function()
        require("smart-splits").resize_down()
      end,
      desc = "Resize split down",
    },

    {
      "<A-k>",
      function()
        require("smart-splits").resize_up()
      end,
      desc = "Resize split up",
    },

    {
      "<A-l>",
      function()
        require("smart-splits").resize_right()
      end,
      desc = "Resize split right",
    },

    {
      "<C-h>",
      function()
        require("smart-splits").move_cursor_left()
      end,
      desc = "Move to left split",
    },

    {
      "<C-j>",
      function()
        require("smart-splits").move_cursor_down()
      end,
      desc = "Move to lower split",
    },

    {
      "<C-k>",
      function()
        require("smart-splits").move_cursor_up()
      end,
      desc = "Move to upper split",
    },

    {
      "<C-l>",
      function()
        require("smart-splits").move_cursor_right()
      end,
      desc = "Move to right split",
    },

    {
      "<C-\\>",
      "<C-w>p",
      desc = "Move to previous split",
    },

    {
      "<leader><leader>h",
      function()
        require("smart-splits").swap_buf_left()
      end,
      desc = "Swap buffer left",
    },

    {
      "<leader><leader>j",
      function()
        require("smart-splits").swap_buf_down()
      end,
      desc = "Swap buffer down",
    },

    {
      "<leader><leader>k",
      function()
        require("smart-splits").swap_buf_up()
      end,
      desc = "Swap buffer up",
    },

    {
      "<leader><leader>l",
      function()
        require("smart-splits").swap_buf_right()
      end,
      desc = "Swap buffer right",
    },
  },
}

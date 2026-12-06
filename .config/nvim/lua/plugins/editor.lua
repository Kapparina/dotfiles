return {
  "tpope/vim-surround",

  "tpope/vim-sleuth",
  {
    "jinh0/eyeliner.nvim",

    opts = {
      highlight_on_key = true,
    },
  },

  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>c", group = "CSV" },
      },
    },
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    opts = {},
  },

  {
    "numToStr/Comment.nvim",
    opts = {},
  },

  {
    "mbbill/undotree",

    keys = {
      {
        "<leader>u",
        "<cmd>UndotreeToggle<cr>",
        desc = "Toggle undo tree",
      },
    },
  },
}

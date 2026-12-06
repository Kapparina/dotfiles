return {
  "emmanueltouzery/decisive.nvim",

  ft = {
    "csv",
    "tsv",
    "csv_semicolon",
    "csv_whitespace",
    "csv_pipe",
    "rfc_csv",
    "rfc_semicolon",
  },

  opts = {},

  init = function()
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("CSVOptions", {
        clear = true,
      }),
      pattern = filetypes,
      callback = function()
        vim.opt_local.wrap = false
      end,
    })
  end,

  keys = {
    {
      "<leader>ca",
      function()
        require("decisive").align_csv({})
      end,
      desc = "CSV: Virtual alignment",
    },
    {
      "<leader>cs",
      function()
        require("decisive").align_csv_clear({})
      end,
      desc = "CSV: Clear virtual alignment",
    },
    {
      "]c",
      function()
        require("decisive").align_csv_next_col()
      end,
      desc = "CSV: Next column",
      ft = filetypes,
    },
    {
      "[c",
      function()
        require("decisive").align_csv_prev_col()
      end,
      desc = "CSV: Previous column",
      ft = filetypes,
    },
  },
}


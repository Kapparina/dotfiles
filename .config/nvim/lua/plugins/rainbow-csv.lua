local filetypes = {
    "csv",
    "tsv",
    "csv_semicolon",
    "csv_whitespace",
    "csv_pipe",
    "rfc_csv",
    "rfc_semicolon",
}

return {
    "cameron-wags/rainbow_csv.nvim",
    main = "rainbow_csv",
    config = function()
        require("rainbow_csv").setup()
        vim.cmd("syntax enable")
    end,
    ft = filetypes,

    cmd = {
        "RainbowDelim",
        "RainbowDelimSimple",
        "RainbowDelimQuoted",
        "RainbowMultiDelim",
        "NoRainbowDelim",
        "RainbowAlign",
        "RainbowShrink",
        "RainbowComment",
        "RainbowCommentMulti",
        "NoRainbowComment",
        "RainbowName",
        "CSVLint",
        "RbSelect",
        "Select",
        "Update",
    },

    init = function()
        vim.g.disable_rainbow_key_mappings = 1
        vim.g.disable_rainbow_statusline = 1
        vim.g.disable_rainbow_hover = 0
        vim.g.rainbow_hover_debounce_ms = 200
        vim.g.disable_rainbow_csv_autodetect = 0
        vim.g.rcsv_max_columns = 100
        vim.g.rcsv_delimiters = { ",", "\t", ";", "|" }

        vim.g.rbql_backend_language = "python"
        vim.g.rbql_encoding = "utf-8"
        vim.g.rbql_output_format = "input"
    end,

    keys = {
        {
            "<leader>ca",
            "<cmd>RainbowAlign<cr>",
            desc = "CSV: Align columns",
            ft = filetypes,
        },
        {
            "<leader>cs",
            "<cmd>RainbowShrink<cr>",
            desc = "CSV: Shrink columns",
            ft = filetypes,
        },
        {
            "<leader>cl",
            "<cmd>CSVLint<cr>",
            desc = "CSV: Lint",
            ft = filetypes,
        },
        {
            "<leader>cd",
            "<cmd>RainbowDelim<cr>",
            desc = "CSV: Set delimiter",
        },
        {
            "<leader>cd",
            ":RainbowMultiDelim<cr>",
            mode = "x",
            desc = "CSV: Set selected delimiter",
        },
        {
            "<leader>cD",
            "<cmd>NoRainbowDelim<cr>",
            desc = "CSV: Disable highlighting",
        },
        {
            "<leader>cc",
            "<cmd>RainbowComment<cr>",
            desc = "CSV: Set comment prefix",
            ft = filetypes,
        },
        {
            "<leader>cC",
            "<cmd>NoRainbowComment<cr>",
            desc = "CSV: Remove comment prefix",
            ft = filetypes,
        },
        {
            "<leader>cq",
            "<cmd>RbSelect<cr>",
            desc = "CSV: Query editor",
            ft = filetypes,
        },
        {
            "<leader>cf",
            ":Select ",
            desc = "CSV: Select query",
            ft = filetypes,
        },
        {
            "<leader>cu",
            ":Update ",
            desc = "CSV: Update query",
            ft = filetypes,
        },
        {
            "<leader>cn",
            ":RainbowName ",
            desc = "CSV: Name table",
            ft = filetypes,
        },
    },
}

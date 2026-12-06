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
        vim.env.PYTHONWARNINGS = "ignore::DeprecationWarning"
        vim.g.disable_rainbow_key_mappings = 1
        vim.g.rbql_with_headers = 1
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
          "<leader>cr",
          "<cmd>RbRun<cr>",
          desc = "CSV: Run query",
        },
        {
          "<leader>cb",
          function()
            local result = vim.api.nvim_get_current_buf()
            local original = vim.b.root_table_buf_number

            if not original or not vim.api.nvim_buf_is_valid(original) then
              vim.notify("Not an RBQL result buffer", vim.log.levels.WARN)
              return
            end

            if vim.bo[original].modified then
              vim.notify("Original CSV has unsaved changes", vim.log.levels.WARN)
              return
            end

            local lines = vim.api.nvim_buf_get_lines(result, 0, -1, false)

            vim.api.nvim_buf_set_lines(original, 0, -1, false, lines)

            local ok, err = pcall(vim.api.nvim_buf_call, original, function()
              vim.cmd.write()
            end)

            if not ok then
              vim.notify(tostring(err), vim.log.levels.ERROR)
              return
            end

            vim.api.nvim_buf_delete(result, { force = true })
            vim.api.nvim_set_current_buf(original)

            vim.notify("CSV changes applied and saved", vim.log.levels.INFO)
          end,
          desc = "CSV: Apply and save query results",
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

return {
  "nvim-treesitter/nvim-treesitter",

  branch = "main",
  lazy = false,
  build = ":TSUpdate",

  dependencies = {
    {
      "nvim-treesitter/nvim-treesitter-textobjects",
      branch = "main",
    },
    "nvim-treesitter/nvim-treesitter-context",
  },

  config = function()
    local treesitter = require("nvim-treesitter")

    treesitter.setup({})

    treesitter.install({
      "c",
      "cpp",
      "go",
      "lua",
      "python",
      "rust",
      "tsx",
      "javascript",
      "typescript",
      "vimdoc",
      "vim",
      "bash",
      "query",
      "markdown",
      "markdown_inline",
      "powershell",
      "json",
      "yaml",
    })

    local installing = {}

    local rainbow_filetypes = {
      csv = true,
      tsv = true,
      csv_semicolon = true,
      csv_whitespace = true,
      csv_pipe = true,
      rfc_csv = true,
      rfc_semicolon = true,
    }

    local function enable_treesitter(buf, lang)
      if not vim.api.nvim_buf_is_valid(buf) then
        return
      end

      vim.treesitter.start(buf, lang)

      if #vim.treesitter.query.get_files(lang, "indents") > 0 then
        vim.bo[buf].indentexpr =
          "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("TreesitterSetup", {
        clear = true,
      }),

      callback = function(event)
        local ft = vim.bo[event.buf].filetype

        -- Leave Rainbow CSV responsible for highlighting.
        if rainbow_filetypes[ft] then
          vim.treesitter.stop(event.buf)
          vim.bo[event.buf].syntax = ft
          return
        end

        local lang = vim.treesitter.language.get_lang(ft)

        if not lang then
          return
        end

        -- Enable highlighting and indentation.
        if vim.treesitter.language.add(lang) then
          enable_treesitter(event.buf, lang)
          return
        end

        -- Automatically install missing supported parsers.
        if installing[lang] then
          return
        end

        if not vim.tbl_contains(treesitter.get_available(), lang) then
          return
        end

        installing[lang] = true

        treesitter.install({ lang })

        -- Highlighting becomes available when the parser
        -- finishes installing and the buffer is reopened.
      end,
    })

    -- Incremental selection using Neovim's native API.
    vim.keymap.set({ "n", "x" }, "<C-Space>", function()
      vim.treesitter.select("parent")
    end, {
      desc = "Expand Treesitter selection",
    })

    vim.keymap.set("x", "<M-Space>", function()
      vim.treesitter.select("child")
    end, {
      desc = "Shrink Treesitter selection",
    })
  end,
}

return {
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = vim.tbl_deep_extend("force", opts.formatters_by_ft or {}, {
        javascript = { "prettier", "injected" },
        typescript = { "prettier", "injected" },
        javascriptreact = { "prettier", "injected" },
        typescriptreact = { "prettier", "injected" },
        html = { "prettier" },
        htmlangular = { "prettier" },
        css = { "prettier" },
        scss = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        yaml = { "prettier" },
        markdown = { "prettier", "injected" },
        sql = { "sql_formatter" },
        xml = { "xmlformatter" },
        toml = { "taplo" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
        ["_"] = { "trim_whitespace" },
      })

      opts.formatters = vim.tbl_deep_extend("force", opts.formatters or {}, {
        injected = {
          options = {
            ignore_errors = true,
            lang_to_formatters = {
              html = { "prettier" },
              css = { "prettier" },
              sql = { "sql_formatter" },
            },
          },
        },
        shfmt = {
          prepend_args = { "-i", "2", "-ci" },
        },
      })
    end,
  },
}

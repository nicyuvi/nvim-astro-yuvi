-- Customize None-ls sources

---@type LazySpec
return {
  "nvimtools/none-ls.nvim",
  dependencies = {
    "nvimtools/none-ls-extras.nvim",
  },
  opts = function(_, opts)
    -- opts variable is the default configuration table for the setup function call
    local null_ls = require "null-ls"

    -- Check supported formatters and linters
    -- https://github.com/nvimtools/none-ls.nvim/tree/main/lua/null-ls/builtins/formatting
    -- https://github.com/nvimtools/none-ls.nvim/tree/main/lua/null-ls/builtins/diagnostics

    -- Some builtins were removed https://github.com/nvimtools/none-ls.nvim/discussions/81
    -- check out more here: https://github.com/nvimtools/none-ls-extras.nvim
    -- i.e. deleted: diagnostics/cpplint.lua (use clangd / available in none-ls-extras.nvim)

    -- Only insert new sources, do not replace the existing ones
    -- (If you wish to replace, use `opts.sources = {}` instead of the `list_insert_unique` function)
    opts.sources = require("astrocore").list_insert_unique(opts.sources, {
      null_ls.builtins.formatting.prettierd,
      null_ls.builtins.diagnostics.markuplint.with {
        -- WARN: Markuplint exits 1 when error-level violations are found
        -- none-ls expects exit 0 from builtins meaning errors are warnings were found
        -- the  mismatch in exit codes caused the json output from markuplint builtin to
        -- fail, resulting in no inline diagnostics. so we tell none-ls to expect exit 0 or 1
        check_exit_code = function(code) return code == 0 or code == 1 end,
      },
      require("none-ls.diagnostics.eslint_d").with {
        filetypes = {
          "javascript",
          "typescript",
          "javascriptreact",
          "typescriptreact",
          "css",
        },
      },
      require "none-ls.code_actions.eslint_d",
      require "none-ls.diagnostics.cpplint",
    })
  end,
}

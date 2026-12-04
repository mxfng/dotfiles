-- nvim-lint's golangcilint linter looks for go.mod only once, from nvim's
-- working directory. If nvim starts above the module (for example at a repo
-- root with the module in a subfolder), it lints each file alone. Then every
-- name from another file in the package shows up as "undefined".
-- Fix: on each run, find the go.mod above the buffer, run from that folder,
-- and lint the buffer's whole package directory.
return {
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters = {
        -- A function linter is called on each lint run.
        golangcilint = function()
          local base = require("lint.linters.golangcilint")
          local root = vim.fs.root(0, "go.mod")
          if not root then
            return base
          end
          local linter = vim.deepcopy(base)
          linter.cwd = root
          -- The last argument is the path to lint. Use the package directory.
          linter.args[#linter.args] = function()
            return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p:h")
          end
          return linter
        end,
      },
    },
  },
}

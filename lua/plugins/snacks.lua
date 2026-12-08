-- snacks.nvim is already installed as a dependency of claudecode.nvim. This turns on
-- its input field, which replaces the command-line prompt of vim.ui.input (remark
-- comments, LSP rename) with a floating field at the cursor.
return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    input = { enabled = true },
    styles = {
      -- Directly below the cursor line, so a selection made downwards stays visible.
      input = { relative = "cursor", row = 1, col = 0 },
    },
  },
}

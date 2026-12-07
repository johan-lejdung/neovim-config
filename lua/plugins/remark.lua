-- Review comments on lines, ranges or whole files, kept in memory and exported
-- together: to the clipboard for Claude Code, or as a pending GitHub PR review.
-- Needs Neovim >= 0.12. The GitHub export needs the `gh` CLI, authenticated.
-- https://github.com/smnatale/remark.nvim
return {
  "smnatale/remark.nvim",
  cmd = {
    "RemarkStart",
    "RemarkClear",
    "RemarkComment",
    "RemarkComments",
    "RemarkEdit",
    "RemarkDelete",
    "RemarkDone",
    "RemarkView",
    "RemarkExport",
  },
  keys = {
    { "<leader>rc", "<cmd>RemarkComment<cr>", mode = { "n", "x" }, desc = "[R]eview [C]omment on line/selection" },
    { "<leader>rf", "<cmd>RemarkComment!<cr>", desc = "[R]eview comment on [F]ile" },
    { "<leader>rl", "<cmd>RemarkComments<cr>", desc = "[R]eview [L]ist comments" },
    { "<leader>re", "<cmd>RemarkEdit<cr>", desc = "[R]eview [E]dit comment" },
    { "<leader>rx", "<cmd>RemarkDelete<cr>", desc = "[R]eview delete comment" },
    { "<leader>rd", "<cmd>RemarkDone<cr>", desc = "[R]eview [D]one (copy to clipboard)" },
    { "<leader>rv", "<cmd>RemarkView<cr>", desc = "[R]eview [V]iew in a split" },
    { "<leader>rg", "<cmd>RemarkExport github<cr>", desc = "[R]eview export to [G]itHub PR" },
    { "<leader>rX", "<cmd>RemarkClear<cr>", desc = "[R]eview clear all comments" },
  },
  opts = {
    -- Show the comment text at the end of the commented line, next to the sign.
    virtual_text = true,
  },
}

return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewToggleFiles", "DiffviewFocusFiles", "DiffviewFileHistory" },
  opts = {
    file_panel = {
      win_config = { width = 50 },
    },
    file_history_panel = {
      win_config = { height = 25 },
    },
  },
  keys = {
    {
      "<leader>hv",
      function()
        local lib = require("diffview.lib")
        if lib.get_current_view() then
          vim.cmd("DiffviewClose")
          return
        end
        -- A view is open in another tab: go there instead of opening a second one.
        for _, view in ipairs(lib.views) do
          if view.tabpage and vim.api.nvim_tabpage_is_valid(view.tabpage) then
            vim.api.nvim_set_current_tabpage(view.tabpage)
            return
          end
        end
        vim.cmd("DiffviewOpen")
      end,
      desc = "git diff [v]iew (toggle)",
    },
    {
      "<leader>hm",
      function()
        local branch = require("custom.git").default_branch()
        if not branch then
          vim.notify("No default branch found", vim.log.levels.WARN)
          return
        end
        -- Three dots: diff from the merge base, so only this branch's changes show.
        -- --imply-local uses the working-tree files on the right side, so they are editable.
        vim.cmd("DiffviewOpen " .. branch .. "...HEAD --imply-local")
      end,
      desc = "git diff branch against [m]ain",
    },
    {
      "<leader>hf",
      "<cmd>DiffviewFileHistory %<cr>",
      desc = "git [f]ile history",
    },
  },
}

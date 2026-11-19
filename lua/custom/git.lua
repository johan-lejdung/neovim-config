-- Helpers for diffing against the repository's default branch.
local M = {}

-- Run git in the repository of the current file, falling back to Neovim's cwd.
local function git(args)
  local dir = vim.fn.expand("%:p:h")
  if vim.bo.buftype ~= "" or vim.fn.isdirectory(dir) == 0 then
    dir = vim.fn.getcwd()
  end
  local result = vim.system(vim.list_extend({ "git" }, args), { cwd = dir, text = true }):wait()
  if result.code ~= 0 then
    return nil
  end
  return vim.trim(result.stdout)
end

--- The default branch as a ref, e.g. "origin/main". Returns nil outside a repository.
function M.default_branch()
  local head = git({ "symbolic-ref", "--short", "refs/remotes/origin/HEAD" })
  if head and head ~= "" then
    return head
  end
  -- origin/HEAD is not set in every clone, so try the usual names.
  for _, ref in ipairs({ "origin/main", "origin/master", "main", "master" }) do
    if git({ "rev-parse", "--verify", "--quiet", ref }) then
      return ref
    end
  end
  return nil
end

--- The commit where the current branch forked from the default branch.
function M.merge_base()
  local branch = M.default_branch()
  if not branch then
    return nil
  end
  local sha = git({ "merge-base", branch, "HEAD" })
  if sha and sha ~= "" then
    return sha, branch
  end
  return nil
end

return M

-- Parsers and queries for treesitter. Highlighting and language injections are built
-- into Neovim; this plugin installs the languages and provides indentation.
-- The `main` branch needs Neovim >= 0.12 and the `tree-sitter` CLI
-- (`brew install tree-sitter-cli`). The old `master` branch stops at Neovim 0.11.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- the plugin does not support lazy-loading
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")

      -- Bruno is not in nvim-treesitter's parser list, so add it. The highlight and
      -- injection queries for it are in queries/bruno in this config.
      vim.api.nvim_create_autocmd("User", {
        pattern = "TSUpdate",
        callback = function()
          require("nvim-treesitter.parsers").bruno = {
            install_info = {
              url = "https://github.com/Scalamando/tree-sitter-bruno",
              branch = "main",
            },
          }
        end,
      })

      vim.filetype.add({
        extension = {
          bru = "bruno",
          -- OpenTofu's own extensions; tofu_ls attaches to these filetypes and the
          -- terraform parser highlights them
          tofu = "opentofu",
          tofuvars = "opentofu-vars",
        },
      })
      vim.treesitter.language.register("terraform", { "opentofu", "opentofu-vars" })

      ts.install({
        "bash",
        "bruno",
        "c",
        "go",
        "javascript",
        "diff",
        "hcl",
        "html",
        "lua",
        "luadoc",
        "markdown",
        "markdown_inline",
        "sql",
        "query",
        "terraform",
        "vim",
        "vimdoc",
      })

      -- Languages with regex syntax highlighting kept on and treesitter indentation off.
      local regex_syntax = { ruby = true }

      -- Nothing is enabled by default on this branch, so start highlighting and
      -- indentation for each buffer whose language has a parser.
      local function enable(buf, lang)
        if not vim.api.nvim_buf_is_valid(buf) or not vim.treesitter.language.add(lang) then
          return
        end
        if vim.treesitter.query.get(lang, "highlights") then
          vim.treesitter.start(buf, lang)
        end
        if regex_syntax[lang] then
          vim.bo[buf].syntax = "on"
        elseif vim.treesitter.query.get(lang, "indents") then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter-enable", { clear = true }),
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang then
            return
          end
          if vim.treesitter.language.add(lang) then
            enable(args.buf, lang)
          elseif vim.list_contains(ts.get_available(), lang) then
            -- Install a missing parser the first time its filetype is opened.
            ts.install(lang):await(function()
              if not vim.api.nvim_buf_is_valid(args.buf) then
                return
              end
              enable(args.buf, lang)
              -- The jump keys in treesitter-textobjects.lua are set on FileType as
              -- well; run that again now that the parser exists.
              vim.api.nvim_buf_call(args.buf, function()
                pcall(vim.api.nvim_exec_autocmds, "FileType", {
                  group = "treesitter-textobjects-jumps",
                  pattern = args.match,
                })
              end)
            end)
          end
        end,
      })
    end,
  },
}

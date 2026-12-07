-- Jump between functions, calls, classes, conditionals and loops with treesitter queries.
return {
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    dependencies = "nvim-treesitter/nvim-treesitter",
    event = "BufReadPre",
    config = function()
      require("nvim-treesitter-textobjects").setup({
        move = {
          set_jumps = true, -- whether to set jumps in the jumplist
        },
      })

      local move = require("nvim-treesitter-textobjects.move")

      -- { key, move function, capture, description, query group (default "textobjects") }
      local jumps = {
        { "]f", "goto_next_start", "@call.outer", "Next function call start" },
        { "]m", "goto_next_start", "@function.outer", "Next method/function def start" },
        { "]c", "goto_next_start", "@class.outer", "Next class start" },
        { "]i", "goto_next_start", "@conditional.outer", "Next conditional start" },
        { "]l", "goto_next_start", "@loop.outer", "Next loop start" },
        { "]s", "goto_next_start", "@local.scope", "Next scope", "locals" },
        { "]z", "goto_next_start", "@fold", "Next fold", "folds" },

        { "]F", "goto_next_end", "@call.outer", "Next function call end" },
        { "]M", "goto_next_end", "@function.outer", "Next method/function def end" },
        { "]C", "goto_next_end", "@class.outer", "Next class end" },
        { "]I", "goto_next_end", "@conditional.outer", "Next conditional end" },
        { "]L", "goto_next_end", "@loop.outer", "Next loop end" },

        { "[f", "goto_previous_start", "@call.outer", "Prev function call start" },
        { "[m", "goto_previous_start", "@function.outer", "Prev method/function def start" },
        { "[c", "goto_previous_start", "@class.outer", "Prev class start" },
        { "[i", "goto_previous_start", "@conditional.outer", "Prev conditional start" },
        { "[l", "goto_previous_start", "@loop.outer", "Prev loop start" },

        { "[F", "goto_previous_end", "@call.outer", "Prev function call end" },
        { "[M", "goto_previous_end", "@function.outer", "Prev method/function def end" },
        { "[C", "goto_previous_end", "@class.outer", "Prev class end" },
        { "[I", "goto_previous_end", "@conditional.outer", "Prev conditional end" },
        { "[L", "goto_previous_end", "@loop.outer", "Prev loop end" },
      }

      -- Map the jumps only in buffers whose language has the queries for them, so the
      -- keys keep their built-in meaning elsewhere (`]c` in a diff, for example).
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter-textobjects-jumps", { clear = true }),
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang or not vim.treesitter.language.add(lang) then
            return
          end
          for _, jump in ipairs(jumps) do
            local key, fn, capture, desc, group = unpack(jump)
            group = group or "textobjects"
            if vim.treesitter.query.get(lang, group) then
              vim.keymap.set({ "n", "x", "o" }, key, function()
                move[fn](capture, group)
              end, { buffer = args.buf, desc = desc })
            end
          end
        end,
      })

      local ts_repeat_move = require("nvim-treesitter-textobjects.repeatable_move")

      -- Repeating a treesitter jump in a buffer without a parser raises an error in
      -- the plugin, so there only f, F, t and T are repeated.
      local function repeat_with(fn)
        return function()
          local last = ts_repeat_move.last_move
          local is_jump = last and type(last.func) ~= "string"
          if is_jump and not vim.treesitter.get_parser(0, nil, { error = false }) then
            return
          end
          fn()
        end
      end

      -- vim way: ; goes to the direction you were moving.
      vim.keymap.set({ "n", "x", "o" }, ";", repeat_with(ts_repeat_move.repeat_last_move))
      vim.keymap.set({ "n", "x", "o" }, ",", repeat_with(ts_repeat_move.repeat_last_move_opposite))

      -- Optionally, make builtin f, F, t, T also repeatable with ; and ,
      vim.keymap.set({ "n", "x", "o" }, "f", ts_repeat_move.builtin_f_expr, { expr = true })
      vim.keymap.set({ "n", "x", "o" }, "F", ts_repeat_move.builtin_F_expr, { expr = true })
      vim.keymap.set({ "n", "x", "o" }, "t", ts_repeat_move.builtin_t_expr, { expr = true })
      vim.keymap.set({ "n", "x", "o" }, "T", ts_repeat_move.builtin_T_expr, { expr = true })
    end,
  },
}

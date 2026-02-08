-- ============================================================================
-- Editor: Treesitter, Autopairs, Comments, Surround, Which-Key
-- ============================================================================

return {
  -- Treesitter (syntax highlighting)
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      -- nvim 0.11+ uses vim.treesitter natively; just ensure parsers are installed
      local ensure = {
        "bash", "css", "dockerfile", "gitcommit", "gitignore",
        "html", "javascript", "json", "jsonc", "lua", "markdown",
        "markdown_inline", "regex", "scss", "sql",
        "swift", "toml", "tsx", "typescript", "vim", "vimdoc", "yaml",
      }
      -- Auto-install missing parsers on open
      vim.api.nvim_create_autocmd("FileType", {
        once = true,
        callback = function()
          pcall(function()
            for _, lang in ipairs(ensure) do
              pcall(vim.treesitter.language.add, lang)
            end
          end)
        end,
      })
    end,
  },

  -- Treesitter text objects (keymaps set manually for nvim 0.11+)
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      local ts_repeat_move = require("nvim-treesitter-textobjects.repeatable_move")
      local ts_select = require("nvim-treesitter-textobjects.select")
      local ts_swap = require("nvim-treesitter-textobjects.swap")
      local ts_move = require("nvim-treesitter-textobjects.move")

      -- Select text objects
      local select_maps = {
        ["af"] = "@function.outer",
        ["if"] = "@function.inner",
        ["ac"] = "@class.outer",
        ["ic"] = "@class.inner",
        ["aa"] = "@parameter.outer",
        ["ia"] = "@parameter.inner",
      }
      for key, query in pairs(select_maps) do
        vim.keymap.set({ "x", "o" }, key, function()
          ts_select.select_textobject(query, "textobjects")
        end, { desc = "Select " .. query })
      end

      -- Move between functions/classes
      local move_maps = {
        ["]f"] = { query = "@function.outer", desc = "Next function start" },
        ["]F"] = { query = "@function.outer", desc = "Next function end", query_group = "textobjects", start = false },
        ["[f"] = { query = "@function.outer", desc = "Prev function start" },
        ["[F"] = { query = "@function.outer", desc = "Prev function end", query_group = "textobjects", start = false },
        ["]c"] = { query = "@class.outer", desc = "Next class start" },
        ["[c"] = { query = "@class.outer", desc = "Prev class start" },
      }
      for key, opts in pairs(move_maps) do
        local is_next = key:sub(1, 1) == "]"
        vim.keymap.set({ "n", "x", "o" }, key, function()
          if is_next then
            ts_move.goto_next_start(opts.query, "textobjects")
          else
            ts_move.goto_previous_start(opts.query, "textobjects")
          end
        end, { desc = opts.desc })
      end

      -- Swap parameters
      vim.keymap.set("n", "<leader>a", function()
        ts_swap.swap_next("@parameter.inner", "textobjects")
      end, { desc = "Swap next parameter" })
      vim.keymap.set("n", "<leader>A", function()
        ts_swap.swap_previous("@parameter.inner", "textobjects")
      end, { desc = "Swap prev parameter" })
    end,
  },

  -- Autopairs
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup({
        check_ts = true,
      })
    end,
  },

  -- Auto close/rename HTML tags
  {
    "windwp/nvim-ts-autotag",
    event = "InsertEnter",
    config = function()
      require("nvim-ts-autotag").setup()
    end,
  },

  -- Comments (gcc to toggle line, gc in visual)
  {
    "numToStr/Comment.nvim",
    event = "VeryLazy",
    config = function()
      require("Comment").setup({
        pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
      })
    end,
    dependencies = { "JoosepAlviste/nvim-ts-context-commentstring" },
  },

  -- JSX/TSX aware comments
  {
    "JoosepAlviste/nvim-ts-context-commentstring",
    lazy = true,
    config = function()
      require("ts_context_commentstring").setup({ enable_autocmd = false })
    end,
  },

  -- Surround (ys, ds, cs)
  {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    config = function()
      require("nvim-surround").setup()
    end,
  },

  -- Which-Key (shows available keybindings)
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function()
      local wk = require("which-key")
      wk.setup({
        plugins = { spelling = { enabled = true } },
        win = { border = "rounded" },
      })
      wk.add({
        { "<leader>b", group = "Buffer" },
        { "<leader>f", group = "Find" },
        { "<leader>g", group = "Git" },
        { "<leader>l", group = "LSP" },
        { "<leader>x", group = "Diagnostics" },
      })
    end,
  },

  -- Todo comments (highlight TODO, FIXME, etc.)
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("todo-comments").setup()
    end,
  },

  -- Better quickfix
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics" },
      { "<leader>xd", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics" },
      { "<leader>xl", "<cmd>Trouble loclist toggle<cr>", desc = "Location list" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix list" },
    },
    config = function()
      require("trouble").setup()
    end,
  },
}

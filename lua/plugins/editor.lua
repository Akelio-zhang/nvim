return {
  -- wakatime
  { 'wakatime/vim-wakatime', lazy = false },

  -- explorer
  {
    'mikavilpas/yazi.nvim',
    lazy = false,
    dependencies = {
      'folke/snacks.nvim',
    },
    keys = {
      {
        '<space>ya',
        mode = { 'n', 'v' },
        '<cmd>Yazi<cr>',
        desc = 'Open yazi at the current file',
      },
      {
        '<space>yd',
        '<cmd>Yazi cwd<cr>',
        desc = "Open the file manager in nvim's working directory",
      },
    },
    opts = function()
      local realpath = vim.uv.os_uname().sysname == 'Darwin' and 'grealpath' or 'realpath'
      return {
        open_for_directories = true,
        keymaps = {
          show_help = '<f1>',
          -- Yazi defaults to <C-y>; disable it when its resolver is unavailable.
          copy_relative_path_to_selected_files = vim.fn.executable(realpath) == 1 and '<c-y>' or false,
        },
      }
    end,
  },

  -- file finder
  {
    'nvim-telescope/telescope.nvim',
    cmd = 'Telescope',
    dependencies = {
      'nvim-lua/plenary.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
      },
    },
    keys = {
      { '<space>ff', '<cmd>Telescope find_files<cr>', desc = 'Find Files' },
      { '<space>fh', '<cmd>Telescope find_files search_dirs=~<cr>', desc = 'Find Files in Home' },
      { '<space>fg', '<cmd>Telescope git_files<cr>', desc = 'Git Files' },
      { '<space>fo', '<cmd>Telescope oldfiles<cr>', desc = 'Oldfiles' },
      { '<space>fb', '<cmd>Telescope buffers<cr>', desc = 'Buffers' },
      { '<space>fl', '<cmd>Telescope live_grep<cr>', desc = 'Live Grep' },
      { '<space>fd', '<cmd>Telescope diagnostics<cr>', desc = 'Diagnostics' },
      { '<space>fp', '<cmd>Telescope resume<cr>', desc = 'Resume Search' },
    },
    config = function()
      require('telescope').setup({
        defaults = {
          prompt_prefix = ' ',
          selection_caret = ' ',
          layout_strategy = 'center',
          layout_config = {
            width = 0.8,
            height = 0.7,
          },
          file_ignore_patterns = {
            'node_modules',
            '.git/*',
            '%.zip',
            '%.exe',
            '%.dll',
          },
          mappings = {
            i = {
              ['<C-c>'] = false,
              ['<esc>'] = require('telescope.actions').close,
              ['<C-n>'] = require('telescope.actions').move_selection_next,
              ['<C-p>'] = require('telescope.actions').move_selection_previous,
              ['<C-j>'] = require('telescope.actions').cycle_history_next,
              ['<C-k>'] = require('telescope.actions').cycle_history_prev,
            },
          },
        },
        pickers = {
          find_files = {
            find_command = { 'rg', '--files', '--hidden' },
          },
        },
        extensions = {
          fzf = {
            fuzzy = true,
            override_generic_sorter = true,
            override_file_sorter = true,
            case_mode = 'smart_case',
          },
        },
      })
      require('telescope').load_extension('fzf')
    end,
  },
}

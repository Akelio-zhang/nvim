local prettier = { 'prettierd', 'prettier', stop_after_first = true }

return {
  -- git
  {
    'kdheepak/lazygit.nvim',
    cmd = {
      'LazyGit',
      'LazyGitConfig',
      'LazyGitCurrentFile',
      'LazyGitFilter',
      'LazyGitFilterCurrentFile',
    },
  },
  {
    'lewis6991/gitsigns.nvim',
    event = 'VeryLazy',
    opts = {
      preview_config = {
        border = 'rounded',
      },
    },
  },

  -- treesitter
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      local languages = {
        'bash',
        'c',
        'css',
        'go',
        'html',
        'java',
        'javascript',
        'json',
        'just',
        'lua',
        'markdown',
        'markdown_inline',
        'python',
        'rust',
        'tsx',
        'typescript',
        'vim',
      }

      require('nvim-treesitter').setup({
        install_dir = vim.fn.stdpath('data') .. '/site',
      })
      local enabled_languages = {}
      for _, lang in ipairs(languages) do
        enabled_languages[lang] = true
      end

      local function start_treesitter(buf)
        if not vim.api.nvim_buf_is_loaded(buf) or vim.bo[buf].buftype ~= '' then
          return
        end
        local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
        if lang and enabled_languages[lang] and pcall(vim.treesitter.start, buf, lang) then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('user-treesitter', { clear = true }),
        callback = function(args)
          start_treesitter(args.buf)
        end,
      })

      -- Newly installed parsers must also attach to buffers that are already open.
      require('nvim-treesitter').install(languages):await(vim.schedule_wrap(function()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          start_treesitter(buf)
        end
      end))
    end,
  },

  -- formatting
  {
    'stevearc/conform.nvim',
    event = { 'BufReadPre', 'BufNewFile', 'BufWritePre' },
    opts = {
      formatters_by_ft = {
        lua = { 'stylua' },
        javascript = prettier,
        typescript = prettier,
        javascriptreact = prettier,
        typescriptreact = prettier,
        html = prettier,
        css = prettier,
        json = prettier,
        jsonc = prettier,
        vue = prettier,
        python = { 'ruff_format' },
        java = { 'google-java-format' },
        -- goimports also runs gofmt; only use gofmt if goimports is missing.
        go = { 'goimports', 'gofmt', stop_after_first = true },
        rust = { 'rustfmt' },
      },
      formatters = {
        ['google-java-format'] = {
          prepend_args = { '--aosp' },
        },
      },
      default_format_opts = { lsp_format = 'fallback' },
      format_on_save = { timeout_ms = 1500 },
    },
  },

  -- comment
  {
    'folke/todo-comments.nvim',
    cmd = { 'TodoTrouble', 'TodoTelescope' },
    event = 'VeryLazy',
    config = true,
  },
  {
    'numToStr/Comment.nvim',
    event = 'VeryLazy',
    opts = {
      toggler = { line = '<SPACE>cc' },
      opleader = { line = '<SPACE>cc' },
    },
  },

  -- utils
  {
    'windwp/nvim-autopairs',
    event = 'VeryLazy',
    config = true,
  },
  {
    'windwp/nvim-ts-autotag',
    event = 'VeryLazy',
    config = true,
  },
  {
    'catgoose/nvim-colorizer.lua',
    name = 'colorizer.nvim',
    main = 'colorizer',
    event = { 'BufReadPost', 'BufNewFile' },
    opts = {},
  },
}

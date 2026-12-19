return {
  -- mason
  {
    'mason-org/mason.nvim',
    cmd = 'Mason',
    opts = { PATH = 'prepend' },
  },
  {
    'mason-org/mason-lspconfig.nvim',
    event = 'VeryLazy',
    dependencies = {
      'mason-org/mason.nvim',
      'neovim/nvim-lspconfig',
    },
    opts = {
      ensure_installed = {
        'jdtls',
        'pyright',
        'gopls',
        'rust_analyzer',
        'html',
        'ts_ls',
        'vue_ls',
        'eslint',
        'cssls',
        'jsonls',
        'bashls',
        'lua_ls',
      },
      automatic_enable = true,
    },
  },

  -- lsp core
  {
    'neovim/nvim-lspconfig',
    event = 'VeryLazy',
    dependencies = {
      { 'folke/lazydev.nvim', opts = {} },
      { 'j-hui/fidget.nvim', opts = {} },
      'saghen/blink.cmp',
    },
    config = function()
      local icons = require('plugins.config.icons').diagnostic_icons

      -- diagnostic
      vim.diagnostic.config({
        virtual_text = false,
        float = { border = 'rounded' },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = icons.error,
            [vim.diagnostic.severity.WARN] = icons.warn,
            [vim.diagnostic.severity.HINT] = icons.hint,
            [vim.diagnostic.severity.INFO] = icons.info,
          },
        },
      })

      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('UserLspConfig', {}),
        callback = function(ev)
          vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'

          local opts = { buffer = ev.buf }
          vim.keymap.set('n', '<space>gk', function()
            vim.lsp.buf.hover({ border = 'rounded' })
          end, opts)
          vim.keymap.set('n', '<space>gd', vim.lsp.buf.definition, opts)
          vim.keymap.set('n', '<space>gr', vim.lsp.buf.references, opts)
          vim.keymap.set('n', '<space>rn', vim.lsp.buf.rename, opts)
          vim.keymap.set({ 'n', 'v' }, '<space>ca', vim.lsp.buf.code_action, opts)

          local client = ev.data and vim.lsp.get_client_by_id(ev.data.client_id)
          if vim.lsp.inlay_hint and client and client.server_capabilities.inlayHintProvider then
            vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
          end
        end,
      })

      local capabilities = require('blink.cmp').get_lsp_capabilities()

      vim.lsp.config('*', {
        capabilities = capabilities,
      })

      vim.lsp.config('lua_ls', {
        settings = {
          Lua = {
            diagnostics = { globals = { 'vim' } },
            workspace = { checkThirdParty = false },
            completion = { callSnippet = 'Replace' },
          },
        },
      })

      vim.lsp.config('jdtls', {
        root_markers = {
          -- Prefer the build workspace over an enclosing monorepo.
          { 'mvnw', 'gradlew', 'settings.gradle', 'settings.gradle.kts' },
          { 'pom.xml', 'build.gradle', 'build.gradle.kts', 'build.xml' },
          '.git',
        },
      })

      vim.lsp.config('gopls', {
        settings = {
          gopls = {
            analyses = { unusedparams = true },
            staticcheck = true,
          },
        },
      })

      -- Reuse the same Ruff executable as Conform; no second Mason install.
      local has_ruff = vim.fn.executable('ruff') == 1
      if has_ruff then
        vim.lsp.config('ruff', {
          on_init = function(client)
            client.server_capabilities.hoverProvider = false -- Pyright owns hover
          end,
        })
        vim.lsp.enable('ruff')
      end

      vim.lsp.config('pyright', {
        settings = {
          pyright = { disableOrganizeImports = has_ruff },
          python = {
            analysis = {
              typeCheckingMode = 'standard',
              autoImportCompletions = true,
            },
          },
        },
      })

      -- Keep lspconfig's project detection; ESLint diagnoses, Prettier formats.
      vim.lsp.config('eslint', { settings = { format = false } })

      -- Vue 3 forwards script requests to ts_ls via Mason's bundled plugin.
      local vue_path = vim.fn.stdpath('data') .. '/mason/packages/vue-language-server/node_modules/@vue/language-server'
      vim.lsp.config('ts_ls', {
        filetypes = vim.list_extend(vim.deepcopy(vim.lsp.config.ts_ls.filetypes), { 'vue' }),
        init_options = {
          plugins = {
            { name = '@vue/typescript-plugin', location = vue_path, languages = { 'vue' } },
          },
        },
      })

      vim.lsp.config('rust_analyzer', {
        settings = {
          ['rust-analyzer'] = {
            checkOnSave = true,
            check = { command = 'clippy' },
          },
        },
      })
    end,
  },
}

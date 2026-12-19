-- Run from this checkout: nvim --headless -i NONE '+luafile tests/smoke.lua'
-- Requires the tools and parsers documented in README.md.
local function run()
  local function check(condition, message)
    assert(condition, message)
    print('PASS: ' .. message)
  end

  vim.api.nvim_exec_autocmds('User', { pattern = 'VeryLazy' })
  check(require('core.version').version() == '0.3.2', 'release version')

  local dir = vim.fn.tempname()
  vim.fn.mkdir(dir, 'p')

  -- Exercise the dashboard's unnamed-buffer flow before anything loads Conform.
  check(package.loaded.conform == nil, 'Conform starts unloaded')
  vim.cmd('enew!')
  vim.bo.filetype = 'javascript'
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'const value={a:1,b:2}' })
  local first_save = dir .. '/first-save.js'
  vim.cmd('write ' .. vim.fn.fnameescape(first_save))
  check(
    table.concat(vim.fn.readfile(first_save), '\n') == 'const value = { a: 1, b: 2 };',
    'unnamed buffer formats on first save'
  )

  for _, ft in ipairs({ 'sh', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'markdown' }) do
    vim.cmd('enew!')
    vim.bo.filetype = ft
    local buf = vim.api.nvim_get_current_buf()
    check(vim.treesitter.highlighter.active[buf] ~= nil, 'Treesitter highlighting: ' .. ft)
    check(vim.bo.indentexpr:find('nvim-treesitter', 1, true), 'Treesitter indentation: ' .. ft)
  end

  -- Dispatch the real mapping without reading the clipboard or writing an image.
  vim.api.nvim_exec2(
    [[
    function! mdip#MarkdownClipboardImage()
      let g:nvim_smoke_image_paste_called = 1
    endfunction
  ]],
    {}
  )
  vim.api.nvim_feedkeys(' mi', 'xt', false)
  check(vim.g.nvim_smoke_image_paste_called == 1, 'Markdown image paste mapping dispatches')
  vim.cmd('enew!')
  vim.bo.filetype = 'text'
  check(vim.fn.maparg(' mi', 'n') == '', 'image paste mapping is Markdown-only')

  local project = dir .. '/repo/apps/java-project'
  vim.fn.mkdir(project .. '/src', 'p')
  vim.fn.mkdir(dir .. '/repo/.git', 'p')
  vim.fn.writefile({}, project .. '/pom.xml')
  vim.fn.writefile({}, project .. '/src/Main.java')
  local markers = vim.lsp.config.jdtls.root_markers
  check(
    vim.uv.fs_realpath(vim.fs.root(project .. '/src/Main.java', markers)) == vim.uv.fs_realpath(project),
    'Java project root takes precedence over enclosing Git repo'
  )
  vim.fn.writefile({}, dir .. '/repo/mvnw')
  check(
    vim.uv.fs_realpath(vim.fs.root(project .. '/src/Main.java', markers)) == vim.uv.fs_realpath(dir .. '/repo'),
    'Java Maven wrapper preserves multi-module workspace'
  )

  local file = dir .. '/smoke.js'
  vim.cmd.edit(file)
  local conform = require('conform')
  local formatters = conform.list_formatters_to_run(0)
  check(#formatters == 1, 'exactly one available frontend formatter')
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'const value={a:1,b:2}' })
  vim.cmd.write()
  local formatted = table.concat(vim.fn.readfile(file), '\n')
  check(formatted == 'const value = { a: 1, b: 2 };', 'actual JavaScript format on save')

  -- Make both formatter commands resolvable without requiring the optional daemon.
  -- Only inspect selection here; do not execute prettier with prettierd arguments.
  local original_prettierd = conform.formatters.prettierd
  conform.formatters.prettierd = { command = vim.fn.exepath('prettier') }
  formatters = conform.list_formatters_to_run(0)
  check(#formatters == 1 and formatters[1].name == 'prettierd', 'prefer first formatter when both are available')
  conform.formatters.prettierd = original_prettierd

  -- Simulate both Go tools, then just gofmt, without running either stub.
  vim.cmd.edit(dir .. '/smoke.go')
  local goimports, gofmt = conform.formatters.goimports, conform.formatters.gofmt
  conform.formatters.goimports = { command = vim.v.progpath }
  conform.formatters.gofmt = { command = vim.v.progpath }
  formatters = conform.list_formatters_to_run(0)
  check(#formatters == 1 and formatters[1].name == 'goimports', 'goimports replaces gofmt')
  conform.formatters.goimports = { command = dir .. '/missing-goimports' }
  formatters = conform.list_formatters_to_run(0)
  check(#formatters == 1 and formatters[1].name == 'gofmt', 'gofmt fallback without goimports')
  conform.formatters.goimports, conform.formatters.gofmt = goimports, gofmt

  check(vim.lsp.config.eslint.settings.format == false, 'ESLint does not compete with Prettier')
  check(vim.tbl_contains(vim.lsp.config.ts_ls.filetypes, 'vue'), 'TypeScript handles Vue scripts')
  if vim.fn.executable('ruff') == 1 then
    check(vim.lsp.is_enabled('ruff'), 'Ruff enabled alongside Pyright')
    check(vim.lsp.config.pyright.settings.pyright.disableOrganizeImports, 'Ruff owns import organization')
  end

  vim.cmd.edit(dir .. '/smoke.css')
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'body { color: #ff0000; }' })
  require('colorizer').attach_to_buffer(0)
  local color_namespace = require('colorizer.constants').namespace.default
  check(#vim.api.nvim_buf_get_extmarks(0, color_namespace, 0, -1, {}) > 0, 'color preview renders highlights')
  vim.bo.modified = false

  local before_right, before_below = vim.o.splitright, vim.o.splitbelow
  local initial_window = vim.api.nvim_get_current_win()
  vim.api.nvim_feedkeys(' sl', 'xt', false)
  check(vim.o.splitright == before_right and vim.o.splitbelow == before_below, 'split shortcut preserves preferences')
  check(
    vim.api.nvim_win_get_position(0)[2] < vim.api.nvim_win_get_position(initial_window)[2],
    'split shortcut opens left'
  )
  vim.cmd.close()

  local yazi = require('yazi')
  local open = yazi.yazi
  local opened
  yazi.yazi = function(_, path)
    opened = path
  end
  vim.cmd.edit(dir)
  check(
    vim.wait(1000, function()
      return opened ~= nil
    end),
    'directory edit reaches Yazi'
  )
  check(vim.uv.fs_realpath(opened) == vim.uv.fs_realpath(dir), 'Yazi receives requested directory')
  yazi.yazi = open
  vim.fn.delete(dir, 'rf')

  require('telescope').load_extension('fzf')
  check(true, 'Telescope native fzf extension loads')
  for _, server in ipairs({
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
  }) do
    check(vim.lsp.is_enabled(server), 'LSP enabled: ' .. server)
  end
  print('All smoke checks passed')
end

local ok, err = xpcall(run, debug.traceback)
if not ok then
  vim.api.nvim_err_writeln(err)
  vim.cmd('cquit 1')
else
  vim.cmd('qa!')
end

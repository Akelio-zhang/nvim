return {
  {
    'iamcco/markdown-preview.nvim',
    ft = 'markdown',
    build = function()
      vim.fn['mkdp#util#install']()
    end,
  },
  {
    'dhruvasagar/vim-table-mode',
    ft = 'markdown',
  },
  {
    'ferrine/md-img-paste.vim',
    ft = 'markdown',
    keys = {
      {
        '<space>mi',
        '<cmd>call mdip#MarkdownClipboardImage()<cr>',
        ft = 'markdown',
        desc = 'Paste clipboard image',
      },
    },
  },
}

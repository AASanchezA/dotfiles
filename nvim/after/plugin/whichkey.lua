local wk = require('which-key')
wk.setup {
-- your configuration comes here
-- or leave it empty to use the default settings
-- refer to the configuration section below
}

wk.add {
    { '<leader>g', group = 'LSP / git' },
    { '<leader>gc', group = 'code' },
    { '<leader>gk', group = 'GitHub (snacks)' },
    { '<leader>gs', group = 'CodeCompanion', mode = { 'n', 'v' } },
    { '<leader>o', group = 'Octo' },
    { '<space>f', group = 'find files' },
    { '<space>p', group = 'project' },
    { '<space>s', group = 'search' },
    { '<space>b', group = 'buffers' },
    { '<space>h', group = 'help' },
    { '<space>g', group = 'git' },
    { '<space>gb', group = 'git branch' },
    { '<space>gl', group = 'git log' },
    { '<space>e', group = 'diagnostics' },
}

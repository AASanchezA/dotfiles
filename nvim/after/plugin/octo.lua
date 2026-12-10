require("octo").setup({
    -- or "fzf-lua" or "snacks" or "default"
    picker = "telescope",
    -- bare Octo command opens picker of commands
    enable_builtin = true,
    mappings = {
        submit_win = {
            approve_review = { lhs = "<leader>oa", desc = "approve review", mode = { "n" } },
            comment_review = { lhs = "<leader>or", desc = "comment review", mode = { "n" } },
            request_changes = { lhs = "<leader>oR", desc = "request changes review", mode = { "n" } },
        },
    },
})


vim.keymap.set('n', '<leader>oi', '<CMD>Octo issue list<CR>', { desc = 'List GitHub Issues' })
vim.keymap.set('n', '<leader>op', '<CMD>Octo pr list<CR>', { desc = 'List GitHub PullRequests' })
vim.keymap.set('n', '<leader>oc', '<CMD>Octo pr<CR>', { desc = 'Open PR for current branch' })
vim.keymap.set('n', '<leader>od', '<CMD>Octo discussion list<CR>', { desc = 'List GitHub Discussions' })
vim.keymap.set('n', '<leader>on', '<CMD>Octo notification list<CR>', { desc = 'List GitHub Notifications' })
vim.keymap.set('n', '<leader>os', function()
    require("octo.utils").create_base_search_command { include_current_repo = true }
end, { desc = 'Search GitHub' })
vim.keymap.set('n', '<leader>om', function()
    require("octo.utils").create_base_search_command { include_current_repo = true, query = "is:pr is:open author:@me" }
end, { desc = 'My open PRs' })

local function pick_pr_author()
    local pickers = require('telescope.pickers')
    local finders = require('telescope.finders')
    local conf = require('telescope.config').values
    local actions = require('telescope.actions')
    local action_state = require('telescope.actions.state')

    vim.notify('Fetching PR authors...')
    vim.system({ 'gh', 'pr', 'list', '--state', 'all', '--limit', '300', '--json', 'author',
        '--jq', '.[].author | [.login, (.name // "")] | @tsv' }, { text = true }, vim.schedule_wrap(function(r)
        if r.code ~= 0 then
            return vim.notify(vim.trim(r.stderr), vim.log.levels.ERROR)
        end
        local seen, users = {}, {}
        for line in r.stdout:gmatch('[^\n]+') do
            local login, name = line:match('^([^\t]*)\t?(.*)$')
            if not seen[login] then
                seen[login] = true
                table.insert(users, { login = login, name = name })
            end
        end
        table.sort(users, function(a, b) return a.login:lower() < b.login:lower() end)

        pickers.new({}, {
            prompt_title = 'PR author',
            finder = finders.new_table {
                results = users,
                entry_maker = function(u)
                    return {
                        value = u,
                        display = u.name ~= '' and (u.login .. '  (' .. u.name .. ')') or u.login,
                        ordinal = u.login .. ' ' .. u.name,
                    }
                end,
            },
            sorter = conf.generic_sorter({}),
            attach_mappings = function(prompt_bufnr)
                actions.select_default:replace(function()
                    local entry = action_state.get_selected_entry()
                    actions.close(prompt_bufnr)
                    if entry then
                        require('octo.utils').create_base_search_command {
                            include_current_repo = true,
                            query = 'is:pr is:open author:' .. entry.value.login,
                        }
                    end
                end)
                return true
            end,
        }):find()
    end))
end

vim.keymap.set('n', '<leader>ou', pick_pr_author, { desc = 'Search PRs by author' })

vim.api.nvim_create_autocmd('FileType', {
    pattern = 'octo',
    callback = function(ev)
        vim.keymap.set('n', '<leader>oa', function()
            require('telescope.builtin').keymaps { only_buf = true }
        end, { buffer = ev.buf, desc = 'Octo buffer actions' })
        require('which-key').add {
            buffer = ev.buf,
            { '<localleader>a', group = 'assignee' },
            { '<localleader>c', group = 'comment' },
            { '<localleader>g', group = 'goto' },
            { '<localleader>i', group = 'issue' },
            { '<localleader>l', group = 'label' },
            { '<localleader>p', group = 'PR' },
            { '<localleader>r', group = 'reaction / thread' },
            { '<localleader>s', group = 'suggestion' },
            { '<localleader>t', group = 'toggle' },
            { '<localleader>v', group = 'review / reviewer' },
        }
    end,
})

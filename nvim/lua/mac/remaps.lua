-- vim.keymap.set("n", "<space>pt", function() vim.cmd.Lex vim.api.nvim_buf_get_name(0) end)
vim.keymap.set("n", "<space>pt", vim.cmd.Lex, { desc = "Open netrw sidebar (Lexplore)" })
vim.keymap.set("n", "<space>ft", vim.cmd.Ex, { desc = "Open netrw file explorer" })

-- Move blocks around
vim.keymap.set("v", "<C-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("v", "<C-k>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- change current dir
-- TODO test which one is better :cd or :lcd which change cwd for buffer
vim.keymap.set("n", "<space>cd", ":cd %:p:h<CR>:pwd<CR>", { desc = "cd to current file's directory" })

-- Keep in the middle
vim.keymap.set("n", "J", "mzJ`z", { desc = "Join lines (keep cursor)" })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })
vim.keymap.set("n", "n", "nzzzv", { desc = "Next match (centered)" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous match (centered)" })

-- keep copy
vim.keymap.set("x", "<leader>p", "\"_dP", { desc = "Paste over selection (keep register)" })

-- copy to clipboard
vim.keymap.set("n", "<leader>y", "\"+y", { desc = "Yank to system clipboard" })
vim.keymap.set("v", "<leader>y", "\"+y", { desc = "Yank to system clipboard" })
vim.keymap.set("n", "<leader>Y", "\"+Y", { desc = "Yank line to system clipboard" })

-- delete to /dev/null
vim.keymap.set("n", "<leader>d", "\"_d", { desc = "Delete without yanking" })
vim.keymap.set("v", "<leader>d", "\"_d", { desc = "Delete without yanking" })

-- clean search
vim.keymap.set("n", "<CR><CR>", ":noh<CR><CR>", { desc = "Clear search highlight" })

-- from old vimrc
-- remap to save file with ctr+s
vim.keymap.set("i", "<C-s>", "<esc>:w<cr>", { desc = "Save file" })
vim.keymap.set("n", "<C-s>", ":w<cr>", { desc = "Save file" })

vim.keymap.set("v", "<", "<gv", { desc = "Indent left (keep selection)" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right (keep selection)" })

-- fast togle between last/current buffer
vim.keymap.set("n", "<space><tab>", "<C-^>", { desc = "Alternate buffer" })
-- Buffers - explore/next/previous:
vim.keymap.set("n", "<space>bn", ":bn<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "<space>bp", ":bp<CR>", { desc = "Previous buffer" })

-- Open from the latest commit, the recommended default operation
vim.keymap.set('n', '<leader>bb', '<cmd>Browsher commit<CR>', { noremap = true, silent = true, desc = 'Open in browser (commit)' })
vim.keymap.set('v', '<leader>bb', ":'<,'>Browsher commit<CR>gv", { noremap = true, silent = true, desc = 'Open in browser (commit)' })

-- Open from the latest tag, for more human readable urls (with risk of outdated line numbers)
vim.keymap.set('n', '<leader>BB', '<cmd>Browsher tag<CR>', { noremap = true, silent = true, desc = 'Open in browser (tag)' })
vim.keymap.set('v', '<leader>BB', ":'<,'>Browsher tag<CR>gv", { noremap = true, silent = true, desc = 'Open in browser (tag)' })

-- quickfix list
-- vim.keymap.set("n", "<C-k>", "<cmd>cnext<CR>zz")
-- vim.keymap.set("n", "<C-j>", "<cmd>cprev<CR>zz")

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
    callback = function()
        vim.highlight.on_yank()
    end,
})


-- uncomment the following lines if you want to use vim.keymap.set instead
vim.keymap.set('n', "<leader>gki", function() Snacks.picker.gh_issue() end, { desc = "github issues (open)" })
vim.keymap.set('n', "<leader>gkI", function() Snacks.picker.gh_issue({ state = "all" }) end,
    { desc = "github issues (all)" })
vim.keymap.set('n', "<leader>gkp", function() Snacks.picker.gh_pr() end, { desc = "github pull requests (open)" })
vim.keymap.set('n', "<leader>gkP", function() Snacks.picker.gh_pr({ state = "all" }) end,
    { desc = "github pull requests (all)" })


-- Force a single filetype for every Bazel file, including bzlmod's MODULE.bazel.
-- Neovim core only sets ft=bzl for *.bzl; BUILD/WORKSPACE/MODULE.* get no filetype,
-- so conform's formatters_by_ft never matches and ConformInfo shows <none>.
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
    group = vim.api.nvim_create_augroup("bazel_ft", { clear = true }),
    pattern = {
        "*.bzl",
        "*.star",
        "BUILD",
        "BUILD.bazel",
        "*.BUILD",
        "WORKSPACE",
        "WORKSPACE.bazel",
        "MODULE.bazel",
        "MODULE",
        "*bazelrc",
    },
    callback = function(args)
        vim.bo[args.buf].filetype = "bzl"
    end,
})

-- optional: use conform for gq
vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

local conform = require("conform")

conform.setup({
    format_on_save = {
        timeout_ms = 3000,
    },
    formatters_by_ft = {
        bzl = { "buildifier" },
    },
    formatters = {
        buildifier = {
            args = { "--type=auto" },
            stdin = true,
        },
    },
})

-- keybindings
vim.keymap.set("n", "<leader>cf", function()
  conform.format({ async = true })
end, { desc = "Format buffer" })

vim.keymap.set("x", "<leader>cf", function()
  conform.format({ async = true })
end, { desc = "Format selection" })

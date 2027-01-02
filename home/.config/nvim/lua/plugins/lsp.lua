return {
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            {
                "mason-org/mason.nvim",
                opts = {
                    ui = { package_installed = "✓", package_pending = "➜", package_uninstalled = "✗" },
                },
            },
            {
                "mason-org/mason-lspconfig.nvim",
                opts = {
                    ensure_installed = { "clangd" },
                    automatic_enable = false,
                },
            },
            "saghen/blink.cmp",
        },
        config = function()
            local capabilities = require("blink.cmp").get_lsp_capabilities()
            vim.lsp.config("clangd", { capabilities = capabilities })
            vim.lsp.enable("clangd")

            vim.o.updatetime = 250
            vim.api.nvim_create_autocmd("CursorHold", {
                callback = function()
                    vim.diagnostic.open_float(nil, {
                        focusable = false,
                        close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
                        border = "rounded",
                        source = false,
                        header = "",
                        prefix = "",
                        max_width = 80,
                        wrap = true,
                        severity_sort = true,
                        scope = "line",
                    })
                end,
            })

            vim.api.nvim_create_autocmd("LspAttach", {
                callback = function(args)
                    vim.keymap.set("n", "<leader>r", vim.lsp.buf.definition, { buffer = args.buf, silent = true, desc = "Go to Definition" })
                    vim.keymap.set("n", "<leader>ca", function() vim.lsp.buf.code_action() end, { buffer = args.buf, silent = true, desc = "Show available LSP code actions"})
                end
            })
        end,
    },
}

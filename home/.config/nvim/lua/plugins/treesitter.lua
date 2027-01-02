return {
    {
        "nvim-treesitter/nvim-treesitter",
        event = { "BufReadPost", "BufNewFile" },
        dependencies = {
            "nvim-treesitter/nvim-treesitter-context",
        },
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter.configs").setup({
                ensure_installed = {
                    "c",
                    "cpp",
                    "lua",
                    "python",
                    "vim",
                    "rust",
                    "typescript",
                    "javascript",
                    "tsx",
                },
                highlight = { enable = true },
            })

            require("treesitter-context").setup({ enable = true })
        end,
    },
}

return {
    {
        "nvim-telescope/telescope.nvim",
        cmd = "Telescope",
        dependencies = {
            "nvim-lua/plenary.nvim",
            { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
        },
        keys = {
            { "<leader>p", "<cmd>Telescope find_files<CR>", desc = "Find Files" },
            { "<leader>f", "<cmd>Telescope live_grep<CR>", desc = "Live Grep" },
            { "<C-f>", "<cmd>Telescope current_buffer_fuzzy_find<CR>", desc = "Buffer Fuzzy Find" },
        },
        config = function()
            local telescope = require("telescope")
            telescope.setup({
                extensions = {
                    fzf = {
                        fuzzy = true,
                        override_generic_sorter = true,
                        override_file_sorter = true,
                        case_mode = "smart_case",
                    },
                },
                defaults = {
                    prompt_prefix = "❯ ",
                    selection_caret = "❯ ",
                },
                pickers = {
                    find_files = {
                        find_command = { "rg", "--files", "--hidden", "--no-ignore-vcs" },
                        file_ignore_patterns = { ".git/*", ".cache/*", "node_modules" },
                    },
                    buffers = { ignore_current_buffer = true, sort_mru = true },
                },
            })

            telescope.load_extension("fzf")
        end,
    }
}

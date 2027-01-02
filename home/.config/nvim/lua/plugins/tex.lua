return {
    {
        "lervag/vimtex",
        ft = "tex",
        config = function()
            vim.g["vimtex_view_general_viewer"] = "zathura"
            vim.g["vimtex_quickfix_mode"] = 0
            vim.g["vimtex_syntax_enabled"] = 1
            vim.g["tex_conceal"] = "abdmg"
            vim.g["vimtex_compiler_method"] = "tectonic"

            vim.keymap.set('n', '<leader>b', '<cmd>VimtexCompile<CR>', { silent = true, noremap = true })
            vim.keymap.set('n', '<leader>v', '<cmd>VimtexView<CR>', { silent = true, noremap = true })
        end,
    },
}

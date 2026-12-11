-- Every file in lua/plugins/ returns a lazy.nvim plugin spec
require("lazy").setup({
    spec = {
        { import = "plugins" },
    },
    checker = { enabled = true },
})

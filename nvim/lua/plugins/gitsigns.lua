return {
    "lewis6991/gitsigns.nvim",
    config = function()
        require("gitsigns").setup({
            signs = {
                add = { text = '+' }, ---@diagnostic disable-line: missing-fields
                change = { text = '~' }, ---@diagnostic disable-line: missing-fields
                delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
                topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
                changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
            },
            -- Hunk keymaps (the <leader>h "Git [H]unk" group in which-key)
            on_attach = function(bufnr)
                local gitsigns = require("gitsigns")
                local function map(mode, keys, func, desc)
                    vim.keymap.set(mode, keys, func, { buffer = bufnr, desc = desc })
                end

                -- Navigation (falls back to the built-in ]c/[c in diff mode)
                map('n', ']c', function()
                    if vim.wo.diff then vim.cmd.normal({ ']c', bang = true }) else gitsigns.nav_hunk('next') end
                end, 'Jump to next git [c]hange')
                map('n', '[c', function()
                    if vim.wo.diff then vim.cmd.normal({ '[c', bang = true }) else gitsigns.nav_hunk('prev') end
                end, 'Jump to previous git [c]hange')

                -- Actions
                map('v', '<leader>hs', function() gitsigns.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end, 'git [s]tage hunk')
                map('v', '<leader>hr', function() gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end, 'git [r]eset hunk')
                map('n', '<leader>hs', gitsigns.stage_hunk, 'git [s]tage hunk')
                map('n', '<leader>hr', gitsigns.reset_hunk, 'git [r]eset hunk')
                map('n', '<leader>hS', gitsigns.stage_buffer, 'git [S]tage buffer')
                map('n', '<leader>hR', gitsigns.reset_buffer, 'git [R]eset buffer')
                map('n', '<leader>hp', gitsigns.preview_hunk, 'git [p]review hunk')
                map('n', '<leader>hb', gitsigns.blame_line, 'git [b]lame line')
                map('n', '<leader>hd', gitsigns.diffthis, 'git [d]iff against index')
                map('n', '<leader>hD', function() gitsigns.diffthis('@') end, 'git [D]iff against last commit')

                -- Toggles
                map('n', '<leader>tb', gitsigns.toggle_current_line_blame, '[T]oggle git show [b]lame line')
                map('n', '<leader>tD', gitsigns.preview_hunk_inline, '[T]oggle git show [D]eleted')
            end,
        })
    end
}

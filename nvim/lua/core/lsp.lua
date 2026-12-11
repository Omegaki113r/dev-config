-- Language servers, using Neovim's built-in LSP client. Each server's settings
-- live in nvim/lsp/<name>.lua; list it here to start it for matching files.
-- Keymaps for attached servers are in core/auto_commands.lua.
local servers = { "clangd" }

for _, server in ipairs(servers) do
    if vim.fn.executable(vim.lsp.config[server].cmd[1]) == 1 then
        vim.lsp.enable(server)
    end
end

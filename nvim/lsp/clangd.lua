-- C/C++ language server. Picked up by vim.lsp.enable("clangd") in lua/core/lsp.lua.
-- For CMake projects, configure with -DCMAKE_EXPORT_COMPILE_COMMANDS=ON so clangd
-- finds compile_commands.json.
return {
    cmd = { "clangd", "--background-index", "--clang-tidy" },
    filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
    root_markers = { "compile_commands.json", "compile_flags.txt", ".clangd", ".git" },
}

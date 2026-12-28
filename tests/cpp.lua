-- Optional. Pass a runtime directory with the C++ parser and highlight queries.
local api = vim.api
local root = vim.fn.getcwd()
vim.opt.rtp:prepend(arg[2] == "standalone" and root .. "/standalone" or root)
vim.opt.rtp:append(assert(arg[1]))
vim.o.termguicolors = true
vim.cmd.colorscheme("celour")
vim.bo.filetype = "cpp"
api.nvim_buf_set_lines(0, 0, -1, false, {
    "auto a = NULL;",
    "auto b = INVALID_HANDLE_VALUE;",
    "auto c = nullptr;",
    'auto s = "NULL";',
    "// NULL",
    "const int MAX_SIZE = 42;",
    "#define ABC",
    "#ifdef ABC",
    "int abc;",
    "#else",
    "int def;",
    "#endif",
    "void test() {",
    '    std::cout << "Hello";',
    '    printf("abc");',
    "}",
})
vim.treesitter.start(0, "cpp")
vim.treesitter.get_parser():parse()
-- Simulate clangd's full-line token on the skipped branch.
api.nvim_buf_set_extmark(0, api.nvim_create_namespace("celour-inactive"), 10, 0, {
    end_col = 8,
    hl_group = "@lsp.type.comment.cpp",
    priority = vim.hl.priorities.semantic_tokens,
})
api.nvim_buf_set_extmark(0, api.nvim_create_namespace("celour-inactive"), 14, 0, {
    end_col = 18,
    hl_group = "@lsp.type.comment.cpp",
    priority = vim.hl.priorities.semantic_tokens,
})
api.nvim__inspect_cell(1, 0, 0)
local function cell(row, col)
    return api.nvim__inspect_cell(1, row, col)[2].foreground
end
local function fg(name)
    return api.nvim_get_hl(0, { name = name, link = false }).fg
end
for _, key in ipairs({ "corona", "ocean", "iris", "moss", "camellia", "polaris" }) do
    for _, mode in ipairs({ "dark", "light" }) do
        vim.o.background = mode
        vim.cmd("Celour " .. key)
        vim.cmd("redraw!")
        assert(cell(0, 9) == fg("Macro") and cell(1, 9) == fg("Macro"))
        assert(cell(2, 9) == fg("Number"))
        assert(cell(5, 0) == fg("Keyword") and cell(5, 10) == fg("Constant"), key .. " " .. mode)
        local inactive = fg("@lsp.type.comment.cpp")
        assert(fg("@lsp.type.comment.c") == inactive and not fg("@lsp.type.comment.lua"))
        assert((inactive ~= fg("Comment")) == (key == "corona"))
        assert(cell(8, 4) ~= inactive and cell(10, 4) == inactive and cell(10, 0) == inactive)
        assert(not api.nvim__inspect_cell(1, 10, 4)[2].italic and api.nvim__inspect_cell(1, 4, 3)[2].italic)
        if key == "corona" then
            assert(cell(13, 7) == fg("Normal") and cell(13, 24) == fg("Normal"))
            assert(cell(13, 14) == fg("@operator.cpp") and cell(13, 14) ~= fg("Normal"))
            assert(cell(14, 4) == inactive and not api.nvim__inspect_cell(1, 14, 4)[2].bold)
        else
            assert(cell(13, 7) == fg("Delimiter") and cell(13, 14) == fg("Operator"))
        end
        assert(cell(3, 10) == fg("String") and cell(4, 3) == fg("Comment"))
    end
end
vim.g.celour_integrations = { null_macro = false }
vim.cmd("Celour")
vim.cmd("redraw!")
assert(cell(0, 9) == cell(2, 9))

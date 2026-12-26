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
})
vim.treesitter.start(0, "cpp")
vim.treesitter.get_parser():parse()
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
        assert(cell(3, 10) == fg("String") and cell(4, 3) == fg("Comment"))
    end
end
vim.g.celour_integrations = { null_macro = false }
vim.cmd("Celour")
vim.cmd("redraw!")
assert(cell(0, 9) == cell(2, 9))

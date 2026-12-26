-- Verify the rendered result of semantic overlays without starting an LSP.
local api = vim.api
local root = vim.fn.getcwd()
vim.opt.rtp:prepend(arg[1] == "standalone" and root .. "/standalone" or root)
vim.o.termguicolors = true
api.nvim_buf_set_lines(0, 0, -1, false, { "X X X X X X X X X X X X" })
-- Enable highlight metadata before the first redraw.
api.nvim__inspect_cell(1, 0, 0)
local ns = api.nvim_create_namespace("celour-semantic-test")
local priority = vim.hl.priorities
local cases = {
    { "@variable", "variable", "readonly" },
    { "@property", "property", "readonly" },
    { "@variable.parameter", "parameter", "readonly" },
    { "@constant", "variable", "readonly" },
    { "@function.call", "variable" },
    { "@variable.builtin", "variable", "defaultLibrary" },
    { "@string.escape", "string" },
    { "@punctuation.bracket", "operator" },
    { "@variable", "enumMember", "readonly", "Constant" },
    { "@variable", "macro", nil, "Constant" },
    { "@variable", "method", "deprecated", "Function" },
    { "@variable", "class", nil, "Type" },
}
local function mark(col, name, level)
    api.nvim_buf_set_extmark(0, ns, 0, col, {
        end_col = col + 1,
        hl_group = name,
        priority = level,
        hl_mode = "combine",
    })
end
for i, case in ipairs(cases) do
    local col = (i - 1) * 2
    local capture, kind, mod = unpack(case, 1, 3)
    mark(col, capture, priority.treesitter)
    mark(col, "@lsp.type." .. kind .. ".lua", priority.semantic_tokens)
    if mod then
        mark(col, "@lsp.mod." .. mod .. ".lua", priority.semantic_tokens + 1)
        mark(col, "@lsp.typemod." .. kind .. "." .. mod .. ".lua", priority.semantic_tokens + 2)
    end
end
for _, key in ipairs({ "corona", "ocean", "iris", "moss", "camellia", "polaris" }) do
    vim.g.celour_variant = key
    for _, mode in ipairs({ "dark", "light" }) do
        vim.o.background = mode
        vim.cmd.colorscheme("celour")
        vim.cmd("redraw!")
        for i, case in ipairs(cases) do
            local expected = api.nvim_get_hl(0, { name = case[4] or case[1], link = false })
            local actual = api.nvim__inspect_cell(1, 0, (i - 1) * 2)[2]
            local label = key .. " " .. mode .. " " .. case[1] .. " / " .. case[2]
            assert(actual.foreground == expected.fg, label)
            assert(actual.bold == expected.bold and actual.italic == expected.italic, label)
            assert((actual.strikethrough or false) == (case[3] == "deprecated"), label)
        end
    end
end

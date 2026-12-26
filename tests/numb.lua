-- Pass the numb.nvim checkout and optionally "standalone".
local api = vim.api
local root = vim.fn.getcwd()
vim.opt.rtp:prepend(arg[2] == "standalone" and root .. "/standalone" or root)
vim.cmd.colorscheme("celour")
assert(not package.loaded.numb)
vim.opt.rtp:append(assert(arg[1]))
local numb = require("numb")
numb.setup({
    show_numbers = true,
    show_cursorline = true,
    hide_relativenumbers = true,
    number_only = true,
    centered_peeking = true,
    range_peek = true,
    peek_style = "float",
    float = { height = 7, position = "bottom" },
})
api.nvim_buf_set_lines(0, 0, -1, false, vim.fn["repeat"]({ "local x = 1" }, 100))
local source = api.nvim_get_current_win()
local initial = vim.wo.winhighlight
local win
api.nvim_create_autocmd("User", {
    pattern = "NumbPeek",
    callback = function(ev)
        win = ev.data.float_win
    end,
})
local function hl(name)
    return api.nvim_get_hl(0, { name = name, link = false })
end
for _, key in ipairs({ "corona", "ocean", "iris", "moss", "camellia", "polaris" }) do
    vim.g.celour_variant = key
    for _, mode in ipairs({ "dark", "light" }) do
        vim.o.background = mode
        vim.cmd.colorscheme("celour")
        local peek = numb.peek(0, 50)
        assert(win and win ~= source and api.nvim_win_get_height(win) == 7)
        local wo = vim.wo[win]
        local applied = wo.winhighlight
        assert(applied:find("CursorLine:CelourNumbLine", 1, true), applied)
        assert(wo.winblend == 8 and wo.number and wo.cursorline)
        assert(hl("CelourNumbNumber").fg == hl("CursorLineNr").fg)
        assert(hl("NumbRange").bg and not hl("NumbRange").fg)
        peek:update(52, { range = { 52, 55 } })
        assert(wo.winhighlight == applied)
        assert(vim.wo[source].winhighlight == initial and vim.wo[source].winblend == 0)
        vim.cmd.colorscheme("default")
        assert(wo.winblend == 0 and not wo.winhighlight:find("Celour"))
        assert(api.nvim_get_hl(0, { name = "NumbRange" }).link == "Visual")
        peek:cancel()
    end
end
vim.g.celour_glass = 0
vim.cmd.colorscheme("celour")
local peek = numb.peek(0, 25)
assert(vim.wo[win].winblend == 0)
peek:cancel()
local inline = numb.peek(0, 20, { style = "window" })
assert(not win and vim.wo[source].winhighlight == initial)
inline:cancel()
vim.cmd.colorscheme("default")

vim.g.celour_integrations = { numb = false }
vim.g.celour_glass = 8
vim.cmd.colorscheme("celour")
local plain = numb.peek(0, 37)
assert(vim.wo[win].winblend == 0 and not vim.wo[win].winhighlight:find("Celour"))
plain:cancel()

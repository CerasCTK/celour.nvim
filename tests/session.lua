-- Also runnable against the portable build with no modules on runtimepath.
if arg[1] == "standalone" then
    vim.opt.rtp:prepend(vim.fn.getcwd() .. "/standalone")
end
local api = vim.api
local function hl(name)
    return api.nvim_get_hl(0, { name = name, link = false })
end
vim.cmd.colorscheme("default")
local cursor = vim.o.guicursor
vim.g.terminal_color_2 = "#123456"
local preload = package.preload["lualine.themes.celour"]
local matches = vim.fn.getmatches()
vim.bo.filetype = "gitcommit"
for _ = 1, 3 do
    vim.cmd.colorscheme("celour")
    assert(#vim.fn.getmatches() == #matches + 1)
    assert(require("lualine.themes.celour").normal.a.bg)
    assert(hl("NoiceLspProgressSpinner").fg == hl("AlphaHeader").fg)
    assert(hl("CelourDropbarCursor").blend == 100)
    assert(hl("CelourBufferActive").sp == hl("AlphaHeader").fg)
    assert(hl("CelourBufferActive").bg ~= hl("CelourBufferTab").bg)
    assert(hl("CelourBufferStrip").bg ~= hl("CelourBufferTab").bg)
end
api.nvim_buf_set_lines(0, 0, -1, false, { string.rep("a", 55), "body" })
api.nvim__inspect_cell(1, 0, 0)
vim.cmd("redraw!")
assert(api.nvim__inspect_cell(1, 0, 49)[2].bold)
assert(not api.nvim__inspect_cell(1, 0, 50)[2].bold)
assert(not api.nvim__inspect_cell(1, 1, 0)[2].bold)
local win = api.nvim_open_win(api.nvim_create_buf(false, true), true, {
    relative = "editor",
    row = 1,
    col = 1,
    width = 12,
    height = 2,
    style = "minimal",
})
vim.wo[win].winhighlight = "Normal:BlinkCmpDoc"
api.nvim_set_option_value("winblend", 3, { win = win, scope = "local" })
vim.bo.filetype = "dropbar_menu"
assert(vim.o.guicursor ~= cursor)
assert(vim.wait(100, function()
    return vim.wo.winblend == 8
end))
vim.cmd.colorscheme("default")
assert(vim.o.guicursor == cursor and vim.wo.winblend == 3)
assert(vim.g.terminal_color_2 == "#123456")
assert(package.preload["lualine.themes.celour"] == preload)
assert(not package.loaded["celour.session"])
for _, rule in ipairs(api.nvim_get_autocmds({})) do
    assert(not (rule.group_name or ""):match("^Celour"), rule.group_name)
end
vim.wo[win].winhighlight = "Normal:SnacksPicker"
vim.cmd.colorscheme("celour")
assert(vim.wo.winblend == 8)
vim.wo.winblend = 6
vim.cmd.colorscheme("default")
assert(vim.wo.winblend == 6)
api.nvim_win_close(win, true)
assert(vim.deep_equal(matches, vim.fn.getmatches()))
vim.g.celour_integrations = { gitcommit = false, windows = false, bufferline = false, dropbar_cursor = false }
vim.cmd.colorscheme("celour")
assert(vim.deep_equal(matches, vim.fn.getmatches()))
vim.cmd.colorscheme("default")

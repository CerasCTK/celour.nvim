local standalone = arg[1] == "standalone"
vim.opt.rtp:prepend(vim.fn.getcwd() .. (standalone and "/standalone" or ""))
vim.o.termguicolors = true
vim.o.background = "dark"
local api = vim.api
local function hl(name)
    return api.nvim_get_hl(0, { name = name, link = false })
end

local function popup(name)
    local win = api.nvim_open_win(api.nvim_create_buf(false, true), false, {
        relative = "editor",
        row = 1,
        col = 2,
        width = 14,
        height = 2,
        border = "rounded",
        style = "minimal",
    })
    vim.wo[win].winhighlight = "Normal:" .. name
    api.nvim_set_option_value("winblend", 21, { win = win, scope = "local" })
    return win
end

local opts = {
    variant = "ocean",
    transparent = false,
    glass = { default = 9, completion = 0, documentation = 3, telescope = false, dap = 5, noice = 6, dropbar = 7 },
    ui_accent = { ocean = { dark = "#ABCDEF" } },
}
vim.g.celour_variant = "iris"
vim.g.celour_transparent = true
vim.g.celour_glass = 13
local before = vim.g.colors_name
if standalone then
    vim.g.celour = opts
else
    vim.g.celour = { variant = "moss", glass = { hover = 4 }, integrations = { dap = false } }
    opts.on_highlights = function(overrides, colors)
        overrides.Comment = { fg = colors.ui_accent, italic = false }
    end
    require("celour").setup(opts)
    assert(not package.loaded["celour.palettes"] and not package.loaded["celour.runtime"])
    local resolved = require("celour.config").get()
    assert(resolved.glass.hover == 4 and not resolved.integrations.dap)
end
assert(vim.g.colors_name == before)
vim.cmd.colorscheme("celour")
assert(hl("Normal").bg and hl("AlphaHeader").fg == 0xABCDEF)
if not standalone then
    assert(hl("Comment").fg == 0xABCDEF and not hl("Comment").italic)
end

local cases = {
    NormalFloat = 9,
    BlinkCmpMenu = 0,
    BlinkCmpDoc = 3,
    TelescopeNormal = 21,
    DropBarMenuNormal = 7,
    DapUIFloatNormal = 5,
    NoicePopup = 6,
    NoiceMini = 21,
}
local windows = {}
for name in pairs(cases) do
    windows[name] = popup(name)
end
vim.wait(30)
for name, expected in pairs(cases) do
    assert(vim.wo[windows[name]].winblend == expected, name)
end
vim.cmd("Celour polaris")
assert(opts.variant == "ocean")
local accent = hl("AlphaHeader").fg
assert(accent ~= 0xABCDEF)
vim.cmd.colorscheme("default")
for _, win in pairs(windows) do
    assert(vim.wo[win].winblend == 21)
    api.nvim_win_close(win, true)
end
vim.cmd("Celour")
assert(hl("AlphaHeader").fg == accent)
vim.o.background = "light"
vim.o.background = "dark"
assert(hl("AlphaHeader").fg == accent)

if not standalone then
    dofile("live.lua")
    require("celour.live").stop()
    assert(hl("AlphaHeader").fg == accent and hl("Comment").fg == accent)
    require("celour").setup()
end
vim.g.celour = { glass = false }
vim.cmd("Celour")
local win = popup("NormalFloat")
vim.wait(30)
assert(vim.wo[win].winblend == 21)
vim.g.celour = { glass = 0 }
vim.cmd("Celour")
assert(vim.wo[win].winblend == 0)
vim.g.celour = nil
vim.g.celour_glass = 0
vim.cmd("Celour")
assert(vim.wo[win].winblend == 21 and not hl("Normal").bg)

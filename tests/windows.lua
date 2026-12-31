-- Pass the plugin directory to exercise real Blink and NUI windows as well.
local api = vim.api
local root = vim.fn.getcwd()
vim.opt.rtp:prepend(arg[2] == "standalone" and root .. "/standalone" or root)
local pack = arg[1]
local function hl(name)
    return api.nvim_get_hl(0, { name = name, link = false })
end

local function check(win, blend, label)
    assert(
        vim.wait(300, function()
            return vim.wo[win].winblend == blend
        end),
        label .. ": " .. vim.wo[win].winblend
    )
end

local editor = api.nvim_get_current_win()
local initial = vim.wo.winblend
vim.o.background = "dark"
vim.cmd.colorscheme("celour")
local function popup(group)
    local win = api.nvim_open_win(api.nvim_create_buf(false, true), false, {
        relative = "editor",
        width = 15,
        height = 2,
        row = 1,
        col = 2,
        border = "rounded",
        style = "minimal",
    })
    vim.wo[win].winhighlight = "Normal:" .. group
    return win
end
vim.g.celour_ui_accent = { corona = { dark = "#81C3F8" } }
local constant = hl("Constant").fg
vim.cmd("Celour corona")
assert(hl("AlphaHeader").fg == 0x81C3F8 and hl("Constant").fg == constant)
vim.o.background = "light"
assert(hl("AlphaHeader").fg == 0x714600)
vim.g.celour_ui_accent = nil
vim.o.background = "dark"
local win = popup("NormalFloat")
check(win, 8, "rounded float")
local telescope = popup("TelescopePreviewNormal")
check(telescope, 8, "Telescope")
vim.api.nvim_set_option_value("winblend", 0, { win = telescope, scope = "local" })
api.nvim_win_call(telescope, function()
    api.nvim_exec_autocmds("User", { pattern = "TelescopePreviewerLoaded" })
end)
check(telescope, 8, "Telescope preview reload")
api.nvim_win_close(telescope, true)
local mini = popup("NoiceMini")
vim.wo[mini].winblend = 30
local context = popup("TreesitterContext")
local backdrop = popup("SnacksBackdrop")
for _, key in ipairs({ "corona", "ocean", "iris", "moss", "camellia", "polaris" }) do
    for _, mode in ipairs({ "dark", "light" }) do
        vim.o.background = mode
        vim.cmd("Celour " .. key)
        check(win, 8, key)
        assert(vim.wo[mini].winblend == 30, "NoiceMini: " .. key .. " " .. mode)
        assert(hl("NormalFloat").bg == hl("Normal").bg)
        assert(hl("FloatBorder").bg == hl("Normal").bg)
        assert(hl("AlphaHeader").fg == hl("SnacksDashboardHeader").fg)
        assert(hl("AlphaHeader").fg == hl("PmenuMatch").fg)
        assert(hl("AlphaHeader").fg == hl("Constant").fg or key ~= "corona")
        assert(vim.wo[editor].winblend == initial)
    end
end
assert(vim.wo[context].winblend == 0 and vim.wo[backdrop].winblend == 0)
vim.wo[mini].winblend = 45
vim.g.celour_glass = 17
vim.cmd("Celour")
check(win, 17, "custom")
assert(vim.wo[mini].winblend == 45, "custom NoiceMini blend")
api.nvim_win_close(mini, true)
vim.g.celour_glass = 0
vim.cmd("Celour")
check(win, initial, "off")
vim.g.celour_glass = nil
vim.g.celour_transparent = true
vim.cmd("Celour")
for _, name in ipairs({ "Normal", "NormalFloat", "FloatBorder", "BlinkCmpDoc", "BlinkCmpMenuBorder" }) do
    assert(not hl(name).bg, name)
end
assert(hl("Visual").bg and hl("BlinkCmpMenuSelection").bg)
vim.g.celour_transparent = nil
vim.cmd("Celour")
assert(hl("Normal").bg)
for _, id in ipairs({ win, backdrop, context }) do
    api.nvim_win_close(id, true)
end
local _, hover = vim.lsp.util.open_floating_preview({ "Documentation" }, "markdown", { border = "rounded" })
check(hover, 8, "LSP")
api.nvim_win_close(hover, true)
vim.g.celour_hover_glass = 12
vim.cmd("Celour")
local _, doc = vim.lsp.util.open_floating_preview({ "Hover" }, "markdown", { focus_id = "textDocument/hover" })
check(doc, 12, "LSP hover")
api.nvim_win_close(doc, true)
local other = popup("NormalFloat")
check(other, 8, "non-hover popup")
api.nvim_win_close(other, true)
vim.g.celour_hover_glass = nil
vim.cmd("Celour")
if pack then
    vim.opt.rtp:append(pack .. "/blink.cmp")
    vim.opt.rtp:append(pack .. "/nui.nvim")
    local window = require("blink.cmp.lib.window")
    for _, group in ipairs({ "BlinkCmpMenu", "BlinkCmpDoc", "BlinkCmpSignatureHelp" }) do
        local old = group == "BlinkCmpMenu" and 10 or 0
        local blink = window.new(group, {
            border = "rounded",
            winblend = old,
            winhighlight = "Normal:" .. group .. ",FloatBorder:" .. group .. "Border",
            filetype = "blink-cmp-test",
        })
        blink:open()
        check(blink.id, 8, group)
        vim.cmd.colorscheme("default")
        check(blink.id, old, group .. " reset")
        blink:close()
        vim.cmd.colorscheme("celour")
    end
    local nui = require("nui.popup")({
        position = "50%",
        size = { width = 20, height = 2 },
        border = { style = "rounded" },
        win_options = { winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder" },
    })
    nui:mount()
    check(nui.winid, 8, "NUI")
    nui:unmount()
end
vim.cmd.colorscheme("default")
assert(vim.wo[editor].winblend == initial)

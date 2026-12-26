-- Run with the directory containing the installed plugin checkouts.
local root = assert(arg[1])
vim.opt.rtp:prepend(vim.fn.getcwd())
for _, dir in ipairs({
    "nvim-window-picker",
    "mini.icons",
    "lualine.nvim",
    "indent-blankline.nvim",
    "mini.indentscope",
    "nvim-treesitter-context",
    "neo-tree.nvim",
    "plenary.nvim",
    "nui.nvim",
    "noice.nvim",
    "nvim-notify",
    "blink.cmp",
    "dropbar.nvim",
}) do
    vim.opt.rtp:append(root .. "/" .. dir)
end
local api = vim.api
local function hl(name)
    return api.nvim_get_hl(0, { name = name, link = false })
end
vim.o.termguicolors = true
vim.cmd.colorscheme("default")
local picker = require("window-picker.hints.floating-big-letter-hint"):new()
local function letter()
    picker:_show_letter_in_window(api.nvim_get_current_win(), "X")
    for _, win in ipairs(api.nvim_list_wins()) do
        if api.nvim_win_get_config(win).relative ~= "" then
            return win
        end
    end
    error("No picker float")
end
local first = letter()
local normal = vim.wo[first].winhighlight
api.nvim_win_close(first, true)
require("mini.icons").setup()
require("mini.icons").mock_nvim_web_devicons()
require("mini.indentscope").setup()
require("ibl").setup()
require("treesitter-context").setup()
require("lualine").setup({ options = { theme = "auto" } })
require("blink.cmp.highlights").setup()
require("notify.config.highlights")
require("dropbar.hlgroups").init()
require("neo-tree.ui.highlights").setup()
require("noice.config.highlights").setup()
local before = hl("lualine_a_normal")
for _, bg in ipairs({ "dark", "light" }) do
    vim.o.background = bg
    vim.cmd.colorscheme("celour")
    require("neo-tree.ui.highlights").setup()
    require("noice.config.highlights").setup()
    assert(hl("NeoTreeGitAdded").fg == hl("Added").fg)
    assert(hl("BlinkCmpLabelMatch").fg == hl("AlphaHeader").fg)
    assert(hl("DropBarMenuHoverEntry").bg)
    assert(hl("NoiceLspProgressTitle").fg)
    assert(hl("NotifyERRORIcon").fg == hl("DiagnosticError").fg)
    local win = letter()
    assert(vim.wo[win].winhighlight:find("CelourPickerLetter", 1, true))
    assert(hl("MiniIconsBlue").fg)
    assert(hl("MiniIndentscopeSymbol").fg and hl("IblIndent").fg)
    assert(hl("TreesitterContext").bg)
    assert(hl("lualine_a_normal").bg == hl("PmenuSel").bg)
    vim.cmd.colorscheme("default")
    assert(vim.wo[win].winhighlight == normal, vim.wo[win].winhighlight)
    api.nvim_win_close(win, true)
    if bg == "dark" then
        assert(vim.deep_equal(hl("lualine_a_normal"), before))
    end
    assert(hl("NotifyERRORIcon").fg == 0xF70067)
    assert(not hl("CelourPickerLetter").fg)
end

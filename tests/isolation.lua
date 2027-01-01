local standalone = arg[1] == "standalone"
vim.opt.rtp:prepend(vim.fn.getcwd() .. (standalone and "/standalone" or ""))
vim.o.termguicolors = true

-- Resolve links before and after an override so indirect dependencies fail too.
local function check(source, groups)
    local function read(name)
        local hl = vim.api.nvim_get_hl(0, { name = name, link = false, create = false })
        assert(next(hl), "Missing " .. name)
        return hl
    end

    local before = {}
    for name in groups:gmatch("%S+") do
        before[name] = read(name)
    end
    local original = vim.api.nvim_get_hl(0, { name = source })
    assert(next(original), "Missing " .. source)
    vim.api.nvim_set_hl(0, source, { fg = 0x123456, bg = 0xABCDEF, underline = true })
    for name, spec in pairs(before) do
        assert(vim.deep_equal(spec, read(name)), source .. " changed " .. name)
    end
    vim.api.nvim_set_hl(0, source, original)
end

for _, key in ipairs({ "corona", "ocean", "iris", "moss", "camellia", "polaris" }) do
    vim.g.celour_variant = key
    for _, mode in ipairs({ "dark", "light" }) do
        vim.o.background = mode
        for _, transparent in ipairs({ false, true }) do
            vim.g.celour_transparent = transparent
            vim.cmd.colorscheme("celour")
            check(
                "Pmenu",
                "NeoTreeNormal NeoTreeNormalNC NeoTreeSignColumn NeoTreeTabActive"
                    .. " SnacksNormal SnacksNormalNC SnacksPicker SnacksPickerBox SnacksPickerList SnacksPickerInput NoicePopupmenu"
            )
            check("PmenuBorder", "NoicePopupmenuBorder SnacksPickerListBorder")
            check(
                "PmenuMatch",
                "BlinkCmpLabelMatch CmpItemAbbrMatch CmpItemAbbrMatchFuzzy"
                    .. " TelescopeMatching TelescopePreviewMatch MiniPickMatchRanges MiniPickMatchMarked WhichKeyValue"
                    .. " SnacksPickerMatch SnacksPickerSearch NoiceCmdlineIcon NoiceCmdlineIconSearch"
                    .. " NoiceCmdlinePopupBorderSearch NoiceLspProgressSpinner NoicePopupmenuMatch"
            )
            check("BlinkCmpMenuSelection", "NoicePopupmenuSelected")
            check("BlinkCmpKind", "CmpItemKindConstructor CmpItemKindFile CmpItemKindVariable")
            check("CursorLine", "RenderMarkdownCode RenderMarkdownCodeInline BlinkCmpDocCursorLine")
            check("AlphaHeader", "DashboardHeader MiniStarterHeader SnacksDashboardHeader")
            check("CurSearch", "MiniStatuslineModeNormal MiniStatuslineModeInsert MiniStatuslineModeVisual")
        end
    end
end

local root = vim.fn.getcwd()
vim.opt.runtimepath:prepend(root)
vim.o.termguicolors = true
local function luminance(rgb)
    local function channel(shift)
        local c = math.floor(rgb / 256 ^ shift) % 256 / 255
        return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
    end
    return 0.2126 * channel(2) + 0.7152 * channel(1) + 0.0722 * channel(0)
end

local palettes = require("celour.palettes")
local lsp_before = package.loaded["vim.lsp.protocol"]
vim.cmd.colorscheme("celour")
assert(package.loaded["vim.lsp.protocol"] == lsp_before, "Unexpected LSP startup")
for name, profile in pairs(palettes.profiles) do
    assert(name == "corona" or not package.loaded[profile.module], "Inactive profile loaded")
end
local function hl(name)
    return vim.api.nvim_get_hl(0, { name = name, link = false })
end

local function contrast(fg, bg, minimum, label)
    local a, b = luminance(fg), luminance(bg)
    local ratio = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
    assert(ratio >= minimum, ("%s %.2f"):format(label, ratio))
    return ratio
end

local roles = {
    muted = "Comment LineNr",
    fg = "Normal Identifier @lsp.type.variable",
    subtle = "PreProc",
    delimiter = "Delimiter @punctuation.bracket @punctuation.delimiter @constructor.lua",
    accent = "Constant Macro @constant @constant.macro @function.macro @lsp.type.macro @lsp.type.enumMember @lsp.typemod.variable.readonly @lsp.typemod.property.readonly BlinkCmpKindEnumMember",
    type = "Type @type @lsp.type.class",
    string = "String @string @lsp.type.string",
    special = "Special SpecialChar @string.regexp @string.escape @character.special @string.special @lsp.type.regexp",
    func = "Function @function.call @lsp.type.method BlinkCmpKindFunction",
    keyword = "Keyword @keyword",
    number = "Number Boolean Float @number @number.float @boolean @constant.builtin @lsp.type.number BlinkCmpKindNumber CmpItemKindBoolean",
    cursor_number = "CursorLineNr",
}

local function check_completion(p)
    local menu = hl("BlinkCmpMenu")
    local selected = hl("BlinkCmpMenuSelection")
    assert(selected.bg and selected.bg ~= menu.bg and not selected.fg)
    local match = hl("BlinkCmpLabelMatch")
    assert(match.bold and match.fg == tonumber(p.accent:sub(2), 16))
    for name in
        ("BlinkCmpLabel BlinkCmpLabelMatch BlinkCmpLabelDescription BlinkCmpLabelDetail BlinkCmpSource BlinkCmpLabelDeprecated BlinkCmpKindFunction BlinkCmpKindEnumMember BlinkCmpKindNumber BlinkCmpKindKeyword BlinkCmpKindClass BlinkCmpKindText BlinkCmpSignatureHelpActiveParameter CmpItemAbbrMatch CmpItemAbbrMatchFuzzy PmenuMatch"):gmatch(
            "%S+"
        )
    do
        local spec = hl(name)
        assert(not (spec.underline or spec.undercurl or spec.underdouble or spec.underdotted or spec.underdashed), name)
        contrast(spec.fg, menu.bg, 4.5, name)
        contrast(spec.fg, selected.bg, 4.5, name .. " selected")
    end
    assert(not hl("PmenuMatchSel").underline)
    assert(hl("DiagnosticUnderlineError").undercurl)
end

local function check_typography(p)
    local regular = {
        "Type Structure Typedef PreProc Include Delimiter Operator Identifier Constant Number String",
        "@constructor @constructor.lua @punctuation.bracket @punctuation.delimiter @tag.delimiter",
        "@type @module @variable.parameter @lsp.type.class @lsp.type.struct @lsp.type.namespace",
        "BlinkCmpLabel BlinkCmpLabelDetail BlinkCmpKindClass BlinkCmpKindStruct",
    }
    for name in table.concat(regular, " "):gmatch("%S+") do
        local h = hl(name)
        assert(next(h) and not h.italic and not h.bold, name)
    end
    for name in
        ("Keyword Function BlinkCmpLabelMatch MatchParen LspSignatureActiveParameter SnippetTabstop"):gmatch("%S+")
    do
        local h = hl(name)
        assert(h.bold and not h.italic and not h.underline and not h.undercurl, name)
    end
    assert(hl("MatchParen").bg == tonumber(p.selection:sub(2), 16))
    assert(hl("MatchParen").fg == tonumber(p.bright:sub(2), 16))
    assert(hl("Comment").italic and hl("@comment.documentation").italic)
    assert(hl("@lsp.mod.deprecated").strikethrough)
end

local function check_windows()
    local hover = hl("DropBarMenuHoverEntry")
    local context = hl("DropBarMenuCurrentContext")
    local menu = hl("DropBarMenuNormalFloat")
    assert(hover.bg ~= context.bg and hover.bg ~= menu.bg and context.bg ~= menu.bg)
    assert(not hl("DropBarPreview").fg and not hl("DropBarMenuHoverIcon").reverse)
    contrast(hover.fg, hover.bg, 7, "Dropbar hover")
    contrast(context.fg, context.bg, 4.5, "Dropbar context")
    for name in
        ("DropBarMenuHoverIcon DropBarMenuHoverSymbol DropBarIconUIIndicator DropBarFzfMatch DropBarIconUISeparatorMenu DropBarIconKindEnumMember Keyword Special Function"):gmatch(
            "%S+"
        )
    do
        for _, bg in ipairs({ menu.bg, hover.bg, context.bg }) do
            contrast(hl(name).fg, bg, 4.5, name)
        end
    end
    assert(hl("NeoTreeRootName").bold and hl("NeoTreeDirectoryIcon").bold)
    assert(not hl("NeoTreeDirectoryName").bold)
    for status in ("Added Modified Deleted Renamed Untracked Ignored Staged Unstaged Conflict"):gmatch("%S+") do
        local git = hl("NeoTreeGit" .. status)
        assert(git.fg and (git.bold or false) == (status == "Conflict"), "Git weight " .. status)
        for _, surface in ipairs({ "NeoTreeNormal", "NeoTreeCursorLine", "SnacksPickerListCursorLine" }) do
            contrast(git.fg, hl(surface).bg, 4.5, status .. " on " .. surface)
        end
    end
    assert(hl("gitcommitSummary").bold and not hl("gitcommitOverflow").bold)
    for name in
        ("WindowPickerStatusLine WindowPickerWinBarNC CelourPickerLetter NeoTreeTabActive NeoTreeTabInactive NeoTreeSelected"):gmatch(
            "%S+"
        )
    do
        local spec = hl(name)
        contrast(spec.fg, spec.bg, 4.5, name)
    end
    for name in
        ("NeoTreeRootName NeoTreeFileName NeoTreeDirectoryName NeoTreeGitStaged NeoTreeGitUnstaged NeoTreeGitConflict NeoTreeGitUntracked"):gmatch(
            "%S+"
        )
    do
        contrast(hl(name).fg, hl("NeoTreeNormal").bg, 4.5, name)
        contrast(hl(name).fg, hl("NeoTreeCursorLine").bg, 4.5, name .. " selected")
    end
    local panel = hl("SnacksPickerList")
    local current = hl("SnacksPickerListCursorLine")
    local doc = hl("BlinkCmpDoc")
    for _, name in ipairs({ "BlinkCmpMenu", "BlinkCmpDoc", "BlinkCmpSignatureHelp" }) do
        assert(hl(name).bg == hl("Normal").bg and hl(name .. "Border").bg == hl("Normal").bg)
    end
    assert(hl("NormalFloat").bg ~= doc.bg)
    assert(current.bg and not current.fg and current.bg ~= panel.bg)
    for name in
        ("BlinkCmpDocBorder BlinkCmpSignatureHelpBorder FloatBorder SnacksPickerPreviewBorder SnacksPickerListBorder BlinkCmpMenuBorder"):gmatch(
            "%S+"
        )
    do
        local h = hl(name)
        contrast(h.fg, h.bg, 3, name)
    end
    for name in
        ("SnacksPickerFile SnacksPickerDirectory SnacksPickerMatch SnacksPickerPathHidden SnacksPickerPathIgnored SnacksPickerSelected SnacksPickerGitStatusAdded SnacksPickerGitStatusModified SnacksPickerGitStatusDeleted SnacksPickerGitStatusRenamed SnacksPickerGitStatusUntracked SnacksPickerGitStatusUnmerged SnacksPickerGitStatusStaged"):gmatch(
            "%S+"
        )
    do
        local fg = hl(name).fg
        contrast(fg, panel.bg, 4.5, name)
        contrast(fg, current.bg, 4.5, name .. " selected")
    end
    for name in ("Comment String Keyword Function Type Constant Number"):gmatch("%S+") do
        contrast(hl(name).fg, hl("NormalFloat").bg, 4.5, "Hover " .. name)
    end
    assert(hl("DiffAdd").bg ~= hl("DiffChange").bg and hl("DiffChange").bg ~= hl("DiffDelete").bg)
    assert(hl("GitSignsChange").fg == hl("SnacksPickerGitStatusModified").fg)
end

local function check(key, mode)
    local p = palettes.get(mode, key)
    local git = palettes.git(mode, key, p)
    local seen_git = {}
    for role, hex in pairs(git) do
        local name = role:gsub("^%l", string.upper)
        assert(not seen_git[hex], key .. " duplicate Git color for " .. name)
        seen_git[hex] = true
        local fg = tonumber(hex:sub(2), 16)
        assert(hl("NeoTreeGit" .. name).fg == fg, name)
        local snack = name == "Conflict" and "Unmerged" or name
        assert(hl("SnacksPickerGitStatus" .. snack).fg == fg, snack)
    end
    assert(vim.tbl_count(seen_git) == 7 and git.untracked ~= p.fg)
    if key ~= "corona" then
        assert(git.added ~= p.hint and git.modified ~= p.warn and git.deleted ~= p.error, key)
    end
    assert(hl("NeoTreeGitStaged").fg == hl("Added").fg)
    assert(hl("NeoTreeGitUnstaged").fg == hl("Changed").fg)
    assert(hl("GitSignsUntracked").fg == hl("NeoTreeGitUntracked").fg)
    assert(hl("GitSignsDelete").fg == hl("DiffDelete").fg)
    assert(hl("DiagnosticError").fg == tonumber(p.error:sub(2), 16))
    check_completion(p)
    check_windows()
    check_typography(p)
    local seen = {}
    for _, role in ipairs({ "accent", "string", "func", "keyword", "number" }) do
        assert(not seen[p[role]], key .. " duplicate color for " .. role)
        seen[p[role]] = true
    end
    -- Keep the plugin free to apply the selected indicator to every segment.
    for name in ("BufferLineBufferSelected BufferLineSeparatorSelected BufferLineModifiedSelected"):gmatch("%S+") do
        assert(not next(vim.api.nvim_get_hl(0, { name = name, create = false })), name)
    end
    local normal = hl("Normal")
    assert(normal.bg == tonumber(p.bg:sub(2), 16))
    local icons = {}
    for name in ("Azure Blue Cyan Green Grey Orange Purple Red Yellow"):gmatch("%S+") do
        local icon = hl("MiniIcons" .. name)
        local role = palettes.icon_roles(key)[name]
        assert(icon.fg == tonumber(p[role]:sub(2), 16) and not icon.bg, name)
        assert(not icons[icon.fg], key .. " duplicate icon " .. name)
        icons[icon.fg] = true
        for _, surface in ipairs({
            "Normal",
            "NormalFloat",
            "NeoTreeNormal",
            "NeoTreeCursorLine",
            "SnacksPickerListCursorLine",
        }) do
            contrast(icon.fg, hl(surface).bg, 4.5, key .. " " .. mode .. " " .. name .. " on " .. surface)
        end
    end
    if mode == "light" then
        assert(luminance(normal.bg) > luminance(normal.fg))
        assert(hl("CursorLine").bg ~= normal.bg and hl("Visual").bg ~= hl("CursorLine").bg)
        assert(hl("Number").fg ~= hl("Constant").fg)
    end
    assert(hl("CurSearch").bg == tonumber(p.accent:sub(2), 16))
    local lowest = 21
    for role, groups in pairs(roles) do
        for name in groups:gmatch("%S+") do
            local fg = hl(name).fg
            assert(fg == tonumber(p[role]:sub(2), 16), name)
            lowest = math.min(lowest, contrast(fg, normal.bg, 7, name))
            for _, surface in ipairs({
                "CursorLine",
                "NormalFloat",
                "DiffChange",
                "DiffDelete",
                "DiffAdd",
                "LspReferenceRead",
            }) do
                contrast(fg, hl(surface).bg, 4.5, name .. " on " .. surface)
            end
        end
    end
    for name in
        ("Visual MatchParen Search CurSearch IncSearch PmenuSel DiffText DiffDelete DiagnosticError DiagnosticWarn DiagnosticInfo DiagnosticHint DiagnosticVirtualTextWarn DiagnosticVirtualTextError BlinkCmpKindFunction FlashLabel GitSignsAdd DapBreakpoint SnacksPickerMatch TodoBgFIX TabLineSel LspInlayHint StatusLineNC @markup.heading.1 TelescopePreviewMatch MiniFilesNormal SnacksPickerJump TroubleTitle WhichKeyTitle"):gmatch(
            "%S+"
        )
    do
        local h = hl(name)
        assert(next(h), name)
        contrast(h.fg or normal.fg, h.bg or normal.bg, 4.5, name)
    end
    for _, section in pairs(require("lualine.themes.celour").normal) do
        contrast(tonumber(section.fg:sub(2), 16), tonumber(section.bg:sub(2), 16), 4.5, "Lualine")
    end
    contrast(hl("BlinkCmpSignatureHelpBorder").fg, hl("NormalFloat").bg, 3, "Border")
    assert(require("lualine.themes.celour").normal.a.bg == p.menu)
    print(
        ("%s %s: text %.2f, lowest syntax %.2f"):format(key, mode, contrast(normal.fg, normal.bg, 7, "Normal"), lowest)
    )
end

for _, key in ipairs({ "corona", "ocean", "iris", "moss", "camellia", "polaris" }) do
    assert(palettes.profiles[key], "Missing profile: " .. key)
end
for _, mode in ipairs({ "dark", "light" }) do
    local ocean = palettes.get(mode, "ocean")
    for _, role in ipairs({ "accent", "string", "func", "keyword", "number" }) do
        local hex = ocean[role]
        local r, g, b = tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6), 16)
        assert(r < g and (role == "accent" or role == "string") == (g > b), role)
    end
end
local signatures = {}
for key in pairs(palettes.profiles) do
    for _, mode in ipairs({ "dark", "light" }) do
        local p = palettes.get(mode, key)
        local signature = table.concat({ p.bg, p.fg, p.accent, p.string, p.func, p.keyword })
        assert(not signatures[signature], "Duplicate colors: " .. key)
        signatures[signature] = true
    end
    vim.g.celour_variant = key
    vim.cmd.colorscheme("celour")
    for _, mode in ipairs({ "dark", "light", "dark" }) do
        vim.o.background = mode
        check(key, mode)
    end
end
vim.g.celour_variant = nil
vim.cmd.colorscheme("celour")
assert(hl("Constant").fg == 0xE6C377 and hl("Number").fg == 0xBFB9AC)

-- Loading a palette must not change editor behavior, even on reload.
local api = vim.api
local function snapshot()
    local ids = {}
    for _, event in ipairs({
        "WinEnter",
        "WinLeave",
        "WinNew",
        "WinClosed",
        "BufEnter",
        "BufLeave",
        "FileType",
        "ColorScheme",
        "ColorSchemePre",
        "OptionSet",
        "VimEnter",
        "BufWinEnter",
        "BufWinLeave",
    }) do
        for _, rule in ipairs(api.nvim_get_autocmds({ event = event })) do
            if (rule.group_name or ""):match("^Celour") then
                ids[#ids + 1] = rule.id
            end
        end
    end
    assert(#ids == 0, "Celour installed event handlers")
    return { vim.o.guicursor, vim.wo.winblend, vim.wo.winhighlight, vim.fn.getmatches() }
end
vim.bo.filetype = "gitcommit"
local before = snapshot()
vim.cmd.colorscheme("celour")
assert(vim.deep_equal(before, snapshot()))
assert(hl("CelourDropbarCursor").blend == 100)
assert(hl("CelourBufferActive").sp == hl("Constant").fg)
assert(hl("CelourBufferActive").bg ~= hl("CelourBufferTab").bg)
assert(hl("CelourBufferStrip").bg ~= hl("CelourBufferTab").bg)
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
before = snapshot()
vim.cmd.colorscheme("celour")
vim.wait(20)
assert(vim.deep_equal(before, snapshot()) and vim.wo.winblend == 3)
api.nvim_win_close(win, true)

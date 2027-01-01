local root = vim.fn.getcwd()
vim.opt.runtimepath:prepend(root)
vim.o.termguicolors = true
local function channel(rgb, shift)
    local c = math.floor(rgb / 256 ^ shift) % 256 / 255
    return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
end

local function luminance(rgb)
    return 0.2126 * channel(rgb, 2) + 0.7152 * channel(rgb, 1) + 0.0722 * channel(rgb, 0)
end

-- Compare perceived colors in OKLab. These thresholds are design choices for Celour.
local function oklab(rgb)
    local r, g, b = channel(rgb, 2), channel(rgb, 1), channel(rgb, 0)
    local l = (0.41222147 * r + 0.53633254 * g + 0.05144599 * b) ^ (1 / 3)
    local m = (0.21190350 * r + 0.68069955 * g + 0.10739696 * b) ^ (1 / 3)
    local s = (0.08830246 * r + 0.28171884 * g + 0.62997870 * b) ^ (1 / 3)
    return 0.210454 * l + 0.793618 * m - 0.004072 * s,
        1.977998 * l - 2.428592 * m + 0.450594 * s,
        0.025904 * l + 0.782772 * m - 0.808676 * s
end

local function distinct(first, second, minimum, label)
    local l, a, b = oklab(first)
    local x, y, z = oklab(second)
    local distance = math.sqrt((l - x) ^ 2 + (a - y) ^ 2 + (b - z) ^ 2)
    assert(distance >= minimum, ("%s: OKLab distance %.4f"):format(label, distance))
end

local palettes = require("celour.palettes")
assert(palettes.annotation_roles("new_palette").todo == "func")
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
    muted = "Comment @comment LineNr TelescopePromptCounter NoiceFormatLevelDebug NoiceFormatLevelTrace NoiceFormatLevelOff",
    doc_comment = "@comment.documentation @lsp.typemod.comment.documentation",
    docstring = "@string.documentation @lsp.typemod.string.documentation",
    fg = "Normal Identifier @variable",
    subtle = "PreProc",
    delimiter = "Delimiter @punctuation.bracket @punctuation.delimiter @constructor.lua",
    accent = "Constant Macro @constant @constant.macro @function.macro @lsp.type.macro @lsp.type.constant"
        .. " @lsp.type.enumMember BlinkCmpKindConstant BlinkCmpKindEnumMember CmpItemKindConstant"
        .. " CmpItemKindEnumMember DropBarIconKindConstant DropBarIconKindEnumMember NavicIconsConstant NavicIconsEnumMember",
    type = "Type @type @lsp.type.class TelescopeResultsStruct",
    string = "String @string",
    special = "Special SpecialChar @string.regexp @string.escape @character.special @string.special @lsp.type.regexp",
    func = "Function @function.call @lsp.type.method BlinkCmpKindFunction TelescopeResultsMethod",
    keyword = "Keyword @keyword",
    number = "Number Boolean Float @number @number.float @boolean @constant.builtin @lsp.type.number BlinkCmpKindNumber CmpItemKindBoolean",
    cursor_number = "CursorLineNr",
}

local function check_completion(p)
    local menu = hl("BlinkCmpMenu")
    local selected = hl("BlinkCmpMenuSelection")
    assert(selected.bg and selected.bg ~= menu.bg and not selected.fg)
    local match = hl("BlinkCmpLabelMatch")
    assert(match.bold and match.fg == tonumber(p.ui_accent:sub(2), 16))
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
    assert(not hl("@string.documentation").italic)
    assert(p.doc_comment ~= p.muted and p.docstring ~= p.string and p.doc_comment ~= p.docstring)
    assert(hl("@lsp.mod.deprecated").strikethrough)
end

local function check_markdown()
    local seen = {}
    local normal = hl("Normal").bg
    local previous_contrast = math.huge
    for level = 1, 6 do
        local name = "@markup.heading." .. level .. ".markdown"
        local heading = hl(name)
        assert(heading.bold and not seen[heading.fg], name)
        seen[heading.fg] = true
        if level > 1 then
            local previous = hl("markdownH" .. (level - 1)).fg
            distinct(previous, heading.fg, level == 5 and 0.04 or 0.027, name)
        end
        assert(hl("markdownH" .. level).fg == heading.fg)
        assert(hl("RenderMarkdownH" .. level).fg == heading.fg)
        local bg = hl("RenderMarkdownH" .. level .. "Bg").bg
        contrast(heading.fg, normal, 7, name)
        contrast(heading.fg, bg, 4.5, name)
        local weight = contrast(bg, normal, 1, name)
        assert(weight > 1 and weight < previous_contrast, name .. " background hierarchy")
        previous_contrast = weight
    end
    assert(hl("@markup.list.checked").fg ~= hl("@markup.list.unchecked").fg)
    assert(hl("@markup.list.checked").bold and not hl("@markup.list.unchecked").bold)
    assert(hl("@markup.link.label").underline)
    assert(hl("@markup.link.label").fg ~= hl("@markup.link.url").fg)
    for name in ("RenderMarkdownChecked RenderMarkdownUnchecked RenderMarkdownBullet RenderMarkdownDash"
        .. " RenderMarkdownTableHead RenderMarkdownTableRow @markup.link.label @markup.math"):gmatch("%S+") do
        contrast(hl(name).fg, hl("Normal").bg, 7, name)
    end
end

local function check_annotations()
    local seen = {}
    for _, tag in ipairs({ "note", "info", "hint" }) do
        local name = "@comment." .. tag
        local h = hl(name)
        assert(h.bold and not h.bg and not seen[h.fg], name)
        seen[h.fg] = true
        contrast(h.fg, hl("Normal").bg, 7, name)
        contrast(h.fg, hl("CursorLine").bg, 4.5, name)
    end
    for _, tag in ipairs({ "FIX", "TODO", "NOTE", "HACK", "WARN", "PERF", "TEST" }) do
        local badge = hl("TodoBg" .. tag)
        assert(badge.bold and badge.fg == hl("TodoFg" .. tag).fg and badge.fg == hl("TodoSign" .. tag).fg, tag)
        contrast(badge.fg, badge.bg, 4.5, tag)
        local tint = contrast(badge.bg, hl("Normal").bg, 1, tag)
        assert(tint > 1 and tint < 1.5, tag)
    end
    local hint, info, note = hl("@comment.hint").fg, hl("@comment.info").fg, hl("@comment.note").fg
    distinct(info, note, 0.04, "INFO / NOTE")
    distinct(hint, info, 0.05, "HINT / INFO")
    for _, tag in ipairs({ "NOTE", "TODO", "HACK", "TEST", "PERF" }) do
        distinct(hint, hl("TodoFg" .. tag).fg, 0.04, "HINT / " .. tag)
    end
    assert(vim.deep_equal(hl("@comment.todo"), hl("TodoBgTODO")))
    assert(hl("@comment.note").fg == hl("TodoFgNOTE").fg)
    assert(hl("@comment.error").fg == hl("TodoFgFIX").fg)
    assert(hl("@comment.warning").fg == hl("TodoFgWARN").fg)
    assert(hl("@comment.error").fg == hl("DiagnosticError").fg)
    assert(hl("@comment.warning").fg == hl("DiagnosticWarn").fg)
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
    assert(hl("NormalFloat").bg == doc.bg and hl("FloatBorder").bg == doc.bg)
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
    for _, kind in ipairs({ "Add", "Change", "Delete", "Topdelete", "Changedelete", "Untracked" }) do
        local base = "GitSigns" .. kind
        local staged = "GitSignsStaged" .. kind
        contrast(hl(staged).fg, hl(base).fg, 2, staged .. " on " .. base)
        assert(
            contrast(hl(staged).fg, hl("Normal").bg, 4.5, staged) < contrast(hl(base).fg, hl("Normal").bg, 4.5, base)
        )
        for _, name in ipairs({ base, staged }) do
            local active = hl(name .. "Cul")
            assert(hl(name .. "Nr").fg == hl(name).fg and active.fg == hl(name).fg)
            assert(not hl(name).italic and not hl(name .. "Nr").italic and not active.italic, name)
            assert(active.bold and active.bg == hl("CursorLine").bg)
            contrast(active.fg, active.bg, 4.5, name)
        end
    end
    for _, kind in ipairs({ "Add", "Change", "Delete" }) do
        local base = "GitSigns" .. kind
        local line = hl(base .. "Preview")
        local inline = hl(base .. "Inline")
        local word = hl(base .. "LnInline")
        assert(not line.fg and inline.bold and word.bold)
        contrast(hl("Comment").fg, line.bg, 4.5, base .. " syntax")
        contrast(inline.fg, inline.bg, 4.5, base .. " inline")
        contrast(word.fg, word.bg, 4.5, base .. " word")
        contrast(word.bg, hl("Normal").bg, 1.65, base .. " on editor")
        contrast(inline.bg, line.bg, 1.6, base .. " on preview")
    end
    contrast(hl("GitSignsChangeInline").bg, hl("GitSignsAddPreview").bg, 1.6, "replacement")
    assert(hl("GitSignsDeleteVirtLnInline").bg == hl("GitSignsDeleteInline").bg)
    assert(hl("GitSignsDeleteVirtLn").bg == hl("GitSignsDeletePreview").bg)
    -- A sidebar must keep the same background past its last entry.
    local panel = hl("NeoTreeEndOfBuffer").bg
    for _, name in ipairs({
        "NeoTreeNormal",
        "NeoTreeNormalNC",
        "NeoTreeSignColumn",
        "NeoTreeTabActive",
        "SnacksNormal",
        "SnacksNormalNC",
        "SnacksPicker",
        "SnacksPickerBox",
        "SnacksPickerInput",
        "SnacksPickerList",
        "SnacksPickerPanelBorder",
    }) do
        assert(hl(name).bg == panel, name .. " panel background")
    end
    local popup = hl("Pmenu").bg
    assert(popup ~= panel, "Popup and sidebar backgrounds must be independent")
    contrast(popup, hl("Normal").bg, 1.2, "popup on editor")
    contrast(hl("PmenuSel").bg, popup, 4.5, "popup selection")
    assert(hl("PmenuBorder").fg == hl("FloatBorder").fg)
    for _, name in ipairs({ "Pmenu", "PmenuExtra", "PmenuKind", "PmenuMatch" }) do
        contrast(hl(name).fg, popup, 4.5, name)
    end
    assert(hl("FoldColumn").fg == hl("LineNr").fg)
    assert(hl("CursorLineFold").fg == hl("CursorLineNr").fg)
    assert(hl("CursorLineSign").bg == hl("CursorLine").bg)
    for _, group in ipairs({ "NormalFloat", "NumbRange", "CelourNumbLine" }) do
        for name in
            ("Comment Normal LineNr CursorLineNr String Function Type Constant Keyword Number Delimiter"):gmatch("%S+")
        do
            contrast(hl(name).fg, hl(group).bg, 4.5, name .. " on " .. group)
        end
    end
    assert(hl("NeoTreeGitModified").fg == hl("SnacksPickerGitStatusModified").fg)
end

local function check(key, mode)
    local p = palettes.get(mode, key)
    local git = p.git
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
    local popup = hl("NoicePopupmenu")
    local selected = hl("NoicePopupmenuSelected").bg
    assert(hl("NoicePopupmenuBorder").bg == popup.bg)
    contrast(selected, popup.bg, 1.18, "Noice selection on popup")
    for _, bg in ipairs({ popup.bg, selected }) do
        contrast(popup.fg, bg, 4.5, "Noice popup text")
        contrast(hl("NoicePopupmenuMatch").fg, bg, 4.5, "Noice popup match")
    end
    for _, name in ipairs({ "Normal", "Insert", "Visual", "Replace", "Command" }) do
        assert(vim.deep_equal(hl("MiniStatuslineMode" .. name), hl("StatusMode" .. name)))
    end
    contrast(hl("TelescopePromptCounter").fg, hl("TelescopeNormal").bg, 7, "Telescope counter")
    contrast(hl("NoiceFormatLevelDebug").fg, hl("NoicePopup").bg, 7, "Noice log level")
    for suffix, role in pairs({
        Add = "Added",
        Change = "Changed",
        Delete = "Removed",
        Untracked = "CelourGitUntracked",
    }) do
        local sign = hl("TelescopeResultsDiff" .. suffix)
        assert(sign.fg == hl(role).fg and not sign.bg, suffix)
        contrast(sign.fg, hl("TelescopeNormal").bg, 4.5, suffix)
    end
    assert(vim.tbl_count(seen_git) == 7 and git.untracked ~= p.fg)
    if key ~= "corona" then
        assert(git.added ~= p.hint and git.modified ~= p.warn and git.deleted ~= p.error, key)
    end
    assert(hl("NeoTreeGitStaged").fg == hl("Added").fg)
    assert(hl("NeoTreeGitUnstaged").fg == hl("Changed").fg)
    assert(hl("DiffDelete").fg == tonumber(git.deleted:sub(2), 16))
    for kind, color in pairs(require("celour").gutter(p, git)) do
        assert(hl("GitSigns" .. kind).fg == tonumber(color:sub(2), 16), kind)
    end
    assert(hl("DiagnosticError").fg == tonumber(p.error:sub(2), 16))
    local ui = tonumber(p.ui_accent:sub(2), 16)
    for group in ("AlphaHeader SnacksDashboardHeader MiniStarterHeader DashboardHeader"):gmatch("%S+") do
        local h = hl(group)
        assert(h.bold and h.fg == ui and not h.bg, group)
        contrast(h.fg, hl("Normal").bg, 7, group)
    end
    assert(hl("CelourBufferActive").sp == ui)
    assert(hl("FloatTitle").fg == ui and hl("NeoTreeRootName").fg == ui)
    assert(hl("BookMarksAdd").fg == ui)
    assert(hl("BookMarksAnn").fg ~= ui)
    for _, kind in ipairs({ "BookMarksAdd", "BookMarksAnn" }) do
        local sign = hl(kind)
        local line = hl(kind .. "Ln")
        assert(sign.bold and vim.deep_equal(sign, hl(kind .. "Nr")))
        assert(line.bg and not line.fg, kind)
        contrast(sign.fg, line.bg, 4.5, kind)
    end
    assert(hl("BookMarksAddLn").bg ~= hl("BookMarksAnnLn").bg)
    local annotation = hl("BookMarksVirtText")
    assert(annotation.italic and annotation.fg == hl("BookMarksAnn").fg)
    contrast(annotation.fg, hl("Normal").bg, 7, "Bookmark annotation")
    check_completion(p)
    check_windows()
    assert(vim.api.nvim_get_hl(0, { name = "LeapLabel" }).link == "CurSearch")
    assert(vim.api.nvim_get_hl(0, { name = "LeapMatch" }).link == "Search")
    -- Defining LeapBackdrop opts users into dimming, even with a simple link.
    for _, name in ipairs({ "LeapBackdrop", "LeapLabelDimmed", "LeapLabelPrimary", "LeapLabelSecondary", "LeapLabelSelected" }) do
        assert(not next(vim.api.nvim_get_hl(0, { name = name, create = false })), name)
    end
    check_typography(p)
    check_markdown()
    check_annotations()
    for name in ("@comment.documentation @string.documentation @comment.hint @comment.info @markup.link.label"
        .. " @markup.list.checked markdownH1 markdownH2 markdownH3 markdownH4 markdownH5 markdownH6"
        .. " TodoBgTODO TodoBgNOTE TodoBgHACK TodoBgPERF TodoBgTEST"):gmatch("%S+") do
        local color = hl(name).fg
        assert(color ~= hl("Constant").fg, key .. " " .. name)
        if key == "corona" then
            local r, g, b = math.floor(color / 65536), math.floor(color / 256) % 256, color % 256
            assert(math.max(r, g, b) - math.min(r, g, b) <= 8, name)
        end
    end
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
    local skipped = hl("@lsp.type.comment.cpp")
    local ratio = contrast(skipped.fg, skipped.bg or normal.bg, 4.5, "Inactive C++")
    contrast(skipped.fg, hl("CursorLine").bg, 4.5, "Inactive C++ on cursor line")
    if key == "corona" then
        assert(skipped.bg and skipped.bg ~= normal.bg)
        assert(ratio < contrast(hl("Comment").fg, normal.bg, 7, "Comment"))
    end
    assert(normal.bg == tonumber(p.bg:sub(2), 16))
    local bar, inactive = hl("WinBar"), hl("WinBarNC")
    local ctx, numbers = hl("TreesitterContext"), hl("TreesitterContextLineNumber")
    assert(bar.bg == tonumber(p.raised:sub(2), 16) and bar.bg ~= inactive.bg)
    assert(hl("StatusLine").bg == tonumber(p.statusline:sub(2), 16))
    assert(ctx.bg == tonumber(p.panel:sub(2), 16) and ctx.bg ~= hl("CursorLine").bg)
    assert(numbers.bg == ctx.bg and ctx.fg == normal.fg)
    local direction = mode == "dark" and 1 or -1
    assert(direction * (luminance(bar.bg) - luminance(inactive.bg)) > 0)
    assert(direction * (luminance(inactive.bg) - luminance(ctx.bg)) > 0)
    assert(direction * (luminance(ctx.bg) - luminance(normal.bg)) > 0)
    contrast(bar.fg, bar.bg, 4.5, "WinBar")
    contrast(inactive.fg, inactive.bg, 4.5, "WinBarNC")
    contrast(hl("DropBarIconUISeparator").fg, bar.bg, 4.5, "Dropbar separator")
    assert(contrast(numbers.fg, ctx.bg, 4.5, "Context numbers") < contrast(hl("LineNr").fg, ctx.bg, 4.5, "LineNr"))
    for name in ("Comment Normal Function Type Keyword Number String Delimiter Constant"):gmatch("%S+") do
        contrast(hl(name).fg, ctx.bg, 4.5, name .. " in context")
    end
    for _, name in ipairs({ "TreesitterContextBottom", "TreesitterContextLineNumberBottom" }) do
        assert(hl(name).underline and not hl(name).fg and not hl(name).bg)
    end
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
    assert(hl("CurSearch").bg == tonumber(p.ui_accent:sub(2), 16))
    for name, spec in pairs(vim.api.nvim_get_hl(0, { link = false })) do
        if spec.fg and (name:match("^Dap") or name:match("^NvimDapVirtualText")) and name ~= "DapUIEndofBuffer" then
            contrast(spec.fg, spec.bg or normal.bg, 4.5, key .. " " .. mode .. " " .. name)
        end
    end
    if vim.fn.has("nvim-0.13") == 1 then
        local remote = hl("StatusLineRemote")
        assert(remote.bold and remote.fg == hl("AlphaHeader").fg and remote.bg == hl("StatusLine").bg)
        contrast(remote.fg, remote.bg, 4.5, "StatusLineRemote")
        local dimmed = hl("Dimmed")
        assert(dimmed.fg == hl("Comment").fg and not dimmed.italic)
        assert(hl("Regexp").fg == hl("@string.regexp").fg and hl("Regexp").fg == hl("@lsp.type.regexp").fg)

        local cursor, area = hl("MCursor"), hl("MCursorVisual")
        assert(cursor.bg ~= hl("CurSearch").bg and cursor.bg ~= hl("Cursor").bg)
        assert(area.bg ~= hl("Visual").bg)
        contrast(cursor.fg, cursor.bg, 4.5, "MCursor")
        contrast(area.fg, area.bg, 7, "MCursorVisual")
        contrast(cursor.bg, area.bg, 4, "MCursor on secondary selection")
    end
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
                "DapStoppedLine",
                "BookMarksAddLn",
                "BookMarksAnnLn",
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
-- Gold belongs to Corona. Compare channels so small palette adjustments are fine.
local function check_constant(key, hex)
    local r, g, b = tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6), 16)
    local hues = {
        corona = r > g and g > b,
        ocean = g > b and b > r,
        iris = math.min(r, b) > g,
        moss = g > r and g > b,
        camellia = r > b and b > g,
        polaris = b > g and g > r,
    }
    assert(hues[key] ~= false, key .. " constant " .. hex)
end

local signatures = {}
for key in pairs(palettes.profiles) do
    for _, mode in ipairs({ "dark", "light" }) do
        local p = palettes.get(mode, key)
        check_constant(key, p.accent)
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

dofile("tests/session.lua")

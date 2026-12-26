-- Slanted separators use the strip background as ink. Bufferline also copies
-- each buffer's highlight into dynamically generated file icon groups.
local function setup_bufferline(c)
    local api = vim.api
    local group = api.nvim_create_augroup("CelourBufferline", { clear = true })
    local function apply()
        local config = package.loaded["bufferline.config"]
        local hl = package.loaded["bufferline.highlights"]
        local cfg = config and config.get and config.get()
        if not (cfg and cfg.options and cfg.highlights and hl and hl.set) then
            return
        end
        local style = cfg.options.separator_style
        if not (style == "slant" or style == "padded_slant" or style == "slope" or style == "padded_slope") then
            return
        end
        if cfg.options.themable == false or (cfg.user and cfg.user.highlights) then
            return
        end
        local fill = c.tab_strip
        for name, spec in pairs(cfg.highlights) do
            local edge = name:match("^separator") or name:match("^tab_separator")
            local strip = name == "fill"
                or name == "trunc_marker"
                or name == "offset_separator"
                or name == "group_separator"
            if spec.hl_group and spec.bg and name ~= "group_label" then
                spec.bg = strip and fill or name:match("_selected$") and c.active_tab or c.raised
                if edge then
                    spec.fg = fill
                elseif name == "indicator_visible" then
                    spec.fg = spec.bg
                end
                -- Keep the selected underline continuous across both slanted edges.
                if spec.underline then
                    spec.sp = c.accent
                end
                spec.default = false
                hl.set(spec.hl_group, spec)
            end
        end
        if hl.reset_icon_hl_cache then
            hl.reset_icon_hl_cache()
        end
    end
    api.nvim_create_autocmd("OptionSet", { group = group, pattern = "tabline", callback = apply })
    api.nvim_create_autocmd("VimEnter", { group = group, once = true, callback = apply })
    api.nvim_create_autocmd("ColorScheme", { group = group, pattern = "celour", callback = apply })
    api.nvim_create_autocmd("ColorSchemePre", {
        group = group,
        once = true,
        callback = function()
            api.nvim_clear_autocmds({ group = group })
        end,
    })
end

return function(paint, link, colors, icon_roles)
    -- Dropbar overlays the row, symbol and icon independently.
    link("NormalFloat", "DropBarMenuNormalFloat")
    link("FloatBorder", "DropBarMenuFloatBorder")
    link("PmenuSbar", "DropBarMenuSbar")
    link("PmenuThumb", "DropBarMenuThumb")
    paint("DropBarMenuCurrentContext", "accent", "raised", "bold")
    paint("DropBarMenuHoverEntry", "bright", "drop_hover", "bold")
    paint("DropBarMenuHoverIcon DropBarMenuHoverSymbol", "bright", nil, "bold")
    paint("DropBarIconUIIndicator DropBarIconUISeparatorMenu", "subtle")
    paint("DropBarIconUISeparator DropBarIconUISeparatorNC", "muted")
    paint("DropBarCurrentContext DropBarCurrentContextName", "bright", "focus", "bold")
    paint("DropBarCurrentContextIcon DropBarHover", "accent", "focus", "bold")
    paint("DropBarPreview", nil, "focus")
    paint("DropBarFzfMatch DropBarIconUIPickPivot", "accent", nil, "bold")
    link("Constant", "DropBarIconKindEnumMember")

    link("CursorLine", "TreesitterContext TreesitterContextLineNumber")
    paint("TreesitterContextBottom TreesitterContextLineNumberBottom", nil, nil, "underline", "guide")
    paint("IblIndent IblWhitespace SnacksIndent MiniIndentscopeSymbolOff", "guide")
    paint("IblScope MiniIndentscopeSymbol SnacksIndentScope", "muted")
    link(
        "NormalFloat",
        "TelescopeNormal TelescopePromptNormal LazyNormal MasonNormal TroubleNormal WhichKeyNormal NoicePopup MiniPickNormal"
    )
    link(
        "FloatBorder",
        "TelescopeBorder TelescopePromptBorder TelescopeResultsBorder TelescopePreviewBorder SnacksWinBorder LazyBorder MasonBorder WhichKeyBorder BqfPreviewBorder NoicePopupBorder MiniPickBorder CmpBorder"
    )
    link(
        "FloatTitle",
        "TelescopeTitle TelescopePromptTitle TelescopePreviewTitle TelescopeResultsTitle MiniPickBorderText"
    )
    link(
        "Visual",
        "TelescopeSelection MiniPickMatchCurrent TroublePreview BqfPreviewCursor SearchLens SpectreSearch GrugFarSearchMatch"
    )
    link("PmenuMatch", "TelescopeMatching SnacksPickerMatch MiniPickMatchRanges WhichKeyValue")
    link("Title", "TelescopePromptPrefix WhichKey WhichKeyGroup TroubleSource TroubleCount QuickerHeader")
    link("Directory", "OilDir OilDirIcon NvimTreeFolderName NvimTreeOpenedFolderName MiniFilesDirectory")
    link("Comment", "OilHidden OilLinkTarget SnacksPickerComment TroubleLocation QuickerFilename")
    link("Function", "NvimTreeRootFolder MiniFilesTitleFocused")
    link(
        "CurSearch",
        "FlashLabel LeapLabelPrimary LeapLabelSecondary HopNextKey SneakLabel HlSearchLensCur IncSearchLensCur"
    )
    link("Search", "FlashMatch LeapMatch HlSearchLens IncSearchLens BqfPreviewRange")
    link("Comment", "FlashBackdrop LeapBackdrop HopUnmatched")
    link("IncSearch", "FlashCurrent LeapLabelSelected UndoTreeCurrent UndoTreeCurrentNode")
    link("Special", "UndoTreeSaved UndoTreeHead BookmarkSign MarkSign NumMark")
    link(
        "Visual",
        "BookmarkLine MarksSignHL MiniCursorword MiniCursorwordCurrent IlluminatedWordText IlluminatedWordRead"
    )
    link("LspReferenceWrite", "IlluminatedWordWrite")
    -- Neo-tree keeps its own groups for the source selector and floating panels.
    link("Pmenu", "NeoTreeNormal NeoTreeNormalNC NeoTreeSignColumn")
    link("NormalFloat", "NeoTreeFloatNormal")
    link("FloatBorder", "NeoTreeFloatBorder")
    link("FloatTitle", "NeoTreeFloatTitle")
    link("StatusLine", "NeoTreeStatusLine")
    link("StatusLineNC", "NeoTreeStatusLineNC")
    -- Neo-tree replaces the name highlight with a Git group for changed paths.
    paint("NeoTreeDirectoryName", "folder")
    link("Directory", "NeoTreeDirectoryIcon")
    link(
        "CelourGitConflict",
        "NeoTreeGitConflict SnacksPickerGitStatusUnmerged SnacksDiffConflict DiffviewStatusUnmerged NvimTreeGitMerge"
    )
    link("Added", "NeoTreeGitStaged")
    link("Changed", "NeoTreeGitUnstaged NeoTreeModified")
    link("CelourGitRenamed", "NeoTreeGitRenamed SnacksPickerGitStatusRenamed DiffviewStatusRenamed NvimTreeGitRenamed")
    link(
        "CelourGitUntracked",
        "NeoTreeGitUntracked SnacksPickerGitStatusUntracked GitSignsUntracked GitSignsUntrackedNr GitSignsUntrackedCul DiffviewStatusUntracked"
    )
    link("CelourGitIgnored", "NeoTreeGitIgnored SnacksPickerGitStatusIgnored NvimTreeGitIgnored DiffviewStatusIgnored")
    paint("NeoTreeCursorLine", nil, "focus")
    paint("NeoTreeSelected NeoTreePreview", "bright", "selection", "bold")
    paint("NeoTreeRootName NeoTreeFilterTerm", "accent", nil, "bold")
    paint("NeoTreeFileName NeoTreeFileIcon", "fg")
    paint("NeoTreeFileNameOpened NeoTreeFileStatsHeader", "bright", nil, "bold")
    paint("NeoTreeExpander NeoTreeBufferNumber NeoTreeDotfile NeoTreeSymbolicLinkTarget", "subtle")
    paint("NeoTreeDimText NeoTreeFadeText1 NeoTreeFadeText2 NeoTreeMessage NeoTreeFileStats", "muted")
    paint("NeoTreeHiddenByName NeoTreeIgnored NeoTreeWindowsHidden", "muted")
    paint("NeoTreeIndentMarker NeoTreeWinSeparator NeoTreeVertSplit", "border")
    paint("NeoTreeEndOfBuffer", "panel", "panel")
    paint("NeoTreeTitleBar NeoTreeTabActive", "accent", "panel", "bold")
    paint("NeoTreeTabInactive", "muted", "panel")
    paint("NeoTreeTabSeparatorActive NeoTreeTabSeparatorInactive", "border", "panel")

    paint("WindowPickerStatusLine WindowPickerWinBar", "bg", "accent", "bold")
    paint("WindowPickerStatusLineNC WindowPickerWinBarNC", "bright", "selection", "bold")
    paint("CelourPickerLetter", "accent", "float", "bold")
    paint("CelourPickerBorder", "accent", "float")

    -- Snacks Explorer, buffers and Git status use the same picker windows.
    link("Pmenu", "SnacksNormal SnacksNormalNC SnacksPicker SnacksPickerBox SnacksPickerList SnacksPickerInput")
    link("NormalFloat", "SnacksPickerPreview")
    link("FloatTitle", "SnacksTitle SnacksWinTitle")
    link("FloatFooter", "SnacksFooter")
    paint("SnacksWinBar", "bright", "panel", "bold")
    paint("SnacksWinBarNC", "muted", "panel")
    paint("SnacksWinSeparator SnacksPickerTree", "border")
    paint("SnacksPickerPanelBorder", "rim", "panel")
    for _, part in ipairs({ "", "Box", "Input", "List", "Preview" }) do
        local group = "SnacksPicker" .. part
        link(part == "Preview" and "FloatBorder" or "SnacksPickerPanelBorder", group .. "Border")
        paint(group .. "Title", "accent", nil, "bold")
        paint(group .. "Footer", "subtle")
        paint(group .. "CursorLine", nil, "focus")
    end
    paint("SnacksPickerDirectory", "folder", nil, "bold")
    paint("SnacksPickerFile SnacksPickerIconFile", "fg")
    paint("SnacksPickerPathHidden SnacksPickerDir SnacksPickerLink SnacksPickerBufType", "subtle")
    paint(
        "SnacksPickerPathIgnored SnacksPickerDimmed SnacksPickerUnselected SnacksPickerTotals SnacksPickerBufFlags",
        "muted"
    )
    paint(
        "SnacksPickerSelected SnacksPickerPrompt SnacksPickerInputSearch SnacksPickerGitBranchCurrent",
        "accent",
        nil,
        "bold"
    )
    link("Special", "SnacksPickerGitBranch SnacksPickerGitCommit SnacksPickerBufNr")
    link("DiagnosticError", "SnacksPickerLinkBroken")
    link("Added", "SnacksPickerGitStatusCopied SnacksPickerGitStatusStaged DiffviewStatusCopied")
    link("Changed", "SnacksPickerGitStatusUnstaged")
    link("Special", "SnacksPickerGitStatus")
    link("DiffAdd", "SnacksDiffAdd")
    link("DiffDelete", "SnacksDiffDelete")
    link("Title", "SnacksDiffHeader")
    link("Comment", "SnacksDiffLabel")

    -- Blink combines the selected row with each label and icon. Preserve their foregrounds.
    -- Match the editor inside and outside the rounded border cells.
    link("Normal", "BlinkCmpMenu BlinkCmpDoc BlinkCmpSignatureHelp")
    paint("BlinkCmpMenuBorder BlinkCmpDocBorder BlinkCmpSignatureHelpBorder", "rim", "bg")
    paint("BlinkCmpMenuSelection", nil, "completion")
    paint("BlinkCmpLabel CmpItemAbbr BlinkCmpKind CmpItemKind", "fg")
    paint("BlinkCmpLabelDescription BlinkCmpLabelDetail BlinkCmpSource CmpItemMenu", "muted")
    link("PmenuMatch", "BlinkCmpLabelMatch CmpItemAbbrMatch CmpItemAbbrMatchFuzzy")
    paint("BlinkCmpLabelDeprecated CmpItemAbbrDeprecated", "muted", nil, "strikethrough")
    link("PmenuSbar", "BlinkCmpScrollBarGutter")
    link("PmenuThumb", "BlinkCmpScrollBarThumb")
    link("CursorLine", "BlinkCmpDocCursorLine")
    paint("BlinkCmpDocSeparator", "rim")
    paint("BlinkCmpSignatureHelpActiveParameter", "accent", "completion", "bold")

    -- Cover the standard completion kinds without loading the LSP client.
    for target, kinds in pairs({
        Function = "Function Method",
        Keyword = "Keyword",
        String = "Text Value",
        Constant = "Constant EnumMember",
        Number = "Number Boolean",
        Type = "Class Struct Interface TypeParameter",
        Special = "Snippet Color",
        BlinkCmpKind = "Constructor Field Variable Module Property Unit Enum File Reference Folder Event Operator",
    }) do
        for kind in kinds:gmatch("%S+") do
            link(target, "BlinkCmpKind" .. kind .. " CmpItemKind" .. kind)
        end
    end
    link("PmenuMatch", "SnacksPickerSearch TelescopePreviewMatch MiniPickMatchMarked")
    link("CurSearch", "SnacksPickerJump MiniJump2dSpot")
    link("NormalFloat", "TroubleNormalNC MiniFilesNormal")
    link("FloatBorder", "MiniFilesBorder SnacksInputBorder")
    link("Title", "MiniFilesTitle TroubleTitle WhichKeyTitle")
    link("Comment", "BlinkCmpGhostText CmpGhostText CopilotSuggestion")
    link("SnippetTabstop", "LuasnipInsertNodeActive LuasnipChoiceNodeActive NeogenSnippet")

    link(
        "Added",
        "GitSignsAdd MiniDiffSignAdd DiffviewStatusAdded NeoTreeGitAdded NvimTreeGitNew SnacksPickerGitStatusAdded"
    )
    paint("SpectreReplace GrugFarReplacement NeotestPassed OverseerSUCCESS", "hint")
    link(
        "Removed",
        "GitSignsDelete GitSignsTopdelete MiniDiffSignDelete DiffviewStatusDeleted NeoTreeGitDeleted NvimTreeGitDeleted SnacksPickerGitStatusDeleted"
    )
    paint("NeotestFailed OverseerFAILURE DapBreakpoint DapUIStop", "error")
    link(
        "Changed",
        "GitSignsChange GitSignsChangedelete MiniDiffSignChange DiffviewStatusModified NeoTreeGitModified NvimTreeGitDirty SnacksPickerGitStatusModified"
    )
    link("DiagnosticInfo", "NeotestRunning OverseerRUNNING DapUIType")
    for _, action in ipairs({ "Add", "Change", "Delete" }) do
        local sign = "GitSigns" .. action
        link(sign, sign .. "Nr " .. sign .. "Cul GitSignsStaged" .. action)
        link("Diff" .. action, "GitSigns" .. action .. "Ln GitSigns" .. action .. "Preview")
    end
    link("Comment", "GitSignsCurrentLineBlame NvimDapVirtualText DapUIFloatBorder DapBreakpointRejected NeotestSkipped")
    link("DiagnosticWarn", "DapStopped DapUIBreakpointsCurrentLine DapBreakpointCondition")
    link("Title", "DapUIScope DapUIThread DapUIWatchesValue DapUIFrameName NeotestFocused")
    link("Function", "DapUIFunction DapUIPlayPause DapUIRestart")
    link("Visual", "DapStoppedLine DapUIBreakpointsLine")
    setup_bufferline(colors)
    link("TabLineFill", "MiniTablineFill")
    link("TabLine", "MiniTablineHidden MiniTablineVisible")
    link("TabLineSel", "MiniTablineCurrent")
    link("StatusLine", "MiniStatuslineFileinfo MiniStatuslineDevinfo MiniStatuslineFilename")
    link("CurSearch", "MiniStatuslineModeNormal MiniStatuslineModeInsert MiniStatuslineModeVisual")
    link("Title", "DashboardHeader AlphaHeader SnacksDashboardHeader MiniStarterHeader LazyH1 MasonHeader FidgetTitle")
    link("Comment", "DashboardFooter AlphaFooter SnacksDashboardFooter MiniStarterFooter FidgetTask")
    link("Special", "DashboardCenter DashboardShortCut AlphaButtons SnacksDashboardDesc MiniStarterItem")
    link(
        "Function",
        "DashboardIcon AlphaShortcut SnacksDashboardKey MiniStarterItemPrefix LazyButtonActive MasonHighlight"
    )
    link("NormalFloat", "NotifyBackground SnacksNotifierInfo SnacksNotifierDebug")
    for level, target in pairs({
        ERROR = "DiagnosticError",
        WARN = "DiagnosticWarn",
        INFO = "DiagnosticInfo",
        DEBUG = "Comment",
        TRACE = "Comment",
    }) do
        local suffix = level:sub(1, 1) .. level:sub(2):lower()
        link(
            target,
            "Notify"
                .. level
                .. "Title Notify"
                .. level
                .. "Icon Notify"
                .. level
                .. "Border SnacksNotifierTitle"
                .. suffix
                .. " SnacksNotifierIcon"
                .. suffix
                .. " SnacksNotifierBorder"
                .. suffix
        )
        link("NormalFloat", "Notify" .. level .. "Body")
    end
    for tag, tone in pairs({ FIX = "error", TODO = "info", NOTE = "subtle", HACK = "fg", WARN = "warn", PERF = "subtle", TEST = "fg" }) do
        paint("TodoBg" .. tag, "bg", tone, "bold")
        paint("TodoFg" .. tag .. " TodoSign" .. tag, tone)
    end
    for level = 1, 6 do
        paint("RenderMarkdownH" .. level .. "Bg", nil, "cursor_line")
        link("Title", "RenderMarkdownH" .. level .. " markdownH" .. level)
    end
    link("CursorLine", "RenderMarkdownCode RenderMarkdownCodeInline")
    link("Type", "texCmd texMathCmd texEnvArgName")
    link("Special", "texMathZone texMathDelim")
    for name, role in pairs(icon_roles) do
        vim.api.nvim_set_hl(0, "MiniIcons" .. name, { fg = colors[role] })
    end
end

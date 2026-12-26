-- Static links only. No plugin imports, event handlers or keymaps.
return function(paint, link)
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
    link(
        "Directory",
        "OilDir OilDirIcon NvimTreeFolderName NvimTreeOpenedFolderName NeoTreeDirectoryName NeoTreeDirectoryIcon MiniFilesDirectory"
    )
    link(
        "Comment",
        "OilHidden OilLinkTarget NvimTreeGitIgnored NeoTreeGitIgnored SnacksPickerComment TroubleLocation QuickerFilename"
    )
    link("Function", "NvimTreeRootFolder NeoTreeRootName MiniFilesTitleFocused")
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
        "GitSignsAdd GitSignsUntracked MiniDiffSignAdd DiffviewStatusAdded NeoTreeGitAdded NvimTreeGitNew SnacksPickerGitStatusAdded SpectreReplace GrugFarReplacement NeotestPassed OverseerSUCCESS"
    )
    link(
        "Removed",
        "GitSignsDelete GitSignsTopdelete MiniDiffSignDelete DiffviewStatusDeleted NeoTreeGitDeleted NvimTreeGitDeleted SnacksPickerGitStatusDeleted NeotestFailed OverseerFAILURE DapBreakpoint DapUIStop"
    )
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
    link("TabLineFill", "BufferLineFill BufferLineSeparator BufferLineSeparatorSelected MiniTablineFill")
    link("TabLine", "BufferLineBackground BufferLineBufferVisible BufferLineTab MiniTablineHidden MiniTablineVisible")
    link("TabLineSel", "BufferLineBufferSelected BufferLineTabSelected BufferLineIndicatorSelected MiniTablineCurrent")
    link("Title", "BufferLineModified BufferLineModifiedSelected BufferLineModifiedVisible")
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
    for _, name in ipairs({ "Azure", "Blue", "Cyan", "Green", "Grey", "Orange", "Purple", "Red", "Yellow" }) do
        link("Special", "MiniIcons" .. name)
    end
end

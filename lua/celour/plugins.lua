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
    link("Directory", "OilDir OilDirIcon NvimTreeFolderName NvimTreeOpenedFolderName MiniFilesDirectory")
    link("Comment", "OilHidden OilLinkTarget NvimTreeGitIgnored SnacksPickerComment TroubleLocation QuickerFilename")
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
    link("Directory", "NeoTreeDirectoryName NeoTreeDirectoryIcon")
    link("DiagnosticError", "NeoTreeGitConflict")
    link("Added", "NeoTreeGitStaged")
    link("Changed", "NeoTreeGitUnstaged NeoTreeModified")
    link("DiagnosticInfo", "NeoTreeGitRenamed NeoTreeGitUntracked")
    paint("NeoTreeCursorLine", nil, "focus")
    paint("NeoTreeSelected NeoTreePreview", "bright", "selection", "bold")
    paint("NeoTreeRootName NeoTreeFilterTerm", "accent", nil, "bold")
    paint("NeoTreeFileName NeoTreeFileIcon", "fg")
    paint("NeoTreeFileNameOpened NeoTreeFileStatsHeader", "bright", nil, "bold")
    paint("NeoTreeExpander NeoTreeBufferNumber NeoTreeDotfile NeoTreeSymbolicLinkTarget", "subtle")
    paint("NeoTreeDimText NeoTreeFadeText1 NeoTreeFadeText2 NeoTreeMessage NeoTreeFileStats", "muted")
    paint("NeoTreeGitIgnored NeoTreeHiddenByName NeoTreeIgnored NeoTreeWindowsHidden", "muted")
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
        "SnacksPickerPathIgnored SnacksPickerDimmed SnacksPickerUnselected SnacksPickerTotals SnacksPickerBufFlags SnacksPickerGitStatusIgnored",
        "muted"
    )
    paint(
        "SnacksPickerSelected SnacksPickerPrompt SnacksPickerInputSearch SnacksPickerGitBranchCurrent",
        "accent",
        nil,
        "bold"
    )
    link("Special", "SnacksPickerGitBranch SnacksPickerGitCommit SnacksPickerBufNr")
    link("DiagnosticError", "SnacksPickerLinkBroken SnacksPickerGitStatusUnmerged SnacksDiffConflict")
    link("Added", "SnacksPickerGitStatusCopied SnacksPickerGitStatusStaged")
    link("DiagnosticInfo", "SnacksPickerGitStatusRenamed SnacksPickerGitStatusUntracked")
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

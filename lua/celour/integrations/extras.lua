return function(paint, link)
    link(
        "NormalFloat",
        "TelescopeNormal TelescopePromptNormal LazyNormal MasonNormal TroubleNormal WhichKeyNormal MiniPickNormal"
    )
    link(
        "FloatBorder",
        "TelescopeBorder TelescopePromptBorder TelescopeResultsBorder TelescopePreviewBorder LazyBorder MasonBorder WhichKeyBorder BqfPreviewBorder MiniPickBorder CmpBorder"
    )
    link(
        "FloatTitle",
        "TelescopeTitle TelescopePromptTitle TelescopePreviewTitle TelescopeResultsTitle MiniPickBorderText"
    )
    link(
        "Visual",
        "TelescopeSelection MiniPickMatchCurrent TroublePreview BqfPreviewCursor SearchLens SpectreSearch GrugFarSearchMatch"
    )
    link("PmenuMatch", "TelescopeMatching MiniPickMatchRanges WhichKeyValue")
    link("Title", "TelescopePromptPrefix WhichKey WhichKeyGroup TroubleSource TroubleCount QuickerHeader")
    link("Directory", "OilDir OilDirIcon NvimTreeFolderName NvimTreeOpenedFolderName MiniFilesDirectory")
    link("Comment", "OilHidden OilLinkTarget TroubleLocation QuickerFilename")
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
    link("CelourGitConflict", "DiffviewStatusUnmerged NvimTreeGitMerge")
    link("CelourGitRenamed", "DiffviewStatusRenamed NvimTreeGitRenamed")
    link("CelourGitUntracked", "GitSignsUntracked GitSignsUntrackedNr GitSignsUntrackedCul DiffviewStatusUntracked")
    link("CelourGitIgnored", "NvimTreeGitIgnored DiffviewStatusIgnored")
    link("PmenuMatch", "TelescopePreviewMatch MiniPickMatchMarked")
    link("CurSearch", "MiniJump2dSpot")
    link("NormalFloat", "TroubleNormalNC MiniFilesNormal")
    link("FloatBorder", "MiniFilesBorder")
    link("Title", "MiniFilesTitle TroubleTitle WhichKeyTitle")
    link("SnippetTabstop", "LuasnipInsertNodeActive LuasnipChoiceNodeActive NeogenSnippet")
    link("Added", "GitSignsAdd MiniDiffSignAdd DiffviewStatusAdded NvimTreeGitNew")
    paint("SpectreReplace GrugFarReplacement NeotestPassed OverseerSUCCESS", "hint")
    link("Removed", "GitSignsDelete GitSignsTopdelete MiniDiffSignDelete DiffviewStatusDeleted NvimTreeGitDeleted")
    paint("NeotestFailed OverseerFAILURE DapBreakpoint DapUIStop", "error")
    link("Changed", "GitSignsChange GitSignsChangedelete MiniDiffSignChange DiffviewStatusModified NvimTreeGitDirty")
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
    link("TabLineFill", "MiniTablineFill")
    link("TabLine", "MiniTablineHidden MiniTablineVisible")
    link("TabLineSel", "MiniTablineCurrent")
    link("StatusLine", "MiniStatuslineFileinfo MiniStatuslineDevinfo MiniStatuslineFilename")
    link("CurSearch", "MiniStatuslineModeNormal MiniStatuslineModeInsert MiniStatuslineModeVisual")
    link("Title", "DashboardHeader AlphaHeader MiniStarterHeader LazyH1 MasonHeader")
    link("Comment", "DashboardFooter AlphaFooter MiniStarterFooter")
    link("Special", "DashboardCenter DashboardShortCut AlphaButtons MiniStarterItem")
    link("Function", "DashboardIcon AlphaShortcut MiniStarterItemPrefix LazyButtonActive MasonHighlight")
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
end

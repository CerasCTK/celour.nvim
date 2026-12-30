return function(paint, link, p)
    link(
        "NormalFloat",
        "TelescopeNormal TelescopePromptNormal TelescopePreviewNormal TelescopeResultsNormal LazyNormal MasonNormal TroubleNormal WhichKeyNormal MiniPickNormal"
    )
    link(
        "FloatBorder",
        "TelescopeBorder TelescopePromptBorder TelescopeResultsBorder TelescopePreviewBorder LazyBorder MasonBorder WhichKeyBorder BqfPreviewBorder MiniPickBorder CmpBorder"
    )
    link(
        "FloatTitle",
        "TelescopeTitle TelescopePromptTitle TelescopePreviewTitle TelescopeResultsTitle MiniPickBorderText"
    )
    link("Visual", "TelescopeSelection MiniPickMatchCurrent TroublePreview BqfPreviewCursor SearchLens SpectreSearch")
    link("PmenuMatch", "TelescopeMatching MiniPickMatchRanges WhichKeyValue")
    link("Title", "TelescopePromptPrefix WhichKey WhichKeyGroup TroubleSource TroubleCount QuickerHeader")
    link("Function", "TelescopeResultsMethod")
    link("Structure", "TelescopeResultsStruct")
    paint("TelescopePromptCounter", "muted")
    link("Added", "TelescopeResultsDiffAdd")
    link("Changed", "TelescopeResultsDiffChange")
    link("Removed", "TelescopeResultsDiffDelete")
    link("CelourGitUntracked", "TelescopeResultsDiffUntracked")
    link("Directory", "OilDir OilDirIcon NvimTreeFolderName NvimTreeOpenedFolderName MiniFilesDirectory")
    link("Comment", "OilHidden OilLinkTarget TroubleLocation QuickerFilename")
    link("Function", "NvimTreeRootFolder MiniFilesTitleFocused")
    link("CurSearch", "FlashLabel LeapLabel HopNextKey SneakLabel HlSearchLensCur IncSearchLensCur")
    link("CurSearch", "HlSearchNear HlSearchLensNear")
    link("Search", "FlashMatch LeapMatch HlSearchLens IncSearchLens BqfPreviewRange")
    link("Comment", "FlashBackdrop HopUnmatched")
    link("IncSearch", "FlashCurrent UndoTreeCurrent UndoTreeCurrentNode")
    link("Special", "UndoTreeSaved UndoTreeHead BookmarkSign MarkSign NumMark")
    link(
        "Visual",
        "BookmarkLine MarksSignHL MiniCursorword MiniCursorwordCurrent IlluminatedWordText IlluminatedWordRead"
    )
    link("LspReferenceWrite", "IlluminatedWordWrite")
    link("CelourGitConflict", "DiffviewStatusUnmerged NvimTreeGitMerge")
    link("CelourGitRenamed", "DiffviewStatusRenamed NvimTreeGitRenamed")
    link("CelourGitUntracked", "DiffviewStatusUntracked")
    link("CelourGitIgnored", "NvimTreeGitIgnored DiffviewStatusIgnored")
    link("PmenuMatch", "TelescopePreviewMatch MiniPickMatchMarked")
    link("CurSearch", "MiniJump2dSpot")
    link("NormalFloat", "TroubleNormalNC MiniFilesNormal")
    link("FloatBorder", "MiniFilesBorder")
    link("Title", "MiniFilesTitle TroubleTitle WhichKeyTitle")
    link("SnippetTabstop", "LuasnipInsertNodeActive LuasnipChoiceNodeActive NeogenSnippet")
    link("Added", "MiniDiffSignAdd DiffviewStatusAdded NvimTreeGitNew")
    paint("SpectreReplace NeotestPassed OverseerSUCCESS", "hint")
    link("Removed", "MiniDiffSignDelete DiffviewStatusDeleted NvimTreeGitDeleted")
    paint("NeotestFailed OverseerFAILURE DapBreakpoint DapUIStop", "error")
    link("Changed", "MiniDiffSignChange DiffviewStatusModified NvimTreeGitDirty")
    link("DiagnosticInfo", "NeotestRunning OverseerRUNNING DapUIType")
    link("Comment", "NvimDapVirtualText DapUIFloatBorder DapBreakpointRejected NeotestSkipped")
    link("DiagnosticWarn", "DapStopped DapUIBreakpointsCurrentLine DapBreakpointCondition")
    link("Title", "DapUIScope DapUIThread DapUIWatchesValue DapUIFrameName NeotestFocused")
    link("Function", "DapUIFunction DapUIPlayPause DapUIRestart")
    link("Visual", "DapStoppedLine DapUIBreakpointsLine")
    link("TabLineFill", "MiniTablineFill")
    link("TabLine", "MiniTablineHidden MiniTablineVisible")
    link("TabLineSel", "MiniTablineCurrent")
    link("StatusLine", "MiniStatuslineFileinfo MiniStatuslineDevinfo MiniStatuslineFilename")
    link("CurSearch", "MiniStatuslineModeNormal MiniStatuslineModeInsert MiniStatuslineModeVisual")
    link("AlphaHeader", "DashboardHeader MiniStarterHeader")
    link("Title", "LazyH1 MasonHeader")
    link("Comment", "DashboardFooter MiniStarterFooter")
    link("Special", "DashboardCenter DashboardShortCut MiniStarterItem")
    link("Function", "DashboardIcon MiniStarterItemPrefix LazyButtonActive MasonHighlight")
    paint("AlphaHeader", "ui_accent", nil, "bold")
    paint("AlphaIcon", "folder")
    paint("AlphaButtons", "fg")
    paint("AlphaShortcut", "bright", nil, "bold")
    paint("AlphaFooter", "muted")
    local tags = {
        FIX = "error",
        TODO = "todo",
        NOTE = "subtle",
        HACK = "hack",
        WARN = "warn",
        PERF = "perf",
        TEST = "test",
    }
    for tag, tone in pairs(tags) do
        paint("TodoBg" .. tag, tone, tone .. "_bg", "bold")
        paint("TodoFg" .. tag .. " TodoSign" .. tag, tone)
    end
    for level, bg in ipairs(p.heading_bg) do
        local group = "RenderMarkdownH" .. level
        vim.api.nvim_set_hl(0, group .. "Bg", { bg = bg })
        link("markdownH" .. level, group)
    end
    link("@markup.list.checked", "RenderMarkdownChecked")
    link("@markup.list.unchecked", "RenderMarkdownUnchecked")
    link("Delimiter", "RenderMarkdownBullet RenderMarkdownTableRow")
    link("Comment", "RenderMarkdownDash")
    link("Title", "RenderMarkdownTableHead")
    link("CursorLine", "RenderMarkdownCode RenderMarkdownCodeInline")
    link("Type", "texCmd texMathCmd texEnvArgName")
    link("Special", "texMathZone texMathDelim")
end

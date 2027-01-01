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
    paint("TelescopeMatching MiniPickMatchRanges WhichKeyValue", "ui_accent", nil, "bold")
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
    paint("TelescopePreviewMatch MiniPickMatchMarked", "ui_accent", nil, "bold")
    link("CurSearch", "MiniJump2dSpot")
    link("NormalFloat", "TroubleNormalNC MiniFilesNormal")
    link("FloatBorder", "MiniFilesBorder")
    link("Title", "MiniFilesTitle TroubleTitle WhichKeyTitle")
    link("SnippetTabstop", "LuasnipInsertNodeActive LuasnipChoiceNodeActive NeogenSnippet")
    link("Added", "MiniDiffSignAdd DiffviewStatusAdded NvimTreeGitNew")
    paint("SpectreReplace NeotestPassed OverseerSUCCESS", "hint")
    link("Removed", "MiniDiffSignDelete DiffviewStatusDeleted NvimTreeGitDeleted")
    paint("NeotestFailed OverseerFAILURE", "error")
    link("Changed", "MiniDiffSignChange DiffviewStatusModified NvimTreeGitDirty")
    link("DiagnosticInfo", "NeotestRunning OverseerRUNNING")
    link("Comment", "NeotestSkipped")
    link("Title", "NeotestFocused")
    link("TabLineFill", "MiniTablineFill")
    link("TabLine", "MiniTablineHidden MiniTablineVisible")
    link("TabLineSel", "MiniTablineCurrent")
    link("StatusLine", "MiniStatuslineFileinfo MiniStatuslineDevinfo MiniStatuslineFilename")
    for _, mode in ipairs({ "Normal", "Insert", "Visual", "Replace", "Command" }) do
        link("StatusMode" .. mode, "MiniStatuslineMode" .. mode)
    end
    link("Title", "LazyH1 MasonHeader")
    link("Comment", "DashboardFooter MiniStarterFooter")
    link("Special", "DashboardCenter DashboardShortCut MiniStarterItem")
    link("Function", "DashboardIcon MiniStarterItemPrefix LazyButtonActive MasonHighlight")
    paint("AlphaHeader DashboardHeader MiniStarterHeader", "ui_accent", nil, "bold")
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
    paint("RenderMarkdownCode RenderMarkdownCodeInline", nil, "code_block")
    link("Type", "texCmd texMathCmd texEnvArgName")
    link("Special", "texMathZone texMathDelim")
end

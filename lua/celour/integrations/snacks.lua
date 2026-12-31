return function(paint, link)
    paint("SnacksIndent", "guide")
    paint("SnacksIndentScope", "muted")
    link("FloatBorder", "SnacksWinBorder")
    link("PmenuMatch", "SnacksPickerMatch")
    link("Comment", "SnacksPickerComment")
    link("CelourGitConflict", "SnacksPickerGitStatusUnmerged SnacksDiffConflict")
    link("CelourGitRenamed", "SnacksPickerGitStatusRenamed")
    link("CelourGitUntracked", "SnacksPickerGitStatusUntracked")
    link("CelourGitIgnored", "SnacksPickerGitStatusIgnored")
    -- Snacks Explorer, buffers and Git status use the same picker windows.
    paint("SnacksNormal SnacksNormalNC SnacksPicker SnacksPickerBox SnacksPickerList SnacksPickerInput", "fg", "panel")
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
        paint(group .. "Title", "ui_accent", nil, "bold")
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
        "ui_accent",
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
    link("PmenuMatch", "SnacksPickerSearch")
    link("CurSearch", "SnacksPickerJump")
    link("FloatBorder", "SnacksInputBorder")
    link("Added", "SnacksPickerGitStatusAdded")
    link("Removed", "SnacksPickerGitStatusDeleted")
    link("Changed", "SnacksPickerGitStatusModified")
    link("Normal", "SnacksDashboardNormal")
    paint("SnacksDashboardHeader", "ui_accent", nil, "bold")
    paint("SnacksDashboardIcon", "folder")
    paint("SnacksDashboardDesc", "fg")
    paint("SnacksDashboardKey", "bright", nil, "bold")
    paint("SnacksDashboardFooter", "muted")
    link("NormalFloat", "SnacksNotifierInfo SnacksNotifierDebug")
end

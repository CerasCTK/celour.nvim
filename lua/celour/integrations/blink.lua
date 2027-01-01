return function(paint, link)
    -- Blink combines the selected row with each label and icon. Preserve their foregrounds.
    -- Match the editor inside and outside the rounded border cells.
    link("Normal", "BlinkCmpMenu BlinkCmpDoc BlinkCmpSignatureHelp")
    paint("BlinkCmpMenuBorder BlinkCmpDocBorder BlinkCmpSignatureHelpBorder", "rim", "bg")
    paint("BlinkCmpMenuSelection", nil, "completion")
    paint("BlinkCmpLabel CmpItemAbbr BlinkCmpKind CmpItemKind", "fg")
    paint("BlinkCmpLabelDescription BlinkCmpLabelDetail BlinkCmpSource CmpItemMenu", "muted")
    paint("BlinkCmpLabelMatch CmpItemAbbrMatch CmpItemAbbrMatchFuzzy", "ui_accent", nil, "bold")
    paint("BlinkCmpLabelDeprecated CmpItemAbbrDeprecated", "muted", nil, "strikethrough")
    link("PmenuSbar", "BlinkCmpScrollBarGutter")
    link("PmenuThumb", "BlinkCmpScrollBarThumb")
    paint("BlinkCmpDocCursorLine", nil, "cursor_line")
    paint("BlinkCmpDocSeparator", "rim")
    paint("BlinkCmpSignatureHelpActiveParameter", "ui_accent", "completion", "bold")
    -- Cover the standard completion kinds without loading the LSP client.
    for target, kinds in pairs({
        Function = "Function Method",
        Keyword = "Keyword",
        String = "Text Value",
        Constant = "Constant EnumMember",
        Number = "Number Boolean",
        Type = "Class Struct Interface TypeParameter",
        Special = "Snippet Color",
    }) do
        for kind in kinds:gmatch("%S+") do
            link(target, "BlinkCmpKind" .. kind .. " CmpItemKind" .. kind)
        end
    end
    local plain = "Constructor Field Variable Module Property Unit Enum File Reference Folder Event Operator"
    for kind in plain:gmatch("%S+") do
        link("BlinkCmpKind", "BlinkCmpKind" .. kind)
        link("CmpItemKind", "CmpItemKind" .. kind)
    end
    link("Comment", "BlinkCmpGhostText CmpGhostText CopilotSuggestion")
end

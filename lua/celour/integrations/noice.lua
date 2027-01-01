return function(paint, link)
    link("NormalFloat", "NoiceCmdlinePopup NoiceConfirm NoicePopup NoiceSplit NoiceMini")
    link("FloatBorder", "NoicePopupBorder NoiceSplitBorder NoiceConfirmBorder NoiceCmdlinePopupBorder")
    link("FloatTitle", "NoiceCmdlinePopupTitle")
    paint(
        "NoiceCmdlineIcon NoiceCmdlineIconSearch NoiceCmdlinePopupBorderSearch NoiceLspProgressSpinner",
        "ui_accent",
        nil,
        "bold"
    )
    link("Title", "NoiceCmdlinePrompt NoiceFormatTitle NoiceLspProgressClient")
    paint("NoiceLspProgressTitle NoiceFormatKind NoiceFormatEvent", "subtle")
    paint("NoiceFormatLevelDebug NoiceFormatLevelTrace NoiceFormatLevelOff", "muted")
    paint("NoicePopupmenu", "fg", "popup")
    paint("NoicePopupmenuBorder", "rim", "popup")
    paint("NoicePopupmenuMatch", "ui_accent", nil, "bold")
    paint("NoicePopupmenuSelected", nil, "popup_selection")
    link("Cursor", "NoiceCursor")
    link("PmenuSbar", "NoiceScrollbar")
    link("PmenuThumb", "NoiceScrollbarThumb")
end

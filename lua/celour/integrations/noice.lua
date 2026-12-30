return function(paint, link)
    link("NormalFloat", "NoiceCmdlinePopup NoiceConfirm NoicePopup NoiceSplit NoiceMini")
    link(
        "FloatBorder",
        "NoicePopupBorder NoiceSplitBorder NoiceConfirmBorder NoicePopupmenuBorder NoiceCmdlinePopupBorder"
    )
    link("FloatTitle", "NoiceCmdlinePopupTitle")
    link("PmenuMatch", "NoiceCmdlineIcon NoiceCmdlineIconSearch NoiceCmdlinePopupBorderSearch NoiceLspProgressSpinner")
    link("Title", "NoiceCmdlinePrompt NoiceFormatTitle NoiceLspProgressClient")
    paint("NoiceLspProgressTitle NoiceFormatKind NoiceFormatEvent", "subtle")
    paint("NoiceFormatLevelDebug NoiceFormatLevelTrace NoiceFormatLevelOff", "muted")
    link("Pmenu", "NoicePopupmenu")
    link("PmenuMatch", "NoicePopupmenuMatch")
    link("BlinkCmpMenuSelection", "NoicePopupmenuSelected")
    link("Cursor", "NoiceCursor")
    link("PmenuSbar", "NoiceScrollbar")
    link("PmenuThumb", "NoiceScrollbarThumb")
end

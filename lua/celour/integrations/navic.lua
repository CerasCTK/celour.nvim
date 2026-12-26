return function(paint, link)
    link("WinBar", "NavicText")
    paint("NavicSeparator", "muted")
    link("Function", "NavicIconsFunction NavicIconsMethod NavicIconsConstructor")
    link("Type", "NavicIconsClass NavicIconsStruct NavicIconsInterface NavicIconsEnum")
    link("Constant", "NavicIconsConstant NavicIconsEnumMember")
end

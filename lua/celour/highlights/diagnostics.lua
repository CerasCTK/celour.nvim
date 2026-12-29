return function(paint, link)
    for kind, tone in pairs({ Error = "error", Warn = "warn", Info = "info", Hint = "muted", Ok = "subtle" }) do
        local base = "Diagnostic" .. kind
        paint(base, tone, nil, kind == "Error" and "bold" or nil)
        paint("DiagnosticUnderline" .. kind, nil, nil, "undercurl", tone)
        paint("DiagnosticVirtualText" .. kind, tone, "panel")
        link(base, "DiagnosticSign" .. kind .. " DiagnosticFloating" .. kind .. " DiagnosticVirtualLines" .. kind)
    end
    link("DiagnosticError", "Error ErrorMsg @comment.error")
    link("DiagnosticWarn", "WarningMsg @comment.warning")
    link("Todo", "@comment.todo")
    paint("@comment.note", "subtle", nil, "bold")
    paint("@comment.info", "comment_info", nil, "bold")
    paint("@comment.hint", "comment_hint", nil, "bold")
    for name, tone in pairs({ Bad = "error", Cap = "warn", Rare = "info", Local = "subtle" }) do
        paint("Spell" .. name, nil, nil, "undercurl", tone)
    end
end

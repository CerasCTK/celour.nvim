return function(paint, link)
    link("NormalFloat", "NotifyBackground")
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
end

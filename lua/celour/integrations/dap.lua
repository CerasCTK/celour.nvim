return function(paint, link)
    paint("DapBreakpoint", "error", nil, "bold")
    paint("DapBreakpointCondition", "warn", nil, "bold")
    paint("DapBreakpointRejected", "muted", nil, "strikethrough")
    paint("DapLogPoint", "info")
    paint("DapStopped", "ui_accent", nil, "bold")
    paint("DapStoppedLine", nil, "stopped")
    link("DapStoppedLine", "debugPC")
    link("DapBreakpoint", "debugBreakpoint")

    link("Normal", "DapUINormal")
    link("NormalFloat", "DapUIFloatNormal")
    link("FloatBorder", "DapUIFloatBorder")
    link("EndOfBuffer", "DapUIEndofBuffer")
    link("CurSearch", "DapUIWinSelect")
    link("Type", "DapUIType")
    link("Function", "DapUIFunction")
    paint("DapUIVariable DapUIThread DapUIFrameName", "fg")
    paint("DapUIValue DapUIWatchesValue", "special")
    paint("DapUIScope DapUIStoppedThread DapUICurrentFrameName DapUIBreakpointsCurrentLine", "ui_accent", nil, "bold")
    paint("DapUIDecoration DapUISource DapUIBreakpointsPath", "subtle")
    paint("DapUILineNumber DapUIBreakpointsLine DapUIWatchesEmpty DapUIBreakpointsDisabledLine", "muted")
    paint("DapUIBreakpointsInfo", "info")
    link("DiagnosticError", "DapUIWatchesError")

    -- Controls sit on the winbar, including in inactive splits.
    link("WinBarNC", "DapUINormalNC")
    for _, suffix in ipairs({ "", "NC" }) do
        local bg = suffix == "" and "raised" or "cursor_line"
        paint("DapUIPlayPause" .. suffix, "ui_accent", bg, "bold")
        paint("DapUIRestart" .. suffix, "func", bg)
        paint("DapUIStop" .. suffix, "error", bg)
        paint("DapUIUnavailable" .. suffix, "muted", bg)
        for _, step in ipairs({ "Over", "Into", "Back", "Out" }) do
            paint("DapUIStep" .. step .. suffix, "special", bg)
        end
    end

    paint("NvimDapVirtualText", "muted")
    paint("NvimDapVirtualTextChanged DapUIModifiedValue", "ui_accent", "stopped", "bold")
    link("DiagnosticVirtualTextError", "NvimDapVirtualTextError")
    link("DiagnosticVirtualTextInfo", "NvimDapVirtualTextInfo")
end

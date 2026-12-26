-- statuscol.builtin uses Neovim groups for empty cells and fold markers.
-- Occupied cells keep their GitSigns or DiagnosticSign highlight.
return function(paint, link)
    link("LineNr", "FoldColumn")
    paint("CursorLineSign", "fg", "cursor_line")
    paint("CursorLineFold", "cursor_number", "cursor_line", "bold")
end

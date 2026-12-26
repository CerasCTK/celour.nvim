return function(paint)
    -- The source buffer can be visible in several windows. Keep its syntax.
    paint("NumbRange", nil, "focus")
    paint("CelourNumbLine", nil, "completion")
    paint("CelourNumbNumber", "cursor_number", "completion", "bold")
end

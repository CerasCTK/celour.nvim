return function(paint, link)
    link("CursorLine", "TreesitterContext TreesitterContextLineNumber")
    paint("TreesitterContextBottom TreesitterContextLineNumberBottom", nil, nil, "underline", "guide")
end

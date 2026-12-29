return function(paint, link, p)
    -- Semantic tokens have higher priority than syntax. Leave ambiguous tokens
    -- transparent so a variable cannot repaint a constant, builtin or function.
    -- A readonly modifier alone does not distinguish const locals from constants.
    paint("@lsp.type.variable @lsp.type.property @lsp.type.parameter")
    paint("@lsp.type.operator @lsp.type.string @lsp.type.comment @lsp.type.decorator")

    -- clangd marks skipped preprocessor branches as comment tokens.
    local style = p.inactive_bg and "nocombine" or nil
    paint("@lsp.type.comment.c @lsp.type.comment.cpp", "inactive_code", "inactive_bg", style)

    link(
        "@type",
        "@lsp.type.class @lsp.type.struct @lsp.type.type @lsp.type.enum @lsp.type.interface @lsp.type.typeParameter"
    )
    link("@module", "@lsp.type.namespace")
    link("@function", "@lsp.type.function @lsp.type.method")
    link("@constant", "@lsp.type.enumMember @lsp.type.macro @lsp.type.constant")
    link("@keyword", "@lsp.type.keyword @lsp.type.modifier")
    link("@number", "@lsp.type.number @lsp.type.boolean")
    link("@string.regexp", "@lsp.type.regexp")
    link("@comment.documentation", "@lsp.typemod.comment.documentation")
    link("@string.documentation", "@lsp.typemod.string.documentation")
    paint("@lsp.mod.deprecated", nil, nil, "strikethrough")
    link("Comment", "@lsp.mod.unused")
end

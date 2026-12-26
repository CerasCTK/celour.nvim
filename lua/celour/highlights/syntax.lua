return function(paint, link)
    paint("Comment", "muted", nil, "italic")
    paint("Identifier Operator", "fg")
    paint("Delimiter", "delimiter")
    paint("Statement Keyword", "keyword", nil, "bold")
    paint("Function", "func", nil, "bold")
    paint("Type", "type")
    paint("String", "string")
    paint("Constant", "accent")
    paint("Number", "number")
    paint("Special", "special")
    paint("PreProc", "subtle")
    paint("Todo", "bg", "fg", "bold")
    link("Statement", "Conditional Repeat Label Exception")
    link("Type", "Typedef Structure StorageClass")
    link("PreProc", "Include Define PreCondit")
    link("Special", "Tag Debug SpecialChar")
    link("Identifier", "Character")
    link("Number", "Boolean Float")
    link("Identifier", "@variable @variable.member @property @attribute @tag.attribute @markup.raw")
    link("Type", "@type @type.builtin @module @constructor @tag")
    link("Function", "@function @function.method @function.call @function.method.call @function.builtin")
    link("Keyword", "@keyword @variable.builtin")
    link("Delimiter", "@punctuation @punctuation.special @tag.delimiter @markup.list")
    link("String", "@string @string.special.path")
    link("Constant", "Macro @constant @constant.macro @function.macro")
    link("Number", "@constant.builtin @number @number.float @boolean @lsp.type.number")
    link(
        "SpecialChar",
        "@string.escape @character.special @string.regexp @string.regex @string.special @string.special.symbol"
    )
    link("Comment", "@comment @comment.documentation @markup.quote")
    link("Title", "@markup.heading @markup.strong")
    for level = 1, 6 do
        link("Title", "@markup.heading." .. level)
    end
    link("Underlined", "@markup.link @markup.link.url")
    paint("@markup.italic", "fg", nil, "italic")
    paint("@markup.strikethrough @lsp.mod.deprecated", nil, nil, "strikethrough")
    link(
        "Type",
        "@lsp.type.class @lsp.type.struct @lsp.type.type @lsp.type.namespace @lsp.type.enum @lsp.type.interface @lsp.type.typeParameter"
    )
    link("Function", "@lsp.type.function @lsp.type.method")
    link("Identifier", "@lsp.type.variable @lsp.type.property")
    link(
        "Constant",
        "@lsp.type.enumMember @lsp.type.macro @lsp.typemod.variable.readonly @lsp.typemod.property.readonly"
    )
    link("Keyword", "@lsp.type.keyword @lsp.type.modifier")
    link("String", "@lsp.type.string")
    link("Comment", "@lsp.type.comment")
    link("Operator", "@operator @lsp.type.operator")
    link("Special", "@lsp.type.regexp @lsp.type.decorator")
    -- Lua table braces also receive the constructor capture.
    link("Delimiter", "@punctuation.bracket @punctuation.delimiter @constructor.lua")
    link("Identifier", "@character @variable.parameter @variable.parameter.builtin @lsp.type.parameter")
    link("SpecialChar", "luaEscape cSpecial pythonEscape javaScriptSpecial")
    paint("LspInlayHint LspCodeLens", "muted", "panel")
    paint("LspReferenceRead LspReferenceText LspReferenceTarget", nil, "raised")
    paint("LspReferenceWrite", nil, "raised", "underline")
    link("MatchParen", "LspSignatureActiveParameter SnippetTabstop")
end

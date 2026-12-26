local signs = {
    Add = { "added", "add" },
    Change = { "modified", "change" },
    Changedelete = { "changedelete", "change" },
    Delete = { "deleted", "delete" },
    Topdelete = { "deleted", "delete" },
    Untracked = { "untracked", "untracked" },
}

return function(paint, link, p)
    for kind, role in pairs(signs) do
        local base = "GitSigns" .. kind
        local staged = "GitSignsStaged" .. kind
        local fg = p.git[role[1]] or p.gutter[kind]
        local dim = p.gutter[kind == "Topdelete" and "StagedDelete" or "Staged" .. kind]
        local set = vim.api.nvim_set_hl
        set(0, base, { fg = fg })
        link(base, base .. "Nr")
        set(0, base .. "Cul", { fg = fg, bg = p.cursor_line, bold = true })
        set(0, staged, { fg = dim })
        link(staged, staged .. "Nr")
        set(0, staged .. "Cul", { fg = dim, bg = p.cursor_line, bold = true })
        paint(base .. "Ln " .. staged .. "Ln", nil, role[2])
    end

    for kind, tone in pairs({ Add = "add_word", Change = "change_word", Delete = "delete_word" }) do
        local base = "GitSigns" .. kind
        link("Diff" .. kind, base .. "Preview")
        paint(base .. "Inline " .. base .. "LnInline", "bright", tone, "bold")
    end
    link("DiffDelete", "GitSignsDeleteVirtLn")
    link("GitSignsDeleteInline", "GitSignsDeleteVirtLnInLine")
    link("LineNr", "GitSignsVirtLnum")
    link("Comment", "GitSignsCurrentLineBlame")
end

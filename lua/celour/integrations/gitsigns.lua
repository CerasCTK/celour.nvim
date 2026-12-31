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

    for _, kind in ipairs({ "Add", "Change", "Delete" }) do
        local base = "GitSigns" .. kind
        paint(base .. "Preview", nil, base .. "Preview")
        paint(base .. "Inline", "bright", base .. "Inline", "bold")
        paint(base .. "LnInline", "bright", base .. "LnInline", "bold")
    end
    link("GitSignsDeletePreview", "GitSignsDeleteVirtLn")
    link("GitSignsDeleteInline", "GitSignsDeleteVirtLnInline")
    link("LineNr", "GitSignsVirtLnum")
    link("Comment", "GitSignsCurrentLineBlame")
end

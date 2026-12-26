local signs = {
    Add = { "added", "add" },
    Change = { "modified", "change" },
    Changedelete = { "modified", "change" },
    Delete = { "deleted", "delete" },
    Topdelete = { "deleted", "delete" },
    Untracked = { "untracked", "untracked" },
}

return function(paint, link, p)
    for kind, role in pairs(signs) do
        local base = "GitSigns" .. kind
        local staged = "GitSignsStaged" .. kind
        local fg = p.git[role[1]]
        link("CelourGit" .. role[1], base .. " " .. base .. "Nr")
        vim.api.nvim_set_hl(0, base .. "Cul", { fg = fg, bg = p.cursor_line, bold = true })
        -- Keep staged marks legible on light backgrounds without enabling them.
        vim.api.nvim_set_hl(0, staged, { fg = fg, italic = true })
        link(staged, staged .. "Nr")
        vim.api.nvim_set_hl(0, staged .. "Cul", { fg = fg, bg = p.cursor_line, italic = true, bold = true })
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

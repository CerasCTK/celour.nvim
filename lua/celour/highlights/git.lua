return function(paint, link, p)
    paint("gitcommitSummary", "bright", nil, "bold")
    paint("gitcommitOverflow", "subtle")
    link("Identifier", "gitcommitFirstLine @markup.heading.gitcommit")
    paint("DiffAdd", nil, "add")
    paint("DiffDelete", "git_deleted", "delete")
    paint("DiffChange", nil, "change")
    paint("DiffText", "bright", "change_word", "bold")
    link("DiffText", "DiffTextAdd")
    for role, color in pairs(p.git) do
        local status = role:gsub("^%l", string.upper)
        local spec = { fg = color }
        if status == "Conflict" then
            spec.bold = true
        end
        vim.api.nvim_set_hl(0, "CelourGit" .. status, spec)
    end
    link("CelourGitAdded", "Added diffAdded")
    link("CelourGitDeleted", "Removed diffRemoved")
    link("CelourGitModified", "Changed diffChanged")
end

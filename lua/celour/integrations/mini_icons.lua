return function(paint, link, p)
    for name, role in pairs(p.icon_roles) do
        vim.api.nvim_set_hl(0, "MiniIcons" .. name, { fg = p[role] })
    end
end

return function(paint, link, p)
    vim.api.nvim_set_hl(0, "CelourBufferStrip", { bg = p.tab_strip })
    vim.api.nvim_set_hl(0, "CelourBufferTab", { bg = p.raised })
    vim.api.nvim_set_hl(0, "CelourBufferActive", { bg = p.active_tab, sp = p.ui_accent })
end

-- Slanted separators use the strip background as ink. Bufferline also copies
-- each buffer's highlight into dynamically generated file icon groups.
return function(state, _, p)
    local api = vim.api
    local group = state:group("Bufferline")
    local saved = setmetatable({}, { __mode = "k" })
    local function apply()
        local config = package.loaded["bufferline.config"]
        local hl = package.loaded["bufferline.highlights"]
        local cfg = config and config.get and config.get()
        if not (cfg and cfg.options and cfg.highlights and hl and hl.set) then
            return
        end
        local style = cfg.options.separator_style
        if not (style == "slant" or style == "padded_slant" or style == "slope" or style == "padded_slope") then
            return
        end
        if cfg.options.themable == false or (cfg.user and cfg.user.highlights) then
            return
        end
        local fill, normal = p.tab_strip, p.raised
        local selected, accent = p.active_tab, p.ui_accent
        for name, spec in pairs(cfg.highlights) do
            local edge = name:match("^separator") or name:match("^tab_separator")
            local strip = name == "fill"
                or name == "trunc_marker"
                or name == "offset_separator"
                or name == "group_separator"
            if not saved[spec] and spec.hl_group and spec.bg and name ~= "group_label" then
                -- Keep the original table intact for the plugin and other themes.
                local original = spec
                spec = vim.tbl_extend("force", spec, { default = false })
                saved[spec] = original
                cfg.highlights[name] = spec
                spec.bg = strip and fill or name:match("_selected$") and selected or normal
                if edge then
                    spec.fg = fill
                elseif name == "indicator_visible" then
                    spec.fg = spec.bg
                end
                -- Keep the selected underline continuous across both slanted edges.
                if spec.underline then
                    spec.sp = accent
                end
                hl.set(spec.hl_group, spec)
            end
        end
        if hl.reset_icon_hl_cache then
            hl.reset_icon_hl_cache()
        end
    end
    api.nvim_create_autocmd("OptionSet", { group = group, pattern = "tabline", callback = apply })
    api.nvim_create_autocmd("VimEnter", { group = group, once = true, callback = apply })
    api.nvim_create_autocmd("ColorScheme", { group = group, pattern = "celour", callback = apply })
    state:on_stop(function()
        local config = package.loaded["bufferline.config"]
        local cfg = config and config.get and config.get()
        for name, spec in pairs(cfg and cfg.highlights or {}) do
            if saved[spec] then
                cfg.highlights[name] = saved[spec]
            end
        end
        local hl = package.loaded["bufferline.highlights"]
        if hl and hl.reset_icon_hl_cache then
            hl.reset_icon_hl_cache()
        end
    end)
    apply()
end

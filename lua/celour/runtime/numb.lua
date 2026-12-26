-- Numb opens its preview with noautocmd and reports one live peek at a time.
return function(state, glass)
    local api = vim.api
    local group = state:group("Numb")
    local active
    local function restore()
        local old = active
        active = nil
        if not old or not api.nvim_win_is_valid(old.win) then
            return
        end
        local wo = vim.wo[old.win][0]
        if wo.winhighlight == old.applied then
            wo.winhighlight = old.hl
        end
        if old.blend and wo.winblend == glass then
            wo.winblend = old.blend
        end
    end

    api.nvim_create_autocmd("User", {
        group = group,
        pattern = { "NumbPeek", "NumbUnpeek" },
        callback = function(ev)
            local win = ev.data and ev.data.float_win
            if active and win == active.win then
                return
            end
            restore()
            if not win or not api.nvim_win_is_valid(win) then
                return
            end
            local wo = vim.wo[win][0]
            local hl = wo.winhighlight
            local mappings = {
                CursorLine = "CelourNumbLine",
                CursorLineNr = "CelourNumbNumber",
                SignColumn = "NormalFloat",
            }
            local applied = hl
            for source, target in pairs(mappings) do
                if not ("," .. hl):find("," .. source .. ":", 1, true) then
                    applied = applied .. (applied == "" and "" or ",") .. source .. ":" .. target
                end
            end
            active = { win = win, hl = hl, applied = applied }
            wo.winhighlight = applied
            if glass > 0 and wo.winblend == 0 then
                active.blend = wo.winblend
                wo.winblend = glass
            end
        end,
    })
    state:on_stop(restore)
end

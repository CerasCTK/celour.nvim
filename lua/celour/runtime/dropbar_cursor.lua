-- Dropbar moves the Normal-mode cursor onto the disclosure arrow on click.
-- guicursor is global, so restore the exact previous setting when focus leaves.
return function(state)
    local api = vim.api
    local group = state:group("DropbarCursor")
    local owner, saved, applied
    local function restore()
        if owner and vim.o.guicursor == applied then
            vim.o.guicursor = saved
        end
        owner, saved, applied = nil, nil, nil
    end
    local function attach(buf, reload)
        local function enter()
            if owner == buf or vim.bo[buf].filetype ~= "dropbar_menu" then
                return
            end
            restore()
            saved = vim.o.guicursor
            applied = (saved == "" and "" or saved .. ",") .. "n:ver15-CelourDropbarCursor"
            vim.o.guicursor = applied
            owner = buf
        end
        api.nvim_clear_autocmds({ group = group, buffer = buf })
        api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, { group = group, buffer = buf, callback = enter })
        api.nvim_create_autocmd({ "WinLeave", "BufLeave", "BufWipeout" }, {
            group = group,
            buffer = buf,
            callback = function()
                if owner == buf then
                    restore()
                end
            end,
        })
        api.nvim_create_autocmd("FileType", {
            group = group,
            buffer = buf,
            callback = function()
                if vim.bo[buf].filetype == "dropbar_menu" then
                    return
                end
                if owner == buf then
                    restore()
                end
                api.nvim_clear_autocmds({ group = group, buffer = buf })
            end,
        })
        if reload and api.nvim_get_current_buf() == buf then
            enter()
        end
    end
    if package.loaded["dropbar.menu"] or vim.bo.filetype == "dropbar_menu" then
        for _, win in ipairs(api.nvim_list_wins()) do
            local buf = api.nvim_win_get_buf(win)
            if vim.bo[buf].filetype == "dropbar_menu" then
                attach(buf, true)
            end
        end
    end
    api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "dropbar_menu",
        callback = function(ev)
            attach(ev.buf, true)
        end,
    })
    state:on_stop(restore)
end

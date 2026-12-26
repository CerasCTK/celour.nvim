-- Git's limit is measured in screen columns, including tabs and wide characters.
-- Tree-sitter can mark the whole subject as a heading, so add a window-local
-- prefix match. Vim's regexp engine updates it as the user types.
return function(state)
    local api = vim.api
    local group = state:group("Commit")
    local limit = math.floor(tonumber(vim.g.gitcommit_summary_length) or 50)
    if limit == 0 then
        return
    end
    local prefix = limit < 0 and [[.\+]] or ([[\%(\%<]] .. (limit + 1) .. [[v.\)\+]])
    local pattern = [[^\%1l\%([#;]\)\@!]] .. prefix
    local windows = {}
    local function clear(win)
        local id = windows[win]
        windows[win] = nil
        if id and api.nvim_win_is_valid(win) then
            pcall(vim.fn.matchdelete, id, win)
        end
    end
    local watching = false
    local function attach(buf)
        if vim.bo[buf].filetype ~= "gitcommit" then
            return
        end
        -- BufWinLeave only fires for the last view of a buffer.
        if not watching then
            watching = true
            api.nvim_create_autocmd("BufWinEnter", {
                group = group,
                callback = function(ev)
                    local win = api.nvim_get_current_win()
                    if windows[win] and vim.bo[ev.buf].filetype ~= "gitcommit" then
                        clear(win)
                    end
                end,
            })
            api.nvim_create_autocmd("WinClosed", {
                group = group,
                callback = function(ev)
                    windows[tonumber(ev.match)] = nil
                end,
            })
        end
        api.nvim_clear_autocmds({ group = group, buffer = buf })
        local function show(win)
            if not windows[win] then
                windows[win] = vim.fn.matchadd("gitcommitSummary", pattern, -1, -1, { window = win })
            end
        end
        api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, {
            group = group,
            buffer = buf,
            callback = function()
                show(api.nvim_get_current_win())
            end,
        })
        api.nvim_create_autocmd("BufWinLeave", {
            group = group,
            buffer = buf,
            callback = function()
                clear(api.nvim_get_current_win())
            end,
        })
        api.nvim_create_autocmd("FileType", {
            group = group,
            buffer = buf,
            callback = function()
                if vim.bo[buf].filetype == "gitcommit" then
                    return
                end
                for _, win in ipairs(vim.fn.win_findbuf(buf)) do
                    clear(win)
                end
                api.nvim_clear_autocmds({ group = group, buffer = buf })
            end,
        })
        for _, win in ipairs(vim.fn.win_findbuf(buf)) do
            show(win)
        end
    end
    api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "gitcommit",
        callback = function(ev)
            attach(ev.buf)
        end,
    })
    state:on_stop(function()
        for win in pairs(windows) do
            clear(win)
        end
    end)
    if vim.v.vim_did_enter == 1 then
        for _, buf in ipairs(api.nvim_list_bufs()) do
            if api.nvim_buf_is_loaded(buf) then
                attach(buf)
            end
        end
    elseif vim.bo.filetype == "gitcommit" then
        attach(api.nvim_get_current_buf())
    end
end

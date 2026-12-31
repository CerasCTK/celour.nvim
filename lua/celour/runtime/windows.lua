-- Plugins finish configuring windows after WinNew.
return function(state, settings)
    local opts, glass = settings.integrations, settings.glass
    if opts.numb ~= false then
        require("celour.runtime.numb")(state, glass and glass.default or 0)
    end
    if not glass and opts.window_picker == false then
        return
    end
    local api = vim.api
    local group = state:group("Glass")
    local previous = {}
    local function override(win, key, value)
        local scope = { win = win }
        if key == "winblend" then
            scope.scope = "local"
        end
        local current = api.nvim_get_option_value(key, scope)
        if current == value then
            return
        end
        previous[win] = { key = key, original = current, applied = value }
        api.nvim_set_option_value(key, value, scope)
    end
    local function blend(win, config)
        local buf = api.nvim_win_get_buf(win)
        local ft = vim.bo[buf].filetype
        local hl = vim.wo[win].winhighlight
        if
            hl:find("TreesitterContext")
            or hl:find("CelourPicker")
            or hl:find("CelourNumb")
            or hl:find("NoiceCmdlinePopup")
            or hl:find("Backdrop")
            or ft == "notify"
        then
            return
        end
        if
            vim.w[win]["textDocument/hover"]
            or (ft == "dap-float" and api.nvim_buf_get_name(buf):find("dap%-hover%-%d+:"))
        then
            return glass.hover
        elseif ft == "dap-float" or hl:find("DapUI") then
            return glass.dap
        elseif hl:find("BlinkCmpDoc") or hl:find("BlinkCmpSignature") then
            return glass.documentation
        elseif hl:find("BlinkCmp") or hl:find("CmpPmenu") then
            return glass.completion
        elseif hl:find("Telescope") then
            return glass.telescope
        elseif hl:find("DropBar") then
            return glass.dropbar
        elseif hl:find("NoiceMini") then
            return glass.noice_mini
        elseif hl:find("Noice") then
            return glass.noice
        elseif
            config.border
            or vim.w[win].lsp_floating_bufnr
            or hl:find("NormalFloat")
            or hl:find("SnacksPicker")
            or hl:find("SnacksNormal")
            or hl:find("NeoTreeFloat")
        then
            return glass.default
        end
    end

    local function apply(win)
        local config = api.nvim_win_get_config(win)
        if config.relative ~= "" and not previous[win] then
            local amount = blend(win, config)
            if amount then
                override(win, "winblend", amount)
            end
        end
    end

    -- NUI and Telescope can open the content and border in separate windows
    -- with noautocmd. Wait until both exist and coalesce events from one popup.
    local pending = false
    local function queue()
        if pending then
            return
        end
        pending = true
        vim.schedule(function()
            pending = false
            if state.active then
                for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
                    apply(win)
                end
            end
        end)
    end

    if glass then
        api.nvim_create_autocmd("BufWinEnter", {
            group = group,
            callback = function()
                if api.nvim_win_get_config(0).relative ~= "" then
                    queue()
                end
            end,
        })
        api.nvim_create_autocmd("User", { group = group, pattern = "TelescopeFindPre", callback = queue })
        -- Telescope swaps the preview buffer with noautocmd, resetting local options.
        api.nvim_create_autocmd("User", {
            group = group,
            pattern = "TelescopePreviewerLoaded",
            callback = function()
                local win = api.nvim_get_current_win()
                if glass.telescope and vim.wo[win].winhighlight:find("TelescopePreviewNormal") then
                    override(win, "winblend", glass.telescope)
                end
            end,
        })
    end
    api.nvim_create_autocmd("WinNew", {
        group = group,
        callback = function()
            -- Big letters have no filetype or dedicated highlights. Only style floats
            -- opened directly by this renderer, before the picker waits for input.
            local hint = package.loaded["window-picker.hints.floating-big-letter-hint"]
            if opts.window_picker ~= false and type(hint) == "table" then
                local caller = debug.getinfo(3, "f")
                if caller and caller.func == hint._show_letter_in_window then
                    -- WinNew runs before the scratch buffer receives its window defaults.
                    override(
                        api.nvim_get_current_win(),
                        "winhighlight",
                        "Normal:CelourPickerLetter,NormalFloat:CelourPickerLetter,FloatBorder:CelourPickerBorder"
                    )
                    return
                end
            end
            if glass and api.nvim_win_get_config(0).relative ~= "" then
                queue()
            end
        end,
    })
    api.nvim_create_autocmd("WinClosed", {
        group = group,
        callback = function(ev)
            previous[tonumber(ev.match)] = nil
        end,
    })
    state:on_stop(function()
        for win, entry in pairs(previous) do
            if api.nvim_win_is_valid(win) then
                local scope = { win = win }
                if entry.key == "winblend" then
                    scope.scope = "local"
                end
                local current = api.nvim_get_option_value(entry.key, scope)
                if current == entry.applied then
                    api.nvim_set_option_value(entry.key, entry.original, scope)
                elseif entry.key == "winhighlight" and vim.startswith(current, entry.applied .. ",") then
                    -- Neovim appends EndOfBuffer mappings for style=minimal after WinNew.
                    local suffix = current:sub(#entry.applied + 2)
                    local prefix = entry.original == "" and "" or entry.original .. ","
                    api.nvim_set_option_value(entry.key, prefix .. suffix, scope)
                end
            end
        end
    end)
    -- Only scan existing windows on a reload or late activation.
    if glass and (vim.v.vim_did_enter == 1 or #api.nvim_list_wins() > 1) then
        for _, win in ipairs(api.nvim_list_wins()) do
            apply(win)
        end
    end
end

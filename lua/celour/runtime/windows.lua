-- Window-local translucency. Plugins finish configuring windows after WinNew.
return function(state, opts)
    local value = opts.glass
    if value == nil then
        value = vim.g.celour_glass
    end
    local amount = (value == nil or value == true) and 8 or tonumber(value)
    amount = math.max(0, math.min(100, math.floor(amount or 0)))
    if opts.numb ~= false then
        require("celour.runtime.numb")(state, amount)
    end
    if amount == 0 and opts.window_picker == false then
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
    local function apply(win)
        if not state.active or not api.nvim_win_is_valid(win) then
            return
        end
        if api.nvim_win_get_config(win).relative == "" then
            return
        end
        local opts = { win = win, scope = "local" }
        local hl = api.nvim_get_option_value("winhighlight", opts)
        local blend
        if hl:find("BlinkCmp", 1, true) then
            -- Keep the editor text behind completion and documentation hidden.
            blend = 0
        elseif
            hl:find("SnacksPicker", 1, true)
            or hl:find("SnacksNormal", 1, true)
            or vim.w[win].lsp_floating_bufnr
        then
            blend = amount
        else
            return
        end
        override(win, "winblend", blend)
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
            if amount > 0 then
                local win = api.nvim_get_current_win()
                vim.schedule(function()
                    apply(win)
                end)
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
    if amount > 0 and (vim.v.vim_did_enter == 1 or #api.nvim_list_wins() > 1) then
        for _, win in ipairs(api.nvim_list_wins()) do
            apply(win)
        end
    end
end

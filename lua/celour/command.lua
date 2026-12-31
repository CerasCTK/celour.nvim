local function profiles()
    return require("celour.palettes").profiles
end

return function()
    if vim.fn.exists(":Celour") == 2 then
        return
    end

    vim.api.nvim_create_user_command("Celour", function(opts)
        local name = opts.args
        if name ~= "" then
            if not profiles()[name] then
                error("Unknown Celour palette: " .. name, 0)
            end
            require("celour.config").select(name)
        end
        vim.cmd.colorscheme("celour")
    end, {
        desc = "Switch Celour palettes or reload the current one",
        nargs = "?",
        complete = function(prefix)
            local matches = {}
            for name in pairs(profiles()) do
                if vim.startswith(name, prefix) then
                    matches[#matches + 1] = name
                end
            end
            table.sort(matches)
            return matches
        end,
    })
end

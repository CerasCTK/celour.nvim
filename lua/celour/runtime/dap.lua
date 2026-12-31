-- nvim-dap defaults to SignColumn for every sign. Keep custom icons and highlights.
local signs = { "DapBreakpoint", "DapBreakpointCondition", "DapBreakpointRejected", "DapLogPoint", "DapStopped" }

local function set_color(name, from, to)
    local sign = vim.fn.sign_getdefined(name)[1]
    if sign and sign.texthl == from then
        vim.fn.sign_define(name, { texthl = to })
        return true
    end
end

return function(state)
    local applied = {}
    local function attach()
        if not state.active or not package.loaded.dap then
            return
        end
        for _, name in ipairs(signs) do
            if set_color(name, "SignColumn", name) then
                applied[#applied + 1] = name
            end
        end
        return true
    end

    if not attach() then
        vim.schedule(function()
            if state.active and not attach() then
                vim.api.nvim_create_autocmd("User", {
                    group = state:group("Dap"),
                    pattern = { "DapProgressUpdate", "LazyLoad" },
                    callback = attach,
                })
            end
        end)
    end
    state:on_stop(function()
        for _, name in ipairs(applied) do
            set_color(name, name, "SignColumn")
        end
    end)
end

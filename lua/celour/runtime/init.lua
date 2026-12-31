-- One session per :colorscheme invocation, including the standalone build.
local api = vim.api
local M = {}

function M.start(loader)
    local previous = package.loaded["celour.session"]
    if previous then
        previous.stop()
    end
    local cleanups = {}
    local state = { active = true }
    function state:on_stop(fn)
        cleanups[#cleanups + 1] = fn
    end
    function state:group(name)
        local id = api.nvim_create_augroup("Celour" .. name, { clear = true })
        self:on_stop(function()
            api.nvim_del_augroup_by_id(id)
        end)
        return id
    end
    function state.stop()
        if not state.active then
            return
        end
        state.active = false
        package.loaded["celour.session"] = nil
        for i = #cleanups, 1, -1 do
            local ok, err = pcall(cleanups[i])
            if not ok then
                vim.notify(tostring(err), vim.log.levels.WARN)
            end
        end
    end
    package.loaded["celour.session"] = state
    api.nvim_create_autocmd("ColorSchemePre", {
        group = state:group("Session"),
        once = true,
        callback = state.stop,
    })

    local name = "lualine.themes.celour"
    local preload, cached = package.preload[name], package.loaded[name]
    if loader then
        package.preload[name] = loader
    end
    package.loaded[name] = nil
    state:on_stop(function()
        if loader and package.preload[name] == loader then
            package.preload[name] = preload
        end
        package.loaded[name] = cached
    end)
    return state
end

function M.attach(state, p)
    local opts = vim.g.celour_integrations or {}
    local saved = {}
    for i, color in ipairs(p.terminal) do
        local key = "terminal_color_" .. (i - 1)
        saved[i] = vim.g[key]
        vim.g[key] = color
    end
    state:on_stop(function()
        for i, color in ipairs(p.terminal) do
            local key = "terminal_color_" .. (i - 1)
            if vim.g[key] == color then
                vim.g[key] = saved[i]
            end
        end
    end)
    for _, name in ipairs({ "dap", "gitcommit", "windows", "dropbar_cursor", "bufferline", "null_macro" }) do
        if opts[name] ~= false then
            require("celour.runtime." .. name)(state, opts, p)
        end
    end
end

return M

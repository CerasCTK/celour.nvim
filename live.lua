-- Load this trusted checkout directly from init.lua with dofile().
local root = vim.fs.dirname(vim.fs.normalize(debug.getinfo(1, "S").source:sub(2)))
local uv = vim.uv or vim.loop
local files = {
    ["colors"] = { ["celour.lua"] = true },
    ["lua/celour"] = { ["init.lua"] = true, ["plugins.lua"] = true, ["palettes.lua"] = true },
    ["lua/lualine/themes"] = { ["celour.lua"] = true },
}
local modules = {
    "celour.plugins",
    "celour.palettes",
    "celour",
    "lualine.themes.celour",
}

local function track_profiles()
    for _, profile in pairs(require("celour.palettes").profiles) do
        if profile.module then
            files["lua/celour"][profile.module:match("[^.]+$") .. ".lua"] = profile.module
        end
    end
end

local function reload()
    -- Validate before clearing the active colorscheme.
    for dir, names in pairs(files) do
        for name in pairs(names) do
            assert(loadfile(root .. "/" .. dir .. "/" .. name))
        end
    end
    for name, module in pairs(files["lua/celour"]) do
        if type(module) == "string" then
            package.loaded[module] = nil
            files["lua/celour"][name] = nil
        end
    end
    for _, name in ipairs(modules) do
        package.loaded[name] = nil
    end
    track_profiles()
    if vim.g.colors_name == "celour" then
        vim.cmd.colorscheme("celour")
    end
end

local previous = package.loaded["celour.live"]
if previous then
    previous.stop()
end
vim.opt.runtimepath:remove(root)
vim.opt.runtimepath:prepend(root)
vim.opt.termguicolors = true
if vim.g.colors_name ~= "celour" then
    vim.o.background = "dark"
    vim.cmd.colorscheme("celour")
else
    reload()
end

track_profiles()

local handles, generation, stopped = {}, 0, false
local function stop()
    stopped = true
    for _, handle in ipairs(handles) do
        if not handle:is_closing() then
            handle:close()
        end
    end
end
package.loaded["celour.live"] = { stop = stop }
vim.api.nvim_create_autocmd("VimLeavePre", {
    group = vim.api.nvim_create_augroup("CelourLive", { clear = true }),
    callback = stop,
})

-- Watch directories so an editor can replace a file by renaming it on save.
for dir, names in pairs(files) do
    local watcher = assert(uv.new_fs_event())
    handles[#handles + 1] = watcher
    local ok, reason = watcher:start(
        root .. "/" .. dir,
        {},
        vim.schedule_wrap(function(err, file)
            if stopped then
                return
            end
            if err then
                return vim.notify(tostring(err), vim.log.levels.WARN)
            end
            if file and not names[file:lower()] then
                return
            end
            generation = generation + 1
            local ticket = generation
            vim.defer_fn(function()
                if stopped or ticket ~= generation then
                    return
                end
                local success, message = pcall(reload)
                if not success then
                    vim.notify("Celour: " .. tostring(message), vim.log.levels.ERROR)
                end
            end, 150)
        end)
    )
    if not ok then
        stop()
        error("Celour: " .. tostring(reason))
    end
end

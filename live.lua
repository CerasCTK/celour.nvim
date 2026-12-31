-- Load this trusted checkout directly from init.lua with dofile().
local root = vim.fs.dirname(vim.fs.normalize(vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p")))
local uv = vim.uv or vim.loop
local files = { colors = true }
local function reload()
    local modules = {}
    assert(loadfile(root .. "/colors/celour.lua"))
    for _, path in ipairs(vim.fn.globpath(root, "lua/**/*.lua", false, true)) do
        assert(loadfile(path))
        local rel = vim.fs.normalize(path):sub(#root + 2)
        files[vim.fs.dirname(rel)] = true
        local name = rel:sub(5, -5):gsub("/", "."):gsub("%.init$", "")
        modules[name] = true
    end
    local config = package.loaded["celour.config"]
    for name in pairs(modules) do
        package.loaded[name] = nil
    end
    if config then
        require("celour.config").setup(config.options)
    end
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
reload()
if vim.g.colors_name ~= "celour" then
    vim.cmd.colorscheme("celour")
end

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
for dir in pairs(files) do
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
            if file and not file:lower():match("%.lua$") then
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

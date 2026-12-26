local standalone = arg[1] == "standalone"
local root = vim.fn.getcwd()
vim.opt.rtp:prepend(standalone and root .. "/standalone" or root)
vim.o.termguicolors = true

local function complete(prefix)
    return vim.fn.getcompletion("Celour " .. prefix, "cmdline")
end

if standalone then
    vim.cmd.colorscheme("celour")
else
    local before = vim.g.colors_name
    vim.cmd.runtime("plugin/celour.lua")
    assert(vim.g.colors_name == before)
    assert(not package.loaded.celour and not package.loaded["celour.palettes"])
end

local names = { "camellia", "corona", "iris", "moss", "ocean", "polaris" }
assert(vim.deep_equal(complete(""), names))
assert(vim.deep_equal(complete("c"), { "camellia", "corona" }))
assert(vim.deep_equal(complete("oc"), { "ocean" }))
assert(#complete("xyz") == 0)

for _, mode in ipairs({ "dark", "light" }) do
    vim.o.background = mode
    local seen = {}
    for _, name in ipairs(names) do
        vim.cmd("Celour " .. name)
        assert(vim.g.colors_name == "celour" and vim.g.celour_variant == name)
        assert(vim.o.background == mode)
        local bg = vim.api.nvim_get_hl(0, { name = "Normal" }).bg
        assert(bg and not seen[bg], name)
        seen[bg] = true
    end
end

local session = package.loaded["celour.session"]
local ok, err = pcall(vim.cmd, "Celour unknown")
assert(not ok and err:find("Unknown Celour palette", 1, true))
assert(session.active and vim.g.celour_variant == "polaris")
vim.cmd("Celour")
assert(not session.active and vim.g.celour_variant == "polaris")
vim.cmd.colorscheme("default")
assert(not package.loaded["celour.session"])
vim.cmd("Celour ocean")
assert(vim.g.colors_name == "celour" and vim.g.celour_variant == "ocean")

-- Respect a command already defined in the user's config.
vim.api.nvim_create_user_command("Celour", function()
    vim.g.custom_celour = true
end, {})
if not standalone then
    vim.cmd.runtime("plugin/celour.lua")
end
vim.cmd.colorscheme("celour")
vim.cmd("Celour")
assert(vim.g.custom_celour)

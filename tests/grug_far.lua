local root = vim.fn.getcwd()
vim.opt.runtimepath:prepend(arg[2] == "standalone" and root .. "/standalone" or root)
vim.opt.runtimepath:append(assert(arg[1]))
vim.o.termguicolors = true

-- Discover the groups from the installed plugin before loading Celour.
local setup = require("grug-far.highlights").setup
setup()
local groups = vim.fn.getcompletion("GrugFar", "highlight")
assert(#groups >= 27, "Expected at least the groups from grug-far 1.6.3")

local function hl(name)
    return vim.api.nvim_get_hl(0, { name = name, link = false })
end

for _, variant in ipairs({ "corona", "camellia", "iris", "moss", "ocean", "polaris" }) do
    vim.g.celour_variant = variant
    for _, background in ipairs({ "dark", "light" }) do
        vim.o.background = background
        for _, name in ipairs(groups) do
            vim.api.nvim_set_hl(0, name, {})
        end
        vim.cmd.colorscheme("celour")
        local before = {}
        for _, name in ipairs(groups) do
            before[name] = hl(name)
            assert(before[name].fg or before[name].bg, name)
        end
        setup()
        for _, name in ipairs(groups) do
            assert(vim.deep_equal(before[name], hl(name)), name)
        end
        assert(hl("GrugFarResultsMatch").bg ~= hl("GrugFarCurrentMatch").bg)
        assert(hl("GrugFarResultsMatchAdded").bg ~= hl("GrugFarResultsMatchRemoved").bg)
    end
end
print("Celour grug-far groups checked:", #groups)

-- Run with nvim --clean --headless -l tests/bufferline.lua <bufferline.nvim> [mini.icons]
vim.opt.rtp:prepend(vim.fn.getcwd())
vim.opt.rtp:append(assert(arg[1], "Pass the bufferline.nvim directory"))
if arg[2] then
    vim.opt.rtp:append(arg[2])
    require("mini.icons").setup()
    require("mini.icons").mock_nvim_web_devicons()
end
local api = vim.api
local function hl(name)
    return api.nvim_get_hl(0, { name = "BufferLine" .. name, link = false })
end

vim.o.termguicolors = true
vim.o.columns = 180
vim.cmd.colorscheme("celour")
require("bufferline").setup({
    options = {
        indicator = { style = "underline" },
        separator_style = "slant",
        show_close_icon = false,
    },
})
api.nvim_buf_set_name(0, "bufferline.lua")
for _, file in ipairs({ "plugins.vim", "init.lua", "settings.json" }) do
    api.nvim_buf_set_name(api.nvim_create_buf(true, false), file)
end
vim.cmd("vsplit")
vim.cmd("bnext")

for key in pairs(require("celour.palettes").profiles) do
    vim.g.celour_variant = key
    for _, mode in ipairs({ "dark", "light" }) do
        vim.o.background = mode
        vim.cmd.colorscheme("celour")
        for _, modified in ipairs({ false, true }) do
            vim.bo.modified = modified
            local line =
                api.nvim_eval_statusline(vim.o.tabline, { use_tabline = true, highlights = true, maxwidth = 180 })
            assert(line.str:find("", 1, true), "Missing slant separators")
            local fill, selected = hl("Fill").bg, hl("BufferSelected")
            assert(selected.bg == api.nvim_get_hl(0, { name = "CelourBufferActive" }).bg)
            assert(selected.underline and selected.sp)
            assert(hl("SeparatorSelected").fg == fill)
            assert(hl("SeparatorSelected").bg == selected.bg)
            for _, part in ipairs(line.highlights) do
                if part.group:match("Selected$") then
                    local h = api.nvim_get_hl(0, { name = part.group, link = false })
                    assert(h.underline and h.sp == selected.sp and h.bg == selected.bg, part.group)
                end
            end
        end
    end
end

vim.cmd.colorscheme("default")
assert(require("bufferline.config").get().options.separator_style == "slant")
assert(not package.loaded["celour.session"])
assert(require("bufferline.config").get().highlights.buffer_selected.default ~= false)

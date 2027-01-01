-- Pass the directory containing gitsigns.nvim and statuscol.nvim.
local pack = assert(arg[1])
vim.opt.rtp:prepend(vim.fn.getcwd() .. (arg[2] == "standalone" and "/standalone" or ""))
vim.opt.rtp:append(pack .. "/gitsigns.nvim")
vim.opt.rtp:append(pack .. "/statuscol.nvim")
local api = vim.api
local builtin = require("statuscol.builtin")
vim.wo.number, vim.wo.cursorline, vim.wo.foldcolumn = true, true, "1"
require("statuscol").setup({
    relculright = true,
    segments = {
        { sign = { namespace = { "gitsigns" }, colwidth = 1 } },
        { sign = { name = { ".*" }, namespace = { ".*" } } },
        { text = { builtin.lnumfunc, " " } },
        { text = { builtin.foldfunc } },
    },
})
local stc = vim.wo.statuscolumn
api.nvim_buf_set_lines(0, 0, -1, false, { "one", "two", "three" })
local ns = api.nvim_create_namespace("gitsigns")
api.nvim_buf_set_extmark(0, ns, 0, 0, {
    sign_text = "▎",
    sign_hl_group = "GitSignsAdd",
    cursorline_hl_group = "GitSignsAddCul",
})
local git = require("gitsigns.highlight")
vim.cmd.colorscheme("celour")
vim.cmd("redraw!")
local line = api.nvim_eval_statusline(stc, { use_statuscol_lnum = 1, highlights = true })
local used = {}
for _, span in ipairs(line.highlights) do
    used[span.group] = true
end
assert(used.GitSignsAddCul and used.CursorLineSign and used.CursorLineFold and used.CursorLineNr)
local function hl(name)
    return api.nvim_get_hl(0, { name = name, link = false, create = false })
end
for _, key in ipairs({ "corona", "ocean", "iris", "moss", "camellia", "polaris" }) do
    vim.g.celour_variant = key
    for _, bg in ipairs({ "light", "dark" }) do
        vim.o.background = bg
        vim.cmd.colorscheme("celour")
        for _, spec in ipairs(git.hls) do
            local name = next(spec)
            local group = hl(name)
            assert(group.fg or group.bg, name)
        end
        git.setup_highlights()
        for _, prefix in ipairs({ "GitSigns", "GitSignsStaged" }) do
            local mixed = hl(prefix .. "Changedelete").fg
            assert(mixed ~= hl(prefix .. "Change").fg and mixed ~= hl(prefix .. "Delete").fg)
            assert(hl(prefix .. "Topdelete").fg == hl(prefix .. "Delete").fg)
        end
        for _, suffix in ipairs({ "", "Cul", "Nr" }) do
            local staged = hl("GitSignsStagedChange" .. suffix)
            assert(not staged.italic and staged.fg ~= hl("GitSignsChange" .. suffix).fg)
        end
        local tree = hl("NeoTreeGitModified").fg
        local picker = hl("SnacksPickerGitStatusModified").fg
        local diff = hl("DiffChange").bg
        api.nvim_set_hl(0, "GitSignsChange", { fg = 0x123456 })
        assert(hl("NeoTreeGitModified").fg == tree)
        assert(hl("SnacksPickerGitStatusModified").fg == picker)
        assert(hl("DiffChange").bg == diff)
    end
end
vim.cmd.colorscheme("default")
git.setup_highlights()
assert(vim.wo.statuscolumn == stc and not hl("GitSignsAddCul").bold)

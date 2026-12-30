-- Use the plugin's sign renderer without opening a bookmark database.
local api = vim.api
local root = vim.fn.getcwd()
vim.opt.rtp:prepend(arg[2] == "standalone" and root .. "/standalone" or root)
vim.opt.rtp:append(assert(arg[1]))
vim.o.termguicolors = true
local config = require("bookmarks.config")
local signs = require("bookmarks.signs")
local setup_highlights = require("bookmarks.highlight").setup_highlights

api.nvim_buf_set_lines(0, 0, -1, false, { "local x = 1", "return x" })
for _, enabled in ipairs({ false, true }) do
    config.build({ numhl = enabled, linehl = enabled, virt_text = enabled })
    local renderer = signs.new(config.config.signs)
    renderer:add(0, {
        { id = 1, lnum = 1, type = "add" },
        { id = 2, lnum = 2, type = "ann", virt_text = enabled and "Check the result" or nil },
    })
    for _, key in ipairs({ "corona", "ocean", "iris", "moss", "camellia", "polaris" }) do
        vim.g.celour_variant = key
        for _, mode in ipairs({ "dark", "light" }) do
            vim.o.background = mode
            vim.cmd.colorscheme("celour")
            setup_highlights()
            local marks = api.nvim_buf_get_extmarks(0, renderer.ns, 0, -1, { details = true })
            assert(#marks == 2)
            for i, group in ipairs({ "BookMarksAdd", "BookMarksAnn" }) do
                local mark = marks[i][4]
                assert(mark.sign_hl_group == group)
                assert(mark.number_hl_group == (enabled and group .. "Nr" or nil))
                assert(mark.line_hl_group == (enabled and group .. "Ln" or nil))
                if enabled and i == 2 then
                    assert(mark.virt_text[1][2] == "BookMarksVirtText")
                else
                    assert(not mark.virt_text)
                end
            end
        end
    end
    renderer:remove(0)
end

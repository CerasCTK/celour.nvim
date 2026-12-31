-- Pass paths to nvim-dap, nvim-dap-ui, nvim-nio and nvim-dap-virtual-text.
local root = vim.fn.getcwd()
vim.opt.rtp:prepend(arg[5] == "standalone" and root .. "/standalone" or root)
for i = 1, 4 do
    vim.opt.rtp:append(assert(arg[i]))
end

local function hl(name)
    return vim.api.nvim_get_hl(0, { name = name, link = false })
end

local function sign(name)
    return vim.fn.sign_getdefined(name)[1]
end

vim.o.termguicolors = true
vim.cmd.colorscheme("celour")
assert(not package.loaded.dap)
require("dap")
vim.fn.sign_define("DapBreakpoint", { text = "*" })
require("dapui").setup()
require("nvim-dap-virtual-text").setup()
vim.wait(30)
assert(sign("DapBreakpoint").texthl == "DapBreakpoint")
vim.cmd.colorscheme("default")
assert(sign("DapBreakpoint").texthl == "SignColumn" and vim.trim(sign("DapBreakpoint").text) == "*")
vim.fn.sign_define("DapLogPoint", { text = "!", texthl = "Title" })

for _, key in ipairs({ "corona", "ocean", "iris", "moss", "camellia", "polaris" }) do
    vim.g.celour_variant = key
    for _, mode in ipairs({ "dark", "light" }) do
        vim.o.background = mode
        vim.cmd.colorscheme("celour")
        for _, name in ipairs({ "DapBreakpoint", "DapBreakpointCondition", "DapBreakpointRejected", "DapStopped" }) do
            assert(sign(name).texthl == name and hl(name).fg, name)
        end
        assert(sign("DapLogPoint").texthl == "Title" and sign("DapLogPoint").text:match("^!"))
        assert(hl(sign("DapStopped").linehl).bg == hl("DapStoppedLine").bg)
        assert(hl("DapStoppedLine").bg and not hl("DapStoppedLine").fg)
        assert(hl("DapBreakpoint").fg == hl("AlphaHeader").fg)
        assert(hl("DapBreakpoint").fg ~= hl("DiagnosticError").fg)
        assert(hl("DapBreakpointCondition").fg == hl("Special").fg)
        assert(hl("DapBreakpointRejected").fg == hl("Comment").fg)
        assert(hl("DapLogPoint").fg == hl("DiagnosticInfo").fg)
        assert(hl("DapUIFloatBorder").fg == hl("FloatBorder").fg)
        assert(hl("DapUIStoppedThread").fg == hl("DapStopped").fg)
        assert(hl("DapUIStopNC").bg == hl("WinBarNC").bg)
        assert(hl("DapUIPlayPause").bg == hl("WinBar").bg)
        assert(hl("NvimDapVirtualText").fg ~= hl("NvimDapVirtualTextChanged").fg)
        assert(hl("NvimDapVirtualTextError").fg == hl("DiagnosticError").fg)
        assert(hl("NvimDapVirtualTextInfo").fg == hl("DiagnosticInfo").fg)
    end
end

vim.g.celour_hover_glass = 12
vim.cmd.colorscheme("celour")
vim.api.nvim_set_current_line("count")
local view = require("dap.ui.widgets").hover()
assert(
    vim.wait(300, function()
        return vim.wo[view.win].winblend == 12
    end),
    "DAP hover"
)
view.close()
vim.fn.sign_define("DapStopped", { texthl = "Special" })
vim.cmd.colorscheme("default")
assert(sign("DapStopped").texthl == "Special")
assert(sign("DapBreakpoint").texthl == "SignColumn")
vim.g.celour_integrations = { dap = false }
vim.cmd.colorscheme("celour")
assert(sign("DapBreakpoint").texthl == "SignColumn")

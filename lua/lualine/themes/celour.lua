local p = require("celour").palette()
local function mode(accent)
    return {
        a = { fg = p.bg, bg = accent, gui = "bold" },
        b = { fg = p.fg, bg = p.raised },
        c = { fg = p.subtle, bg = p.panel },
    }
end
return {
    normal = mode(p.menu),
    insert = mode(p.func),
    visual = mode(p.keyword),
    replace = mode(p.bright),
    command = mode(p.subtle),
    terminal = mode(p.fg),
    inactive = mode(p.muted),
}

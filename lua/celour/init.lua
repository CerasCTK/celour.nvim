local config = require("celour.config")
local M = { setup = config.setup }

local function mix(bg, fg, weight)
    local function channel(i)
        local a = tonumber(bg:sub(i, i + 1), 16)
        local b = tonumber(fg:sub(i, i + 1), 16)
        return math.floor(a + (b - a) * weight + 0.5)
    end
    return ("#%02X%02X%02X"):format(channel(2), channel(4), channel(6))
end

function M.gutter(c, git)
    return require("celour.palettes.gutter")(c, git, mix)
end

function M.palette(opts)
    local palettes = require("celour.palettes")
    opts = opts or config.get()
    local key = opts.variant
    if not palettes.profiles[key] then
        key = "corona"
    end
    local mode = vim.o.background
    local c = vim.tbl_extend("force", {}, palettes.get(mode, key))
    local accents = opts.ui_accent
    local choice = type(accents) == "table" and accents[key]
    local color = type(choice) == "table" and choice[mode] or choice
    if type(color) == "string" and color:match("^#%x%x%x%x%x%x$") then
        c.ui_accent = color
        c.cursor_number = color
    end
    local git = c.git
    c.gutter = M.gutter(c, git)
    c.icon_roles = palettes.icon_roles(key)
    c.heading_mid = c.heading_mid or c.func
    c.heading_body = c.heading_body or c.fg
    c.heading_minor = c.heading_minor or c.keyword
    c.heading_last = c.heading_last or c.muted
    c.comment_info = c.comment_info or c.info
    c.inactive_code = c.inactive_code or c.muted
    c.git_deleted = git.deleted
    c.context_number = mix(c.muted, c.panel, 0.12)
    c.completion = mix(c.panel, c.menu, 0.15)
    c.popup = mix(c.bg, c.fg, 0.14)
    -- Keep matched text readable on the selected row in light palettes.
    c.popup_selection = mix(c.popup, c.menu, mode == "light" and 0.12 or 0.16)
    c.code_block = c.code_block or c.cursor_line
    for role, tone in pairs(palettes.annotation_roles(key)) do
        c[role] = c[tone]
    end
    for _, tone in ipairs({ "todo", "error", "warn", "subtle", "hack", "perf", "test" }) do
        c[tone .. "_bg"] = mix(c.bg, c[tone], 0.12)
    end
    if vim.fn.has("nvim-0.13") == 1 then
        c.multi_cursor = mix(c.bg, c.ui_accent, 0.88)
        c.multi_selection = mix(c.bg, c.ui_accent, mode == "dark" and 0.21 or 0.16)
    end
    c.stopped = mix(c.bg, c.ui_accent, 0.13)
    c.float = c.bg
    c.rim = mix(c.border, c.ui_accent, 0.36)
    c.focus = mix(c.panel, c.menu, 0.12)
    c.drop_hover = mix(c.panel, c.menu, 0.17)
    c.add = mix(c.bg, git.added, 0.11)
    c.change = mix(c.bg, git.modified, 0.10)
    c.delete = mix(c.bg, git.deleted, 0.11)
    c.untracked = mix(c.bg, git.untracked, 0.11)
    c.add_word = mix(c.bg, git.added, 0.22)
    c.delete_word = mix(c.bg, git.deleted, 0.22)
    c.change_word = mix(c.bg, git.modified, 0.22)

    -- A hunk already has a tinted background. Standalone word diffs sit on Normal.
    for kind, color in pairs({ Add = git.added, Change = git.modified, Delete = git.deleted }) do
        local base = "GitSigns" .. kind
        c[base .. "Preview"] = mix(c.bg, color, 0.15)
        c[base .. "Inline"] = mix(c.bg, color, mode == "light" and 0.48 or 0.42)
        c[base .. "LnInline"] = mix(c.bg, color, mode == "light" and 0.40 or 0.35)
    end
    return c
end

function M.load(lualine_loader)
    -- Standalone installs and early startup can skip plugin/celour.lua.
    require("celour.command")()
    local opts = config.get()
    local p = M.palette(opts)
    local runtime = require("celour.runtime")
    local state = runtime.start(lualine_loader)
    vim.cmd("highlight clear")
    vim.g.colors_name = "celour"
    local transparent = opts.transparent
    local set_hl = vim.api.nvim_set_hl
    local function paint(names, fg, bg, style, special)
        if transparent and (bg == "bg" or bg == "float") then
            bg = nil
        end
        local spec = { fg = p[fg], bg = p[bg], sp = p[special] }
        for flag in (style or ""):gmatch("%S+") do
            spec[flag] = true
        end
        for name in names:gmatch("%S+") do
            set_hl(0, name, spec)
        end
    end
    local function link(target, names)
        local spec = { link = target }
        for name in names:gmatch("%S+") do
            set_hl(0, name, spec)
        end
    end

    for _, name in ipairs({ "editor", "syntax", "semantic", "git", "diagnostics" }) do
        require("celour.highlights." .. name)(paint, link, p)
    end
    require("celour.integrations")(paint, link, p)
    if opts.on_highlights then
        local overrides = {}
        opts.on_highlights(overrides, p)
        for group, spec in pairs(overrides) do
            set_hl(0, group, spec)
        end
    end
    runtime.attach(state, p, opts)
end

return M

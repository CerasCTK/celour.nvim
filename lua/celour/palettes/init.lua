-- Register a profile here and add its dark/light tables to lua/celour/palettes/<key>.lua.
local profiles = {
    corona = { label = "Nhật Hoa", module = "celour.palettes.corona" },
    ocean = { label = "Hải Mộc", module = "celour.palettes.ocean" },
    iris = { label = "Tử Nguyệt", module = "celour.palettes.iris" },
    moss = { label = "Trầm Mộc", module = "celour.palettes.moss" },
    camellia = { label = "Sơn Trà", module = "celour.palettes.camellia" },
    polaris = { label = "Bắc Đẩu", module = "celour.palettes.polaris" },
}

local M = { profiles = profiles }

-- Resolve these roles against the selected palette's own colors.
local defaults = { todo = "func", hack = "number", perf = "keyword", test = "string" }
local annotations = {
    corona = { todo = "emphasis", hack = "type", perf = "keyword", test = "fg" },
    moss = { todo = "keyword", hack = "number", perf = "func", test = "string" },
    camellia = { todo = "keyword", hack = "number", perf = "string", test = "special" },
    polaris = { todo = "func", hack = "number", perf = "keyword", test = "emphasis" },
}

function M.annotation_roles(key)
    return annotations[key] or defaults
end

local mono = {
    Azure = "fg",
    Blue = "subtle",
    Cyan = "folder",
    Green = "emphasis",
    Grey = "muted",
    Orange = "number",
    Purple = "type",
    Red = "bright",
    Yellow = "accent",
}
local tinted = {
    Azure = "func",
    Blue = "keyword",
    Cyan = "special",
    Green = "string",
    Grey = "muted",
    Orange = "number",
    Purple = "icon_purple",
    Red = "subtle",
    Yellow = "accent",
}

function M.icon_roles(key)
    return (profiles[key] or profiles.corona) == profiles.corona and mono or tinted
end

function M.get(mode, key)
    local source = require((profiles[key] or profiles.corona).module)
    return source[mode]
end

return M

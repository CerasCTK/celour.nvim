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

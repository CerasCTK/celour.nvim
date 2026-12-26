-- Register a profile here and add its dark/light tables to lua/celour/<key>.lua.
local profiles = {
    corona = { label = "Nhật Hoa", module = "celour.corona" },
    ocean = { label = "Hải Mộc", module = "celour.ocean" },
    iris = { label = "Tử Nguyệt", module = "celour.iris" },
    moss = { label = "Trầm Mộc", module = "celour.moss" },
    camellia = { label = "Sơn Trà", module = "celour.camellia" },
    polaris = { label = "Bắc Đẩu", module = "celour.polaris" },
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
    Azure = "icon_azure",
    Blue = "info",
    Cyan = "icon_cyan",
    Green = "hint",
    Grey = "muted",
    Orange = "number",
    Purple = "icon_purple",
    Red = "error",
    Yellow = "warn",
}

function M.icon_roles(key)
    return (profiles[key] or profiles.corona) == profiles.corona and mono or tinted
end

function M.get(mode, key)
    local profile = profiles[key] or profiles.corona
    local colors = require(profile.module)[mode]
    return colors
end

return M

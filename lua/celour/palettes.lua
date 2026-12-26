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

-- Git colors are independent of diagnostic, syntax and terminal colors.
local corona_git = {
    dark = {
        added = "#E6C377",
        modified = "#CFAC72",
        deleted = "#AFAFAF",
        renamed = "#E5E5E5",
        untracked = "#D6C39A",
        ignored = "#969696",
        conflict = "#FFDB89",
    },
    light = {
        added = "#714600",
        modified = "#684E2C",
        deleted = "#535250",
        renamed = "#242320",
        untracked = "#695637",
        ignored = "#5A5957",
        conflict = "#593000",
    },
}

function M.git(mode, key, c)
    if (profiles[key] or profiles.corona) == profiles.corona then
        return corona_git[mode]
    end
    return assert(c.git, "Missing Git palette for " .. key .. " / " .. mode)
end

function M.get(mode, key)
    local profile = profiles[key] or profiles.corona
    local colors = require(profile.module)[mode]
    return colors
end

return M

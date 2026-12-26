-- Register a profile here and add its dark/light tables to lua/celour/<key>.lua.
local profiles = {
    corona = { label = "Nhật Hoa", module = "celour.corona" },
    ocean = { label = "Hải Mộc", module = "celour.ocean" },
    iris = { label = "Tử Nguyệt", module = "celour.iris" },
    moss = { label = "Trầm Mộc", module = "celour.moss" },
}

local M = { profiles = profiles }

function M.get(mode, key)
    local profile = profiles[key] or profiles.corona
    local colors = require(profile.module)[mode]
    return colors
end

return M

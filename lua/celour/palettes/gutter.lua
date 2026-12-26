-- Add 0.05 to relative luminance for contrast comparisons.
local function luminance(hex)
    local function channel(i)
        local v = tonumber(hex:sub(i, i + 1), 16) / 255
        return v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
    end
    return 0.05 + 0.2126 * channel(2) + 0.7152 * channel(4) + 0.0722 * channel(6)
end

local cache = setmetatable({}, { __mode = "k" })
return function(c, git, mix)
    -- The same Git palette is reused by lualine and colorscheme reloads.
    if cache[git] then
        return cache[git]
    end
    local bg, line = luminance(c.bg), luminance(c.cursor_line)
    local function staged(fg)
        -- Fade toward the editor background, including on light themes.
        for amount = 22, 2, -2 do
            local color = mix(fg, c.bg, amount / 100)
            local y = luminance(color)
            if y >= 4.5 * math.max(bg, line) or y <= math.min(bg, line) / 4.5 then
                return color
            end
        end
        return fg
    end
    local combined = mix(git.modified, git.deleted, 0.5)
    local colors = {
        Changedelete = combined,
        StagedAdd = staged(git.added),
        StagedChange = staged(git.modified),
        StagedChangedelete = staged(combined),
        StagedDelete = staged(git.deleted),
        StagedUntracked = staged(git.untracked),
    }
    cache[git] = colors
    return colors
end

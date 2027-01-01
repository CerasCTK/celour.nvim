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
    local dark = luminance(c.fg) > bg
    local surface = dark and math.max(bg, line) or math.min(bg, line)
    local function contrast(color)
        local y = luminance(color)
        return dark and y / surface or surface / y
    end

    -- Find the closest mix that still clears the contrast target.
    local function tone(from, to, target)
        local low, high = 0, 1
        for _ = 1, 7 do
            local mid = (low + high) / 2
            if contrast(mix(from, to, mid)) >= target then
                high = mid
            else
                low = mid
            end
        end
        return mix(from, to, high)
    end

    local colors = {}
    local function pair(kind, fg)
        -- Keep staged signs legible on the cursor line. When fading alone
        -- cannot separate the pair, strengthen only the unstaged gutter.
        local target = math.max(4.55, contrast(fg) / 2.05)
        local staged = tone(c.bg, mix(fg, c.muted, 0.18), target)
        local minimum = 2 * contrast(staged)
        if contrast(fg) < minimum then
            fg = tone(fg, dark and "#FFFFFF" or "#000000", minimum)
        end
        colors[kind] = fg
        colors["Staged" .. kind] = staged
    end

    pair("Add", git.added)
    pair("Change", git.modified)
    pair("Changedelete", mix(git.modified, git.deleted, 0.5))
    pair("Delete", git.deleted)
    pair("Untracked", git.untracked)
    cache[git] = colors
    return colors
end

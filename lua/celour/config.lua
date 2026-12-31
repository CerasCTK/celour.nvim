---@alias CelourVariant "corona"|"ocean"|"iris"|"moss"|"camellia"|"polaris"

---@class CelourGlass
---@field default? number|boolean
---@field hover? number|boolean
---@field completion? number|boolean
---@field documentation? number|boolean
---@field telescope? number|boolean
---@field dropbar? number|boolean
---@field noice? number|boolean
---@field noice_mini? number|boolean
---@field dap? number|boolean

---@class CelourIntegrations
---@field windows? boolean
---@field window_picker? boolean
---@field numb? boolean
---@field bufferline? boolean
---@field dap? boolean
---@field gitcommit? boolean
---@field dropbar_cursor? boolean
---@field null_macro? boolean

---@class CelourOptions
---@field variant? CelourVariant
---@field transparent? boolean
---@field glass? boolean|number|CelourGlass
---@field integrations? CelourIntegrations
---@field ui_accent? table<string, string|table<string, string>>
---@field on_highlights? fun(overrides: table<string, vim.api.keyset.highlight>, colors: table)

local M = { options = {} }

---@param opts? CelourOptions
function M.setup(opts)
    assert(opts == nil or type(opts) == "table", "Celour setup expects a table")
    M.options = vim.deepcopy(opts or {})
end

-- Change the option that owns the palette, including in a standalone reload.
function M.select(name)
    local global = vim.g.celour
    if M.options.variant then
        M.options.variant = name
    elseif type(global) == "table" and global.variant then
        global.variant = name
        vim.g.celour = global
    else
        vim.g.celour_variant = name
    end
end

local function level(value, fallback)
    if value == nil or value == true then
        return fallback
    end
    if value == false then
        return false
    end
    assert(type(value) == "number", "Celour glass levels must be numbers or booleans")
    return math.max(0, math.min(100, math.floor(value)))
end

local function glass(value)
    if value == false then
        return false
    end
    local settings = type(value) == "table" and value or { default = value }
    local default = level(settings.default, 8)
    local result = { default = default }
    for _, name in ipairs({ "hover", "completion", "documentation", "telescope", "dropbar", "noice", "dap" }) do
        result[name] = level(settings[name], default)
    end
    result.noice_mini = settings.noice_mini ~= nil and level(settings.noice_mini, default)
    return result
end

function M.get()
    local integrations = vim.g.celour_integrations or {}
    local old = integrations.glass
    if old == nil then
        old = vim.g.celour_glass
    end
    -- Zero used to disable Glass. In the new API zero requests an opaque window.
    local legacy = {
        variant = vim.g.celour_variant or "corona",
        transparent = vim.g.celour_transparent == true,
        ui_accent = vim.g.celour_ui_accent or {},
        integrations = integrations,
        glass = { default = tonumber(old), hover = tonumber(vim.g.celour_hover_glass) },
    }
    if old == false or (tonumber(old) or 8) < 1 then
        legacy.glass = false
    end
    local opts = vim.tbl_deep_extend("force", legacy, vim.g.celour or {}, M.options)
    assert(type(opts.integrations) == "table", "Celour integrations must be a table")
    assert(type(opts.transparent) == "boolean", "Celour transparent must be a boolean")
    assert(
        opts.on_highlights == nil or type(opts.on_highlights) == "function",
        "Celour on_highlights must be a function"
    )
    opts.glass = glass(opts.glass)
    return opts
end

return M

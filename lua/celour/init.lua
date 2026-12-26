local palettes = require("celour.palettes")
local plugins = require("celour.plugins")
local M = {}

local function mix(bg, fg, weight)
    local function channel(i)
        local a = tonumber(bg:sub(i, i + 1), 16)
        local b = tonumber(fg:sub(i, i + 1), 16)
        return math.floor(a + (b - a) * weight + 0.5)
    end
    return ("#%02X%02X%02X"):format(channel(2), channel(4), channel(6))
end

function M.palette()
    local mode, key = vim.o.background, vim.g.celour_variant
    local c = vim.tbl_extend("force", {}, palettes.get(mode, key))
    local git = palettes.git(mode, key, c)
    c.git = git
    c.git_deleted = git.deleted
    c.completion = mix(c.panel, c.menu, 0.15)
    c.float = mix(c.panel, c.func, 0.045)
    c.rim = mix(c.border, c.func, 0.32)
    c.focus = mix(c.panel, c.menu, 0.12)
    c.drop_hover = mix(c.panel, c.menu, 0.17)
    c.add = mix(c.bg, git.added, 0.11)
    c.change = mix(c.bg, git.modified, 0.10)
    c.delete = mix(c.bg, git.deleted, 0.11)
    c.change_word = mix(c.bg, git.modified, 0.22)
    return c
end

-- Window-local translucency. Plugins finish configuring windows after WinNew.
local function setup_glass()
    local value = vim.g.celour_glass
    local amount = (value == nil or value == true) and 8 or tonumber(value)
    amount = math.max(0, math.min(100, math.floor(amount or 0)))
    local api = vim.api
    local group = api.nvim_create_augroup("CelourGlass", { clear = true })
    local previous, active = {}, true
    local function apply(win)
        if not active or not api.nvim_win_is_valid(win) then
            return
        end
        if api.nvim_win_get_config(win).relative == "" then
            return
        end
        local opts = { win = win, scope = "local" }
        local hl = api.nvim_get_option_value("winhighlight", opts)
        local blend
        if hl:find("BlinkCmp", 1, true) then
            -- Keep the editor text behind completion and documentation hidden.
            blend = 0
        elseif
            hl:find("SnacksPicker", 1, true)
            or hl:find("SnacksNormal", 1, true)
            or vim.w[win].lsp_floating_bufnr
        then
            blend = amount
        else
            return
        end
        local current = api.nvim_get_option_value("winblend", opts)
        if current == blend then
            return
        end
        previous[win] = { original = current, applied = blend }
        api.nvim_set_option_value("winblend", blend, opts)
    end

    api.nvim_create_autocmd("WinNew", {
        group = group,
        callback = function()
            -- Big letters have no filetype or dedicated highlights. Only style floats
            -- opened directly by this renderer, before the picker waits for input.
            local hint = package.loaded["window-picker.hints.floating-big-letter-hint"]
            if type(hint) == "table" then
                local caller = debug.getinfo(3, "f")
                if caller and caller.func == hint._show_letter_in_window then
                    -- WinNew runs before the scratch buffer receives its window defaults.
                    api.nvim_set_option_value(
                        "winhighlight",
                        "Normal:CelourPickerLetter,NormalFloat:CelourPickerLetter,FloatBorder:CelourPickerBorder",
                        { win = 0 }
                    )
                    return
                end
            end
            if amount > 0 then
                local win = api.nvim_get_current_win()
                vim.schedule(function()
                    apply(win)
                end)
            end
        end,
    })
    if amount > 0 then
        api.nvim_create_autocmd("WinClosed", {
            group = group,
            callback = function(ev)
                previous[tonumber(ev.match)] = nil
            end,
        })
    end
    api.nvim_create_autocmd("ColorSchemePre", {
        group = group,
        once = true,
        callback = function()
            active = false
            for win, state in pairs(previous) do
                if api.nvim_win_is_valid(win) and vim.wo[win].winblend == state.applied then
                    api.nvim_set_option_value("winblend", state.original, { win = win, scope = "local" })
                end
            end
            api.nvim_clear_autocmds({ group = group })
        end,
    })
    -- Only scan existing windows on a reload or late activation.
    if amount > 0 and (vim.v.vim_did_enter == 1 or vim.fn.winnr("$") > 1) then
        for _, win in ipairs(api.nvim_list_wins()) do
            apply(win)
        end
    end
end

-- Git's limit is measured in screen columns, including tabs and wide characters.
-- Tree-sitter can mark the whole subject as a heading, so add a window-local
-- prefix match. Vim's regexp engine updates it as the user types.
local function setup_commit()
    local api = vim.api
    local group = api.nvim_create_augroup("CelourCommit", { clear = true })
    local limit = math.floor(tonumber(vim.g.gitcommit_summary_length) or 50)
    if limit == 0 then
        return
    end
    local prefix = limit < 0 and [[.\+]] or ([[\%(\%<]] .. (limit + 1) .. [[v.\)\+]])
    local pattern = [[^\%1l\%([#;]\)\@!]] .. prefix
    local windows = {}
    local function clear(win)
        local id = windows[win]
        windows[win] = nil
        if id and api.nvim_win_is_valid(win) then
            pcall(vim.fn.matchdelete, id, win)
        end
    end
    local watching = false
    local function attach(buf)
        if vim.bo[buf].filetype ~= "gitcommit" then
            return
        end
        -- BufWinLeave only fires for the last view of a buffer.
        if not watching then
            watching = true
            api.nvim_create_autocmd("BufWinEnter", {
                group = group,
                callback = function(ev)
                    local win = api.nvim_get_current_win()
                    if windows[win] and vim.bo[ev.buf].filetype ~= "gitcommit" then
                        clear(win)
                    end
                end,
            })
            api.nvim_create_autocmd("WinClosed", {
                group = group,
                callback = function(ev)
                    windows[tonumber(ev.match)] = nil
                end,
            })
        end
        api.nvim_clear_autocmds({ group = group, buffer = buf })
        local function show(win)
            if not windows[win] then
                windows[win] = vim.fn.matchadd("gitcommitSummary", pattern, -1, -1, { window = win })
            end
        end
        api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, {
            group = group,
            buffer = buf,
            callback = function()
                show(api.nvim_get_current_win())
            end,
        })
        api.nvim_create_autocmd("BufWinLeave", {
            group = group,
            buffer = buf,
            callback = function()
                clear(api.nvim_get_current_win())
            end,
        })
        api.nvim_create_autocmd("FileType", {
            group = group,
            buffer = buf,
            callback = function()
                if vim.bo[buf].filetype == "gitcommit" then
                    return
                end
                for _, win in ipairs(vim.fn.win_findbuf(buf)) do
                    clear(win)
                end
                api.nvim_clear_autocmds({ group = group, buffer = buf })
            end,
        })
        for _, win in ipairs(vim.fn.win_findbuf(buf)) do
            show(win)
        end
    end
    api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "gitcommit",
        callback = function(ev)
            attach(ev.buf)
        end,
    })
    api.nvim_create_autocmd("ColorSchemePre", {
        group = group,
        once = true,
        callback = function()
            for win in pairs(windows) do
                clear(win)
            end
            api.nvim_clear_autocmds({ group = group })
        end,
    })
    if vim.v.vim_did_enter == 1 then
        for _, buf in ipairs(api.nvim_list_bufs()) do
            if api.nvim_buf_is_loaded(buf) then
                attach(buf)
            end
        end
    elseif vim.bo.filetype == "gitcommit" then
        attach(api.nvim_get_current_buf())
    end
end

function M.load()
    local p = M.palette()
    vim.cmd("highlight clear")
    vim.g.colors_name = "celour"
    local set_hl = vim.api.nvim_set_hl
    local function paint(names, fg, bg, style, special)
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

    paint("Normal", "fg", "bg")
    link("Normal", "NormalNC SignColumn")
    paint("NormalFloat", "fg", "float")
    paint("FloatBorder", "rim", "float")
    paint("FloatTitle", "accent", "float", "bold")
    paint("FloatFooter", "subtle", "float")
    paint("Pmenu", "fg", "panel")
    paint("Cursor lCursor TermCursor", "bg", "bright")
    paint("CursorLine CursorColumn ColorColumn", nil, "cursor_line")
    paint("LineNr FoldColumn", "muted")
    link("LineNr", "LineNrAbove LineNrBelow")
    paint("CursorLineNr", "cursor_number", nil, "bold")
    paint("NonText Whitespace EndOfBuffer WinSeparator", "guide")
    paint("SpecialKey", "muted")
    paint("Folded StatusLineNC TabLine WinBarNC", "muted", "panel")
    paint("StatusLine WinBar", "fg", "statusline")

    -- Statusline
    paint("StatusModeNormal", "bg", "accent", "bold")
    paint("StatusModeInsert", "bg", "hint", "bold")
    paint("StatusModeVisual", "bg", "keyword", "bold")
    paint("StatusModeReplace", "bg", "error", "bold")
    paint("StatusModeCommand", "bg", "info", "bold")
    paint("StatusModeTerminal", "bg", "special", "bold")

    paint("StatusFile", "bright", "statusline", "bold")
    paint("StatusPath", "muted", "statusline")
    paint("StatusModified", "accent", "statusline", "bold")
    paint("StatusInfo", "subtle", "statusline")
    paint("StatusPosition", "bright", "raised", "bold")

    paint("StatusDiagnosticError", "error", "statusline")
    paint("StatusDiagnosticWarn", "warn", "statusline")
    paint("StatusDiagnosticInfo", "info", "statusline")
    paint("StatusDiagnosticHint", "hint", "statusline")

    paint("TabLineFill MsgSeparator", "subtle", "panel")
    paint("TabLineSel", "bright", "bg", "bold")
    paint("TabLineVisible", "fg", "panel")
    paint("TabLineSeparator", "guide", "panel")
    paint("TabLineAccent", "accent", "panel")
    paint("TabLineAccentSel", "accent", "bg")
    paint("Visual VisualNOS QuickFixLine", "bright", "selection")
    paint("Search Substitute", "bg", "emphasis")
    paint("CurSearch IncSearch", "bg", "accent", "bold")
    paint("PmenuSel WildMenu", "bg", "menu", "bold")
    paint("PmenuSbar", nil, "raised")
    paint("PmenuThumb", nil, "border")
    paint("PmenuMatch", "accent", nil, "bold")
    paint("PmenuMatchSel", "bg", "menu", "bold")
    link("Pmenu", "PmenuKind PmenuExtra")
    link("PmenuSel", "PmenuKindSel PmenuExtraSel")
    paint("MatchParen", "bright", "selection", "bold")
    paint("Directory", "folder", nil, "bold")
    paint("Title Question MoreMsg ModeMsg", "bright", nil, "bold")
    paint("Underlined", "fg", nil, "underline")
    paint("Conceal", "muted")
    paint("Comment", "muted", nil, "italic")
    paint("Identifier Operator", "fg")
    paint("Delimiter", "delimiter")
    paint("Statement Keyword", "keyword", nil, "bold")
    paint("Function", "func", nil, "bold")
    paint("Type", "type")
    paint("String", "string")
    paint("Constant", "accent")
    paint("Number", "number")
    paint("Special", "special")
    paint("PreProc", "subtle")
    paint("Todo", "bg", "fg", "bold")
    link("Statement", "Conditional Repeat Label Exception")
    link("Type", "Typedef Structure StorageClass")
    link("PreProc", "Include Define PreCondit")
    link("Special", "Tag Debug SpecialChar")
    link("Identifier", "Character")
    link("Number", "Boolean Float")
    link("Identifier", "@variable @variable.member @property @attribute @tag.attribute @markup.raw")
    link("Type", "@type @type.builtin @module @constructor @tag")
    link("Function", "@function @function.method @function.call @function.method.call @function.builtin")
    link("Keyword", "@keyword @variable.builtin")
    link("Delimiter", "@punctuation @punctuation.special @tag.delimiter @markup.list")
    link("String", "@string @string.special.path")
    link("Constant", "Macro @constant @constant.macro @function.macro")
    link("Number", "@constant.builtin @number @number.float @boolean @lsp.type.number")
    link(
        "SpecialChar",
        "@string.escape @character.special @string.regexp @string.regex @string.special @string.special.symbol"
    )
    link("Comment", "@comment @comment.documentation @markup.quote")
    link("Title", "@markup.heading @markup.strong")
    for level = 1, 6 do
        link("Title", "@markup.heading." .. level)
    end
    link("Underlined", "@markup.link @markup.link.url")
    paint("@markup.italic", "fg", nil, "italic")
    paint("@markup.strikethrough @lsp.mod.deprecated", nil, nil, "strikethrough")
    link(
        "Type",
        "@lsp.type.class @lsp.type.struct @lsp.type.type @lsp.type.namespace @lsp.type.enum @lsp.type.interface @lsp.type.typeParameter"
    )
    link("Function", "@lsp.type.function @lsp.type.method")
    link("Identifier", "@lsp.type.variable @lsp.type.property")
    link(
        "Constant",
        "@lsp.type.enumMember @lsp.type.macro @lsp.typemod.variable.readonly @lsp.typemod.property.readonly"
    )
    link("Keyword", "@lsp.type.keyword @lsp.type.modifier")
    link("String", "@lsp.type.string")
    link("Comment", "@lsp.type.comment")
    link("Operator", "@operator @lsp.type.operator")
    link("Special", "@lsp.type.regexp @lsp.type.decorator")
    -- Lua table braces also receive the constructor capture.
    link("Delimiter", "@punctuation.bracket @punctuation.delimiter @constructor.lua")
    link("Identifier", "@character @variable.parameter @variable.parameter.builtin @lsp.type.parameter")
    link("SpecialChar", "luaEscape cSpecial pythonEscape javaScriptSpecial")
    paint("LspInlayHint LspCodeLens", "muted", "panel")
    paint("LspReferenceRead LspReferenceText LspReferenceTarget", nil, "raised")
    paint("LspReferenceWrite", nil, "raised", "underline")
    link("MatchParen", "LspSignatureActiveParameter SnippetTabstop")
    paint("gitcommitSummary", "bright", nil, "bold")
    paint("gitcommitOverflow", "subtle")
    link("Identifier", "gitcommitFirstLine @markup.heading.gitcommit")
    paint("DiffAdd", nil, "add")
    paint("DiffDelete", "git_deleted", "delete")
    paint("DiffChange", nil, "change")
    paint("DiffText", "bright", "change_word", "bold")
    link("DiffText", "DiffTextAdd")
    for role, color in pairs(p.git) do
        local status = role:gsub("^%l", string.upper)
        local spec = { fg = color }
        if status == "Conflict" then
            spec.bold = true
        end
        set_hl(0, "CelourGit" .. status, spec)
    end
    link("CelourGitAdded", "Added diffAdded")
    link("CelourGitDeleted", "Removed diffRemoved")
    link("CelourGitModified", "Changed diffChanged")
    for kind, tone in pairs({ Error = "error", Warn = "warn", Info = "info", Hint = "muted", Ok = "subtle" }) do
        local base = "Diagnostic" .. kind
        paint(base, tone, nil, kind == "Error" and "bold" or nil)
        paint("DiagnosticUnderline" .. kind, nil, nil, "undercurl", tone)
        paint("DiagnosticVirtualText" .. kind, tone, "panel")
        link(base, "DiagnosticSign" .. kind .. " DiagnosticFloating" .. kind .. " DiagnosticVirtualLines" .. kind)
    end
    link("DiagnosticError", "Error ErrorMsg @comment.error")
    link("DiagnosticWarn", "WarningMsg @comment.warning")
    link("Todo", "@comment.todo @comment.note")
    for name, tone in pairs({ Bad = "error", Cap = "warn", Rare = "info", Local = "subtle" }) do
        paint("Spell" .. name, nil, nil, "undercurl", tone)
    end
    package.loaded["lualine.themes.celour"] = nil
    plugins(paint, link, p, palettes.icon_roles(vim.g.celour_variant))
    set_hl(0, "CelourDropbarCursor", { bg = p.drop_hover, blend = 100 })
    setup_commit()
    setup_glass()
    for i, color in ipairs(p.terminal) do
        vim.g["terminal_color_" .. (i - 1)] = color
    end
end

return M

-- The C parser gives NULL and nullptr the same capture. Match only a null
-- syntax node so comments and strings keep their normal highlighting.
return function(state)
    local api = vim.api
    local ns = api.nvim_create_namespace("CelourNull")
    local queries = {}
    local function draw(_, _, buf, top, bottom)
        local module = package.loaded["vim.treesitter.highlighter"]
        local highlighter = module and module.active[buf]
        local lang = highlighter and highlighter.tree:lang()
        if lang ~= "cpp" and lang ~= "c" then
            return false
        end
        local tree = highlighter.tree:trees()[1]
        if not tree then
            return false
        end
        if queries[lang] == nil then
            local ok, query = pcall(vim.treesitter.query.parse, lang, '((null) @macro (#eq? @macro "NULL"))')
            queries[lang] = ok and query or false
        end
        local query = queries[lang]
        if query then
            for _, node in query:iter_captures(tree:root(), buf, top, bottom + 1) do
                local row, col, _, last = node:range()
                api.nvim_buf_set_extmark(buf, ns, row, col, {
                    end_col = last,
                    hl_group = "Macro",
                    priority = (vim.hl or vim.highlight).priorities.treesitter + 1,
                    ephemeral = true,
                })
            end
        end
        return false
    end

    api.nvim_set_decoration_provider(ns, { on_win = draw })
    state:on_stop(function()
        api.nvim_set_decoration_provider(ns, {})
    end)
end

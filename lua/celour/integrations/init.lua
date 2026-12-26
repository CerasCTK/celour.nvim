local plugins = {
    "blink",
    "bufferline",
    "dropbar",
    "indent",
    "mini_icons",
    "navic",
    "neo_tree",
    "noice",
    "notify",
    "snacks",
    "treesitter_context",
    "window_picker",
    "extras",
}

return function(paint, link, p)
    for _, name in ipairs(plugins) do
        require("celour.integrations." .. name)(paint, link, p)
    end
end

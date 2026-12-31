# Celour

I started Celour because I wanted a black Neovim theme with just a little gold. In **Corona**, most of the code is silver. I saved the gold for constants, macros and enum members so I could pick them out in a long function.

There are now six palettes. Each has a dark and a light version, and its own colors for Git changes.

[Install](#install) · [Palettes](#palettes) · [Switching themes](#switching-themes) · [Settings](#settings) · [Plugin support](#plugin-support) · [Troubleshooting](#troubleshooting) · [Development](#development)

## Install

Celour runs on its own. I test it on Neovim 0.12 with true color enabled. Pick one of the installation methods below, then load the theme with `:colorscheme celour`.

### vim.pack

On Neovim 0.12 or later, put the following in `init.lua`.

```lua
vim.pack.add({ "https://github.com/CerasCTK/celour.nvim" })

vim.opt.termguicolors = true
vim.cmd.colorscheme("celour")
```

If you already have a [`vim.pack.add`](https://neovim.io/doc/user/pack/#vim.pack.add()) list, add the URL there and load Celour after the call.

<details>
<summary><strong>lazy.nvim</strong></summary>

Add this table to your plugin list. A high [priority](https://lazy.folke.io/spec) loads Celour before other startup plugins.

```lua
{
    "CerasCTK/celour.nvim",
    lazy = false,
    priority = 1000,
    config = function()
        vim.opt.termguicolors = true
        vim.cmd.colorscheme("celour")
    end,
}
```

</details>

<details>
<summary><strong>mini.deps</strong></summary>

Place this after [`require("mini.deps").setup()`](https://nvim-mini.org/mini.nvim/doc/mini-deps.html). If you split startup into `now` and `later`, put Celour in `now`.

```lua
MiniDeps.add("CerasCTK/celour.nvim", { bang = true })

vim.opt.termguicolors = true
vim.cmd.colorscheme("celour")
```

</details>

<details>
<summary><strong>One file, no plugin manager</strong></summary>

1. Open [standalone/colors/celour.lua](standalone/colors/celour.lua) on GitHub and click **Download raw file**.
2. Run `:echo stdpath('config')` in Neovim. Create a `colors` directory there if needed.
3. Save the downloaded file as `colors/celour.lua` inside that config directory.
4. Add these lines to `init.lua`.

```lua
vim.opt.termguicolors = true
vim.cmd.colorscheme("celour")
```

For custom settings, assign [`vim.g.celour`](#settings) before the colorscheme line. The standalone file includes all six palettes, both backgrounds and the plugin integrations. Replace it to update. The much smaller [colors/celour.lua](colors/celour.lua) at the root of this repo is the loader for a full checkout.

</details>

<details>
<summary><strong>Local checkout</strong></summary>

Clone the repository wherever you keep your projects.

```sh
git clone https://github.com/CerasCTK/celour.nvim.git
```

Point Neovim at the repository root. The example assumes you cloned it under `~/src`.

```lua
vim.opt.runtimepath:prepend(vim.fn.expand("~/src/celour.nvim"))
vim.opt.termguicolors = true
vim.cmd.colorscheme("celour")
```

Restart Neovim to pick up edits, or use [live reload](#live-reload) while you work.

</details>

## Palettes

| Name | `variant` | What to expect |
| --- | --- | --- |
| Nhật Hoa · Corona | `corona` | Near-black, silver and champagne gold. The default. |
| Hải Mộc · Ocean | `ocean` | Sunlit shallows by day, deep ocean blues with a turquoise glow by night. |
| Tử Nguyệt · Iris | `iris` | Violet shadows, lavender functions and orchid constants. |
| Trầm Mộc · Moss | `moss` | Deep forest greens at night, fresh leaves and a shaft of morning light on the cursor line by day. |
| Sơn Trà · Camellia | `camellia` | Raspberry constants, peach functions and soft teal strings. |
| Bắc Đẩu · Polaris | `polaris` | Silver stars against deep blue at night, clear skies and a peach horizon at dawn. |

On Neovim 0.13, secondary cursors use the palette’s accent and their Visual selections get a softer tint. Try `VjjQ` followed by `viw` on three lines of text. Celour leaves the primary cursor and your mappings alone. Terminals that draw their own secondary cursors may use a different color.

## Switching themes

Try `:Celour ocean`. If you forget a name, type `:Celour ` and press **Tab**. Type a few letters first to narrow the list. For example, `:Celour c<Tab>` matches `camellia` and `corona`.

| Command | What it does |
| --- | --- |
| `:Celour iris` | Switch to Iris and keep the current background |
| `:Celour` | Reload the last Celour palette, even after switching away |
| `:set background=light` | Use the light version |
| `:set background=dark` | Use the dark version |
| `:colorscheme default` | Return to Neovim’s default theme |

The plugin registers `:Celour` when it loads. With the standalone file, run `:colorscheme celour` once per session to register it. If your config already does that at startup, you’re all set.

If you copied the old `nvim_create_user_command("Celour", ...)` example into your config, remove it and restart Neovim. Celour leaves existing commands alone.

To keep Ocean light on startup, put these lines where your installation snippet loads Celour. With lazy.nvim, put them inside `config`.

```lua
require("celour").setup({ variant = "ocean" })
vim.opt.background = "light"
vim.cmd.colorscheme("celour")
```

For standalone, replace the first line with `vim.g.celour = { variant = "ocean" }`. An unset or unknown variant falls back to `corona`. If you manage the background elsewhere, leave out the `vim.opt.background` line.

## Settings

The plugin works without `setup()`. If you want to change a few things, call it once after your plugin manager adds Celour to the runtime path and before you load the colorscheme.

```lua
require("celour").setup({
    variant = "corona",
    glass = { default = 8, hover = 4 },
})
vim.cmd.colorscheme("celour")
```

With the **standalone file**, put the same settings in `vim.g.celour` instead. The single file doesn't install a Lua module.

```lua
vim.g.celour = {
    variant = "corona",
    glass = { default = 8, hover = 4 },
}
vim.cmd.colorscheme("celour")
```

Calling `setup()` replaces your previous setup table. It won't switch themes. If Celour is already active, run `:Celour` to apply the new settings. The examples below show fields you can put in that same table.

### Floating windows

I keep Glass at 8 for most popups. For long documentation, a lower value makes the text behind the window less distracting.

```lua
glass = {
    default = 8,
    hover = 4,
    documentation = 4,
    telescope = false,
},
```

- Omit a field or set it to `true` to use the default. A number from `0` to `100` sets Neovim's `winblend`. Zero means opaque.
- Use `false` to leave a plugin's own setting alone. Use `glass = false` to turn off all Glass adjustments.
- Set `transparent = true` at the top level to let the terminal background show through the editor and standard floats. This is independent of Glass. For blur behind the terminal, use your terminal or compositor.

| Glass field | Windows |
| --- | --- |
| `default` | Other supported popups. Defaults to 8. |
| `hover` | LSP and nvim-dap hovers |
| `completion` | Blink completion menu |
| `documentation` | Blink documentation and signature help |
| `telescope` | Telescope prompts, results and previews |
| `dropbar` | Dropbar menus |
| `dap` | Other nvim-dap and DAP UI floats |
| `noice` | Noice popups except the command line and mini messages |
| `noice_mini` | Mini messages. Noice controls these unless you set this field explicitly. |

### Interface colors

The dashboard, popup titles, active tab underline and completion matches follow each palette’s UI accent. You can change it without changing constants or Git colors.

```lua
ui_accent = {
    ocean = { dark = "#87D7F6", light = "#005980" },
    camellia = "#A85970",
},
```

A single hex color applies to both backgrounds. Leave out a palette or background to keep its original color.

For individual highlights, the plugin also accepts a Lua callback in `setup()`. It receives an empty table for your overrides and the current palette each time Celour loads.

```lua
on_highlights = function(hl, colors)
    hl.Comment = { fg = colors.muted, italic = false }
end,
```

### Existing configurations

You can keep your current settings. Celour reads `setup()` first, then `vim.g.celour`, then the older globals for any missing fields. The standalone file starts with `vim.g.celour`.

| Older setting | New field |
| --- | --- |
| `vim.g.celour_variant` | `variant` |
| `vim.g.celour_transparent` | `transparent` |
| `vim.g.celour_glass` or `vim.g.celour_integrations.glass` | `glass.default` |
| `vim.g.celour_hover_glass` | `glass.hover` |
| `vim.g.celour_ui_accent` | `ui_accent` |
| `vim.g.celour_integrations` | `integrations` |

The old `vim.g.celour_glass = 0` still disables Glass. When migrating, use `glass = false` for the same behavior.

### Optional behavior

I like a thin cursor in Dropbar menus and a bold subject line when writing a commit. If you prefer to manage either yourself, turn off just that part.

```lua
integrations = {
    dropbar_cursor = false,
    gitcommit = false,
},
```

All switches below default to `true`. They control behavior independently of the highlight groups.

| Switch | What Celour does when enabled |
| --- | --- |
| `dap` | Colors nvim-dap signs that use `SignColumn`. Keeps custom icons and highlight groups. |
| `null_macro` | Uses the active C or C++ Tree-sitter parser to color `NULL` as a macro before the language server starts. |
| `gitcommit` | Bolds the first 50 display columns of a commit subject. Honors `vim.g.gitcommit_summary_length`. |
| `bufferline` | Matches slanted separators to the tab strip and carries the active underline across the edges. |
| `dropbar_cursor` | Uses a thin cursor while a Dropbar menu has focus. |
| `windows` | Enables window adjustments, including Glass, Numb and Window Picker. |
| `numb` | Styles the target line and number in floating previews reported by `NumbPeek`. |
| `window_picker` | Colors the letters and borders for `hint = "floating-big-letter"`. |

Switching to another colorscheme removes Celour’s event handlers and restores the temporary settings it manages. You can try this with `:colorscheme default`.

## Plugin support

Celour defines highlights ahead of time. You can install a supported plugin later without changing your theme configuration.

| Area | Plugins |
| --- | --- |
| Completion and messages | blink.cmp, nvim-cmp, Noice, nvim-notify |
| Navigation and windows | [bookmarks.nvim](https://github.com/tomasky/bookmarks.nvim), Leap, Dropbar, nvim-navic, nvim-treesitter-context, numb.nvim, nvim-window-picker |
| Files and search | Neo-tree, Snacks, Telescope, grug-far.nvim, Oil, mini.files, mini.pick |
| Bars and icons | lualine, bufferline.nvim, mini.icons, mini.statusline, mini.tabline |
| Debugging | nvim-dap, nvim-dap-ui, nvim-dap-virtual-text |
| Git and indentation | Gitsigns, statuscol.nvim, mini.diff, Diffview, indent-blankline.nvim, mini.indentscope |
| Dashboards | Alpha, Snacks, mini.starter |

You can look up the individual groups in the [integration modules](lua/celour/integrations).

- **lualine** picks up [Celour’s theme](lua/lualine/themes/celour.lua) with `options.theme = "auto"`. This also lets it follow you when you switch colorschemes.
- **bookmarks.nvim** uses the palette’s UI accent for plain bookmarks and its string color for annotations. To highlight line numbers, tint lines or show notes at the end of a line, enable `numhl`, `linehl` or `virt_text` in the plugin’s setup.
- **Leap** uses `CurSearch` for labels and `Search` for matches. Leap handles dimmed labels and leaves the backdrop off unless you enable it.
- **Bufferline** keeps your custom highlights. Celour skips the slanted tab adjustments if you supply a highlights table or set `themable = false`.
- **Gitsigns** uses softer colors for staged changes. A line with both changes and deletions gets a shade between the two. Choose the symbols in Gitsigns.
- **Tree-sitter Context** sits between the winbar and the editor in brightness. The thin line below the last pinned row marks where scrolling text begins.

### Syntax and semantic tokens

One thing that bothered me was watching half a file change color as soon as the language server started. Celour lets the underlying syntax highlight show through for variables, properties, parameters, operators, strings, comments and decorators.

Markdown headings start with the brightest text on dark backgrounds and the darkest on light backgrounds. H3 uses the function color except in Corona, where it stays neutral. H5 and H6 usually follow keywords and comments. Corona uses neutral shades where those colors lean warm. Checked boxes are bold, and link labels have a different color from URLs. With render-markdown.nvim, the line background is strongest at H1 and fades toward the editor background at H6. To adjust it, edit the six colors in the palette’s `heading_bg` list in H1–H6 order.

Documentation comments use italics and docstrings use upright text. Each has its own color when Tree-sitter or the language server identifies it as documentation.

When a Tree-sitter query marks NOTE, INFO or HINT in a comment, Celour highlights the tag in bold without a background. TODO has a faint tint and a separate color from constants. Corona keeps routine tags neutral and reserves red and amber for fixes and warnings. With todo-comments.nvim, each keyword has a tinted background and matches its sign and text color. The plugin decides which keywords to highlight and treats INFO as an alias for NOTE by default.

In C and C++, clangd marks inactive preprocessor branches as comment tokens. Celour dims those lines without adding italics. If a branch looks unexpectedly dim, check which macros your build defines.

A `readonly` modifier alone won’t change the color of a local variable. A name Tree-sitter already recognizes as a constant keeps its color. Enum members and macros still get the accent. The exact result depends on the language server and the parser. Run `:Inspect` over a token to see what Neovim received.

## Troubleshooting

**Neovim can’t find Celour.** Run the following command to see which copies Neovim can load.

```vim
:lua print(vim.inspect(vim.api.nvim_get_runtime_file("colors/celour.lua", true)))
```

An empty list means Celour is missing from your runtime path. If you see both a standalone copy and a plugin checkout, keep one installation. An old standalone file can hide a newer plugin version.

**The wrong palette loads.** Check `:echo g:colors_name` and `:verbose set background?`. Review the `variant` field in your setup table or `vim.g.celour`. Use the lowercase key from the table above. A later colorscheme command can override your choice.

**One highlight looks wrong.** Start with `:Inspect` on the text, then check the group with a command such as `:verbose highlight WinBar`. For terminal colors, check `:set termguicolors?` and make sure your terminal supports true color.

## Development

To try the checkout in isolation, run this from the repository root.

```sh
nvim --clean -n -i NONE --cmd "set runtimepath^=." --cmd "set termguicolors background=dark" --cmd "colorscheme celour" lua/celour/init.lua
```

### Live reload

While editing Celour, use this in place of your regular installation snippet. Point it at a checkout you trust. Saving Lua files there can execute code in your running Neovim session.

```lua
vim.opt.termguicolors = true
dofile(vim.fn.expand("~/src/celour.nvim/live.lua"))
```

[The watcher](live.lua) reloads Celour only while it’s active. If you switch themes, saving a file won’t switch you back. Run `:lua require("celour.live").stop()` to stop watching for this session. Remove the `dofile` line to disable it on startup.

### Edit a palette

Use [ocean.lua](lua/celour/palettes/ocean.lua) as a template and register the new module in [palettes/init.lua](lua/celour/palettes/init.lua). Each mode has its own Git colors and a separate `comment_hint`. Annotation tags use the new palette’s function, number, keyword and string colors by default. Override their roles in `palettes/init.lua` if needed. Use `ui_accent` for dashboard headers, tabs, prompts and popup titles. The separate `accent` color is for constants in code.

Shared editor groups live in [highlights](lua/celour/highlights). Plugin colors live in [integrations](lua/celour/integrations). Code that changes temporary editor settings belongs in [runtime](lua/celour/runtime) and registers cleanup through `state:on_stop()`.

### Build and test

Run these commands from the repository root to rebuild the [standalone file](standalone/colors/celour.lua) and run the core tests.

```sh
nvim --clean -n -i NONE --headless -l standalone/build.lua
nvim --clean -n -i NONE --headless -l tests/check.lua
nvim --clean -n -i NONE --headless -l tests/command.lua
nvim --clean -n -i NONE --headless -l tests/command.lua standalone
nvim --clean -n -i NONE --headless -l tests/session.lua standalone
nvim --clean -n -i NONE --headless -l tests/semantic.lua
nvim --clean -n -i NONE --headless -l tests/semantic.lua standalone
```

To test C++ highlighting before clangd starts, run `nvim --clean -n -i NONE --headless -l tests/cpp.lua SITE`. Replace `SITE` with the directory that contains `parser/` and `queries/` for C and C++. Append `standalone` to test the single-file build.

The [palette checks](tests/check.lua) cover both backgrounds for all six variants. They check sampled syntax colors against the editor background at 7:1 and selected UI combinations at 4.5:1. The semantic tests check how token overlays affect the colors and font styles Neovim actually draws.

<details>
<summary><strong>Run the plugin integration tests</strong></summary>

Replace `PACK` with the directory containing your plugin checkouts. [tests/plugins.lua](tests/plugins.lua) lists the folders it uses. The remaining tests can run separately with just the plugins named in each command.

```sh
nvim --clean -n -i NONE --headless -l tests/plugins.lua PACK
nvim --clean -n -i NONE --headless -l tests/bookmarks.lua PACK/bookmarks.nvim
nvim --clean -n -i NONE --headless -l tests/bookmarks.lua PACK/bookmarks.nvim standalone
nvim --clean -n -i NONE --headless -l tests/grug_far.lua PACK/grug-far.nvim
nvim --clean -n -i NONE --headless -l tests/grug_far.lua PACK/grug-far.nvim standalone
nvim --clean -n -i NONE --headless -l tests/windows.lua PACK
nvim --clean -n -i NONE --headless -l tests/windows.lua PACK standalone
nvim --clean -n -i NONE --headless -l tests/gutter.lua PACK
nvim --clean -n -i NONE --headless -l tests/gutter.lua PACK standalone
nvim --clean -n -i NONE --headless -l tests/numb.lua PACK/numb.nvim
nvim --clean -n -i NONE --headless -l tests/numb.lua PACK/numb.nvim standalone
nvim --clean -n -i NONE --headless -l tests/bufferline.lua PACK/bufferline.nvim PACK/mini.icons
```

</details>

## Reporting a problem

If you report a color issue, include the palette, background, Neovim version and a small code sample. A screenshot and the output of `:Inspect` on the affected token help me reproduce it.

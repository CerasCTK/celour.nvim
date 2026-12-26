# Celour

Sáu bảng màu cho Neovim, mỗi bảng có chế độ sáng và tối. Celour nạp bảng màu được chọn khi chạy `:colorscheme celour`.

## Cài đặt

Chọn một trong hai cách dưới đây trong `init.lua`. Ví dụ dùng địa chỉ dự kiến `CerasCTK/celour`. Khi repo được công khai, dùng đúng tên chủ sở hữu và tên repo trên GitHub.

### Neovim 0.12+ với vim.pack

```lua
vim.pack.add({ "https://github.com/CerasCTK/celour" })

vim.opt.termguicolors = true
vim.opt.background = "dark"
vim.cmd.colorscheme("celour")
```

Nếu đã có danh sách plugin, thêm URL vào danh sách hiện tại và gọi colorscheme sau `vim.pack.add()`. Lần đầu, xác nhận cài đặt khi Neovim hỏi. Trong lúc đọc init.lua, [vim.pack.add](https://neovim.io/doc/user/pack/#vim.pack.add()) mặc định dùng `load = false`. Thư mục plugin vẫn có trên runtimepath. Celour không cần thêm lệnh packadd hay setup.

### mini.deps

Sau khi đã gọi `require("mini.deps").setup()`, thêm đoạn sau để nạp theme ngay khi khởi động.

```lua
MiniDeps.add("CerasCTK/celour", { bang = true })

vim.opt.termguicolors = true
vim.opt.background = "dark"
vim.cmd.colorscheme("celour")
```

[MiniDeps.add](https://nvim-mini.org/mini.nvim/doc/mini-deps.html) hỗ trợ cú pháp rút gọn của GitHub. Nếu dùng cấu trúc `MiniDeps.now` và `MiniDeps.later`, đặt đoạn trên trong `now`.

## Chọn bảng màu

Mặc định là Nhật Hoa. Để đổi, đặt `vim.g.celour_variant` trước `vim.cmd.colorscheme("celour")`. Chọn `vim.opt.background = "light"` để dùng bản sáng.

```lua
vim.g.celour_variant = "ocean"
```

**Nhật Hoa** là mặc định ở cả hai chế độ. Nền tối #0A0A0A, chữ bạc và vàng champagne #E6C377 cho hằng số. Số thường dùng xám ấm #BFB9AC để các bảng dữ liệu bớt chói.

**Hải Mộc** (`ocean`) dùng nền biển đêm `#060F15`. Hàm và từ khóa có màu xanh biển, chuỗi và hằng số có màu xanh lá. Số và kiểu dữ liệu dùng xám xanh. Màu đỏ và vàng dành cho trạng thái như lỗi, cảnh báo và dòng bị xóa. Bản sáng giữ cách phân nhóm này trên nền trắng xanh.

**Tử Nguyệt** (`iris`) dùng tím oải hương trên nền đêm, hằng số màu hồng lan và chuỗi xanh pha tím. Bản sáng chuyển sang mực tím trên nền giấy phớt tím.

**Trầm Mộc** (`moss`) lấy cảm hứng từ bảng màu ấm của Gruvbox. Từ khóa xanh ô-liu, hàm xanh ngọc và hằng số hổ phách. Bản sáng dùng nền kem cùng xanh rêu đậm.

**Sơn Trà** (`camellia`) dùng nền nâu son, hàm màu đào, từ khóa hồng trà và chuỗi xanh ngọc dịu. Bản sáng dùng giấy hồng ngà.

**Bắc Đẩu** (`polaris`) dùng nền chàm, hàm xanh băng, từ khóa xanh tím và hằng số màu đồng. Bản sáng dùng mực lam trên nền sương.

## Các bản sáng

| Bảng màu | Nền | Chữ chính | Hàm | Chuỗi | Hằng số |
- --- | --- | --- | --- | ---
| Nhật Hoa sáng | #F4F2EC | #302E2B | #201E1A | #49473E | #714600 |
| Hải Mộc sáng | #EEF5F4 | #20343C | #084D78 | #34531E | #095637 |
| Tử Nguyệt sáng | #F4F0F9 | #352943 | #562189 | #364A78 | #81305E |
| Trầm Mộc sáng | #F2EEDB | #373724 | #104D40 | #4C5018 | #734004 |
| Sơn Trà sáng | #F8EFE8 | #42282C | #853519 | #20514B | #6D410A |
| Bắc Đẩu sáng | #EDF3FA | #26374F | #104B83 | #16525B | #7D3919 |

Dùng `:set background=light` để chuyển sang nền sáng và `:set background=dark` để trở về nền tối. Để luôn khởi động ở chế độ sáng, đặt `vim.o.background = "light"` **sau** dòng dofile nạp live.lua. Nếu dùng bản một tệp, đổi giá trị `background` trong ví dụ bên dưới thành `"light"`.

Trong Neovim, sau khi đã nạp Celour, dùng một trong các lệnh sau để đổi bảng màu cho phiên hiện tại.

```vim
:lua vim.g.celour_variant = "camellia"; vim.cmd.colorscheme("celour")
:lua vim.g.celour_variant = "polaris"; vim.cmd.colorscheme("celour")
:lua vim.g.celour_variant = "iris"; vim.cmd.colorscheme("celour")
:lua vim.g.celour_variant = "moss"; vim.cmd.colorscheme("celour")
:lua vim.g.celour_variant = "ocean"; vim.cmd.colorscheme("celour")
:lua vim.g.celour_variant = nil; vim.cmd.colorscheme("celour")
```

Để giữ Hải Mộc khi khởi động, đặt `vim.g.celour_variant = "ocean"` trước khi nạp theme. Giá trị `corona` vẫn chọn Nhật Hoa. Tên khác sẽ trở về mặc định.

## Git commit, Neo-tree và window-picker

Celour tô đậm phần đầu tiêu đề Git theo `vim.g.gitcommit_summary_length` (mặc định 50 cột, 0 để tắt). Neo-tree tự nhận màu. Window Picker giữ nguyên `hint = "floating-big-letter"`. Celour nhận diện hàm vẽ của plugin khi tạo cửa sổ. Nếu plugin đổi hàm này, cửa sổ sẽ dùng màu nổi thông thường.

Nhật Hoa dùng vàng kim cho tệp thêm mới, champagne cho tệp chưa theo dõi và các sắc bạc cho tệp đổi tên, đã xóa hoặc bị bỏ qua. Xung đột có màu vàng đậm nét. Neo-tree chọn nhóm màu cho tên tệp và biểu tượng Git riêng biệt nên một tệp xung đột có thể mang màu sửa đổi và biểu tượng xung đột.

Hải Mộc phối ngọc biển với xanh sóng, Tử Nguyệt dùng lan tím và tím lam, Trầm Mộc dùng rêu non và đồng đất, Sơn Trà dùng đào và hồng trà, Bắc Đẩu dùng băng lam và chàm. Mỗi biến thể khai báo màu Git riêng trong bảng `git` của từng chế độ. Các biểu tượng mini.icons dùng màu cú pháp của cùng bảng màu.

## Semantic Tokens

Celour giữ màu cú pháp bên dưới khi LSP trả về biến, tham số, thuộc tính, toán tử, chuỗi, chú thích hoặc decorator. Modifier `readonly` không tự đổi màu. Tên đã được cú pháp nhận diện là hằng số vẫn giữ màu nhấn. Tên chỉ được nhận diện là biến chỉ đọc có thể mang màu chữ thường. Enum member, macro, kiểu, hàm và phương thức dùng nhóm màu tương ứng với Tree-sitter.

Các quy tắc trong `lua/celour/highlights/semantic.lua` được khai báo sẵn cho mọi bảng màu. Neovim tự áp dụng khi nhận token. Không cần cài thêm plugin, không cần gọi `setup()`. Khi thiếu parser, màu nền tảng phụ thuộc cú pháp hiện có của Neovim. Dùng `:Inspect` trên một tên để xem nhóm đang áp dụng.

## numb.nvim

Với phiên bản có sự kiện `User NumbPeek` và trường `float_win`, Celour tự nhận diện cửa sổ nổi. Dòng đích và số dòng được làm nổi bật, còn vùng `NumbRange` chỉ đổi nền để giữ màu cú pháp. Vì vùng này thuộc buffer, nó cũng hiện ở các cửa sổ khác đang mở cùng buffer.

Glass dùng mức hiện tại của Celour (mặc định 8) khi `winblend` của cửa sổ bằng 0. Celour giữ nguyên viền, vị trí và kích thước do plugin chọn. Đặt `vim.g.celour_integrations = { numb = false }` trước khi nạp theme để bỏ tùy chỉnh cửa sổ. Màu `NumbRange` vẫn dùng được khi xem ngay trong cửa sổ gốc.

## Gitsigns và statuscol

Gitsigns dùng cùng màu thêm, sửa, xóa và chưa theo dõi với Neo-tree. Dòng hiện tại dùng dấu đậm. Dấu đã stage đứng thẳng và dịu hơn, với độ tương phản tối thiểu 4,5:1 trên cả nền thường và dòng hiện tại của sáu bảng màu. Dấu vừa sửa vừa xóa dùng màu trung gian giữa sửa và xóa. Ký hiệu do Gitsigns quyết định. Preview hunk, diff từng từ, dòng ảo và blame dùng màu của biến thể hiện tại. Celour khai báo cả nhóm staged nhưng giữ nguyên tùy chọn `signs_staged_enable` của plugin.

statuscol dùng các nhóm gốc `SignColumn`, `CursorLineSign`, `LineNr`, `CursorLineNr`, `FoldColumn` và `CursorLineFold`. Celour chỉ tô màu, giữ nguyên các segment, biểu tượng, phím tắt và xử lý nhấp chuột. Các nhóm này cũng áp dụng cho cột mặc định của Neovim.

## Cửa sổ nổi, Explorer và Git

Khi dùng `:colorscheme celour`, Glass mặc định ở mức 8 cho cửa sổ LSP và Snacks được nhận diện. Blink dùng nền đặc để tránh chữ phía sau xuyên qua. Plugin quyết định kiểu viền. Glass dùng `winblend`, hiệu ứng nhòe trong preview chỉ là mô phỏng.

Dropbar dùng con trỏ mảnh trong menu. Bufferline giữ kiểu phân cách nghiêng và đường gạch chân đã chọn trong plugin. Celour tôn trọng `themable = false` và cấu hình highlight riêng của Bufferline.

Khi chuyển bằng `:colorscheme default` hoặc một theme khác, Celour gỡ autocmd, xóa phần đánh dấu tiêu đề Git và hoàn tác thiết lập tạm thời. Màu highlight sau đó do theme mới và plugin quản lý. Lựa chọn đã đặt trong cấu hình cá nhân vẫn được giữ. Không cần nạp script giao diện riêng.

Để tắt từng hiệu ứng, đặt các tùy chọn mong muốn trước khi nạp Celour. Bỏ qua phần này để dùng mặc định.

```lua
vim.g.celour_glass = 0
vim.g.celour_integrations = {
    gitcommit = false,
    dropbar_cursor = false,
    bufferline = false,
    window_picker = false,
}
```

Snacks Explorer dùng chung các nhóm SnacksPicker với danh sách buffer và Git. Đặt `git_status = true` trong tùy chọn picker Explorer nếu muốn hiển thị trạng thái Git. Màu cho diff gốc, GitSigns, mini.diff và Snacks được tạo từ cùng bảng màu. Celour không tự chạy Git hoặc cài plugin.

## Chọn cách nạp

- Khi phát triển theme, dùng `live.lua` để theo dõi thay đổi.
- Khi sử dụng hằng ngày, chọn một trình quản lý plugin ở phần Cài đặt. Neovim chỉ đọc module của bảng màu đang chọn. Các bảng từng dùng được Lua giữ trong bộ nhớ đệm.
- Bản một tệp phù hợp khi muốn giảm số lần đọc đĩa. Tệp chứa mã của cả sáu bảng màu và chỉ tạo bảng màu được chọn khi nạp.
- Chỉ chọn một cách. Không cần chạy lệnh đóng gói khi khởi động hoặc khi mở dự án.

## Tự cập nhật khi lưu mã nguồn

Dành cho người chỉnh mã nguồn. Thay đường dẫn ví dụ bằng đường dẫn bản sao cục bộ của bạn. Dùng đoạn này thay cho cách cài qua trình quản lý plugin.

```lua
dofile("/path/to/celour/live.lua")
```

Chỉ dùng với thư mục mã nguồn bạn tin cậy. Neovim sẽ chạy lại mã Lua khi bạn lưu, kể cả từ trình soạn thảo khác. Live reload giữ nguyên chế độ nền đang dùng. Dùng `:set background=light` để chuyển sáng. Nếu đã chép bản một tệp, bạn có thể giữ nó làm dự phòng vì đường dẫn mã nguồn được ưu tiên.

- Thêm bảng màu bằng cách sao chép `lua/celour/palettes/ocean.lua` sang một module mới, sửa đủ hai bảng `dark` và `light` rồi đăng ký `label` và `module` trong `lua/celour/palettes/init.lua`. Chạy `nvim --clean -n -i NONE --headless -l standalone/build.lua` từ gốc Celour để tạo lại bản một tệp.
- Sửa ánh xạ trong `lua/celour/init.lua`, `lua/celour/integrations/` hoặc `lua/lualine/themes/celour.lua`. Trình nạp `colors/celour.lua` cũng được theo dõi.
- Khi chuyển sang theme khác, thao tác lưu không ép Neovim đổi lại Celour. Dùng `:colorscheme celour` để quay lại.
- Không chỉnh bản tự sinh `standalone/colors/celour.lua` nếu dùng chế độ này. Bản đóng gói không tự tạo lại. Nếu sửa live.lua, nạp lại bằng dofile hoặc khởi động lại Neovim.

## Dùng một tệp, không cần plugin

Chép **standalone/colors/celour.lua** vào **colors/celour.lua** trong thư mục cấu hình Neovim (xem `:echo stdpath('config')`). Tạo thư mục colors nếu chưa có. Tệp colors/celour.lua ở gốc repo chỉ là trình nạp cho bản nhiều tệp.

Trong Neovim chạy `:colorscheme celour`. Để dùng mỗi lần mở, thêm vào cuối init.lua:

```lua
vim.opt.termguicolors = true
vim.opt.background = "dark"
vim.cmd.colorscheme("celour")
```

Dùng `:set background=light` hoặc `:set background=dark` để đổi chế độ. Bản này không cần thêm runtimepath, không cần cài trình quản lý plugin. Nếu trước đó đã thêm đường dẫn tới repo Celour, bỏ dòng đó khi chuyển sang bản một tệp.

Bản một tệp là bản sao tại thời điểm đóng gói. Sau khi thay đổi mã nguồn, chạy `nvim --clean -n -i NONE --headless -l standalone/build.lua` từ gốc repo Celour rồi chép lại tệp đã tạo. Các mục dưới đây dành cho cách dùng khác.

## Thử từ thư mục gốc của repo

```sh
nvim --clean -n -i NONE --cmd "set runtimepath^=." --cmd "set termguicolors background=dark" --cmd "colorscheme celour" lua/celour/init.lua
```



Với lualine, giữ `options.theme = "auto"` để plugin chọn màu theo colorscheme hiện tại. Nếu tự viết hàm chọn theme, chỉ trả về màu Celour khi `vim.g.colors_name == "celour"`. Terminal tích hợp nhận bảng ANSI khi tạo phiên mới. Theme không chỉnh phông, độ sáng hay thiết lập terminal ngoài.

## Cấu trúc dự án

| Đường dẫn | Nội dung |
| --- | --- |
| `colors/celour.lua` | Điểm vào của Neovim |
| `lua/celour/palettes/` | Mỗi bảng màu có một module. `init.lua` đăng ký tên và module. |
| `lua/celour/highlights/` | Giao diện Neovim, cú pháp, Tree-sitter, LSP, Git và chẩn đoán |
| `lua/celour/integrations/` | Màu theo plugin. Thêm module và đăng ký trong `init.lua`. |
| `lua/celour/runtime/` | Hiệu ứng tạm thời. Đăng ký dọn dẹp bằng `state:on_stop()`. |
| `lua/lualine/themes/celour.lua` | Theme do lualine tự tìm |
| `standalone/build.lua` | Tạo bản một tệp và cập nhật dữ liệu preview |

## Phạm vi hỗ trợ

Noice và nvim-notify có nhóm màu cho dòng lệnh, thông báo và tiến trình LSP. NUI dùng nhóm màu gốc của cửa sổ nổi. Friendly-snippets hiển thị qua Blink. Plenary, nvim-autopairs và nvim-treesitter-textobjects không cần theme riêng. Celour không gọi `setup()` của plugin. Khi dùng mini.icons, biểu tượng nhận bảng màu Celour. Nếu chuyển sang nvim-web-devicons, plugin đó tự quản lý màu biểu tượng.

Kiểm tra trong Neovim sạch từ thư mục gốc, thay `PACK` bằng thư mục chứa các plugin đã cài.

```sh
nvim --clean -n -i NONE --headless -l tests/check.lua
nvim --clean -n -i NONE --headless -l tests/session.lua standalone
nvim --clean -n -i NONE --headless -l tests/semantic.lua
nvim --clean -n -i NONE --headless -l tests/semantic.lua standalone
nvim --clean -n -i NONE --headless -l tests/plugins.lua PACK
nvim --clean -n -i NONE --headless -l tests/numb.lua PACK/numb.nvim
nvim --clean -n -i NONE --headless -l tests/numb.lua PACK/numb.nvim standalone
nvim --clean -n -i NONE --headless -l tests/gutter.lua PACK
nvim --clean -n -i NONE --headless -l tests/gutter.lua PACK standalone
nvim --clean -n -i NONE --headless -l tests/bufferline.lua PACK/bufferline.nvim PACK/mini.icons
```

Xem `lua/celour/integrations/` để biết các nhóm highlight được khai báo.

- Tree-sitter, context, UndoTree, Oil, Neo-tree, nvim-tree, Telescope, Snacks, mini.files/pick, Flash, Leap, hlslens, Spectre, grug-far, bookmarks, Quickfix, bqf, quicker, Trouble
- LSP, semantic tokens, diagnostics, Mason, completion gốc, blink.cmp, nvim-cmp, snippet, LuaSnip. Giữ nguyên màu mẫu do plugin chọn màu cung cấp
- diff gốc, GitSigns, mini.diff, Diffview, terminal, Overseer, Neotest, DAP, dap-ui, virtual text, render-markdown, TeX/VimTeX
- gutter, IBL, mini.indentscope, TODO, illuminate, notify, Snacks, bufferline, lualine, mini.statusline/tabline/icons, which-key, Noice, Alpha, dashboard, mini.starter
- MatchParen, chọn vùng, Neogen, Flash, Leap, Hop

Các plugin chỉ thay đổi hành vi như textobjects, mini.deps, persistence, neoscroll, mini.animate, none-ls hay tự đóng ngoặc dùng giao diện gốc khi có. Theme không điều khiển trình duyệt, PDF, biểu tượng tự tô màu hoặc plugin ghi đè highlight. Dùng `:Inspect` và `:verbose highlight TênNhóm` khi cần kiểm tra. Chưa thử trực tiếp từng plugin.

## Độ dễ đọc

Tham chiếu [W3C](https://www.w3.org/WAI/WCAG21/Understanding/contrast-enhanced) cho tương phản sRGB. Mục tiêu 7:1 cho chữ chính và comment trên nền chính, 4.5:1 cho các mẫu chữ còn lại trong bài kiểm tra. Không phải chứng nhận WCAG hay cam kết y khoa. [Nghiên cứu đọc nhanh](https://pubmed.ncbi.nlm.nih.gov/28166901/) cho thấy nền sáng có lợi trong tác vụ này. [AOA](https://www.aoa.org/healthy-eyes/eye-and-vision-conditions/computer-vision-syndrome) khuyên giảm phản chiếu, nghỉ mắt và bố trí màn hình phù hợp.

Từ thư mục Celour chạy `nvim --clean -n -i NONE --headless -l tests/check.lua` để kiểm tra các nhóm mẫu và chuyển dark → light → dark.

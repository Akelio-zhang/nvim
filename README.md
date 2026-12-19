# Neovim Config

基于 `lazy.nvim` 的模块化配置，核心语言栈：`Java / Python / Go / Rust / HTML / JS`。

## 快速开始

环境要求：Neovim 0.12+、Git、C 编译器、`tree-sitter` CLI、`rg`。
文件管理和 Git 界面还需要 `yazi`、`lazygit`，图标需要 Nerd Font。

1. 启动 Neovim 后执行 `:Lazy sync`
2. 执行 `:Mason` 确认语言服务器已安装
3. 前端格式化安装 `bun add --global prettier`，确保 Bun 的 bin 目录在 PATH 中；也可以在项目中使用 `bun add --dev prettier`
4. 按需准备 `stylua`、`ruff`、`gofmt` 和 `rustfmt`。其余工具可用 `:MasonInstall goimports google-java-format shellcheck shfmt` 安装，已有对应命令则无需重复安装
5. 执行 `:ConformInfo` 和 `:checkhealth` 排查环境问题

Treesitter 在首次启动时异步安装配置中的解析器，完成后会自动为已打开的
受支持文件启用高亮和缩进。Shell、JSX、TypeScript/TSX、Markdown 均已覆盖。
`nvim .` 和 `:edit <目录>` 会交给 Yazi 打开。

## 诊断与格式化

保存（含无名缓冲区首次保存）和手动格式化统一由 Conform 调度。仅当外部格式化器不可用时回退到 LSP；保存超时为 1500 ms。

- Python：Pyright 负责类型检查、补全和悬停。检测到 `ruff` 时，用其内置服务器做 lint 和导入整理，保存只执行 `ruff format`，不自动修复 lint。
- Go：gopls 启用 Staticcheck；保存优先使用 `goimports`，缺失时才用 `gofmt`。
- JS/TS、Vue、HTML、CSS、JSON/JSONC：优先 `prettierd`，否则 `prettier`。ESLint 仅在有配置的项目中提供诊断和手动修复，需在项目内安装 ESLint。Vue 3 的脚本由 ts_ls 和 Mason 随 vue_ls 安装的 TypeScript 插件处理。
- Bash：bashls 调用 ShellCheck 和 shfmt，无需再注册单独的 lint 或格式化钩子。
- Rust：rust-analyzer 使用 Clippy 检查，按项目选择 features；保存用 rustfmt。

## 常用快捷键

### 文件与检索（Telescope / Yazi）

- `<space>ff`：查找文件
- `<space>fg`：Git 文件
- `<space>fl`：全文检索
- `<space>fb`：Buffer 列表
- `<space>fo`：最近文件
- `<space>fd`：诊断列表
- `<space>fp`：恢复上次 Telescope 会话
- `<space>ya`：在当前文件位置打开 Yazi
- `<space>yd`：在工作目录打开 Yazi

Yazi 的 `<C-y>` 复制相对路径功能仅在路径解析工具可用时启用：macOS 需要
`grealpath`（GNU coreutils），其他平台需要 `realpath`。

### LSP / 诊断 / 格式化

- `<space>gd`：跳转定义
- `<space>gr`：查找引用
- `<space>gk`：悬停文档
- `<space>rn`：重命名符号
- `<space>ca`：代码操作
- `<space>dt`：当前诊断浮窗
- `<space>dp` / `<space>dn`：上一个 / 下一个诊断
- `<space>dl`：诊断写入 location list
- `<space>cf`：格式化（`conform`，可回退到 LSP）

### Git

- `<space>gg`：打开 LazyGit
- `<space>hl`：预览当前 hunk
- `<space>hn` / `<space>hp`：下一个 / 上一个 hunk
- `<space>hr`：重置当前 hunk

### Markdown

- `<space>mi`：粘贴剪贴板图片到当前 Markdown 文件旁的 `img/` 目录
- `<M-T>`：表格模式开关（table-mode）
- `<M-R>`：表格重排
- `:MarkdownPreview`：打开 Markdown 实时预览

### 性能与健康检查

- `<space>sp`：打开 `:Lazy profile`
- `<space>sh`：运行 `:checkhealth`
- `<space>ss`：显示启动耗时统计

安装好依赖和解析器后，可在配置目录运行回归检查：

```sh
nvim --headless -i NONE '+luafile tests/smoke.lua'
```

检查会使用临时文件验证高亮、保存格式化、颜色预览、分屏、目录路由及 LSP 启用状态。

受限环境中若 WakaTime 无法写入用户目录，可仅为测试禁用它：

```sh
nvim --headless -i NONE --cmd 'let g:loaded_wakatime = 1' '+luafile tests/smoke.lua'
```

Java 工作区优先按 Maven/Gradle 包装器及 settings 文件识别，再查找项目构建文件，
最后回退到 Git 根目录，避免把仓库内独立项目合并为同一个工作区。

## 插件功能索引

### UI

- `folke/tokyonight.nvim`：主题
- `goolord/alpha-nvim`：启动页
- `nvim-lualine/lualine.nvim`：状态栏
- `lukas-reineke/indent-blankline.nvim`：缩进指示

### 编辑与导航

- `nvim-telescope/telescope.nvim` + `telescope-fzf-native.nvim`：检索
- `mikavilpas/yazi.nvim`：文件管理
- `windwp/nvim-autopairs`：自动补全括号
- `windwp/nvim-ts-autotag`：HTML/JSX 标签补全
- `catgoose/nvim-colorizer.lua`：颜色预览
- `junegunn/vim-easy-align`：对齐文本

### LSP 与补全

- `mason.nvim` + `mason-lspconfig.nvim`：LSP 安装管理
- `nvim-lspconfig`：LSP 客户端配置
- `saghen/blink.cmp`：补全引擎
- `L3MON4D3/LuaSnip` + `friendly-snippets`：片段
- `j-hui/fidget.nvim`：LSP 状态提示

### 代码与 Git

- `nvim-treesitter`：语法高亮和语法树
- `stevearc/conform.nvim`：格式化框架
- `lewis6991/gitsigns.nvim`：Git 标记
- `kdheepak/lazygit.nvim`：Git TUI
- `folke/todo-comments.nvim`：TODO/FIXME 跳转
- `numToStr/Comment.nvim`：注释

### Markdown / 其他

- `iamcco/markdown-preview.nvim`：Markdown 预览
- `dhruvasagar/vim-table-mode`：Markdown 表格编辑
- `ferrine/md-img-paste.vim`：粘贴图片
- `wakatime/vim-wakatime`：编码时长统计

### Credits

- https://github.com/gin-18/nvim

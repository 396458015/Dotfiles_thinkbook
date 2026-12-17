# Windows 11 开发环境安装与配置

> 适用环境：Windows 11 + Windows Terminal + PowerShell 7 + Scoop + uv + Neovim。  
> 软件统一安装到 `D:\Scoop`；Python 虚拟环境放在 `D:\Py_Envs`。命令除特别说明外，均在 **PowerShell** 中执行。  
> 这是一份新电脑重装流程；带有“可选”“排错”的步骤不需要每次执行。下面以本次已使用的 Python 3.15 为例。

## 1. Scoop：安装与仓库

### 1.1 安装到 D 盘

在普通 Windows PowerShell 中执行（无须管理员权限）：

```powershell
[Environment]::SetEnvironmentVariable('SCOOP', 'D:\Scoop', 'User')
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

**关闭并重新打开 PowerShell**，再安装 Scoop：

```powershell
irm get.scoop.sh | iex
scoop --version
```

### 1.2 安装 Git、PowerShell 7 和仓库

```powershell
scoop install git pwsh
scoop bucket add extras
scoop bucket add versions
scoop bucket list
```

后续在 Windows Terminal 中使用 `pwsh`（PowerShell 7），而非 Windows 自带的 `powershell.exe`（5.1）。

### 1.3 GitHub 网络代理（仅在连接失败时使用）

本机代理服务运行在 `127.0.0.1:7890` 时：

```powershell
git config --global http.proxy http://127.0.0.1:7890
scoop config proxy 127.0.0.1:7890
```

查看：

```powershell
git config --global --get http.proxy
scoop config proxy
```

不再使用此代理时可清除：

```powershell
git config --global --unset http.proxy
scoop config rm proxy
```

**说明：** Git/Scoop 代理不会自动作用于 `curl`、`npm` 或所有 Neovim 子进程；网络正常时无需统一设置代理。安装完 Scoop 软件后，若命令暂时找不到，先彻底关闭并重新打开 Windows Terminal。

## 2. Windows Terminal 与 PowerShell 7

### 2.1 安装迁移 Windows Terminal 外观

Windows 11 通常已自带 Windows Terminal，但是版本不是最新的，因此通过scoop 安装 windows-terminal。

```powershell
scoop install windows-terminal
```

把旧电脑的 `settings.json` 中所需的配色方案、配置文件设置迁移到新电脑；不要盲目覆盖新版特有设置。商店版配置常见于：

```text
%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json
```

检查 `profiles.defaults.colorScheme`（或具体 Profile 的 `colorScheme`）是否选中了目标配色；同时设置所需的 Nerd Font 字体。**仅有 `schemes` 定义，不代表配色已经应用。**

### 2.2 PowerShell Profile、图标和 Starship

```powershell
scoop install terminal-icons starship fastfetch fzf bat scoop-completion scoop-search
```

PowerShell 7 配置文件的位置请以以下命令为准：

```powershell
$PROFILE
notepad $PROFILE
```

将原电脑的 `Microsoft.PowerShell_profile.ps1` 配置迁移到此文件，并检查其中失效的旧路径。常用初始化示例（已有配置时避免重复添加）：

```powershell
Import-Module Terminal-Icons

# 此处沿用原先存放在 PowerShell 目录下的自定义 Starship 配置
$env:STARSHIP_CONFIG = Join-Path (Split-Path $PROFILE) 'starship.toml'
Invoke-Expression (&starship init powershell)

# 已安装 zoxide 时启用目录跳转
Invoke-Expression (& { (zoxide init powershell | Out-String) })
```

- **Catppuccin**：手动迁移原 PowerShell 模块（来源：<https://github.com/catppuccin/powershell>），按原 Profile 方式导入；模块目录一般在 `~/Documents/PowerShell/Modules/Catppuccin`，实际以 `$env:PSModulePath` 为准。
- **Starship**：原配置文件为 `~/Documents/PowerShell/starship.toml`；非默认位置时必须设置 `STARSHIP_CONFIG`。配色还受 Windows Terminal、PowerShell 和 Starship 各自配置影响。
- **Terminal-Icons**：安装模块后，还必须通过 `Import-Module Terminal-Icons` 加载。
- **PSReadLine**：PowerShell 7 通常自带，无需重复安装；补全/快捷键沿用迁移的 Profile。
- **fastfetch**：原配置 `C:\Users\ThinkPad\.config\fastfetch\config.jsonc`，安装完成后使用`fastfetch --gen-config`创建配置文件。项目：<https://github.com/fastfetch-cli/fastfetch>。
- **fzf**：`Ctrl+F`、`Ctrl+G` 为原 Profile 中的自定义快捷键，并非 fzf 安装后的统一默认值。中文路径显示异常时检查终端 UTF-8 设置。

Bat 常用命令：

```powershell
bat --list-themes
bat --list-languages
bat cache --build     # 添加自定义语法文件后重建缓存
bat cache --clear     # 清除自定义缓存
```

Bat 配置一般位于 `$env:LOCALAPPDATA\bat`；可配合 fzf 显示带语法高亮的预览。

## 3. Yazi：终端文件管理

### 3.1 安装

```powershell
scoop install yazi
scoop install ffmpeg 7zip jq poppler fd ripgrep zoxide resvg imagemagick
scoop install ouch  # 压缩文件预览，ndtoan96/ouch.yazi插件，需要安装ouch
```

其中 `fzf` 已在第 2 节安装。Yazi 配置目录通常是：

```text
%APPDATA%\yazi\config
```

如沿用旧电脑的 Yazi 配置，请将整个配置目录迁移后再核对插件及快捷键。

### 3.2 常用操作

| 按键 | 功能 |
| --- | --- |
| `a` | 新建文件；名称以 `/` 结尾表示新建文件夹 |
| `y` / `d` | 复制选中项 / 剪切选中项 |
| `x` / `X` | 移到回收站 / 永久删除 |
| `r` | 重命名（可配合多选） |
| `s` / `S` | `fd` 按名称查找 / `rg` 搜索文件内容 |
| `z` / `Z` | zoxide 跳转 / fzf 模糊搜索 |
| `g` 后接空格 | 跳转目录 |
| `o` / `Enter` | 打开文件 |
| `O` / `Ctrl+Enter` | 选择打开方式 |
| `Alt+PageUp/Down` | 预览区域上下滚动（以自己的键位配置为准） |

常用 `zoxide` 示例：

```powershell
z a1    # 跳转至曾经访问过、匹配 a1 的目录
```

## 4. uv：Python 及独立环境

> Python 使用 **uv**（不是 nv）管理；不必再通过 Scoop 安装第二套系统级 Python。Neovim 的插件 Python 环境与日常代码环境相互独立。

### 4.1 安装 Python

```powershell
scoop install uv
uv python install 3.15
uv python list --only-installed
```

由 Scoop 安装的 uv，其持久化 Python 通常位于 `D:\Scoop\persist\uv\python\...`。`uv python list` 显示的 shim、版本别名可能指向同一套 Python，不代表安装了多个解释器。

### 4.2 `nvim` 环境：供 Neovim Python Provider 使用

```powershell
uv venv D:\Py_Envs\nvim --python 3.15 --managed-python
uv pip install --python D:\Py_Envs\nvim\Scripts\python.exe pynvim
```

如使用 VimTeX 的 `nvr` 远程控制 / PDF 反向搜索，可选安装：

```powershell
uv pip install --python D:\Py_Envs\nvim\Scripts\python.exe neovim-remote
```

若 `nvr --version` 报 `ModuleNotFoundError: pkg_resources`，说明该版本的 `neovim-remote` 与新版 setuptools 不兼容，可使用已验证的兼容版本：

```powershell
uv pip install --python D:\Py_Envs\nvim\Scripts\python.exe "setuptools==81.0.0"
& D:\Py_Envs\nvim\Scripts\nvr.exe --version
```

如需在任意终端直接执行 `nvr`，创建 Scoop 命令入口：

```powershell
scoop shim add nvr "D:\Py_Envs\nvim\Scripts\nvr.exe"
nvr --version
```

提示 `pkg_resources is deprecated` 是旧接口弃用警告，并非执行失败。不使用 `nvr` 时，安装 `pynvim` 即可；不应为了 Neovim 将整个 `nvim\Scripts` 目录加入系统 PATH。

### 4.3 `general` 环境：日常代码与科学绘图

```powershell
uv venv D:\Py_Envs\general --python 3.15 --managed-python

uv pip install --python D:\Py_Envs\general\Scripts\python.exe `
    numpy scipy pandas matplotlib ipython xlrd xlwt
```

按需扩展（无需一次装全）：

```powershell
uv pip install --python D:\Py_Envs\general\Scripts\python.exe `
    seaborn pillow openpyxl sympy requests psutil colorama
```

不必手动安装 `cycler`、`contourpy`、`jedi`、`parso` 等间接依赖；uv 会自动解析。也不建议把旧电脑的全部包版本原样锁定到 Python 3.15。

检查：

```powershell
uv pip list --python D:\Py_Envs\general\Scripts\python.exe
uv pip check --python D:\Py_Envs\general\Scripts\python.exe
```

### 4.4 使用、升级和重置

```powershell
# 临时激活 general（当前 PowerShell 窗口）
& D:\Py_Envs\general\Scripts\activate.ps1
python --version
ipython

# 退出环境
deactivate

# 不激活也能调用 general 运行任意路径脚本
& D:\Py_Envs\general\Scripts\python.exe "$HOME\Desktop\test.py"

# 安装或卸载单个包
uv pip install --python D:\Py_Envs\general\Scripts\python.exe XXX
uv pip uninstall --python D:\Py_Envs\general\Scripts\python.exe XXX

# 清空 general 中的第三方库并重建干净环境（谨慎执行）
uv venv --clear D:\Py_Envs\general --python 3.15 --managed-python
```

`uv pip uninstall` **不会自动递归删除已无用的依赖**；希望精确清理时，可维护直接依赖清单并使用 `uv pip sync`。正式科研项目推荐 `uv init` / `uv add` / `uv run`，使用项目自己的 `.venv`，不要全部装进 `general`。

## 5. Neovim、Tree-sitter 与 LSP

### 5.1 安装编辑器和工具

```powershell
scoop install neovim tree-sitter nodejs-lts
scoop install versions/mingw-winlibs-llvm-msvcrt

# 可选：图形界面
scoop install neovide
```

验证：

```powershell
nvim --version
tree-sitter --version
node --version
npm --version
scoop prefix mingw-winlibs-llvm-msvcrt
```

`nodejs-lts` 主要为 Pyright 等 npm/Node.js 语言服务器及部分插件服务；不等于需要安装 Neovim 的 Node.js Provider。Tree-sitter CLI 编译解析器需要 C 编译器，与 Python Provider 无关。

### 5.2 恢复 Neovim 配置

在 `init.lua` 中、**lazy.nvim 初始化前**指定：

```lua
-- Neovim 的 Python Provider（固定使用 nvim 环境）
if vim.fn.has("win32") == 1 then
    -- MinGW 编译器
    local mingw_bin = "D:/Scoop/apps/mingw-winlibs-llvm-msvcrt/current/bin"
    vim.env.PATH = mingw_bin .. ";" .. vim.env.PATH
    vim.env.CC = mingw_bin .. "/gcc.exe"

    -- GitHub 下载代理
    local proxy = "http://127.0.0.1:7890"
    vim.env.HTTP_PROXY = proxy
    vim.env.HTTPS_PROXY = proxy
end

vim.g.python3_host_prog = vim.fn.has("unix") == 1
    and "/usr/bin/python3"
    or "D:/Py_Envs/nvim/Scripts/python.exe"

```

**不要**将 `general` 的 Python 路径写进 `python3_host_prog`；该设置只服务 Neovim 插件。你通过 Floaterm 执行自己写的 `.py` 文件时可使用另一个环境。

如希望 `Ctrl+Enter` 默认用 `general` 执行当前 Python 文件，可将原 Windows 端的 `py "%:p"` 改成：

```lua
vim.cmd([[au FileType python nnoremap <silent><C-CR> :FloatermNew --width=0.8 --height=1.0 D:/Py_Envs/general/Scripts/python.exe "%:p"<CR>]])
```

### 5.3 Tree-sitter 检查与排错（main 分支）

进入 Neovim：

```vim
:checkhealth nvim-treesitter
:TSInstall python
:TSUpdate
:TSLog
:lua print(table.concat(require("nvim-treesitter").get_installed(), "\n"))
```

- `cl.exe: program not found`：Windows 默认选择 MSVC，但未安装；本机已通过 `vim.env.CC` 指向 MinGW 的 `gcc.exe` 成功解决。
- `gcc: program not found`：检查 `scoop prefix ...`、`gcc --version`、Neovim 内的 `vim.env.CC` 和 `vim.fn.exepath("gcc")`。
- `curl (35)/(56) Connection was reset`：这是 **下载网络问题**，不是编译失败；仅在必要时给启动 Neovim 的进程设置 `HTTP_PROXY` / `HTTPS_PROXY`，网络正常时不必永久配置代理。

### 5.4 Mason 与语言服务器

Neovim 内：

```vim
:Mason
:MasonInstall pyright
:MasonLog
:checkhealth vim.lsp
```

按原配置安装 `lua_ls`、`tinymist` 等语言服务器。`pyright` 依赖 Node.js/npm；如果 Mason 安装失败，先检查 `node --version`、`npm --version` 及 npm 网络。Pyright **不用**装进 `D:\Py_Envs\nvim`。

## 6. LeaderF：不选 C 扩展加速

LeaderF 的 Python 功能依赖前述 `pynvim`。C 扩展是可选加速项；不编译仍可搜索文件。Windows 下自带的 `:LeaderfInstallCExtension` 调用 `install.bat`，可能找不到 uv 环境中的 `python3`。此外，`install.sh` 是 Shell 脚本，**不能用 `python.exe install.sh` 执行**。因此配置中注释`build = ":LeaderfInstallCExtension"`。

## 7. 常用命令速查

### Scoop

```powershell
scoop search <名称>          # 搜索（PowerShell 中实际替换名称，不要输入尖括号）
scoop install <名称>         # 安装
scoop uninstall <名称>       # 卸载
scoop info <名称>            # 详情
scoop list                   # 已安装软件
scoop status                 # 可更新状态
scoop update                 # 更新 Scoop 本身
scoop update '*'             # 更新全部软件
scoop cleanup '*'            # 删除旧版本
scoop bucket list            # 已添加仓库
scoop bucket known           # 已知仓库
scoop cache rm '*'           # 清理下载缓存
```

说明：上面的 `<名称>` 是说明文字，不可照抄到 PowerShell 中；不要随意执行 `scoop bucket rm main` 删除默认仓库。

### uv / Python

```powershell
uv python list --only-installed
uv pip list --python D:\Py_Envs\general\Scripts\python.exe
uv pip check --python D:\Py_Envs\general\Scripts\python.exe
uv pip tree --python D:\Py_Envs\general\Scripts\python.exe
```

## 8. 迁移与最终检查清单

- [ ] Scoop 安装在 `D:\Scoop`，`extras`、`versions` 已添加，Git 访问正常。
- [ ] Windows Terminal 选用了正确的配色方案和 Nerd Font；PowerShell Profile、Starship、Catppuccin、Terminal-Icons 已迁移。
- [ ] fzf、bat、fastfetch、Yazi、zoxide 能正常运行，中文路径和快捷键符合原习惯。
- [ ] `uv python list --only-installed` 可看到 Python 3.15；`nvim` 与 `general` 虚拟环境隔离。
- [ ] Neovim 的 `:checkhealth vim.provider` 正常，Python Provider 指向 `D:/Py_Envs/nvim/Scripts/python.exe`。
- [ ] Neovim 中 `:lua print(table.concat(require('nvim-treesitter').get_installed(), ', '))` 能列出安装的解析器。
- [ ] `:Mason` 已安装所需 LSP（尤其是 `pyright`）；`node`、`npm` 可调用。
- [ ] Floaterm 的 `Ctrl+Enter` 使用 `general` 或目标项目 `.venv` 运行 Python。
- [ ] 若使用 LeaderF C 加速：两个 `.pyd` 可被 Python 导入，`g:Lf_fuzzyEngine_C` 为 `1`。
- [ ] 如果使用 D 盘 Dotfiles 与 C 盘符号链接，确认 `init.lua`、`nvim-data`、LeaderF 的实际路径一致。

> **原则：** 代理按需配置；Neovim Provider 固定 `nvim`；日常脚本默认 `general`；科研项目使用单独 `.venv`；Tree-sitter 的 GCC 与 LeaderF 的 Python C 扩展属于不同的构建流程。

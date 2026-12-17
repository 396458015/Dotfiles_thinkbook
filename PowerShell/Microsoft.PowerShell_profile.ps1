# PowerShell settings

# Import the module

# {{{ 颜色设置
# 下载"https://github.com/catppuccin/powershell"主题到C:\Users\ThinkPad\Documents\PowerShell\Modules\Catppuccin
Import-Module Catppuccin
$Flavor = $Catppuccin['Frappe']  #'Latte'

# Set the colours of PSReadLine
$Colors = @{
	# Powershell colours
	ContinuationPrompt     = $Flavor.Teal.Foreground()
	Emphasis               = $Flavor.Red.Foreground()
	Selection              = $Flavor.Surface0.Background()

	# PSReadLine prediction colours
	InlinePrediction       = $Flavor.Overlay0.Foreground()
	ListPrediction         = $Flavor.Mauve.Foreground()
	ListPredictionSelected = $Flavor.Surface0.Background()

	# Syntax highlighting
	Command                = $Flavor.Blue.Foreground()
	Comment                = $Flavor.Overlay0.Foreground()
	Default                = $Flavor.Text.Foreground()
	Error                  = $Flavor.Red.Foreground()
	Keyword                = $Flavor.Mauve.Foreground()
	Member                 = $Flavor.Rosewater.Foreground()
	Number                 = $Flavor.Peach.Foreground()
	Operator               = $Flavor.Sky.Foreground()
	Parameter              = $Flavor.Pink.Foreground()
	String                 = $Flavor.Green.Foreground()
	Type                   = $Flavor.Yellow.Foreground()
	Variable               = $Flavor.Lavender.Foreground()
}
Set-PSReadLineOption -Colors $Colors
# }}}

# {{{ starship + Terminal-Icons + PSReadline
# starship
$env:STARSHIP_CONFIG = "$HOME\Documents\PowerShell\starship.toml"
Invoke-Expression (&starship init powershell)

# Terminal-Icons
Import-Module Terminal-Icons

# zoxide
Invoke-Expression (& { (zoxide init powershell | Out-String) })

# PSReadline settings
Set-PSReadLineOption -ShowToolTips
Set-PSReadLineOption -BellStyle None
Set-PSReadLineOption -HistoryNoDuplicates
Set-PSReadLineOption -PredictionSource HistoryAndPlugin
Set-PSReadLineOption -PredictionViewStyle ListView
# Set-PSReadLineOption -PredictionViewStyle InlineView
# Set-PSReadLineOption -EditMode Emacs
Set-PSReadLineOption -EditMode Windows
Set-PSReadLineOption -HistorySearchCursorMovesToEnd
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
# Set-PSReadlineKeyHandler -Key Tab -Function Complete
Set-PSReadLineKeyHandler -Key Shift+Tab -Function TabCompletePrevious
# Set-PSReadlineKeyHandler -Key "Ctrl+w" -Function ViExit
Set-PSReadLineKeyHandler -Key "Ctrl+z" -Function Undo
Set-PSReadLineKeyHandler -Key Ctrl+Backspace -Function BackwardKillWord
Set-PSReadLineKeyHandler -Chord "Ctrl+j" -Function HistorySearchForward
Set-PSReadLineKeyHandler -Chord "Ctrl+k" -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Chord "Ctrl+u" -Function BackwardDeleteLine
# }}}

# {{{ scoop-completion scoop-search
# scoop Tab键补全插件: scoop-completion
# scoop 加速搜索插件: scoop-search
# 需要在pwsh中安装 scoop install scoop-completion scoop-search

# scoop-completion
Import-Module "$($(Get-Item $(Get-Command scoop.ps1).Path).Directory.Parent.FullName)\modules\scoop-completion"
# scoop-search, scoop search XXX  ----> scoop-search XXX
. ([ScriptBlock]::Create((& scoop-search --hook | Out-String)))
# }}}

# {{{ Alias
Set-Alias v nvim
Set-Alias gg LazyGit
Set-Alias ipy ipython
Set-Alias rename Rename-Item

# Git bash
Set-Alias gitbash "D:\Scoop\apps\git\current\bin\bash.exe"

# 打开子系统,路径为~
function ww {
    wsl --cd /home/thinkpad
}

# 复制当前路径 /
function Copy-WorkingDirectory {
    $path = (Get-Location).Path
    $quotedPath = "`'$path`'"
    $quotedPath | Set-Clipboard
    Write-Host "`nCopied path to clipboard:`n`n$quotedPath`n" #`n是换行符
    # Write-Host "`nCopied path to clipboard:`n`n$Path`n" #`n是换行符
}
Set-Alias -Name / -Value Copy-WorkingDirectory

# Utilities
function which ($command) {
  Get-Command -Name $command -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty Path -ErrorAction SilentlyContinue
}

# 查看目录 ls & ll
function ListDirectory {
	(Get-ChildItem).Name
	Write-Host("")
}
Set-Alias -Name ls -Value ListDirectory
Set-Alias -Name ll -Value Get-ChildItem

# 树状图
function list_tree{ tree /F }
Set-Alias -Name lt -Value list_tree

# Computer info
Set-Alias ff fastfetch

# Basic commands
function touch($file) { "" | Out-File $file -Encoding ASCII }
function q { exit }
function cdd {cd C:\Users\ThinkPad\Desktop}
function md { mkdir }
function rm { Reomve-Item }
function .. { cd .. }
function ... { cd ..; cd ..}
function .... { cd ..; cd ..; cd .. }
function ..... { cd ..; cd ..; cd ..; cd ..}

# 当前工作目录以 Directory Opus 形式打开, o
function OpenCurrentFolder_DO {
    Start-Process "D:\Program Files\Directory Opus\dopusrt.exe" -ArgumentList '/cmd', "Go `"$PWD`" NEWTAB"
}
Set-Alias -Name o -Value OpenCurrentFolder_DO

function dt { cd '~/Desktop' }

# 修改 PSreadLine 历史记录, 删除错误的记录
function edith { nvim -c 'normal! G' (Get-PSReadLineOption).HistorySavePath }
Set-PSReadLineKeyHandler -Chord ctrl+e -ScriptBlock {
    [Microsoft.Powershell.PSConsoleReadline]::RevertLine()
    [Microsoft.Powershell.PSConsoleReadline]::Insert("edith")
    [Microsoft.Powershell.PSConsoleReadline]::AcceptLine()
}

# ------------------- open app -------------------
function start_wt {
    $wt_path = "D:\Scoop\apps\windows-terminal\current\wt.exe"
    Start-Process $wt_path
}
Set-Alias -Name wt -Value start_wt

function sumatrapdf_start {
    $sumatrapdf_path = "D:\Scoop\apps\SumatraPDF\current\SumatraPDF.exe"
    Start-Process $sumatrapdf_path
}
Set-Alias -Name sumatrapdf -Value sumatrapdf_start

function word_start {
    $word_path = "C:\Program Files\Microsoft Office\root\Office16\WINWORD.EXE"
    Start-Process $word_path
}
Set-Alias -Name word -Value word_start

function ppt_start {
    $ppt_path = "C:\Program Files\Microsoft Office\root\Office16\POWERPNT.EXE"
    Start-Process $ppt_path
}
Set-Alias -Name ppt -Value ppt_start

function excel_start {
    $excel_path = "C:\Program Files\Microsoft Office\root\Office16\EXCEL.EXE"
    Start-Process $excel_path
}
Set-Alias -Name excel -Value excel_start

function chrome_start {
    $chrome_path = "C:\Program Files\Google\Chrome\Application\chrome.exe"
    Start-Process $chrome_path
}
Set-Alias -Name chrome -Value chrome_start
# }}}

# {{{ yazi
# 设置yazi环境
$Env:YAZI_FILE_ONE = "D:\Scoop\apps\git\current\usr\bin\file.exe"

function yzcd {
    $tmp = (New-TemporaryFile).FullName
    try {
        # 显式从 PowerShell 当前目录启动 Yazi
        yazi.exe "$($PWD.ProviderPath)" @args --cwd-file="$tmp"
        # 退出后进入 Yazi 最后所在的目录
        $cwd = Get-Content -LiteralPath $tmp -Encoding UTF8
        if (
            $cwd -and
            $cwd -ne $PWD.Path -and
            (Test-Path -LiteralPath $cwd -PathType Container)
        ) {
            Set-Location -LiteralPath $cwd
        }
    }
    finally {
        Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue
    }
}

Set-PSReadLineKeyHandler -Chord Alt+f -ScriptBlock {
    [Microsoft.Powershell.PSConsoleReadline]::RevertLine()
    [Microsoft.Powershell.PSConsoleReadline]::Insert("yzcd")
    [Microsoft.Powershell.PSConsoleReadline]::AcceptLine()
}
# }}}

# {{{ fzf + nvim + bat
# 解决fzf查询结果含有CJK,路径乱码nvim打不开的情况, set PowerShell to UTF-8
$OutputEncoding = [console]::InputEncoding = [console]::OutputEncoding = New-Object System.Text.UTF8Encoding

#█▓▒░ fzf
$fzf_opts = @(
    # "--multi",
    # "--reverse",
    # "--exact",
    "--height 100%",
    "--preview-window=right:55%",
    "--header='      '",
    "--prompt=''",#
    "--marker='󰸞'",#✓
    "--pointer='▶'",#➤▶
    "--info=inline:'󰶺  '",
    "--no-separator --scrollbar='▐'",
    "--ansi",
    "--cycle",
    "--border=rounded --border-label='󰞘  󰞗'",
    "--margin=0,0",

    # "--preview 'bat --theme=TwoDark --color=always --style=numbers --line-range :500 {}'",
    "--preview 'bat --theme=`"Visual Studio Dark+`" --color=always --style=numbers --line-range :500 -- {}'",

    "--color=fg:#949cbb,bg+:$($Flavor.Surface0),gutter:#3a3f5a,pointer:#ca9ee6,info:$($Flavor.Mauve),hl:$($Flavor.Red),hl+:$($Flavor.Red),label:#80a0ff",
    "--color=marker:$($Flavor.Rosewater),spinner:$($Flavor.Rosewater),header:$($Flavor.Red),fg+:$($Flavor.Text),prompt:$($Flavor.Mauve),border:$($Flavor.Surface2)", # catppuccin
    "--bind ctrl-p:toggle-preview",
    "--bind ctrl-j:down",
    "--bind ctrl-k:up",
    "--bind ctrl-s:toggle-sort",
    "--bind ctrl-f:preview-half-page-down",
    "--bind ctrl-b:preview-half-page-up",
    "--bind ctrl-a:select-all"
    # "--bind ctrl-u:preview-up",
    # "--bind ctrl-d:preview-down",
    # "--bind ctrl-f:page-down",
    # "--bind ctrl-b:page-up"
)
Set-Item Env:FZF_DEFAULT_OPTS -Value ($fzf_opts -join " ")

# fzf,用nvim打开文件
function Invoke-FZF {
    $r = fzf
    if ($r) { nvim $r }
}
Set-PSReadLineKeyHandler -Chord alt+v -ScriptBlock {
    [Microsoft.Powershell.PSConsoleReadline]::RevertLine()
    [Microsoft.Powershell.PSConsoleReadline]::Insert("Invoke-FZF")
    [Microsoft.Powershell.PSConsoleReadline]::AcceptLine()
}

# fzf,cd到文件路径
function Invoke-FZF-CD {
    $r = fzf
    if ($r) {
        $dir = Split-Path $r
        if ($dir) { Set-Location $dir }
    }
}
Set-PSReadLineKeyHandler -Chord alt+c -ScriptBlock {
    [Microsoft.Powershell.PSConsoleReadLine]::RevertLine()
    [Microsoft.Powershell.PSConsoleReadLine]::Insert('Invoke-FZF-CD')
    [Microsoft.Powershell.PSConsoleReadLine]::AcceptLine()
}
# }}}








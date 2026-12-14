-- Last Modified Date: <2026-08-30 Sun>
-- Desc              : NEOVIM 0.13(support Python, Lua)
--                          __
--  __  ____   __   __  __ /\_\    ___ ___     ____   ____
-- |  \/  \ \ / /  /\ \/\ \\/\ \ /'' __` _`\  |  _ \ / ___|
-- | |\/| |\ V /   \ \ \_/ |\ \ \/\ \/\ \/\ \ | |_) | |
-- | |  | | | |     \ \___/  \ \_\ \_\ \_\ \_\|  _ <| |___
-- |_|  |_| |_|      \/__/    \/_/\/_/\/_/\/_/|_| \_\\____|
-- ========================================================

-- {{{ ThinkBook
-- windows编译treesitter和网络代理配置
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

-- Floaterm(plugin) terminal
local pwsh_exe = "D:/scoop/apps/pwsh/current/pwsh.exe"

-- Python 环境
local is_win = vim.fn.has("win32") == 1

local python_envs = is_win and {
    general = "D:/Py_Envs/general/Scripts/python.exe",
    nvim    = "D:/Py_Envs/nvim/Scripts/python.exe",
} or {
    general = vim.fn.expand("~/miniforge3/envs/general/bin/python"),
    nvim    = vim.fn.expand("~/miniforge3/envs/nvim/bin/python"),
}

vim.g.python3_host_prog = python_envs.nvim
local python_exe = python_envs.general
vim.cmd([[ let $PYTHONUNBUFFERED=1 ]]) -- 禁用python stdout缓冲 ]
-- }}}

-- -- {{{ ThinkPad
-- -- Floaterm(plugin) terminal
-- local pwsh_exe = "C:/Users/ThinkPad/scoop/apps/pwsh/current/pwsh.exe"

-- -- Python 环境
-- local is_win = vim.fn.has("win32") == 1

-- local python_envs = is_win and {
--     general = "C:/Python/Python311/python.exe",
--     nvim    = "C:/Python/Python311/python.exe",
-- } or {
--     general = vim.fn.expand("/usr/bin/python3"),
--     nvim    = vim.fn.expand("/usr/bin/python3"),
-- }

-- vim.g.python3_host_prog = python_envs.nvim
-- local python_exe = python_envs.general
-- vim.cmd([[ let $PYTHONUNBUFFERED=1 ]]) -- 禁用python stdout缓冲 ]
-- -- }}}

-- {{{ mapping - original neovim
vim.g.mapleader      = " "
vim.g.maplocalleader = ","

local neomap        = vim.keymap.set  -- vim.api.nvim_set_keymap
local key_opts_ns   = { noremap = true, silent = true }
local key_opts_n    = { noremap = true }
local key_opts_s    = { silent = true }
neomap("", ";", ":", key_opts_n)
neomap({ "n", "x" }, "s", "<nop>", key_opts_ns)
neomap({ "n", "x" }, "r", "<nop>", key_opts_ns)
-- x,c仅复制,不更改寄存器.(d为剪切)
neomap("n", "x", "\"_x", key_opts_ns)
neomap("v", "x", "\"_x", key_opts_ns)
neomap("n", "c", "\"_c", key_opts_ns)
neomap("v", "c", "\"_c", key_opts_ns)
neomap("n", "Y", "y$", key_opts_ns)
neomap("x", "p", "pgvy", key_opts_ns)
neomap("x", "P", "Pgvy", key_opts_ns)
-- 光标移动
neomap("i", "<m-h>", "<Left>", key_opts_ns)
neomap("i", "<m-j>", "<Down>", key_opts_ns)
neomap("i", "<m-k>", "<Up>", key_opts_ns)
neomap("i", "<m-l>", "<Right>", key_opts_ns)
-- INSERT Mode下使用光标移动一个单词
neomap("i", "<C-h>", "<C-Left>", key_opts_ns)
neomap("i", "<C-l>", "<C-Right>", key_opts_ns)
-- Indentation
neomap("n", "<", "<<", key_opts_ns)
neomap("n", ">", ">>", key_opts_ns)
-- marks
-- ma        设置 mark a
-- mb        设置 mark b
-- `a 或 'a  跳到 mark a 的精确位置
-- `b 或 'b  跳到 mark b 的精确位置
neomap("n", "<leader>mc", ":delmarks!<cr>", key_opts_ns)  --删除所有小写marks
neomap("n", "<leader>mC", ":delmarks A-Z<cr>", key_opts_ns)  --删除所有大写marks
-- 单词的 选/改/删
--[[ neomap("n", "vi", "viw", key_opts_ns)
neomap("n", "ci", "ciw", key_opts_ns)
neomap("n", "di", "diw", key_opts_ns) ]]
-- IDE like delete
neomap("i", "<C-BS>", "<Esc>b\"_dei", key_opts_ns)
-- 代码折叠
-- zf:创建折叠;zd:删除折叠,仅在manual/marker中有效;zD:删除嵌套折叠,仅在manual/marker中有效;za:打开/关闭当前折叠;zM:关闭所有折叠;zR:打开所有折叠
neomap("n", "<Tab>", "@=((foldclosed(line('.')) < 0) ? 'zc' : 'zo')<CR>", key_opts_ns)
-- 相对行号绝对行号切换
neomap("n", "<F5>", function()
    vim.opt.relativenumber = not vim.opt.relativenumber:get()
    vim.opt.number = true
end, { desc = "Toggle Relative Line Number" })
-------------------- copy path(file) --------------------
-- path without filename
-- neomap("n", "<leader>y", [[:let @+=('cd ' .. expand('%:p:h'))<CR>:echo "File path in clipboard"<CR>]], { desc = 'Copy Path(file)' }) -- 路径没有引号
neomap("n", "<leader>y", [[:let @+=('cd ' .. "'" .. expand('%:p:h') .. "'")<CR>:echo "File path in clipboard"<CR>]], { desc = '[Y]ank Path (file)' }) -- 路径有引号
-- if "expand('%:p')", path with filename
-------------------- spell checking --------------------
-- 设置拼写检查开关
neomap('n', '<Leader>sc', ':set spell!<CR>', { desc = 'Spell Word' })
-- 拼写检查导航
neomap('n', '<leader>sn', ']s', { desc = 'Next Wrong Word' })
neomap('n', '<leader>sp', '[s', { desc = 'previou Wrong Word' })
neomap('n', '<leader>sa', 'zg', key_opts_ns)
-- 显示单词拼写建议
neomap('n', '<leader>s?', 'z=', { desc = 'Word Candidate' })
-- 查找并替换
neomap('n', '<leader>z', [[:%s/\<<C-R>=expand("<cword>")<CR>\>/<C-R>=expand("<cword>")<CR>/g<left><left>]], { desc = 'Replace Word' })
neomap('v', '<leader>z', [[:s///g<left><left><left>]], { desc = 'Replace Word' })
neomap('n', '<leader>Z', [[:<C-u>%s///g<left><left><left>]], { desc = 'Replace Word (whole file)' })
-- 统计选中的字符
neomap('v', '<localleader>w', [[:s/\%V[\u4E00-\u9FFF\u3000-\u303F\uFF00-\uFFEF]//gn<CR>]])
-- 创建列表
neomap('n', '<leader>b', [[:put =range(,,1)<left><left><left><left>]], { desc = 'Columns Num' })
-------------------- 分屏 --------------------
-- 分屏后窗口最大化和恢复
neomap("n", "<m-,>", "<c-w>_<c-w>|", key_opts_ns)
neomap("n", "<m-.>", "<c-w>=", key_opts_ns)
-- 互换分割窗口
neomap('n', '<leader>wm', '<C-w>x', key_opts_ns)
-- 光标移动
neomap('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
neomap('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
neomap('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
neomap('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
-- 终端分屏窗口移动
neomap('t', '<C-h>', '<C-w><C-h>', key_opts_s)
neomap('t', '<C-j>', '<C-w><C-j>', key_opts_s)
neomap('t', '<C-k>', '<C-w><C-k>', key_opts_s)
neomap('t', '<C-l>', '<C-w><C-l>', key_opts_s)
neomap('t', '<Esc>', '<C-\\><C-n>', key_opts_s)
-------------------- 调整分屏尺寸 --------------------
-- 左右分栏：固定移动方向
local function resize_vsplit(delta)
    local win = vim.api.nvim_get_current_win()
    vim.cmd("wincmd h")
    vim.cmd("vertical resize " .. (delta > 0 and "+" or "") .. delta)
    vim.api.nvim_set_current_win(win)
end

-- 上下分栏：固定移动方向
local function resize_hsplit(delta)
    local win = vim.api.nvim_get_current_win()
    vim.cmd("wincmd k")
    vim.cmd("resize " .. (delta > 0 and "+" or "") .. delta)
    vim.api.nvim_set_current_win(win)
end

-- 左右调整
neomap('n', '<S-h>', function() resize_vsplit(-3) end, key_opts_ns)
neomap('n', '<S-l>', function() resize_vsplit(3) end, key_opts_ns)

-- 上下调整
neomap('n', '<S-up>', function() resize_hsplit(-3) end, key_opts_ns)
neomap('n', '<S-down>', function() resize_hsplit(3) end, key_opts_ns)
-------------------- Quickfix list --------------------
local function toggle_quickfix()
    local qf_exists = false
    for _, win in pairs(vim.fn.getwininfo()) do
        if win["quickfix"] == 1 then qf_exists = true break
        end
    end
    if qf_exists then
        vim.cmd("cclose")
    else
        vim.cmd("copen")
    end
end
neomap("n", "<leader>Q", toggle_quickfix, { desc = "[Q]uickfix list toggle" })
-------------------- 标签页 --------------------
-- 将新的空白缓冲区替换当前页
neomap('n', '<c-w>e', ':enew<cr>', key_opts_ns)
-- 新建标签页
neomap('n', '<leader><Tab>', ':tabnew<CR>', { desc = '[Tab]new' })
-- 切换标签页 LocalLeader + 1~7：切换到对应 Tab
for i = 1, 7 do
    neomap("n", "<leader>" .. i, i .. "gt", {
        desc = "Go to Tab " .. i,
        silent = true,
    })
end
-- Alt+左右键来移动标签顺序
neomap('n', '<M-left>', [[<Cmd>if tabpagenr() == 1 | execute "tabm " . tabpagenr("$") | else | execute "tabm " . (tabpagenr()-2) | endif<CR>]], key_opts_ns)
neomap('n', '<M-right>', [[<Cmd>if tabpagenr() == tabpagenr("$") | tabm 0 | else | execute "tabm " . tabpagenr() | endif<CR>]], key_opts_ns)
-- buffer
neomap('n', '<leader>q', ':bd<CR>', { desc = '[Q]uit/Kill Buffer' })  -- bd!: quit even not save
------------- Command Mode related ---------------
neomap('c', '<C-a>', '<Home>', key_opts_n)
neomap('c', '<C-e>', '<End>', key_opts_n)
-- neomap('c', '<C-K>', '<C-U>', key_opts_n)
neomap('c', '<C-h>', '<C-Left>', key_opts_n)
neomap('c', '<C-l>', '<C-Right>', key_opts_n)
-- cmdline move
neomap('c', '<M-h>', '<left>', key_opts_n)
neomap('c', '<M-l>', '<right>', key_opts_n)
neomap('c', '<M-j>', '<down>', key_opts_n)
neomap('c', '<M-k>', '<up>', key_opts_n)
neomap('c', '<C-j>', '<down>', key_opts_n)
neomap('c', '<C-k>', '<up>', key_opts_n)
-- 在命令行粘贴的快捷键
neomap('c', '<C-V>', '<C-R>+', key_opts_n)
-- -------------------- function --------------------
-- 删除空行
neomap('n', '<leader>dd', '<cmd>g/^$/d<CR>', { desc = '[d]elete empty lines' })
-- diff this
neomap('n', '<leader>dt', ':windo diffthis<CR>', { desc = '[d]iff [t]his' })
-- vimrc
neomap('n', '<leader>rc', function()
    local path = vim.fn.resolve(vim.fn.expand("$MYVIMRC"))
    vim.cmd.edit(vim.fn.fnameescape(path))
end, { desc = 'Edit VIMRC' })
neomap('n', '<leader>rr', ':restart<CR>', { desc = '[R]eload VIMRC' })
-- 取消高亮和多光标
neomap('n', '<BS>', function()
  vim.cmd('nohlsearch')
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace('nvim.multicursor'), 0, -1)
end, key_opts_ns)
-- 显示列表，使用`.`表示空格
neomap('n', '<F3>', ':set list!<CR>', key_opts_ns)
neomap('i', '<F3>', '<C-o>:set list!<CR>', key_opts_ns)
neomap('c', '<F3>', '<C-c>:set list!<CR>', key_opts_ns)
-- 高亮光标行列
neomap('n', '<F4>', ':set cuc! cul!<CR>', key_opts_ns)
neomap('i', '<F4>', '<C-o>:set cuc! cul!<CR>', key_opts_ns)
-- smart split
local function smart_split()
    if vim.api.nvim_win_get_width(0) > vim.api.nvim_win_get_height(0) * 3 then
        -- vim.cmd("vsplit")  --当前文件分屏
        vim.cmd("vnew")  --空白分屏
    else
        -- vim.cmd("split")  --当前文件分屏
        vim.cmd("new")  --空白分屏
    end
end
neomap("n", "<leader>\\", smart_split, { desc = "Smart split" })
-- }}}

-- {{{ font
-- 英文 (all have Nerd): 'Delugia Mono' ≈ Cascadia Code; 'CodeNewRoman NFM'; 'OperatorMono NF'; 'ComicMono NF'
-- 中文: 'Noto Sans Mono CJK SC'(whitout Nerd); 'LXGW WenKai Mono'(whitout Nerd); 'inconsolatago qihei nf'(Nerd)
--       '霞鹜新晰黑＋'; '霞鹜新致宋 屏幕阅读版 补全'
local default_guifont_size = 12
local guifont_size = default_guifont_size
-- local guifont = "Delugia Mono,霞鹜新晰黑＋"
local guifont = "Delugia Mono,霞鹜新致宋 屏幕阅读版 补全"

local function set_guifont()
    vim.opt.guifont = guifont .. ":h" .. guifont_size
end

local function adjust_font_size(amount)
    guifont_size = math.max(6, guifont_size + amount)
    set_guifont()
end

local function reset_font_size()
    guifont_size = default_guifont_size
    set_guifont()
end

set_guifont()

-- keyboard
neomap("n", "<C-->", function() adjust_font_size(-1) end, key_opts_ns)
neomap("n", "<C-=>", function() adjust_font_size(1) end, key_opts_ns)
neomap("n", "<C-0>", reset_font_size, key_opts_ns)

neomap("i", "<C-->", function() adjust_font_size(-1) end, key_opts_ns)
neomap("i", "<C-=>", function() adjust_font_size(1) end, key_opts_ns)
neomap("i", "<C-0>", reset_font_size, key_opts_ns)

-- mouse
neomap({ "n", "i" }, "<C-ScrollWheelUp>", function() adjust_font_size(1) end, key_opts_ns)
neomap({ "n", "i" }, "<C-ScrollWheelDown>", function() adjust_font_size(-1) end, key_opts_ns)
-- }}}

-- {{{ options
vim.g.have_nerd_font = true
vim.opt.autoindent = true  -- 自动对齐
vim.opt.autoread = true  -- 自动读取
vim.opt.backspace = "indent,eol,start"
vim.opt.backup = false
vim.opt.backupskip = "/tmp/*,$TMPDIR/*,$TMP/*,$TEMP/*,*/shm/*,/private/var/*,.vault.vim"
vim.opt.clipboard = "unnamedplus"  -- Sync with system clipboard
vim.opt.cmdheight = 1
vim.opt.linespace = 4  -- 行高
vim.opt.confirm = true
vim.opt.cursorline = false
vim.opt.encoding = "utf-8"
vim.opt.errorbells = false
vim.opt.expandtab = true  -- 在输入tab后,vim用个空格来填充这个tab
vim.opt.fileencoding = "utf-8"
vim.opt.fileencodings = "utf-8,gbk,gb18030,big5,ucs-bom,euc-jp,latin1"
vim.opt.foldenable = true
vim.opt.foldlevel = 33
vim.opt.foldmethod = 'marker'  -- 折叠类型---对文中标志折叠
vim.opt.formatoptions = "1jcroql"
vim.opt.hidden = true  -- 允许在有未保存的修改时切换缓冲区
vim.opt.showmode = false
vim.opt.hlsearch = true
vim.opt.ignorecase = true  -- 忽略大小写
vim.opt.incsearch = true  -- 开启实时搜索功能
vim.opt.laststatus = 2  -- 3:global Statusline, default is 2
vim.opt.linebreak = true
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.magic = true
vim.opt.mouse = "a"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.ruler = false  -- 右下角显示光标位置的状态行
vim.opt.scrolloff = 5  -- 设置目标行与顶部底部的距离(5行)
vim.opt.sessionoptions = "buffers,curdir,help,tabpages,winsize"
vim.opt.shiftround = true
vim.opt.shiftwidth = 4  -- Size of an indent
vim.opt.showcmd = true
vim.opt.showcmdloc = "statusline"
vim.opt.showmatch = true  -- 显示括号配对情况
vim.opt.sidescroll = 5
vim.opt.sidescrolloff = 15
vim.opt.signcolumn = "yes"
vim.opt.smartcase = true
vim.opt.smartindent = true  -- Insert indents automatically
vim.opt.softtabstop = 4  -- 退格键的长度
vim.opt.spelllang = "en_us"
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.startofline = false
vim.opt.swapfile = false
vim.opt.tabstop = 4  -- 设置tab键的宽度
vim.opt.termguicolors = true
vim.opt.breakindent = true
vim.opt.timeout = true
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.visualbell = true
vim.opt.whichwrap = "h,l,<,>,[,],~"  -- 允许backspace和光标键跨越行边界
vim.opt.wildignore = ".git,.hg,.svn,*.pyc,*.o,*.out,*.jpg,*.jpeg,*.png,*.gif,*.zip,**/tmp/**,*.DS_Store,**/node_modules/**,**/bower_modules/**"
vim.opt.wildignorecase = true
vim.opt.wildmenu = true
vim.opt.wildmode = "longest:full,full"  -- Command-line completion mode
vim.opt.wrap = true
vim.opt.writebackup = false
vim.opt.inccommand="nosplit"
vim.opt.winborder = 'rounded'
vim.opt.foldcolumn = "2"
vim.opt.splitkeep = "screen"
vim.opt.shortmess:append({ C = true })
vim.opt.undofile = true
if vim.fn.has("unix") == 1 then
    vim.opt.undodir = vim.fn.expand("~/dotfiles_wsl/.config/nvim/support/.cache/undodir//")
else
    vim.opt.undodir = "D:/Dotfiles/nvim/nvim/support/.cache/undodir//"
end

-- Windows or WSL2: Requires equalsraf/win32yank.  try: choco install win32yank
vim.g.clipboard = {
    name = 'win32yank',
    copy = {
        ['+'] = 'win32yank.exe -i --crlf',
        ['*'] = 'win32yank.exe -i --crlf',
    },
    paste = {
        ['+'] = 'win32yank.exe -o --lf',
        ['*'] = 'win32yank.exe -o --lf',
    },
    cache_enabled = 0,
}

-- Return to last edit position when opening files (You want this!)
vim.cmd([[ au BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif ]])

-- neovim 0.12 new feature
require('vim._core.ui2').enable({
    enable = true,
    msg = {
        target = "cmd", -- options: cmd(classic), msg(similar to noice)
        pager = { height = 1 },
        msg   = { height = 0.5 },
        dialog = { height = 0.5 },
    },
})
-- }}}

-- {{{ autocmds
-- 文件类型设置
-- 设置高亮: norg --> org, rpy --> python
vim.filetype.add({
    extension = {
        rpy = "python",
        norg = "org",
    },
})

-- nvim_create_augroups(autocmds)
local function nvim_create_augroups(definitions)
    for group_name, definition in pairs(definitions) do
        vim.api.nvim_command("augroup " .. group_name)
        vim.api.nvim_command("autocmd!")
        for _, def in ipairs(definition) do
            local command = table.concat(
                vim.iter({ "autocmd", def }):flatten():totable(),
                " "
            )
            vim.api.nvim_command(command)
        end
        vim.api.nvim_command("augroup END")
    end
end

nvim_create_augroups({
    file_options = {
        { "BufNewFile,BufRead", "*.py", "set fileformat=unix" },
        { "BufNewFile,BufRead", "*.m", "set fileencoding=cp936" },  -- matlab中文乱码
    },
    autosave_shada = {
        { "VimLeave", "*", "wshada!" },
    },  -- save marks
    textwidth_by_filetype = {
        { "FileType", "tex", "setlocal textwidth=72" },
        { "FileType", "markdown", "setlocal textwidth=80" },
    },
    highlight_column_limit = {
        -- 下划线显示第80个字符
        {
            "BufRead,BufNewFile",
            "*.asm,*.c,*.cpp,*.java,*.cs,*.sh,*.lua,*.pl,*.pm,*.py,*.rb,*.hs,*.vim,*.md",
            [[2match Underlined /.\%81v/]],
        },
        -- 下划线显示第72个字符(遵循Fortran77固定格式)
        {
            "BufRead,BufNewFile",
            "*.for",
            [[2match Underlined /.\%73v/]],
        },
    },
})

-- 检查文件是否被外部修改
local checkfile_group = vim.api.nvim_create_augroup("CheckFileChange", {
    clear = true,
})

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
    group = checkfile_group,
    callback = function(args)
        if vim.bo[args.buf].buftype == "" then
            vim.cmd("checktime")
        end
    end,
})

-- 文件被外部修改后显示提示
vim.api.nvim_create_autocmd("FileChangedShellPost", {
    group = checkfile_group,
    callback = function()
        vim.fn.confirm(" File changed on disk!", "OK", 1)
    end,
})

-- 复制时高亮显示文本
local function set_yank_hl()
    if vim.o.background == "light" then
        vim.api.nvim_set_hl(0, "MyYankHighlight", { fg = "#4c4f69", bg = "#a8d8e6", bold = true })
    else
        vim.api.nvim_set_hl(0, "MyYankHighlight", { fg = "#000000", bg = "#8fc1cc", bold = true })
    end
end
set_yank_hl()
vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("MyYankHl", { clear = true }),
    callback = set_yank_hl,
})
vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
    desc = "Highlight when yanking or putting text",
    group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
    callback = function()
        vim.hl.hl_op({
            higroup = "MyYankHighlight",
            timeout = 200,
        })
    end,
})

-- Tab 切换时避免焦点落到 ScrollView 等 UI 浮窗
local tab_last_win = {}
local group = vim.api.nvim_create_augroup("TabFocus", { clear = true })

local function is_normal_win(win)
    return win
        and vim.api.nvim_win_is_valid(win)
        and vim.api.nvim_win_get_config(win).relative == ""
end

-- 记住每个 Tab 最后使用的普通窗口
vim.api.nvim_create_autocmd("WinEnter", {
    group = group,
    callback = function()
        local win = vim.api.nvim_get_current_win()
        if is_normal_win(win) then
            tab_last_win[vim.api.nvim_get_current_tabpage()] = win
        end
    end,
})

-- 切回 Tab 时，如果焦点落在不可聚焦的 float，则恢复普通窗口
vim.api.nvim_create_autocmd("TabEnter", {
    group = group,
    callback = function()
        local tab = vim.api.nvim_get_current_tabpage()

        vim.schedule(function()
            if vim.api.nvim_get_current_tabpage() ~= tab then return end

            local win = vim.api.nvim_get_current_win()
            local cfg = vim.api.nvim_win_get_config(win)

            if cfg.relative == "" or cfg.focusable ~= false then return end

            local target = tab_last_win[tab]

            if not is_normal_win(target)
                or vim.api.nvim_win_get_tabpage(target) ~= tab
            then
                target = vim.iter(vim.api.nvim_tabpage_list_wins(tab))
                    :find(is_normal_win)
            end

            if target then
                vim.api.nvim_set_current_win(target)
            end
        end)
    end,
})
-- }}}

-- {{{ plugins
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out, "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

    -- {{{ mg979/vim-visual-multi
    -- {
    --     "mg979/vim-visual-multi",
    --     keys = {
    --         { "<C-Up>", desc = "Visual Multi up" },
    --         { "<C-Down>", desc = "Visual Multi down" },
    --         { "<C-z>", desc = "Visual Multi select all" },
    --         { "<C-n>", mode = { "n", "x" }, desc = "visual multi" },
    --     },
    --     config = function()
    --         if vim.o.background == "dark" then
    --             vim.g.VM_theme = 'iceblue'
    --         else
    --             vim.g.VM_theme = 'lightblue2'
    --         end
    --     end,
    --     init = function()
    --         vim.g.VM_highlight_matches = 'underline'
    --         vim.g.VM_maps = {
    --             ["Find Under"]         = "<C-n>",
    --             ["Find Subword Under"] = "<C-n>",
    --             ["Select All"]         = "<C-z>",
    --             ["Add Cursor Up"]      = "<C-Up>",
    --             ["Add Cursor Down"]    = "<C-Down>",
    --         }
    --     end,
    -- },
    -- }}}
    -- {{{ nvim-lualine/lualine.nvim
    {
        'nvim-lualine/lualine.nvim',
        event = "VeryLazy",
        config = function()

            local function modified()
                if vim.bo.modified then
                    return '[+]'  -- +
                elseif vim.bo.modifiable == false or vim.bo.readonly == true then
                    return '-'
                end
                return ''
            end

            local function search_result()
                if vim.v.hlsearch == 0 then
                    return ''
                end
                local last_search = vim.fn.getreg('/')
                if not last_search or last_search == '' then
                    return ''
                end
                local searchcount = vim.fn.searchcount { maxcount = 9999 }
                return last_search .. '(' .. searchcount.current .. '/' .. searchcount.total .. ')'
            end

            require('lualine').setup {
                options = {
                    icons_enabled = true,
                    theme = 'auto',
                    component_separators = { left = '', right = '' },
                    section_separators = { left = '', right = ''},
                    disabled_filetypes = {
                        statusline = { 'snacks_dashboard', 'startify' },
                        winbar = { 'snacks_dashboard' },
                    },
                    ignore_focus = {},
                    always_divide_middle = true,
                    globalstatus = false,
                    refresh = {
                        statusline = 100,
                        tabline = 100,
                        winbar = 100,
                    }
                },
                sections = {
                    lualine_a = {
                        {
                            'windows',
                            use_mode_colors = true,
                            show_filename_only = true,
                            show_modified_status = false,
                            mode = 0,
                            max_length = vim.o.columns * 2 / 3,
                            symbols = {
                                modified = ' [+]',  -- 🈚, [+], , ' [𝓐 ]'
                                alternate_file = '#',
                                directory =  '',
                            },
                            filetype_names = {
                                startuptime = '⏳',
                            },
                            padding = { right = 1 },  -- 该组件右侧空白长度
                        },
                        {   modified, color = { fg = '#ca1243', gui = 'bold' }, padding = { left = 0 }, },  -- bg = '#ca1243'
                    },
                    lualine_b = {
                        {
                            'branch', icon = {'', align='right', color={fg='#ff8800'}},
                        },  --  
                        {
                            'diff',
                            symbols = {added = '+', modified = '~', removed = '-'},
                        },
                        {
                            'diagnostics',
                            sources = { "nvim_diagnostic" },
                            sections = { "error", "warn", "hint", "info" },
                            symbols = {
                                error = ' ',
                                warn  = ' ',
                                hint  = ' ',
                                info  = ' ',
                            },
                            colored = true,
                            update_in_insert = false,
                            always_visible = false,
                            cond = function()
                                return vim.diagnostic.is_enabled()
                            end,
                        },
                    },
                    lualine_c = {
                        {
                            'filename',
                            file_status = false,
                            newfile_status = false,
                            path = 2,
                            shorting_target = 40,
                        },
                    },
                    lualine_x = {
                        {
                            '%S',
                        },
                        {
                            'encoding',
                        },
                        {
                            search_result,
                        },
                        {
                            'filetype',
                            colored = true,
                            icon_only = true,
                        },
                    },  -- 'os.date("%H:%M %a")'
                    lualine_y = { '%c' },
                    lualine_z = { '%l - %L' },
                },
                extensions = {
                    "neo-tree"
                }
            }

            --Match colorscheme
            local max_lualine_theme_frappe_transparent = require('lualine_custom_theme').max_lualine_theme_frappe_transparent
            local max_lualine_theme_latte_transparent  = require('lualine_custom_theme').max_lualine_theme_latte_transparent
            local max_lualine_theme_frappe             = require('lualine_custom_theme').max_lualine_theme_frappe
            local max_lualine_theme_latte              = require('lualine_custom_theme').max_lualine_theme_latte
            local max_lualine_theme_macchiato          = require('lualine_custom_theme').max_lualine_theme_macchiato
            local max_lualine_theme_mocha              = require('lualine_custom_theme').max_lualine_theme_mocha

            if vim.fn.has('gui_running') == 1 then
                if vim.g.colors_name == 'catppuccin-frappe' then
                    require'lualine'.setup {options = { theme = max_lualine_theme_frappe }}
                elseif vim.g.colors_name == 'catppuccin-macchiato' then
                    require'lualine'.setup {options = { theme = max_lualine_theme_macchiato }}
                elseif vim.g.colors_name == 'catppuccin-mocha' then
                    require'lualine'.setup {options = { theme = max_lualine_theme_mocha }}
                elseif vim.g.colors_name == 'catppuccin-latte' then
                    require'lualine'.setup {options = { theme = max_lualine_theme_latte }}
                end
            else
                if vim.g.colors_name == 'catppuccin-frappe' then
                    require'lualine'.setup {options = { theme = max_lualine_theme_frappe_transparent }}
                elseif vim.g.colors_name == 'catppuccin-latte' then
                    require'lualine'.setup {options = { theme = max_lualine_theme_latte_transparent }}
                end
            end
        end,
    },
    -- }}}
    -- {{{ dstein64/vim-startuptime
    {
        "dstein64/vim-startuptime",
        keys = { { "<F12>", mode = { "n" }, ":StartupTime<CR>", desc = "StartupTime" } },
        init = function()
            vim.g.startuptime_tries = 10
        end,
    },
    -- }}}
    -- {{{ arecarn/vim-crunch
    {
        "arecarn/vim-crunch",
        keys = {
            { "<leader> ", mode = "n", "<Plug>(crunch-operator-line)", desc = "Calculator" },
            { "<leader> ", mode = "x", "<Plug>(visual-crunch-operator)", desc = "Calculator" },
        },
    },
    -- }}}
    -- {{{ sustech-data/wildfire.nvim
    {
        "sustech-data/wildfire.nvim",
        keys = { "<CR>" },
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("wildfire").setup({
                surrounds = {
                    { "(", ")" },
                    { "{", "}" },
                    { "<", ">" },
                    { "[", "]" },
                },
                keymaps = {
                    init_selection = "<CR>",
                    node_incremental = "<CR>",
                    node_decremental = "<BS>",
                },
            })
        end,
    },
    -- }}}
    -- {{{ AndrewRadev/linediff.vim
    {
        "AndrewRadev/linediff.vim",
        keys = { { "<leader>dl", mode = { "n", "v" }, ":Linediff<CR>", desc = "[D]iff [L]ine" } },
    },
    -- }}}
    -- {{{ alpertuna/vim-header
    {
        "alpertuna/vim-header",
        keys = { { "<F10>", mode = { "n" }, ":AddHeader<CR>", desc = "Add Header" } },
        config = function()
            vim.g.header_field_author           = 'Max'
            vim.g.header_field_author_email     = 'ismaxiaolong@gmail.com'
            vim.g.header_field_timestamp_format = '%Y.%m.%d'
            vim.g.header_field_modified_by      = 0
            vim.g.header_field_license_id       = ''
        end,
    },
    -- }}}
    -- {{{ iqxd/vim-mine-sweeping
    -- { "iqxd/vim-mine-sweeping", cmd = "MineSweep" },
    -- }}}
    -- {{{ Yggdroot/LeaderF
    {
        "Yggdroot/LeaderF",
        -- build = ":LeaderfInstallCExtension",
        event = { "BufReadPre", "BufNewFile" },
        cmd = { "Leaderf" },
        keys = {
            -- { "<leader>fs", mode = { "n" }, ":LeaderfFile :/<left><left>", desc = "File by Path" },
            -- { "<leader>fp", mode = { "n" }, "<cmd>Leaderf rg<cr>", desc = "Fuzzy word" },
            -- { "<leader>ff", mode = { "n" }, "<cmd>Leaderf file<cr>", desc = "[F]ile" },
            -- { "<leader>fg", mode = { "n" }, "<cmd>Leaderf git<cr>", desc = "[G]it" },
            -- { "<leader>fl", mode = { "n" }, "<cmd>Leaderf line<cr>", desc = "[L]ine" },
            -- { "<leader>fc", mode = { "n" }, "<cmd>Leaderf colorscheme<cr>", desc = "[C]olorscheme" },
            -- { "<leader>fh", mode = { "n" }, "<cmd>Leaderf searchHistory<cr>", desc = "Search [H]istory" },
            { "<localleader>T", mode = { "n" }, "<cmd>Leaderf bufTag<cr>", desc = "[T]ag" },
            { "<localleader>F", mode = { "n" }, "<cmd>Leaderf function<cr>", desc = "[F]unction" },
            { "<leader>fr", mode = { "n" }, "<cmd>Leaderf mru<cr>", desc = "[r]ecently Files" },
            { "<localleader>r", mode = { "n" }, "<cmd>Leaderf mru<cr>", desc = "[r]ecently Files" },
            -- { "<leader>fb", mode = { "n" }, "<cmd>Leaderf buffer<cr>", desc = "[B]uffer" },
            -- { "<leader>fq", mode = { "n" }, "<cmd>Leaderf quickfix<cr>", desc = "[Q]uickfix list" },
        },
        init = function()
            vim.g.Lf_ShortcutF = ""
            vim.g.Lf_ShortcutB = ""
        end,
        config = function()
            require('leaderf_PopupTheme_and_Icons')  -- 修改leaderf主题配色和icon
            vim.g.Lf_Ctags = vim.fn.exepath("ctags")
            vim.g.Lf_Rg = vim.fn.exepath("rg")
            vim.g.Lf_CursorBlink  = 0
            vim.g.Lf_ShowDevIcons = 1
            vim.g.Lf_SpacesAfterIcon = ' '
            vim.g.Lf_DevIconsFont = "Delugia Mono"
            vim.g.Lf_ReverseOrder = 1
            vim.g.Lf_HideHelp = 1
            vim.g.Lf_UseCache = 1
            vim.g.Lf_UseMemoryCache = 1
            vim.g.Lf_UseVersionControlTool = 0
            vim.g.Lf_IgnoreCurrentBufferName = 1
            vim.g.Lf_WorkingDirectoryMode = 'Ac'
            vim.g.Lf_DefaultMode = 'NameOnly'
            vim.g.Lf_PreviewCode = 1
            vim.g.Lf_PreviewInPopup = 1
            vim.g.Lf_StlSeparator = { left = "", right = "" }  -- left = "", right = ""
            vim.g.Lf_JumpToExistingWindow = 0
            vim.g.Lf_PreviewResult = {
                File        = 1,
                Buffer      = 0,
                Mru         = 0,
                Tag         = 0,
                BufTag      = 1,
                Function    = 1,
                Line        = 1,
                Colorscheme = 0,
                Rg          = 1,
                Gtags       = 0,
            }-- 0:不自动预览; 1:自动预览
            vim.g.Lf_NeedCacheTime = 0.1  -- cache the files list,if time > 0.1s.
            vim.g.Lf_CacheDirectory = vim.fn.has("unix") == 1
            and vim.fn.expand("~/dotfiles_wsl/.config/nvim/support/.cache")
            or "D:/Dotfiles/nvim/nvim/support/.cache"
            vim.g.Lf_MruMaxFiles = 2048
            vim.g.Lf_MruEnableFrecency = 0
            vim.g.Lf_ShowRelativePath = 1
            vim.g.Lf_WildIgnore = {
                dir = { ".svn", ".git", ".hg" },
                file = { "*.sw?", "~$*", "*.bak", "*.exe", "*.o", "*.so", "*.py[co]" },
            }
            -- 使用:LeaderfRg 路径不全时, 默认搜索该文件目录下的文件
            vim.cmd([[command! -bar -nargs=? -complete=dir LeaderfRg Leaderf! rg "" <q-args>]])

            -- 修改预览窗口移动,默认为<C-Up>和<C-Down>,修改为<C-b>和<C-f>,竖直分屏打开文件由<C-]>修改为<C-\>.
            -- 水平分屏打开文件为<C-x>, 竖直分屏为<c-\>, tab打开文件为<C-t>.
            vim.g.Lf_CommandMap = { ['<C-Up>'] = { '<C-b>' }, ['<C-Down>'] = { '<C-f>' }, ['<C-]>'] = { '<C-\\>' } }

            -- Bottom mode & Change statusline color (not popup mode)
            vim.g.Lf_WindowPosition = 'bottom'
            vim.api.nvim_set_hl(0, "Lf_hl_stlName",         { link = "StatuslineNC" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlMode",         { link = "StatuslineNC" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlSeparator0",   { link = "StatuslineNC" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlSeparator1",   { link = "StatuslineNC" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlSeparator2",   { link = "StatuslineNC" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlSeparator3",   { link = "StatuslineNC" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlSeparator4",   { link = "StatuslineNC" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlSeparator5",   { link = "StatuslineNC" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlLineInfo",     { link = "Statusline" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlRegexMode",    { link = "StatuslineNC" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlFullPathMode", { link = "StatuslineNC" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlFuzzyMode",    { link = "StatuslineNC" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlBlank",        { link = "Statusline" })
            vim.api.nvim_set_hl(0, "Lf_hl_stlTotal",        { link = "Statusline" })

            if vim.fn.has('gui_running') == 1 then
                if vim.o.background == "dark" then
                    vim.api.nvim_set_hl(0, "Lf_hl_stlCategory",     { bg="#303446", fg="#429940", bold=true, italic=true } )  --2 domain
                    vim.api.nvim_set_hl(0, "Lf_hl_stlNameOnlyMode", { bg="#303446", fg="#737994" } )                          --3 domain
                    vim.api.nvim_set_hl(0, "Lf_hl_stlCwd",          { fg="#b09a6f" } )                                        --4 domain
                else
                    vim.api.nvim_set_hl(0, "Lf_hl_stlCategory",     { bg="#e1e2e7", fg="#8839ef", bold=true, italic=true } )  --2 domain
                    vim.api.nvim_set_hl(0, "Lf_hl_stlNameOnlyMode", { bg="#e1e2e7", fg="#838ba7" } )                          --3 domain
                    vim.api.nvim_set_hl(0, "Lf_hl_stlCwd",          { bg="#e1e2e7", fg="#de6d78" } )                          --4 domain
                end
            else
                if vim.o.background == "dark" then
                    vim.api.nvim_set_hl(0, "Lf_hl_stlCategory",     { bg=nil, fg="#429940", bold=true, italic=true } )  --2 domain
                    vim.api.nvim_set_hl(0, "Lf_hl_stlNameOnlyMode", { bg=nil, fg="#737994" } )                          --3 domain
                    vim.api.nvim_set_hl(0, "Lf_hl_stlCwd",          { bg=nil, fg="#b09a6f" } )                          --4 domain
                else
                    vim.api.nvim_set_hl(0, "Lf_hl_stlCategory",     { bg=nil, fg="#8839ef", bold=true, italic=true } )  --2 domain
                    vim.api.nvim_set_hl(0, "Lf_hl_stlNameOnlyMode", { bg=nil, fg="#838ba7" } )                          --3 domain
                    vim.api.nvim_set_hl(0, "Lf_hl_stlCwd",          { bg=nil, fg="#de6d78" } )                          --4 domain
                end
            end
        end,
    },
    -- }}}
    -- {{{ voldikss/vim-floaterm
    {
        "voldikss/vim-floaterm",
        cmd = { "FloatermNew", "FloatermSend", "FloatermToggle", "FloatermNext", "FloatermPrev" },
        config = function()
            if vim.o.background == "dark" then
                vim.api.nvim_set_hl(0, "FloatermBorder", { fg = "#89a0c3", bg = "#303446" })
            else
                vim.api.nvim_set_hl(0, "FloatermBorder", { fg = "#40a02b", bg = "#e1e2e7" })
            end
        end,
        init = function()
            vim.g.floaterm_wintype = 'float'
            vim.g.floaterm_title = '─────  Terminal [$1|$2] '
            vim.g.floaterm_borderchars = "─│─│╭╮╯╰"
            vim.g.floaterm_autoclose = 0
            vim.g.floaterm_keymap_kill = '<C-q>'
            vim.g.floaterm_keymap_next = '<leader>tn'
            vim.g.floaterm_shell = vim.fn.has("unix") == 1
            and "/bin/bash"
            or pwsh_exe
            -- 从':terminal '中打开外部nvim中的文件的命令。
            vim.g.floaterm_opener = 'edit'  -- 'edit', 'split', 'vsplit', 'tabe', 'drop'
            neomap("n","<leader>to",":FloatermNew --position=center --width=0.9 --height=0.9<CR>", { desc = 'New Term' })
            -- neomap("n","<localleader>e",":FloatermNew! --position=center --width=0.9 --height=0.9 --autoclose=1 lfcd<CR>") --slower
            -- neomap("n","<localleader>e",":FloatermNew --position=center --width=0.9 --height=0.9 --autoclose=1 lfcd<CR>") --faster
            -- neomap("n","<localleader>e",":FloatermNew --position=center --width=0.99 --height=0.99 --autoclose=1 yazi<CR>", { desc = 'Yazi' }) --faster
            neomap("n","<leader>tt",":FloatermToggle<CR>", { desc = '[T]oggle Term' })
            neomap("n","<leader>tr",":FloatermNew<CR>rg.exe<Space>" , { desc = '[R]g' })
            neomap('n', '<M-o>', ':FloatermNew SumatraPdf <C-r><C-l><CR>', {})
            -- Lazygit. 首先在系统安装'jesseduffield/lazygit'
            -- lazygit的配置文件'C:\Users\ThinkPad\AppData\Roaming\lazygit\config.yml'
            -- neomap("n","<leader>gg",":FloatermNew --position=center --width=0.99 --height=0.99 --autoclose=1 Lazygit<CR>", { desc = 'Lazy[G]it' }) --faster
            neomap("n","<leader>tj",":FloatermNext<CR>", { desc = 'Next Term' } )
            neomap("n","<leader>tk",":FloatermPrev<CR>", { desc = 'Prev Term' } )

            vim.cmd([[
                augroup Compiler_code
                au!

                au FileType floaterm nnoremap <buffer> <Esc> :q<CR>

                " Python：Ctrl + Enter 运行当前文件
                au FileType python nnoremap <silent><buffer><C-CR> :FloatermNew --width=0.8 --height=1.0 "]]
                .. python_exe ..
                [[" "%:p"<CR>

                " Python REPL (IPython)
                nnoremap <leader>tp :FloatermNew --width=0.5 --wintype=vsplit --name=repl --position=rightbelow ]]
                .. python_exe ..
                [[ -m IPython<CR>

                " Matlab
                au FileType matlab nnoremap <silent><buffer><C-CR> :w<CR>:!matlab -nosplash -nodesktop -r "run('%:p')"<CR><CR>

                " Fortran
                au FileType fortran nnoremap <silent><buffer><C-CR> :FloatermNew<CR>compilervars.bat intel64<CR>ifort<Space>

                " Typst
                au BufRead,BufNewFile *.typ setlocal filetype=typst
                " au FileType typst nnoremap <silent><buffer><C-CR> :FloatermNew --height=1.0 typst watch %:p<CR>
                au FileType typst nnoremap <silent><buffer><C-CR> :FloatermNew --height=1.0 typst watch "%:p"<CR>
                au FileType typst nnoremap <silent> <M-v> :call jobstart(['sumatrapdf', expand('%:r') . '.pdf'], {'detach': v:true})<CR>

                augroup END
            ]])

            -- 发送代码到 IPython
            local function send_to_repl(code, multiline)
                local buf = vim.fn["floaterm#terminal#get_bufnr"]("repl")
                if buf < 0 then return end

                local chan = vim.bo[buf].channel

                if multiline then
                    -- 多行代码：使用 Bracketed Paste 保留缩进
                    vim.fn.chansend(chan, "\27[200~" .. code .. "\27[201~")
                    vim.defer_fn(function()
                        vim.fn.chansend(chan, "\r")
                    end, 100)
                else
                    -- 单行代码
                    vim.fn.chansend(chan, code .. "\r")
                end
            end

            -- 普通模式：发送当前行
            vim.keymap.set("n", "<leader>w", function()
                send_to_repl(vim.api.nvim_get_current_line(), false)
            end, { silent = true })

            -- 可视模式：发送选中的代码块
            vim.keymap.set("x", "<leader>w", function()
                local start_line = vim.fn.line("v")
                local end_line = vim.fn.line(".")
                local lines = vim.api.nvim_buf_get_lines(
                    0, math.min(start_line, end_line) - 1,
                    math.max(start_line, end_line), false
                )
                send_to_repl(table.concat(lines, "\n"), true)
            end, { silent = true })
        end,
    },
    -- }}}
    -- {{{ iamcco/markdown-preview.nvim
    {
        "iamcco/markdown-preview.nvim",
        ft = "markdown",
        build = function() vim.fn["mkdp#util#install"]() end,
        init = function()
            vim.g.mkdp_auto_close = 0
            --设置预览代码高亮(绝对路径)
            if vim.fn.has("unix") == 1 then
                vim.g.mkdp_markdown_css = vim.fn.expand("~/dotfiles_wsl/.config/nvim/support/github-markdown.css")
                vim.g.mkdp_highlight_css = vim.fn.expand("~/dotfiles_wsl/.config/nvim/support/markdown.css")
            else
                vim.g.mkdp_markdown_css = "D:/Dotfiles/nvim/nvim/support/github-markdown.css"
                vim.g.mkdp_highlight_css = "D:/Dotfiles/nvim/nvim/support/markdown.css"
                -- vim.g.mkdp_highlight_css = "D:/Dotfiles/nvim/nvim/support/markdown_highlight_solarized_dark.css"
            end
            vim.g.mkdp_theme = "light"  --"dark", 若不设置则和系统一致

            vim.cmd[[
            augroup markdown_preview
            au!
            au FileType markdown nnoremap <silent><C-CR> <Plug>MarkdownPreview
            augroup END
            ]]
        end,
    },
    -- }}}
    -- {{{ OXY2DEV/markview.nvim
    {
        "OXY2DEV/markview.nvim",
        ft = {"markdown", "typst"},
        opts = {
            preview = {
                callbacks = {
                    -- Markview 默认使用 conceallevel=3。
                    -- Markdown 为了显示反引号、链接标记等原始语法，强制设为 0；
                    -- Typst 等其他文件类型保持 Markview 默认的 conceallevel=3。
                    on_attach = function(buf, wins)
                        local level = vim.bo[buf].filetype == "markdown" and 0 or 3

                        for _, win in ipairs(wins) do
                            vim.wo[win].conceallevel = level
                        end
                    end,

                    -- Markview 重新启用预览时重新设置，
                    -- 避免窗口从 Markdown 切换到 Typst 后继承 conceallevel=0。
                    on_enable = function(buf, wins)
                        local level = vim.bo[buf].filetype == "markdown" and 0 or 3

                        for _, win in ipairs(wins) do
                            vim.wo[win].conceallevel = level
                        end
                    end,

                    -- 模式切换时保持：
                    -- Markdown = 0，其他文件类型 = 3。
                    on_mode_change = function(buf, wins, _)
                        local level = vim.bo[buf].filetype == "markdown" and 0 or 3

                        for _, win in ipairs(wins) do
                            vim.wo[win].conceallevel = level
                        end
                    end,
                },
            },
            markdown = {
                code_blocks = { enable = false },       -- 保留 ``` 代码块原始形式
            },
            markdown_inline = {
                inline_codes = { enable = false },      -- 保留 `行内代码` 的反引号
            },
            typst = {
                symbols = { enable = false },          -- 数学符号（β、∑、∇ 等）
                subscripts = { enable = false },       -- 下标
                superscripts = { enable = false },     -- 上标
                math_blocks = { enable = false },      -- 块公式
                math_spans = { enable = false },       -- 行内公式
                reference_links = { enable = false },  -- 文献/标签引用
            },
        },
    },
    -- }}}
    -- {{{ chomosuke/typst-preview.nvim
    {
        'chomosuke/typst-preview.nvim',
        ft = 'typst',
        version = '1.*',
        keys = {
            { "<leader>p", "<cmd>TypstPreview<CR>", ft = "typst", desc = "typst-preview" },
        },
        config = function()
            require("typst-preview").setup {
                invert_colors = 'never',  -- never, always, auto
                dependencies_bin = {
                    tinymist = vim.fn.has("win32") == 1 and 'tinymist.cmd' or 'tinymist',
                },
            }
            if vim.fn.has("win32") == 1 then
                local typst_utils = require("typst-preview.utils")
                typst_utils.visit = function(link)
                    vim.fn.jobstart({"explorer.exe", "http://" .. link})
                end
            end
        end,
    },
    -- }}}
    -- {{{ lervag/vimtex
    {
        "lervag/vimtex",
        ft = {"tex", "latex", "bib"},
        keys = {
            { "<localleader>li", "<plug>(vimtex-info)", mode = "n" ,ft = { "tex", "latex", "bib" }},
            { "<localleader>lt", "<plug>(vimtex-toc-open)", mode = "n" ,ft = { "tex", "latex", "bib" } },
            { "<localleader>lT", "<plug>(vimtex-toc-toggle)", mode = "n" ,ft = { "tex", "latex", "bib" } },
            { "<localleader>lv", "<plug>(vimtex-view)", mode = "n" ,ft = { "tex", "latex", "bib" } },
            { "<localleader>ll", "<plug>(vimtex-compile)", mode = "n", desc = 'Compile' ,ft = { "tex", "latex", "bib" } },
            { "<localleader>lo", "<plug>(vimtex-compile-output)", mode = "n" ,ft = { "tex", "latex", "bib" } },
            { "<localleader>lg", "<plug>(vimtex-status)", mode = "n" ,ft = { "tex", "latex", "bib" } },
            { "<localleader>lG", "<plug>(vimtex-status-all)", mode = "n" ,ft = { "tex", "latex", "bib" } },
            { "<localleader>lc", "<plug>(vimtex-clean)", mode = "n" ,ft = { "tex", "latex", "bib" } },
            { "<localleader>lC", "<plug>(vimtex-clean-full)", mode = "n" ,ft = { "tex", "latex", "bib" } },
        },
        config = function()
            vim.g.tex_flavor = "latex"
            vim.g.vimtex_quickfix_mode = 1
            vim.g.vimtex_compiler_progname = "nvr"
            vim.g.vimtex_view_reverse_search_edit_cmd = "nvr --remote-silent %f -c %l"
            vim.g.vimtex_compiler_latexmk = {
                continuous = 0, -- 1: save file auto compile and preview
            }
            vim.g.vimtex_compiler_latexmk_engines = { _ = "-xelatex" } --{["_"] = "-lualatex"}
            vim.g.vimtex_view_automatic = 1
            vim.g.vimtex_indent_on_ampersands = 0
            vim.g.vimtex_view_general_viewer = "SumatraPDF"
            vim.g.vimtex_view_general_options = "-reuse-instance -forward-search @tex @line @pdf"
            vim.g.vimtex_fold_enabled = true
            -- Using Treesitter requires these settings
            vim.g.vimtex_syntax_enabled = 0
            vim.g.vimtex_syntax_conceal_disable = 1
            -- neovim ---(highlight)---> pdf by 'lv'
            local function open_sumatra_pdf()
                local pdf_file = vim.fn.expand("%:r") .. ".pdf"
                if vim.fn.filereadable(pdf_file) == 0 then
                    return
                end
                vim.system({
                    "SumatraPDF",
                    "-reuse-instance",
                    pdf_file,
                }, {
                        detach = true,
                    })
            end
            vim.api.nvim_create_autocmd("BufReadPost", {
                pattern = { "*.tex", "*.latex" },
                callback = open_sumatra_pdf,
            })
            -- Disable conceal
            vim.g.vimtex_syntax_conceal = {
                accents = 0,
                cites = 0,
                fancy = 0,
                greek = 0,
                math_bounds = 0,
                math_delimiters = 0,
                math_fracs = 0,
                math_super_sub = 0,
                math_symbols = 0,
                sections = 0,
                styles = 0,
            }
        end,
    },
    -- }}}
    -- {{{ wellle/targets.vim
    { "wellle/targets.vim", keys = { "c", "d", "y", "v"} },
    -- }}}
    -- {{{ chrisbra/csv.vim
    { "chrisbra/csv.vim", ft = "csv" },
    -- }}}
    -- {{{ johnfrankmorgan/whitespace.nvim
    {
        "johnfrankmorgan/whitespace.nvim",
        event = { "BufReadPre", "BufNewFile" },
        keys = {
            { "<leader>di", function() require("whitespace-nvim").trim() end,
                mode = "n", desc = "[d]elete WhiteSpace" },
        },
        config = function()
            vim.api.nvim_set_hl(0, "ExtraWhitespace", { bg = "#E06C75", ctermbg = "red", })
            require("whitespace-nvim").setup({
                highlight = "ExtraWhitespace",
                ignored_filetypes = {
                    "diff", "git", "gitcommit", "unite", "qf", "help", "markdown",
                    "startify", "snacks_dashboard","snacks_picker_input","Trouble",
                },
                ignore_terminal = true,
                return_cursor = true,
            })
        end,
    },
    -- }}}
    -- {{{ lfv89/vim-interestingwords
    {
        "lfv89/vim-interestingwords",
        keys = {
            { "<leader>k", ":call InterestingWords('n')<cr>", mode = { "n" }, desc = 'Toggle Color Word(n)' },
            { "<leader>k", ":call InterestingWords('v')<cr>", mode = { "v" }, desc = 'Toggle Color Word(v)' },
            { "<leader>K", ":call UncolorAllWords()<cr>", mode = { "n" }, desc = 'Uncolor all Word' },
        },
        config = function()
            vim.g.interestingWordsGUIColors = {
                '#78d3cc', '#f0c53f', '#ff8784', '#c5c7f1',
                '#c2d735', '#72b5e4', '#ea8336', '#e43542',
                '#ebab35', '#ebe735', '#aadd32', '#dcca6b',
                '#219286', '#2f569c', '#ffb577', '#5282a4',
                '#edfccf', '#67064c', '#f5bca7', '#95c474',
                '#dece83', '#de9783', '#f2e700', '#e9e9e9',
                '#69636d', '#626b98', '#f5f5a7', '#dcca6b',
                '#b72a83', '#6f2b9d', '#69636d', '#5f569c',
            }
        end,
    },
    -- }}}
    -- {{{ markonm/traces.vim
    {
        "markonm/traces.vim",
        event = { "BufReadPre", "BufNewFile", "InsertEnter", "CmdlineEnter" },
        config = function()
            vim.g.traces_normal_preview = 1
            vim.g.traces_num_range_preview = 1
        end,
    },
    -- }}}
    -- {{{ triglav/vim-visual-increment
    {
        "triglav/vim-visual-increment",
        event = "InsertEnter",
        config = function()
            vim.cmd[[set nrformats=alpha,octal,hex]]
        end,
    },
    -- }}}
    -- {{{ sontungexpt/stcursorword
    { "sontungexpt/stcursorword", event = "BufReadPre", config = true },
    -- }}}
    -- {{{ alvarosevilla95/luatab.nvim
    {
        "alvarosevilla95/luatab.nvim",
        event = "BufReadPre",
        config = function()
            local luatab = require("luatab")
            local helpers = luatab.helpers
            local devicons = require("nvim-web-devicons")

            -- 动态 DevIcon 高亮缓存
            local icon_hl_cache = {}

            -- ============================================================
            -- Luatab colors - Catppuccin Frappe
            -- ============================================================
            local function luatab_palette()
                if vim.o.background == "dark" then
                    return {
                        active_fg       = "#f2d5cf",
                        active_bg       = "#6f4a78",
                        active_index    = "#babbf1",
                        inactive_fg     = "#838ba7",
                        inactive_bg     = "#303446",
                        inactive_index  = "#949cbb",
                        mod_active      = "#ef9f76",
                        mod_inactive    = "#e5c890",
                        fill_bg         = "#303446",
                    }
                end
                return {
                    active_fg       = "#4c4f69",
                    active_bg       = "#d6c6ef",  -- 淡 mauve
                    active_index    = "#8839ef",
                    inactive_fg     = "#7c7f93",
                    inactive_bg     = "#e1e2e7",
                    inactive_index  = "#6c6f85",
                    mod_active      = "#b0102f",
                    mod_inactive    = "#df8e1d",
                    fill_bg         = "#e1e2e7",
                }
            end

            local function set_luatab_highlights()
                local p = luatab_palette()
                vim.api.nvim_set_hl(0, "LuatabActive",           { fg = p.active_fg,      bg = p.active_bg,   bold = true })
                vim.api.nvim_set_hl(0, "LuatabActiveIndex",      { fg = p.active_index,   bg = p.active_bg,   bold = true })
                vim.api.nvim_set_hl(0, "LuatabInactive",         { fg = p.inactive_fg,    bg = p.inactive_bg })
                vim.api.nvim_set_hl(0, "LuatabInactiveIndex",    { fg = p.inactive_index, bg = p.inactive_bg })
                vim.api.nvim_set_hl(0, "LuatabModifiedActive",   { fg = p.mod_active,     bg = p.active_bg,   bold = true })
                vim.api.nvim_set_hl(0, "LuatabModifiedInactive", { fg = p.mod_inactive,   bg = p.inactive_bg })
                vim.api.nvim_set_hl(0, "TabLineFill",            { bg = p.fill_bg })
                icon_hl_cache = {}
            end

            set_luatab_highlights()

            vim.api.nvim_create_autocmd("ColorScheme", {
                group = vim.api.nvim_create_augroup(
                    "LuatabHighlights",
                    { clear = true }
                ),
                callback = set_luatab_highlights,
            })

            -- ============================================================
            -- DevIcon
            -- 保留文件类型颜色，但背景与 Tab 完全一致
            -- ============================================================
            local function tab_icon(bufnr, is_selected)
                local file = vim.api.nvim_buf_get_name(bufnr)

                if file == "" then
                    return ""
                end

                local name = vim.fn.fnamemodify(file, ":t")
                local ext = vim.fn.fnamemodify(name, ":e")

                local icon, color = devicons.get_icon_color(
                    name,
                    ext,
                    { default = true }
                )

                if not icon or not color then
                    return ""
                end

                -- local bg = is_selected and "#6f4a78" or "#303446"

                local p = luatab_palette()
                local bg = is_selected and p.active_bg or p.inactive_bg

                -- 每种 icon 颜色分别创建 Active / Inactive 高亮
                local hl = "LuatabIcon_"
                .. vim.o.background .. "_"
                .. (is_selected and "Active_" or "Inactive_")
                .. color:gsub("#", "")

                if not icon_hl_cache[hl] then
                    vim.api.nvim_set_hl(0, hl, {
                        fg = color,
                        bg = bg,
                    })

                    icon_hl_cache[hl] = true
                end

                return "%#" .. hl .. "#" .. icon
            end

            -- ============================================================
            -- 获取某个 Tab 对应的正常编辑 buffer
            -- 忽略 ScrollView 等 floating window
            -- ============================================================
            local function get_tab_normal_buffer(index)
                local tab = vim.api.nvim_list_tabpages()[index]

                if not tab then
                    return nil
                end

                local current_win = vim.api.nvim_tabpage_get_win(tab)

                if vim.api.nvim_win_is_valid(current_win)
                    and vim.api.nvim_win_get_config(current_win).relative == ""
                then
                    return vim.api.nvim_win_get_buf(current_win)
                end

                for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
                    if vim.api.nvim_win_is_valid(win)
                        and vim.api.nvim_win_get_config(win).relative == ""
                    then
                        return vim.api.nvim_win_get_buf(win)
                    end
                end

                return nil
            end

            luatab.setup({
                separator = function()
                    return ""
                end,

                windowCount = function(index)
                    return index .. " "
                end,

                modified = function(bufnr)
                    return vim.fn.getbufvar(bufnr, "&modified") == 1
                        and "[+] "
                        or ""
                end,

                title = function(bufnr)
                    local file = vim.fn.bufname(bufnr)
                    local buftype = vim.fn.getbufvar(bufnr, "&buftype")
                    local filetype = vim.fn.getbufvar(bufnr, "&filetype")

                    if buftype == "help" then
                        return "help:" .. vim.fn.fnamemodify(file, ":t:r")

                    elseif buftype == "quickfix" then
                        return "quickfix"

                    elseif filetype == "TelescopePrompt" then
                        return "Telescope"

                    elseif buftype == "terminal" then
                        local _, mtch =
                        string.match(file, "term:(.*):(%a+)")

                        return mtch ~= nil
                            and mtch
                            or vim.fn.fnamemodify(vim.env.SHELL, ":t")

                    elseif file == "" then
                        return "[No Name]"

                    else
                        return vim.fn.fnamemodify(file, ":t")
                    end
                end,

                -- ========================================================
                -- 自定义 Tab cell
                -- ========================================================
                cell = function(index)
                    local is_selected = vim.fn.tabpagenr() == index
                    local bufnr = get_tab_normal_buffer(index)

                    if not bufnr then
                        return ""
                    end

                    local index_hl = is_selected
                    and "%#LuatabActiveIndex#"
                    or "%#LuatabInactiveIndex#"

                    local text_hl = is_selected
                    and "%#LuatabActive#"
                    or "%#LuatabInactive#"

                    local modified_hl = is_selected
                    and "%#LuatabModifiedActive#"
                    or "%#LuatabModifiedInactive#"

                    local modified = ""

                    if vim.fn.getbufvar(bufnr, "&modified") == 1 then
                        modified =
                        modified_hl
                        .. "[+] "
                        .. text_hl
                    end

                    return "%"
                        .. index
                        .. "T "
                        .. index_hl
                        .. helpers.windowCount(index)
                        .. text_hl
                        .. helpers.title(bufnr)
                        .. " "
                        .. modified
                        .. tab_icon(bufnr, is_selected)
                        .. "%T"
                        .. helpers.separator(index)
                end,
            })
        end,
    },
    -- }}}
    -- {{{ folke/snacks.nvim
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        init = function()
            -- snacks_dashboard color
            vim.api.nvim_set_hl(0, 'NeovimDashboardLogo1', { fg = '#5b3cc4' })
            vim.api.nvim_set_hl(0, 'NeovimDashboardLogo2', { fg = '#7b4fd6' })
            vim.api.nvim_set_hl(0, 'NeovimDashboardLogo3', { fg = '#9d6ff0' })
            vim.api.nvim_set_hl(0, 'NeovimDashboardLogo4', { fg = '#c77dff' })
            vim.api.nvim_set_hl(0, 'NeovimDashboardLogo5', { fg = '#e38fff' })

            -- 软链接icon颜色
            vim.api.nvim_set_hl(0, "SnacksPickerSymlink", { fg = "#99d1db" })
        end,
        opts = {
            picker = {
                enabled = true,
                layout = { preset = "default" },
                sources = {
                    files = {
                        hidden = true, -- 文件搜索包含隐藏文件/目录
                        exclude = {
                            -- Local cache / runtime data
                            ".cache",
                            ".local/share",
                            ".local/state",
                            ".local/lib",

                            -- Development environments / toolchains
                            ".npm",
                            ".nvm",
                            ".cargo",
                            ".rustup",
                            ".vscode-server",

                            -- SDK / system tools
                            ".texlive2024",
                            ".dotnet",
                            ".landscape",

                            -- Project dependencies / environments
                            "node_modules",
                            "__pycache__",
                            ".venv",
                            "venv",

                            -- Git / build artifacts
                            ".git",
                            "target",
                            "build",
                            "dist",
                        },
                        -- 文件搜索中显示软连接icon
                        format = function(item, picker)
                            local ret = Snacks.picker.format.file(item, picker)

                            local path = Snacks.picker.util.path(item)
                            local stat = path and vim.uv.fs_lstat(path)

                            if stat and stat.type == "link" then
                                table.insert(ret, 1, { " ", "SnacksPickerSymlink", })
                            end
                            return ret
                        end,

                        -- Oil 采用懒加载，Snacks 直接打开目录时 Oil 尚未加载，因此手动交给 Oil 处理
                        confirm = function(picker, item, action)
                            local path = Snacks.picker.util.path(item)
                            local stat = path and vim.uv.fs_stat(path)

                            if stat and stat.type == "directory" then
                                picker:close()

                                vim.schedule(function()
                                    vim.cmd("Oil " .. vim.fn.fnameescape(path))
                                end)

                                return
                            end
                            Snacks.picker.actions.jump(picker, item, action)
                        end,

                    },
                    grep = {
                        hidden = true, -- 全文搜索包含隐藏文件/目录
                        exclude = {
                            -- Local cache / runtime data
                            ".cache",
                            ".local/share",
                            ".local/state",
                            ".local/lib",

                            -- Development environments / toolchains
                            ".npm",
                            ".nvm",
                            ".cargo",
                            ".rustup",
                            ".vscode-server",

                            -- SDK / system tools
                            ".texlive2024",
                            ".dotnet",
                            ".landscape",

                            -- Project dependencies / environments
                            "node_modules",
                            "__pycache__",
                            ".venv",
                            "venv",

                            -- Git / build artifacts
                            ".git",
                            "target",
                            "build",
                            "dist",
                        },
                    },
                },
                win = {
                    input = {
                        keys = {
                            ["\\"] = { "edit_vsplit", mode = { "i", "n" } },
                            ["|"] = { "edit_split", mode = { "i", "n" } },
                            ["<c-t>"] = { "edit_tab", mode = { "i", "n" } },
                        },
                    },
                },
            },
            bigfile = { enabled = true },
            quickfile = { enabled = true },
            indent = {
                enabled = true,
                indent = {
                    char = "¦", -- | ¦ ┆ ┊ │ 
                    hl = "LineNr",
                },
                animate = { enabled = false },
                scope = { enabled = true, hl = "LineNr", char = "│" },
                chunk = {
                    enabled = true,
                    char = {
                        corner_top = "╭",
                        corner_bottom = "╰",
                        horizontal = "─",
                        vertical = "│",
                        arrow = ">",
                    },
                },
                blank = {
                    char = ' ',
                },
            },
            dashboard = {
                enabled = true,
                preset = {
                    keys = {
                        { icon = "  ", key = "i", desc = "New File", action = ":ene | startinsert" },
                        -- { icon = "  ", key = "f", desc = "Find File", action = ":Leaderf file" },
                        { icon = "  ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
                        { icon = "  ", key = "s", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
                        { icon = "  ", key = "r", desc = "Recently Files", action = ":Leaderf mru" },
                        { icon = "💤 ", key = "l", desc = "Manage Plugins", action = ":Lazy", enabled = package.loaded.lazy ~= nil },  --  鈴💤
                        {
                            icon = "  ",
                            key = "d",
                            desc = "Dotfiles",
                            action = function()
                                local init = vim.fn.resolve(vim.fn.expand("$MYVIMRC"))
                                local config_dir = vim.fs.dirname(init)
                                Snacks.dashboard.pick("files", {
                                    cwd = config_dir,
                                })
                            end,
                        },
                        { icon = "  ", key = "q", desc = "Quit", action = ":qa" },  --  
                    },
                },
                sections = {
                    { text = { [[     ▄████▄              ▒▒▒▒▒       ▒▒▒▒▒       ]], hl = 'NeovimDashboardLogo1' }, align = 'center' }, ---@diagnostic disable-line
                    { text = { [[    ███▄█▀              ▒ ▄▒ ▄▒     ▒ ▄▒ ▄▒      ]], hl = 'NeovimDashboardLogo2' }, align = 'center' }, ---@diagnostic disable-line
                    { text = { [[   ▐████     █  █  █   ▒▒▒▒▒▒▒▒▒   ▒▒▒▒▒▒▒▒▒     ]], hl = 'NeovimDashboardLogo3' }, align = 'center' }, ---@diagnostic disable-line
                    { text = { [[    █████▄             ▒▒▒▒▒▒▒▒▒   ▒▒▒▒▒▒▒▒▒     ]], hl = 'NeovimDashboardLogo4' }, align = 'center' }, ---@diagnostic disable-line
                    { text = { [[     ▀████▀            ▒ ▒ ▒ ▒ ▒   ▒ ▒ ▒ ▒ ▒    ]], hl = 'NeovimDashboardLogo5' }, align = 'center' }, ---@diagnostic disable-line
                    { text = { [[                                                 ]], hl = 'NeovimDashboardLogo1' }, align = 'center' }, ---@diagnostic disable-line
                    { padding = 1 },
                    -- { section = "header" },
                    { section = 'keys', gap = 1, padding = 1 },
                    { section = 'startup' },
                },
            },
        },
        keys = {
            { "<leader>ff", ":lua Snacks.picker.files()<CR>",   mode = { "n" }, desc = '[F]ile' },
            { "<leader>fs", ":lua Snacks.picker('live_grep')<CR>", mode = { "n" }, desc = 'Fuzzy word' },
            { "<leader>fc", ":lua Snacks.picker.colorschemes()<CR>", mode = { "n" }, desc = "Colorschemes" },
            { "<leader>fl", ":lua Snacks.picker.lines()<CR>", mode = { "n" }, desc = "[L]ine" },
            -- { "<leader>fh", ":lua Snacks.picker.search_history()<CR>", mode = { "n" }, desc = "Search [H]istory" },
            { "<leader>fh", ":lua Snacks.picker.help()<CR>", mode = { "n" }, desc = "Search in [H]elp" },
            { "<leader>fg", ":lua Snacks.picker.git_diff()<CR>", mode = { "n" }, desc = "[G]it diff" },
            { "<leader>fk", ":lua Snacks.picker.keymaps()<CR>", mode = { "n" }, desc = "[K]eymaps" },

            { "<leader>gg", function() Snacks.lazygit({ cwd = Snacks.git.get_root() }) end, mode = { "n" }, desc = "Lazy[G]it", silent = true },
        },
    },
    -- }}}
    -- {{{ windwp/nvim-autopairs
    {
        'windwp/nvim-autopairs',
        event = "InsertEnter",
        config = function()
            require("nvim-autopairs").setup({})
            local Rule = require("nvim-autopairs.rule")
            require("nvim-autopairs").add_rule(Rule("$", "$", "typst"))
        end
    },
    -- }}}
    -- {{{ karb94/neoscroll.nvim
    {
        "karb94/neoscroll.nvim",
        event = "BufReadPre",
        config = function()
            local neoscroll = require('neoscroll')
            local scroll_keymap = {
                ["<C-u>"] = function() neoscroll.ctrl_u({ duration = 45; easing = 'sine' }) end;
                ["<C-d>"] = function() neoscroll.ctrl_d({ duration = 45; easing = 'sine' }) end;
                ["<C-b>"] = function() neoscroll.ctrl_b({ duration = 90; easing = 'circular' }) end;
                ["<C-f>"] = function() neoscroll.ctrl_f({ duration = 90; easing = 'circular' }) end;
                ["<C-y>"] = function() neoscroll.scroll(-0.1, { move_cursor=false; duration = 20 }) end;
                ["<C-e>"] = function() neoscroll.scroll(0.1, { move_cursor=false; duration = 20 }) end;
                ["zt"]    = function() neoscroll.zt({ half_win_duration = 90 }) end;
                ["zz"]    = function() neoscroll.zz({ half_win_duration = 90 }) end;
                ["zb"]    = function() neoscroll.zb({ half_win_duration = 90 }) end;
            }
            local scroll_modes = { 'n', 'v', 'x' }
            for key, func in pairs(scroll_keymap) do
                vim.keymap.set(scroll_modes, key, func)
            end
        end,
    },
    -- }}}
    -- {{{ dstein64/nvim-scrollview
    {
        "dstein64/nvim-scrollview",
        event = "BufReadPre",
        keys = {
            { "]]", "<Cmd>ScrollViewNext<cr>",  mode = { "n" }, desc = "Next sign" },
            { "[[", "<Cmd>ScrollViewPrev<cr>",  mode = { "n" }, desc = "Prev sign" },
            { "[\\", "<Cmd>ScrollViewFirst<cr>", mode = { "n" }, desc = "First sign" },
            { "]\\", "<Cmd>ScrollViewLast<cr>",  mode = { "n" }, desc = "Last sign" },
        },
        config = function()
            -- Scrollview colors
            if vim.o.background == "light" then
                vim.api.nvim_set_hl(0, "ScrollView", { bg = "#9399ad" })
                vim.api.nvim_set_hl(0, "ScrollViewCursor", { fg = "#b45f06", bg = nil, })
                vim.api.nvim_set_hl(0, "ScrollViewSearch", { fg = "#b42345", bg = nil, })
                vim.api.nvim_set_hl(0, "ScrollViewHover", { bg = "#6c6f85", })
            else
                vim.api.nvim_set_hl(0, "ScrollViewHover", { bg = "#949cbb", })
            end
            require("scrollview").setup {
                excluded_filetypes = { 'snacks_dashboard', 'neo-tree','mason','floaterm' },
                winblend = 50,
                -- winblend_gui = 0,
                -- signs_on_startup = {'all'},
                signs_on_startup = {
                    "conflicts",
                    "cursor",
                    "diagnostics",
                    "folds",
                    "loclist",
                    "marks",
                    "quickfix",
                    "search",
                    "spell",
                    -- "textwidth",
                    -- "trail",
                },
                -- cursor_symbol = "•",
                diagnostics_error_symbol = '',  --󰨓
                diagnostics_warn_symbol  = '',  --󰨓
                diagnostics_hint_symbol  = '',  --󰨓
                diagnostics_info_symbol  = '',  --󰨓
            }

            -- 自定义显示的diagnostics icon
            vim.g.scrollview_diagnostics_severities = {
                vim.diagnostic.severity.ERROR,
                -- vim.diagnostic.severity.WARN,
                -- vim.diagnostic.severity.INFO,
                -- vim.diagnostic.severity.HINT,
            }

            require("scrollview.contrib.gitsigns").setup {
                add_priority = 100,
                change_priority = 100,
                delete_priority = 100,
                -- add_symbol = '│',
                -- change_symbol = '│',
                -- delete_symbol = '_',
            }
        end,
    },
    -- }}}
    -- {{{ kevinhwang91/nvim-hlslens
    {
        "kevinhwang91/nvim-hlslens",
        event = { "InsertEnter", "CmdlineEnter" },
        config = function()
            require('hlslens').setup({
                override_lens = function(render, posList, nearest, idx, relIdx)
                    local sfw = vim.v.searchforward == 1
                    local indicator, text, chunks
                    local absRelIdx = math.abs(relIdx)
                    if absRelIdx > 1 then
                        indicator = ('%d%s'):format(absRelIdx, sfw ~= (relIdx > 1) and '▲' or '▼')
                    elseif absRelIdx == 1 then
                        indicator = sfw ~= (relIdx == 1) and '▲' or '▼'
                    else
                        indicator = ''
                    end

                    local lnum, col = unpack(posList[idx])
                    if nearest then
                        local cnt = #posList
                        if indicator ~= '' then
                            text = ('[%s %d/%d]'):format(indicator, idx, cnt)
                        else
                            text = ('[%d/%d]'):format(idx, cnt)
                        end
                        chunks = {{' ', 'Ignore'}, {text, 'HlSearchLensNear'}}
                    else
                        text = ('[%s %d]'):format(indicator, idx)
                        chunks = {{' ', 'Ignore'}, {text, 'HlSearchLens'}}
                    end
                    render.setVirt(0, lnum - 1, col - 1, chunks, nearest)
                end,
            })
            --mapping
            -- vim.cmd[[nnoremap <leader>/ /\<<C-R>=expand("<cword>")<CR>\><left><left>]]
            neomap('n', "<leader>/", [[:/\<<C-R>=expand("<cword>")<CR>\><left><left>]], { desc = 'Search <Pattern>' })
            --color
            if vim.o.background == "dark" then
                vim.api.nvim_set_hl(0, "IncSearch", { fg = "#000000", bg = "#d73a4a", bold = true })
                vim.api.nvim_set_hl(0, "CurSearch", { fg = "#000000", bg = "#d73a4a", bold = true }) -- set hlslens color
            else
                vim.api.nvim_set_hl(0, "IncSearch", { fg = "#000000", bg = "#e78284", bold = true })
                vim.api.nvim_set_hl(0, "CurSearch", { fg = "#000000", bg = "#e78284", bold = true }) -- set hlslens color
            end
        end,
    },
    -- }}}
    -- {{{ b3nj5m1n/kommentary
    {
        "b3nj5m1n/kommentary",
        keys = {
            { "<leader>cc", "<Plug>kommentary_line_increase",   mode = { "n" }, desc = '[C]omment' },
            { "<leader>cc", "<Plug>kommentary_visual_increase", mode = { "x" }, desc = '[C]omment' },
            { "<leader>ci", "<Plug>kommentary_line_decrease",   mode = { "n" }, desc = 'Uncomment' },
            { "<leader>ci", "<Plug>kommentary_visual_decrease", mode = { "x" }, desc = 'Uncomment' },
        },
        config = function()
            require('kommentary.config').configure_language({"lua"}, {
                prefer_single_line_comments = true,
            })
            vim.g.kommentary_create_default_mappings = false
        end,
    },
    -- }}}
    -- {{{ nvim-tree/nvim-web-devicons
    {
        "nvim-tree/nvim-web-devicons",
        branch = "master",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            -- 设置icon (lualine, neo-tree, Oil)
            require('nvim_web_devicons_edit_icons')
        end,
    },
    -- }}}
    -- {{{ nvim-mini/mini.align
    {
        "nvim-mini/mini.align",
        version = "*",
        keys = {
            { mode = { 'x' }, '<leader>a', desc = '[A]lign' },
            { mode = { 'x' }, '<leader>A', desc = 'Interactive [A]lign' },
        },
        config = function()
            require('mini.align').setup({
                mappings = {
                    start = '<leader>a',
                    start_with_preview = '<leader>A',
                },
            })
        end,
    },
    -- }}}
    -- {{{ oil.nvim + oil-git-status.nvim
    {
        'stevearc/oil.nvim',
        keys = {
            -- { '<leader>e', function() require('oil').toggle_float() end, mode = 'n', desc = "Oil File Explorer", },
            {
                "<leader>e",
                function()
                    if vim.bo.filetype == "oil" then
                        require("oil.actions").close.callback()
                    else
                        vim.cmd("Oil")
                    end
                end,
                mode = "n",
                desc = "Oil File Explorer"
            },
        },
        cmd = "Oil",
        opts = {},
        dependencies = {
            { "nvim-tree/nvim-web-devicons" },
            { "refractalize/oil-git-status.nvim" },
        },
        -- lazy = false,
        config = function()

            function _G.get_oil_winbar()   -- 显示当前目录
                local bufnr = vim.api.nvim_win_get_buf(vim.g.statusline_winid)
                local dir = require("oil").get_current_dir(bufnr)
                if dir then
                    return vim.fn.fnamemodify(dir, ":~")
                else
                    -- If there is no current directory (e.g. over ssh), just show the buffer name
                    return vim.api.nvim_buf_get_name(0)
                end
            end

            local oil_detail = false
            require("oil").setup({
                default_file_explorer = true,
                delete_to_trash = true,
                skip_confirm_for_simple_edits = false,
                use_default_keymaps = false,
                view_options = {
                    show_hidden = false,
                    natural_order = "fast",
                },
                win_options = {
                    wrap = true,
                    signcolumn = "yes:1",  -- 隐藏了git的index,只显示git的working_tree,1就够了
                    winbar = "%!v:lua.get_oil_winbar()",
                },
                keymaps = {
                    ["g?"] = { "actions.show_help", mode = "n" },
                    ["<CR>"] = "actions.select",
                    ["\\"] = { "actions.select", opts = { vertical = true } },
                    ["|"] = { "actions.select", opts = { horizontal = true } },
                    ["<C-t>"] = { "actions.select", opts = { tab = true } },
                    ["<C-p>"] = "actions.preview",
                    ["q"] = { "actions.close", mode = "n" },
                    ["<C-r>"] = "actions.refresh",
                    ["<BS>"] = { "actions.parent", mode = "n" },
                    ["_"] = { "actions.open_cwd", mode = "n" },
                    -- ["`"] = { "actions.cd", mode = "n" },
                    -- ["g~"] = { "actions.cd", opts = { scope = "tab" }, mode = "n" },
                    ["gs"] = { "actions.change_sort", mode = "n" },
                    ["gx"] = "actions.open_external",
                    ["g."] = { "actions.toggle_hidden", mode = "n" },
                    ["g\\"] = { "actions.toggle_trash", mode = "n" },
                    ["<C-h>"] = false,
                    ["<C-j>"] = false,
                    ["<C-k>"] = false,
                    ["<C-l>"] = false,
                    ["gd"] = {
                        desc = "Toggle file detail view",
                        callback = function()
                            oil_detail = not oil_detail
                            if oil_detail then
                                require("oil").set_columns({ "icon", "permissions", "size", "mtime" })
                            else
                                require("oil").set_columns({ "icon" })
                            end
                        end,
                    },
                },
            })
            require("oil-git-status").setup({
                show_ignored = true, -- show files that match gitignore with !!
                symbols = { -- customize the symbols that appear in the git status columns
                    index = {
                        ["!"] = "", -- ignored
                        ["?"] = "", -- untracked
                        ["A"] = "", -- added
                        -- ["C"] = "", -- copied
                        ["D"] = "", -- deleted
                        ["M"] = "", -- modified
                        -- ["R"] = "", -- renamed
                        -- ["T"] = "", -- type changed
                        -- ["U"] = "", -- unmerged
                        [" "] = "", -- clean
                    },
                    working_tree = {
                        ["!"] = ".", --󰘓 ignored
                        ["?"] = "?", -- untracked
                        ["A"] = "A", -- added
                        -- ["C"] = "○", -- copied
                        ["D"] = "D", --○ deleted
                        ["M"] = "M", -- modified
                        -- ["R"] = "→", -- renamed
                        -- ["T"] = "○", -- type changed
                        -- ["U"] = "○", -- unmerged
                        [" "] = "✓", -- clean
                    },
                },
            })
            vim.api.nvim_set_hl(0, "OilGitStatusWorkingTreeUnmodified", { fg = "#6cc749" })
            vim.api.nvim_set_hl(0, "OilGitStatusWorkingTreeIgnored", { fg = "#ae96ee" })
            vim.api.nvim_set_hl(0, "OilGitStatusWorkingTreeUntracked", { fg = "#FFD700" })
            vim.api.nvim_set_hl(0, "OilGitStatusWorkingTreeAdded", { fg = "#98c379" })
            vim.api.nvim_set_hl(0, "OilGitStatusWorkingTreeModified", { fg = "#ec613f" })
            vim.api.nvim_set_hl(0, "OilGitStatusWorkingTreeRenamed", { fg = "#61afef" })
        end
    },
    -- }}}
    -- {{{ kylechui/nvim-surround
    { "kylechui/nvim-surround",
        keys = {
            -- 触发 + 保持默认 ys/cs/ds 行为
            { mode = "n", "ys" },  --ysiw
            { mode = "n", "cs" },  -- css
            { mode = "n", "ds" },  -- dss

            -- Visual 模式用 <C-s> 包裹选中内容
            { mode = "x", "<C-s>", "<Plug>(nvim-surround-visual)", remap = true },

            -- 快捷包裹当前单词
            { mode = "n", "))", "ysiw)", remap = true, desc = "Surround word with ()"},
            { mode = "n", "((", "ysiw)", remap = true, desc = "Surround word with ()"},
            { mode = "n", "}}", "ysiw}", remap = true, desc = "Surround word with {}"},
            { mode = "n", '""', 'ysiw"', remap = true, desc = 'Surround word with ""'},
            { mode = "n", "''", "ysiw'", remap = true, desc = "Surround word with ''"},
            -- { mode = "n", "]]", "ysiw]", remap = true},
        },
        config = function()
            require("nvim-surround").setup()
        end,
    },
    -- }}}
    -- {{{ folke/flash.nvim
    {
        "folke/flash.nvim",
        keys = {
            { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
            { "S", mode = { "n", "o", "x" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
            -- { "f", mode = { "n" } },
            -- { "F", mode = { "n" } },
            -- { "t", mode = { "n" } },
            -- { "T", mode = { "n" } },
            -- { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
            -- { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
            -- { "<C-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
        },
        opts = {
            jump = {
                autojump = false,
            },
            label = {
                after = { 0, 0 },
                rainbow = {
                    enabled = true,
                    shade = 3,
                },
            },
            modes = {
                char = {
                    enabled = false,  -- 不接管 f/F/t/T/;/,
                    jump_labels = true,
                    autohide = true,
                    char_actions = function()
                        return {
                            [";"] = "right", -- set to `right` to always go right
                            [","] = "left", -- set to `left` to always go left
                        }
                    end,
                },
                search = {
                    enabled = false,  -- 不接管 / 和 ?
                },
            },
        },
    },
    -- }}}
    -- {{{ catppuccin/nvim
    {
        "catppuccin/nvim",
        name = "catppuccin",
        lazy = true,
        config = function()
            require("catppuccin").setup({
                transparent_background = vim.g.transparent,
                term_colors = true,
                styles = {
                    comments = {},
                    conditionals = { "italic" },
                    loops = {},
                    functions = { "italic" },
                    keywords = { "bold" },
                    strings = {},
                    variables = {},
                    numbers = { "italic" },
                    booleans = {},
                    properties = {},
                    types = { "italic", "bold" },
                    operators = {},
                },
                color_overrides = {
                    latte = {
                        base = '#e1e2e7',
                        mantle = "#e1e2e7",
                        overlay2 = "#8c8fa1",  -- 对应comment颜色,浅一点
                    },
                    frappe = {
                        text   = "#abb2bf",
                        mantle = "#303446",
                    },
                    macchiato = {
                        text   = "#abb2bf",
                        mantle = "#24273A",
                    },
                    mocha = {
                        text     = "#abb2bf",
                        subtext1 = "#DEBAD4",
                        subtext0 = "#C8A6BE",
                        overlay2 = "#B293A8",
                        overlay1 = "#9C7F92",
                        overlay0 = "#866C7D",
                        surface2 = "#705867",
                        surface1 = "#5A4551",
                        surface0 = "#44313B",
                        base     = "#352939",
                        mantle   = "#352939", --origin "#1E1E2E"
                        crust    = "#1a1016",
                    },
                },
                custom_highlights = {},
                integrations = {
                    -- blink_cmp = true,
                    snacks = true,
                    snacks_dashboard = true,
                    gitsigns = true,
                    flash = true,
                    markdown = true,
                    mason = true,
                    neotree = true,
                    treesitter = true,
                    treesitter_context = true,
                    rainbow_delimiters = true,
                    which_key = true,
                },
            })
        end,
    },
    -- }}}
    -- {{{ catgoose/nvim-colorizer.lua
    {
        "catgoose/nvim-colorizer.lua",
        keys = { { "<leader>co", mode = { "n" }, "<cmd>ColorizerToggle<cr>", desc = "Toggle Colorizer" } },
        opts = {},
    },
    -- }}}
    -- {{{ nvim-orgmode/orgmode
    {
        "nvim-orgmode/orgmode",  -- orgmode 会自动安装org parser,无需设置nvim-treesitter安装org
        ft = "org",
        keys = {
            { "<leader>oa", "<cmd>Org agenda<CR>",  mode = "n", desc = "[a]genda" },
            { "<leader>oc", "<cmd>Org capture<CR>", mode = "n", desc = "[c]apture" },
        },
        -- commit = "b0c9896",  -- 最新commit: 1ab7b45
        dependencies = {
            {
                "nvim-orgmode/org-bullets.nvim",
                ft = "org",
                config = function()
                    require('org-bullets').setup({
                        concealcursor = false,
                        symbols = {
                            list = "•",
                            headlines = { "⦿", "●", "◈", "◆", "◇", "▶", "○", "⤷" },  -- neorg level1: ◉⦿
                            --  { "◉", "○", "✸", "✺", "♦", "▶", "◇", "⤷" }, {"🌸","🌱","💧","✨","💗" }, ♠, ♣, ♦, ❀, ▼,󰼏󰎨󰼑󰎲󰼓󰎴
                            checkboxes = {
                                half = { '', 'OrgTSCheckboxHalfChecked' },  --   
                                done = { '', 'OrgDone' },--✓
                                todo = { '', 'OrgTODO' },--×
                            },
                        },
                    })
                end,
            },
            {
                "hamidi-dev/org-list.nvim",
                dependencies = { 'tpope/vim-repeat' },  -- for repeatable actions with '.'
                config = function()
                    require("org-list").setup({
                        mapping = {
                            key = "<localleader>a",  -- nvim-orgmode users: you might want to change this to <leader>olt
                            desc = "Toggle: Cycle through list types"
                        },
                        checkbox_toggle = {
                            enabled = true,
                            key = "<Cr>",
                            desc = "Toggle checkbox state",
                            filetypes = { "org", "markdown" }  -- Add more filetypes as needed
                        }
                    })
                end
            },
        },

        config = function()
            -- 固定 LC_TIME 为 C，使插入的日期统一为英文。
            if vim.fn.has("win32") == 1 then
                vim.cmd("language time C")
            end

            local is_light = vim.o.background == "light"

            local orgmode = require('orgmode')
            local org_dir = vim.fn.has("unix") == 1
            and vim.fn.expand("~/dotfiles_wsl/.config/nvim/support/Org")
            or "D:/Dotfiles/nvim/nvim/support/Org"

            orgmode.setup({
                org_agenda_files = org_dir .. '/**/*',
                org_default_notes_file = org_dir .. '/index.org',
                org_tags_column = 0,
                org_hide_leading_stars = true,
                org_hide_emphasis_markers = true,
                org_adapt_indentation = true,                         -- 实际空格缩进
                org_startup_indented = true,                          -- 虚拟缩进
                org_indent_mode_turns_off_org_adapt_indentation = false,
                org_todo_keywords = { 'TODO(t)', 'WAITING', 'IN-PROGRESS', '|', 'DONE(d)', 'CANCELLED' },
                org_todo_keyword_faces = is_light and {
                    ['TODO']        = ':foreground #d20f39 :background #f3d3d8 :weight bold',
                    ['WAITING']     = ':foreground #a8650a :background #f6e6c8 :weight bold',
                    ['IN-PROGRESS'] = ':foreground #5b6bd6 :background #dfe1f7 :weight bold',
                    ['DONE']        = ':foreground #2f7d1f :background #d5ecc9 :weight bold',
                    ['CANCELLED']   = ':foreground #7c7f93 :background #d4d6de :weight bold',
                } or {
                        ['TODO']        = ':foreground #e06c75 :background #4a3038 :weight bold',
                        ['WAITING']     = ':foreground #d9b26f :background #4a4332 :weight bold',
                        ['IN-PROGRESS'] = ':foreground #a9a1e1 :background #403d52 :weight bold',
                        ['DONE']        = ':foreground #98be65 :background #394534 :weight bold',
                        ['CANCELLED']   = ':foreground #8b9098 :background #3d4047 :weight bold',
                    },
                mappings = {
                    global = {
                        org_agenda = '<leader>oa',
                        org_capture = '<leader>oc',
                    },
                    capture = {
                        org_capture_finalize = '<C-c>', -- Insert 模式下按 <C-c>：保存并结束 Capture
                        org_capture_kill = '<C-q>',     -- Normal 模式下按 <C-q>：放弃 Capture；:q 会保存到 index.org，:q! 不保存
                    },
                    agenda = {
                        org_agenda_show_help = 'g?',
                    },
                    org = {
                        -- 启用功能:
                        -- State
                        org_todo = '<leader>ot',
                        org_schedule = '<leader>os',
                        org_deadline = '<leader>od',

                        -- Time / Date
                        org_time_stamp = '<leader>oi',
                        org_time_stamp_inactive = '<leader>oI',
                        org_toggle_timestamp_type = '<leader>ox',
                        org_change_date = '<leader>oD',

                        -- Tags
                        org_set_tags_command = '<leader>ogi',

                        -- Priority
                        org_priority = '<leader>op',

                        -- Link
                        org_insert_link = '<leader>ol',
                        org_store_link = '<leader>oL',
                        org_open_at_point = '<leader>oo',

                        -- Code
                        org_edit_special = '<leader>oe',

                        -- Clock
                        org_clock_in = '<leader>oki',
                        org_clock_out = '<leader>oko',
                        org_clock_cancel = '<leader>okc',

                        -- Refile
                        org_refile = '<leader>or',

                        -- Checkbox
                        org_toggle_checkbox = '<cr>',

                        -- 禁用功能:

                        -- 日期/时间增减交给 vim-speeddating-modified
                        org_timestamp_up = false,
                        org_timestamp_down = false,

                        -- Babel
                        org_babel_tangle = false,

                        -- Archive
                        org_archive_subtree = false,
                        org_toggle_archive_tag = false,

                        -- Priority
                        org_priority_up = false,
                        org_priority_down = false,

                        -- Headline 辅助
                        org_toggle_heading = false,
                        org_insert_heading_respect_content = false,
                        org_insert_todo_heading = false,
                        org_insert_todo_heading_respect_content = false,

                        -- 其他
                        org_add_note = false,
                        org_export = false,

                        -- Subtree 移动
                        org_move_subtree_up = false,
                        org_move_subtree_down = false,

                        -- Clock
                        org_clock_goto = false,
                        org_set_effort = false,
                    },
                },
            })

            -- Org tags
            neomap("n", "<leader>ogt", function()
                require("orgmode").action("org_mappings.set_tags", { "TEACHING" })
            end, { desc = "[t]eaching" })

            neomap("n", "<leader>ogr", function()
                require("orgmode").action("org_mappings.set_tags", { "RESEARCH" })
            end, { desc = "[r]esearch" })

            neomap("n", "<leader>ogo", function()
                require("orgmode").action("org_mappings.set_tags", { "OFFICE" })
            end, { desc = "[o]ffice" })

            neomap("n", "<leader>ogp", function()
                require("orgmode").action("org_mappings.set_tags", { "PRIVATE" })
            end, { desc = "[p]rivate" })

            -- color

            if vim.o.background == "dark" then
                -- Planning keywords: SCHEDULED / DEADLINE / CLOSED
                vim.api.nvim_set_hl(0, "@org.plan", { fg = "#73797e" })

                -- Priority: A / B / C
                vim.api.nvim_set_hl(0, "@org.priority.highest", { fg = "#e06c75", bg = "#4a3038", bold = true, })
                vim.api.nvim_set_hl(0, "@org.priority.default", { fg = "#d9b26f", bg = "#4a4332", bold = true, })
                vim.api.nvim_set_hl(0, "@org.priority.lowest", { fg = "#a9b4c2", bg = "#3d4652", bold = true, })

                -- Checkbox
                vim.api.nvim_set_hl(0, "@org.checkbox",             { fg = "#f23f42" })
                vim.api.nvim_set_hl(0, "@org.checkbox.halfchecked", { fg = "#0AC40A" })
                vim.api.nvim_set_hl(0, "@org.checkbox.checked",     { fg = "#0AC40A" })

                -- Tags
                vim.api.nvim_set_hl(0, "@org.tag", { fg = "#73797e", italic = true, })

                -- org-colors-doom-soft
                vim.api.nvim_set_hl(0, "@org.headline.level1", { fg = "#d16d9e" })
                vim.api.nvim_set_hl(0, "@org.headline.level2", { fg = "#c9824f" })
                vim.api.nvim_set_hl(0, "@org.headline.level3", { fg = "#51afef" })
                vim.api.nvim_set_hl(0, "@org.headline.level4", { fg = "#7faa68" })
                vim.api.nvim_set_hl(0, "@org.headline.level5", { fg = "#e29abc" })
                vim.api.nvim_set_hl(0, "@org.headline.level6", { fg = "#edc5a0" })
                vim.api.nvim_set_hl(0, "@org.headline.level7", { fg = "#8dcef6" })
                vim.api.nvim_set_hl(0, "@org.headline.level8", { fg = "#b9d7a5" })
            else
                -- Planning keywords: SCHEDULED / DEADLINE / CLOSED
                vim.api.nvim_set_hl(0, "@org.plan", { fg = "#7c7f93" })

                -- Priority
                vim.api.nvim_set_hl(0, "@org.priority.highest", { fg = "#d20f39", bg = "#f3d3d8", bold = true })
                vim.api.nvim_set_hl(0, "@org.priority.default", { fg = "#a8650a", bg = "#f6e6c8", bold = true })
                vim.api.nvim_set_hl(0, "@org.priority.lowest",  { fg = "#5c5f77", bg = "#d4d6de", bold = true })

                -- Checkbox
                vim.api.nvim_set_hl(0, "@org.checkbox",             { fg = "#d20f39" })
                vim.api.nvim_set_hl(0, "@org.checkbox.halfchecked", { fg = "#40a02b" })
                vim.api.nvim_set_hl(0, "@org.checkbox.checked",     { fg = "#40a02b" })

                -- Tags
                vim.api.nvim_set_hl(0, "@org.tag", { fg = "#7c7f93", italic = true })

                -- Headlines (doom-soft 的浅色版: 同色相, 压暗以保证对比度)
                vim.api.nvim_set_hl(0, "@org.headline.level1", { fg = "#b83f80" })
                vim.api.nvim_set_hl(0, "@org.headline.level2", { fg = "#c25f0b" })
                vim.api.nvim_set_hl(0, "@org.headline.level3", { fg = "#1e66f5" })
                vim.api.nvim_set_hl(0, "@org.headline.level4", { fg = "#40a02b" })
                vim.api.nvim_set_hl(0, "@org.headline.level5", { fg = "#b14f9c" })
                vim.api.nvim_set_hl(0, "@org.headline.level6", { fg = "#b9783b" })
                vim.api.nvim_set_hl(0, "@org.headline.level7", { fg = "#2a8bbf" })
                vim.api.nvim_set_hl(0, "@org.headline.level8", { fg = "#5a9a3f" })
            end
        end,
        init = function()
            vim.cmd([[au FileType org setlocal nofoldenable]])

            if vim.fn.has("unix") == 1 then
                neomap("n", "<leader>oO", ":Oil ~/dotfiles_wsl/.config/nvim/support/Org/<CR>", { desc = '[O]rg Directories' })
            else
                neomap("n", "<leader>oO", ":Oil D:/Dotfiles/nvim/nvim/support/Org/<CR>", { desc = '[O]rg Directories' })
            end
        end,
    },
    -- }}}
    -- {{{ nvzone/showkeys
    {
        "nvzone/showkeys",
        cmd = "ShowkeysToggle",
        opts = {
            maxkeys = 5,
            position = 'top-center',  -- bottom-left, bottom-right, bottom-center, top-left, top-right, top-center
        },
    },
    -- }}}

    -- {{{ nvim-treesitter/nvim-treesitter --- kickstart
    { -- Highlight, edit, and navigate code
        'nvim-treesitter/nvim-treesitter',
        lazy = false,
        build = ':TSUpdate',
        branch = 'main',
        -- event = { 'BufReadPost', 'BufNewFile', 'BufReadPre' },
        dependencies = {
            "hiphish/rainbow-delimiters.nvim",
        },
        config = function()
            local parsers = { 'bash', 'python', 'fortran', 'c', 'vim', 'vimdoc', 'query', 'lua', 'bibtex', 'markdown', 'matlab', 'json', 'toml', 'yaml', 'typst', 'ini', 'latex' }
            require('nvim-treesitter').install(parsers)

            local function treesitter_try_attach(buf, language)
                if not vim.treesitter.language.add(language) then
                    return
                end
                vim.treesitter.start(buf, language)
                vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end

            local available_parsers = require('nvim-treesitter').get_available()
            vim.api.nvim_create_autocmd('FileType', {
                callback = function(args)
                    local buf, filetype = args.buf, args.match

                    local language = vim.treesitter.language.get_lang(filetype)
                    if not language then return end

                    local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

                    if vim.tbl_contains(installed_parsers, language) then
                        -- enable the parser if it is installed
                        treesitter_try_attach(buf, language)
                    elseif vim.tbl_contains(available_parsers, language) then
                        -- if a parser is available in `nvim-treesitter` auto install it, and enable it after the installation is done
                        require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
                    else
                        -- try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
                        treesitter_try_attach(buf, language)
                    end
                end,
            })
        end,
    },
    -- }}}
    -- {{{ neovim/nvim-lspconfig
    -- from "nvim-lua/kickstart.nvim"
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },

        dependencies = {
            { "saghen/blink.cmp" },
            {
                "mason-org/mason.nvim",
                build = ":MasonUpdate",
                config = function()
                    require("mason").setup()
                end,
            },
            { "mason-org/mason-lspconfig.nvim" },
        },

        config = function()
            -- ============================================================
            -- LSP Attach
            -- ============================================================
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),

                callback = function(event)
                    local map = function(mode, keys, func, desc)
                        vim.keymap.set(mode, keys, func, {
                            buffer = event.buf,
                            desc = "LSP: " .. desc,
                        })
                    end

                    map("n", "gd", vim.lsp.buf.definition, "[G]oto [D]efinition")
                    -- map("n", "gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
                    map("n", "gD", vim.lsp.buf.type_definition, "[G]oto Type [D]efinition")
                    map("n", "K", function() vim.lsp.buf.hover({ border = "single" }) end, "Hover Documentation")
                    map("n", "gh", function() vim.lsp.buf.signature_help({ border = "single" }) end, "[G]oto signature [H]elp")
                    map("n", "gr", vim.lsp.buf.references, "[G]oto [R]eferences")
                    map("n", "gi", vim.lsp.buf.implementation, "[G]oto [I]mplementation")
                    map("n", "<leader>lr", vim.lsp.buf.rename, "[R]ename")
                    map("n", "<leader>la", vim.lsp.buf.code_action, "Code [A]ction")
                    map("n", "<leader>lf", vim.lsp.buf.format, "[F]ormat")
                    -- Diagnostic keymaps
                    map("n", "<leader>lq", vim.diagnostic.setqflist, "Diagnostic [Q]uickfix")
                end,
            })
            -- ============================================================
            -- LSP capabilities
            -- ============================================================
            local capabilities = vim.lsp.protocol.make_client_capabilities()

            capabilities = vim.tbl_deep_extend(
                "force",
                capabilities,
                require("blink.cmp").get_lsp_capabilities()
            )

            -- ============================================================
            -- LSP Servers
            -- ============================================================
            local servers = {
                pyright = {
                    settings = {
                        python = {
                            pythonPath = python_exe,
                        },
                    },
                },

                tinymist = {
                    single_file_support = true,
                    settings = {
                        formatterMode = "typstyle",
                        exportPdf = "onSave",
                        -- exportPdf = "onType",
                    },
                },

                lua_ls = {
                    -- 不使用 .git 作为 Lua workspace root
                    -- 避免 ~/.git 导致整个 $HOME 被识别成 Lua workspace
                    root_markers = {
                        { ".emmyrc.json", ".luarc.json", ".luarc.jsonc" },
                        {
                            ".luacheckrc",
                            ".stylua.toml",
                            "stylua.toml",
                            "selene.toml",
                            "selene.yml",
                        },
                    },

                    settings = {
                        Lua = {
                            runtime = {
                                version = "LuaJIT",
                            },
                            workspace = {
                                checkThirdParty = false,
                                library = {
                                    vim.env.VIMRUNTIME,
                                },
                            },
                            completion = {
                                callSnippet = "Replace",
                            },
                            diagnostics = {
                                disable = {
                                    "missing-fields",
                                },
                            },
                        },
                    },
                },
            }

            -- ============================================================
            -- Mason
            -- ============================================================
            local ensure_installed = vim.tbl_keys(servers)

            require("mason-lspconfig").setup({
                ensure_installed = ensure_installed,
                automatic_enable = false,
            })

            -- ============================================================
            -- Neovim 0.11+ 原生 LSP 配置
            -- ============================================================
            for server_name, server in pairs(servers) do
                server.capabilities = vim.tbl_deep_extend(
                    "force",
                    {},
                    capabilities,
                    server.capabilities or {}
                )
                vim.lsp.config(server_name, server)
                vim.lsp.enable(server_name)
            end

            -- ============================================================
            -- Diagnostic signs / config
            -- ============================================================
            local diagnostic_signs = {
                [vim.diagnostic.severity.ERROR] = "",
                [vim.diagnostic.severity.WARN]  = "",
                [vim.diagnostic.severity.HINT]  = "",
                [vim.diagnostic.severity.INFO]  = "",
            }
            local diagnostic_numhl = {
                [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
                [vim.diagnostic.severity.WARN]  = "DiagnosticSignWarn",
                [vim.diagnostic.severity.HINT]  = "DiagnosticSignHint",
                [vim.diagnostic.severity.INFO]  = "DiagnosticSignInfo",
            }
            local function diagnostic_on_jump(diagnostic, bufnr)
                if not diagnostic then
                    return
                end
                vim.diagnostic.open_float({
                    bufnr = bufnr,
                    pos = { diagnostic.lnum, diagnostic.col },
                    scope = "cursor",
                })
            end

            vim.diagnostic.config({
                virtual_text = {
                    prefix = "●",
                },
                underline = false,
                signs = {
                    text = diagnostic_signs,
                    numhl = diagnostic_numhl,
                },
                update_in_insert = false,
                severity_sort = true,
                jump = {
                    on_jump = diagnostic_on_jump,
                },
                float = {
                    focusable = true,
                    style = "minimal",
                    border = "rounded",
                    source = true,
                    header = "",
                    prefix = "",
                },
            })
            -- ============================================================
            -- Diagnostics 开关
            -- ============================================================
            local diagnostics_active = false

            vim.diagnostic.enable(diagnostics_active)

            local function toggle_diagnostics()
                diagnostics_active = not diagnostics_active
                vim.diagnostic.enable(diagnostics_active)

                require("lualine").refresh()

                print(
                    diagnostics_active
                    and "Diagnostics ON"
                    or "Diagnostics OFF"
                )
            end

            neomap( "n", "<F8>", toggle_diagnostics, { desc = "Toggle diagnostics" })
            neomap( "n", "<F7>", vim.diagnostic.open_float, { desc = "Show diagnostic [E]rror messages" })
            neomap( "n", "<leader>ld", vim.diagnostic.setloclist, { desc = "LSP: [D]iagnostic quickfix list" })
        end,
    },
    -- }}}
    -- {{{ Saghen/blink.cmp
    {
        'saghen/blink.cmp',
        event = { "InsertEnter", "CmdlineEnter" },
        dependencies = {
            -- { "saghen/blink.compat", opts = { impersontate_nvim_cmp = true, } },
            { "saghen/blink.compat", opts = {} },
            { "L3MON4D3/LuaSnip",
                config = function()
                    -- 自定义日期变量 DATE_DAY_SHORT：
                    -- 固定生成英文星期缩写（Sun~Sat），避免 Windows locale 导致星期乱码。
                    -- 供 global.json 中的 date / time snippets 使用。
                    require("luasnip").env_namespace("DATE", {
                        init = function()
                            local weekdays = {
                                "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"
                            }
                            return {
                                DAY_SHORT = weekdays[tonumber(os.date("%w")) + 1],
                            }
                        end,
                    })

                    if vim.fn.has("unix") == 1 then
                        require("luasnip/loaders/from_vscode").lazy_load({
                            paths = {
                                vim.fn.expand("~/dotfiles_wsl/.config/nvim/support/friendly-snippets")
                            }
                        })
                    else
                        require("luasnip/loaders/from_vscode").lazy_load({ paths = {"D:/Dotfiles/nvim/nvim/support/friendly-snippets"}})
                    end
                end,
                init = function()
                    if vim.fn.has("unix") == 1 then
                        neomap("n", "<leader>rsm", ":<C-U>e ~/dotfiles_wsl/.config/nvim/support/friendly-snippets/add_snippets/Maxl_matlab.json<CR>", { desc = 'Snippets: [M]atlab' })
                        neomap("n", "<leader>rsp", ":<C-U>e ~/dotfiles_wsl/.config/nvim/support/friendly-snippets/add_snippets/Maxl_python.json<CR>", { desc = 'Snippets: [P]ython' })
                        neomap("n", "<leader>rso", ":<C-U>e ~/dotfiles_wsl/.config/nvim/support/friendly-snippets/add_snippets/Maxl_org.json<CR>", { desc = 'Snippets: [O]rg' })
                        neomap("n", "<leader>rst", function()
                            Snacks.picker.files({
                                cwd = "~/dotfiles_wsl/.config/nvim/support/friendly-snippets/add_snippets/Typst",
                            })
                        end, { desc = "Snippets: [T]ypst" })
                        neomap("n", "<leader>rsg", ":<C-U>e ~/dotfiles_wsl/.config/nvim/support/friendly-snippets/snippets/global.json<CR>", { desc = '[G]lobel Snippets' })
                    else
                        neomap("n", "<leader>rsm", ":<C-U>e D:/Dotfiles/nvim/nvim/support/friendly-snippets/add_snippets/Maxl_matlab.json<CR>", { desc = 'Snippets: [M]atlab' })
                        neomap("n", "<leader>rsp", ":<C-U>e D:/Dotfiles/nvim/nvim/support/friendly-snippets/add_snippets/Maxl_python.json<CR>", { desc = 'Snippets: [P]ython' })
                        neomap("n", "<leader>rso", ":<C-U>e D:/Dotfiles/nvim/nvim/support/friendly-snippets/add_snippets/Maxl_org.json<CR>", { desc = 'Snippets: [O]rg' })
                        neomap("n", "<leader>rst", function()
                            Snacks.picker.files({
                                cwd = "D:/Dotfiles/nvim/nvim/support/friendly-snippets/add_snippets/Typst",
                            })
                        end, { desc = "Snippets: [T]ypst" })
                        neomap("n", "<leader>rsg", ":<C-U>e D:/Dotfiles/nvim/nvim/support/friendly-snippets/snippets/global.json<CR>", { desc = '[G]lobel Snippets' })
                        neomap("n", "<leader>rsT", ":<C-U>e C:/Users/ThinkPad/AppData/Roaming/Code/User/snippets/typst.json<CR>", { desc = 'VSC Snippets: [T]ypst' })
                        neomap("n", "<leader>rsL", ":<C-U>e C:/Users/ThinkPad/AppData/Roaming/Code/User/snippets/latex.json<CR>", { desc = 'VSC Snippets: [L]aTeX' })
                    end
                end,
            },
            { "mstanciu552/cmp-matlab" },
            {
                "uga-rosa/cmp-dictionary",
                branch = "main",
                commit = "93f3e2c",
                config = function()
                    local dic = {}
                    if vim.fn.has("unix") == 1 then
                        dic["*"] = vim.fn.expand("~/dotfiles_wsl/.config/nvim/support/Directionary-8813.dic")
                        -- dic["*"] = vim.fn.expand("~/dotfiles_wsl/.config/nvim/support/Directionary-69903.dic")
                    else
                        dic["*"] = "D:/Dotfiles/nvim/nvim/support/Directionary-8813.dic"
                        -- dic["*"] = "D:/Dotfiles/nvim/nvim/support/Directionary-69903.dic"
                    end
                    require("cmp_dictionary").setup({
                        dic = dic,
                        exact = 2,
                        first_case_insensitive = true,
                        document = false,
                        document_command = "wn %s -over",
                        async = true,     --If you are using a very large dictionary and the body operation is blocked, try 'true'
                        max_items = -1,   --This is the maximum number of candidates that this source will return to the nvim-cmp body. -1 means no limit.
                        capacity = 5,
                        debug = false,
                    })
                    vim.cmd("CmpDictionaryUpdate")
                end,
            },
        },
        version = '1.*',
        branch = "main",
        -- commit = "cb5e346",  -- 对应v1.1.1版本; v1.2.0版本报错
        ---@module 'blink.cmp'
        ---@type blink.cmp.Config
        opts = {
            keymap = {
                -- preset = 'default',
                ['<Tab>'] = { 'accept', 'fallback' },
                ['<Cr>'] = { 'accept', 'fallback' },
                -- ["<Esc>"] = { "hide", "fallback" },

                ['<C-k>'] = { 'select_prev', 'fallback' },
                ['<C-j>'] = { 'select_next', 'fallback' },

                ['<C-l>'] = { 'snippet_forward', 'fallback' },
                ['<C-h>'] = { 'snippet_backward', 'fallback' },

                ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
                ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },

                ['<C-p>'] = { 'show', 'show_documentation', 'hide_documentation' },

                -- disable a keymap from the preset
                -- ['<C-e>'] = {},
            },

            cmdline = {
                enabled = true,
                keymap = {
                    ['<C-k>'] = { 'select_prev', 'fallback' },
                    ['<C-j>'] = { 'select_next', 'fallback' },
                    ['<Tab>'] = { 'accept', 'fallback' },
                },
                sources = function()
                    local type = vim.fn.getcmdtype()

                    if type == "/" or type == "?" then return { "buffer" } end
                    if type == ":" or type == "@" then
                        return { "cmdline" }
                    end
                    return {}
                end,
                completion = { menu = { auto_show = true } },
            },

            enabled = function() return vim.bo.buftype ~= "prompt" and vim.b.completion ~= false end,

            snippets = { preset = 'luasnip' },
            completion = {
                accept = {
                    auto_brackets = { enabled = true },
                },
                menu = {
                    -- border = 'single',
                    -- border = { "╭", "─", "╮", "│", "╯", "─", "╰", "│" },
                    border = { "╭", " ", "╮", "│", "╯", " ", "╰", "│" },
                    min_width = 15,
                    max_height = 15,
                    draw = {
                        columns = { { "label", "label_description", gap = 1 }, { "kind_icon", "kind" } },
                        cursorline_priority = 0,
                    },
                },
                documentation = {
                    auto_show = true,
                    auto_show_delay_ms = 50,  --200文档跳出时间
                    update_delay_ms = 50,
                    treesitter_highlighting = true,
                    window = {
                        min_width = 10,
                        max_width = 60,
                        max_height = 20,
                        -- border = 'single', -- padded
                        border = { "┌", " ", "┐", "│", "┘", " ", "└", "│" },
                        winblend = 0,
                        winhighlight = 'Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder,CursorLine:BlinkCmpDocCursorLine,Search:None',
                        scrollbar = true,
                        direction_priority = {
                            -- menu_north = { 'e', 'w', 'n', 's' },
                            -- menu_south = { 'e', 'w', 's', 'n' },
                            menu_north = { 'e' },
                            menu_south = { 'e' },
                        },
                    },
                },
                ghost_text = {
                    enabled = false,
                },
            },
            signature = {  --🐼,🧐🤔📌
                enabled = true,
                window = { border = 'single' },
            },
            sources = {
                -- default = { 'lsp', 'path', 'snippets', 'buffer', 'cmp_matlab', 'dictionary' },
                default = { 'lsp', 'path', 'snippets', 'buffer', 'cmp_matlab' },

                per_filetype = {
                    -- lua = { 'lsp', 'path', 'snippets' },
                    -- python = { 'lsp', 'path', 'snippets' },
                    -- typst = { 'lsp', 'path', 'snippets', 'buffer' },
                },

                providers = {
                    lsp = {
                        name = 'LSP',
                        module = 'blink.cmp.sources.lsp',

                        enabled = true, -- Whether or not to enable the provider
                        transform_items = nil, -- Function to transform the items before they're returned
                        should_show_items = true, -- Whether or not to show the items
                        max_items = nil, -- Maximum number of items to display in the menu
                        min_keyword_length = 0, -- Minimum number of characters in the keyword to trigger the provider
                        fallbacks = {}, -- If any of these providers return 0 items, it will fallback to this provider
                        score_offset = 0, -- Boost/penalize the score of the items
                        override = nil, -- Override the source's functions
                    },
                    path = {
                        name = 'Path',
                        module = 'blink.cmp.sources.path',
                        score_offset = 3,
                        opts = {
                            trailing_slash = false,
                            label_trailing_slash = true,
                            get_cwd = function(context) return vim.fn.expand(('#%d:p:h'):format(context.bufnr)) end,
                            show_hidden_files_by_default = false,
                        }
                    },
                    snippets = {
                        name = 'Snippets',
                        module = 'blink.cmp.sources.snippets',
                        score_offset = -3,
                        opts = {
                            use_show_condition = true,
                            show_autosnippets = true,
                        },
                    },

                    buffer = {
                        name = 'Buffer',
                        module = 'blink.cmp.sources.buffer',
                        opts = {
                            -- default to all visible buffers
                            get_bufnrs = function()
                                return vim
                                    .iter(vim.api.nvim_list_wins())
                                    :map(function(win) return vim.api.nvim_win_get_buf(win) end)
                                    :filter(function(buf) return vim.bo[buf].buftype ~= 'nofile' end)
                                    :totable()
                            end,
                        },
                    },
                    cmp_matlab = {
                        name = 'cmp_matlab',
                        module = 'blink.compat.source',
                        score_offset = -3,
                        opts = {},
                        transform_items = function(ctx, items)
                            local kind = require("blink.cmp.types").CompletionItemKind.Function
                            for i, _ in ipairs(items) do
                                items[i].kind = kind
                            end
                            return items
                        end,
                    },
                    dictionary = {
                        name = 'dictionary',
                        module = 'blink.compat.source',
                        score_offset = -3,
                        opts = {},
                        transform_items = function(ctx, items)
                            local kind = require("blink.cmp.types").CompletionItemKind.Text
                            for i, _ in ipairs(items) do
                                items[i].kind = kind
                            end
                            return items
                        end,
                    },
                },
            },
            appearance = {
                use_nvim_cmp_as_default = true,
                nerd_font_variant = 'mono',
                kind_icons = {
                    Text = '  ',  --󰉿
                    Method = '  ',  --󰊕
                    Function = '  ',  --󰊕 ƒ
                    Constructor = '  ',  --󰒓

                    Field = '  ',  --󰜢
                    Variable = '  ',  --󰜢
                    Property = ' ﰠ ',  --󰖷

                    Class = ' ﴯ ',  --󱡠
                    Interface = ' ﰮ ',  --󱡠
                    Struct = ' פּ ',  --󱡠
                    Module = '  ',  --󰅩

                    Unit = '  ',  --󰪚
                    Value = '  ',  --󰦨
                    Enum = '  ',  --󰦨
                    EnumMember = '  ',  --󰦨

                    Keyword = '  ',  --󰻾
                    Constant = '  ',  --󰏿

                    Snippet = '  ',  --󱄽 
                    Color = '  ',  --󰏘
                    File = '  ',  --󰈔
                    Reference = '  ',  --󰬲
                    Folder = '  ',  --󰉋
                    Event = '  ',  --󱐋
                    Operator = '  ',  --󰪚
                    TypeParameter = '  ',  --󰬛
                },
            },
        },
        opts_extend = { "sources.default" }
    },
    -- }}}
    -- {{{ dirichy/imselect.nvim
    {
        "dirichy/imselect.nvim",
        event = { "BufReadPre", "BufNewFile", "InsertEnter" },
        config = function()
            local imselect = require("imselect")
            imselect.setup({
                driver = "im_select",
                im_select = {
                    command = vim.fn.has("unix") == 1
                        and "/mnt/d/Dotfiles/nvim/nvim/support/im-select.exe"
                        or  "D:/Dotfiles/nvim/nvim/support/im-select.exe",
                    ascii = "1033",
                },
            })
            -- 指定文件类型始终恢复中文输入法你好
            imselect.set_inspector(function() return true end, { language = { "text", "markdown_inline", "org" } })
        end,
    },
    -- }}}

    -- {{{ 396458015/vim-speeddating-modified
    { "396458015/vim-speeddating-modified", ft = { "markdown", "org" } }, --modified
    -- }}}
    -- {{{ 396458015/foldmarker.nvim
    {
        "396458015/foldmarker.nvim",
        keys = {
            { "<leader>mm", "<cmd>FoldmarkerAdd<CR>", mode = "x", desc = "Add fold marker" },
            { "<leader>mi", "<cmd>FoldmarkerDelete<CR>", mode = "n", desc = "Delete fold marker" },
        },
        opts = {
            enable_title = true,
            title_prompt = "Fold title: ",
        },
    },
    -- }}}

    -- {{{ Eandrju/cellular-automaton.nvim
    {
        "Eandrju/cellular-automaton.nvim",
        keys = { { "<localleader>,", "<cmd>CellularAutomaton make_it_rain<CR>", mode = "n", desc = "make it rain" } }
    },
    -- }}}
    -- {{{ HaoHao-Ting/vim-matlab-formatter
    { "HaoHao-Ting/vim-matlab-formatter",
        ft = "matlab",
        cmd = "MatlabFormatter",
        config = function()
            if vim.bo.filetype == 'matlab' then
                neomap('n', '<leader>lf', ':MatlabFormatter<CR>', { desc = "Matlab [F]ormat" })
            end
        end,
    },
    -- }}}
    -- {{{ lewis6991/gitsigns.nvim
    {
        "lewis6991/gitsigns.nvim",
        -- branch = "main",
        -- commit = "6668f37",  -- 对应v1.0.1版本; v1.0.2版本软件不生效
        event = "BufRead",
        keys = {
            { "<leader>gp", mode = { "n" }, "<cmd>Gitsigns preview_hunk<cr>", desc = "[P]review Hunk" },
            { "<leader>gd", mode = { "n" }, "<cmd>Gitsigns diffthis<cr>", desc = "[D]iff" },

            { "<leader>gl", mode = { "n" }, "<cmd>Gitsigns blame_line<cr>", desc = "B[l]ame" },

            { "<leader>gj", mode = { "n" }, "<cmd>Gitsigns next_hunk<cr>", desc = "Next Hunk" },
            { "<leader>gk", mode = { "n" }, "<cmd>Gitsigns prev_hunk<cr>", desc = "Prev Hunk" },

            { "<leader>gr", mode = { "n" }, "<cmd>Gitsigns reset_hunk<cr>", desc = "[r]eset Hunk" },
            { "<leader>gR", mode = { "n" }, "<cmd>Gitsigns reset_buffer<cr>", desc = "[R]eset Buffer" },

            { "<leader>gt", mode = { "n" }, "<cmd>Gitsigns toggle_word_diff<cr>", desc = "[T]oggle word_diff" },

            -- { "<leader>gs", mode = { "n", "v" }, "<cmd>Gitsigns stage_hunk<cr>", desc = "Stage Hunk" },
            -- { "<leader>gu", mode = { "n", "v" }, "<cmd>Gitsigns undo_stage_hunk<cr>", desc = "Undo Stage Hunk" },
        },
        config = function()
            local gitsigns = require("gitsigns")
            gitsigns.setup({
                signs = {
                    add          = { text = ' ' },  -- 
                    change       = { text = ' ' },  -- 
                    delete       = { text = ' ' },  --  
                    topdelete    = { text = ' ' },  --  
                    changedelete = { text = ' ' },  -- ▐ 
                    untracked    = { text = ' ' },  -- ★  
                },
                signs_staged = {
                    add          = { text = ' ' },
                    change       = { text = ' ' },
                    delete       = { text = ' ' },
                    topdelete    = { text = ' ' },
                    changedelete = { text = ' ' },
                    untracked    = { text = ' ' },
                },
                signs_staged_enable = true,
                signcolumn     = true,   -- Toggle with `:Gitsigns toggle_signs`
                linehl         = false,  -- Toggle with `:Gitsigns toggle_linehl`
                numhl          = false,  -- Toggle with `:Gitsigns toggle_nunhl`
                word_diff      = true,   -- Toggle with `:Gitsigns toggle_word_diff`
                sign_priority  = 9,
                watch_gitdir   = {
                    interval     = 1000,
                },
                attach_to_untracked = false,
            })
            if vim.o.background == "dark" then
                -- signs color
                vim.api.nvim_set_hl(0, "GitSignsAdd",    { fg = "#7ee787", bg = "NONE" })
                vim.api.nvim_set_hl(0, "GitSignsChange", { fg = "#ffd866", bg = "NONE" })
                vim.api.nvim_set_hl(0, "GitSignsDelete", { fg = "#ff6b9a", bg = "NONE" })

                -- word_diff color
                vim.api.nvim_set_hl(0, "GitSignsAddInline",    { fg = "#00cc00", bg = "#005500" })
                vim.api.nvim_set_hl(0, "GitSignsDeleteInline", { fg = "#cc0000", bg = "#550000" })
                vim.api.nvim_set_hl(0, "GitSignsChangeInline", { fg = "#00cc00", bg = "#005500" })

            else
                -- signs color
                vim.api.nvim_set_hl(0, "GitSignsAdd",    { fg = "#229447", bg = "NONE" })
                vim.api.nvim_set_hl(0, "GitSignsChange", { fg = "#c58d00", bg = "NONE" })
                vim.api.nvim_set_hl(0, "GitSignsDelete", { fg = "#d81b60", bg = "NONE" })

                -- word_diff color
                vim.api.nvim_set_hl(0, "GitSignsAddInline",    { fg = "#2d7a1e", bg = "#cfe8c4" })
                vim.api.nvim_set_hl(0, "GitSignsDeleteInline", { fg = "#d20f39", bg = "#f4c9d0" })
                vim.api.nvim_set_hl(0, "GitSignsChangeInline", { fg = "#1e66f5", bg = "#cfe0fb" })
            end
        end,
    },
    -- }}}
    -- {{{ nguyenvukhang/nvim-toggler
    {
        "nguyenvukhang/nvim-toggler",
        keys = { { "<leader>i", function() require('nvim-toggler').toggle() end, mode = { "n", "v" }, desc = "Toggle word" } },
        config = function()
            require('nvim-toggler').setup({
                inverses = {
                    ['True'] = 'False',
                    ['true'] = 'false',
                    ['yes'] = 'no',
                    ['on'] = 'off',
                    ['left'] = 'right',
                    ['up'] = 'down',
                    -- ['!='] = '==',
                },
                remove_default_keybinds = true, -- removes the default <leader>i keymap
                remove_default_inverses = true, -- removes the default set of inverses
            })
        end,
    },
    -- }}}
    -- {{{ folke/which-key.nvim
    {
        "folke/which-key.nvim",
        event = { "VeryLazy" },
        opts = {
            preset = "helix",  --classic, modern, helix
            plugins = {
                spelling = { enabled = false },
            },
            win = {
                title_pos = "center",
            },
            icons = {
                breadcrumb = "", -- »
                separator = "│",  -- ➜   │
                group = "", -- + 󰙅    
                -- set plugin icon (color: azure, blue, cyan, green, grey, orange, purple, red, yellow)
                rules = {
                    -- { plugin = "neo-tree.nvim",           icon = "󰙅", color = "orange" },
                    { plugin = "oil.nvim",                icon = "󰙅", color = "orange" },
                    { plugin = "vim-interestingwords",    icon = "", color = "red" },
                    -- { plugin = "undotree",                icon = "", color = "red" },
                    { plugin = "cellular-automaton.nvim", icon = "", color = "red" },
                },
            },
            spec = {
                { "<leader>c",      desc = "[c]omment",            icon = { icon = "", color = "red" } },
                { "<leader>d",      desc = "[d]iff",               icon = { icon = "", color = "orange" } },
                { "<leader>f",      desc = "Leader[f]",            icon = { icon = "", color = "cyan" } },
                { "<leader>fr",     desc = "[r]ecently Files",     icon = { icon = "", color = "green" } },
                { "<leader>g",      desc = "[g]it",                icon = { icon = "", color = "orange" } },
                { "<leader>s",      desc = "[s]pell",              icon = { icon = "", color = "red" } },
                { "<leader>o",      desc = "[o]rg",                icon = { icon = "", color = "green" } },
                { "<leader>l",      desc = "[l]SP",                icon = { icon = "ﲳ", color = "orange" } },

                { "<leader>r",      desc = "VIM[r]C & [s]nippets", icon = { icon = "", color = "green" } },
                { "<leader>rs",     desc = "[s]nippets",           icon = { icon = "", color = "yellow" } },

                { "<leader>t",      desc = "[t]erminal",           icon = { icon = "", color = "grey" } },
                { "<leader>tn",     desc = "Term [n]ext",          icon = { icon = "", color = "grey" } },
                { "<leader>tp",     desc = "I[p]yhon",             icon = { icon = "", color = "yellow" } },
                { "<leader>ta",     desc = "Term([a]dmin)",        icon = { icon = "", color = "yellow" } },

                { "<localleader>w", desc = "Count Chinese [w]ords",   icon = { icon = "", color = "blue" }, mode = { "v" } }, -- 

                -- set function icon
                { "<leader> ",      desc = "Calculator",   icon = { icon = "", color = "cyan" } }, -- bug
                { "<leader> ",      mode = "x", desc = "Calculator",   icon = { icon = "", color = "cyan" } }, -- bug
                { "<leader>\\",     desc = "Smart split",  icon = { icon = "", color = "yellow" } },
                { "<leader>z",      desc = "Replace Word", icon = { icon = "", color = "red" } },
                { "<leader>b",      desc = "Columns Num",  icon = { icon = "", color = "cyan" } },
                { "<leader>q",      desc = "[q]uit/Kill Buffer",  icon = { icon = "", color = "purple" } },
                { "<leader>y",      desc = "[y]ank Path (file)",  icon = { icon = "", color = "cyan" } },
                { "<leader><Tab>",  desc = "[Tab]new",  icon = { icon = "󰓩", color = "yellow" } },

                { "<localleader>T",  desc = "[T]ag",  icon = { icon = "ﰠ", color = "purple" } },
                { "<localleader>F",  desc = "[F]unction",  icon = { icon = "", color = "cyan" } },
                { "<localleader>r",  desc = "[r]ecently Files",  icon = { icon = "", color = "green" } },

                { "<leader>d",  mode = "x", desc = "Diff",      icon = { icon = "", color = "orange" } },
                { "<leader>dl",  mode = "x", desc = "Diff [l]ine",      icon = { icon = "", color = "orange" } },
                { "<leader>d",  desc = "[d]elete & Diff",      icon = { icon = "󰆴", color = "orange" } },
                { "<leader>dd", desc = "[d]elete Empty Lines", icon = { icon = "󰆴", color = "red" } },
                { "<leader>di", desc = "Delete Wh[i]tespace",  icon = { icon = "󰃢", color = "red" } },
                { "<leader>dl", desc = "Diff [l]ine",           icon = { icon = "", color = "orange" } },
                { "<leader>dt", desc = "Diff [t]his",           icon = { icon = "", color = "orange" } },

                { "<leader>a", mode = "x", desc = "[a]lign",             icon = { icon = "", color = "cyan" } },
                { "<leader>A", mode = "x", desc = "Interactive [A]lign", icon = { icon = "", color = "cyan" } },

                { "<leader>z", mode = "x", desc = "Replace Word",        icon = { icon = "󰛔", color = "orange" } },

                -- Marker
                { "<leader>m",  desc = "[m]arker",             icon = { icon = "", color = "yellow" } },
                { "<leader>mc", desc = "Clear Local Marks",    icon = { icon = "󰆴", color = "grey" } },
                { "<leader>mC", desc = "Clear Global Marks",   icon = { icon = "󰆴", color = "red" } },
                { "<leader>mi", desc = "Delete Fold Marker",   icon = { icon = "", color = "orange" } },
                { "<leader>m",  mode = "x", desc = "Add Fold Marker", icon = { icon = "", color = "green" } },
                { "<leader>mm", mode = "x", desc = "Add Fold Marker", icon = { icon = "", color = "green" } },

                -- Comment
                { "<leader>c",  desc = "[c]omment", icon = { icon = "󰅺", color = "cyan" } },
                { "<leader>cc", desc = "[c]omment", icon = { icon = "󰆈", color = "green" } },
                { "<leader>ci", desc = "Uncomment", icon = { icon = "󰅙", color = "red" } },
                { "<leader>c",  mode = "x", desc = "[c]omment", icon = { icon = "󰅺", color = "cyan" } },
                { "<leader>cc", mode = "x", desc = "[c]omment", icon = { icon = "󰆈", color = "green" } },
                { "<leader>ci", mode = "x", desc = "Uncomment", icon = { icon = "󰅙", color = "red" } },

                -- LaTeX
                { "<localleader>l", group = "[l]atex", icon = { icon = "ﭨ", color = "green" } },

                -- Org
                { "<leader>o",      group = "[o]rg",               icon = { icon = "", color = "green" } },
                -- Open
                { "<leader>oO",     desc = '[O]rg Directories',    icon = { icon = "󰙅", color = "orange" } },
                -- Date / Time
                { "<leader>od",     desc = "[d]eadline",           icon = { icon = "", color = "red" } },
                { "<leader>oD",     desc = "Change [D]ate",        icon = { icon = "", color = "yellow" } },
                { "<leader>os",     desc = "[s]chedule",           icon = { icon = "", color = "blue" } },
                { "<leader>oi",     desc = "T[i]mestamp",            icon = { icon = "", color = "green" } },
                { "<leader>oI",     desc = "Timestamp ([I]nactive)", icon = { icon = "", color = "grey" } },
                { "<leader>ox",     desc = "Toggle Timestamp",     icon = { icon = "", color = "yellow" } },
                -- Task
                { "<leader>ot",     desc = "[t]odo State",         icon = { icon = "", color = "green" } },
                -- Link
                { "<leader>ol",     desc = "Insert [l]ink",        icon = { icon = "", color = "cyan" } },
                { "<leader>oL",     desc = "Store [L]ink",         icon = { icon = "", color = "yellow" } },
                { "<leader>oo",     desc = "[o]pen",               icon = { icon = "", color = "blue" } },
                -- Global
                { "<leader>oa",     desc = "[a]genda",             icon = { icon = "󰃭", color = "purple" } },
                { "<leader>oc",     desc = "[c]apture",            icon = { icon = "", color = "cyan" } },
                -- Tag
                { "<leader>og",  group = "Ta[g]s",    icon = { icon = "", color = "yellow" } },
                { "<leader>ogt", desc = "[t]eaching", icon = { icon = "", color = "blue" } },
                { "<leader>ogr", desc = "[r]esearch", icon = { icon = "", color = "purple" } },
                { "<leader>ogo", desc = "[o]ffice",   icon = { icon = "", color = "orange" } },
                { "<leader>ogp", desc = "[p]rivate",  icon = { icon = "󰌾", color = "grey" } },
                -- Priority
                { "<leader>op", desc = "[p]riority", icon = { icon = "", color = "red" } },
                -- Code
                { "<leader>oe", desc = "[e]dit Code", icon = { icon = "", color = "cyan" } },
                -- Clock
                { "<leader>ok",  group = "Cloc[k]",       icon = { icon = "󰔛", color = "yellow" } },
                { "<leader>oki", desc = "Clock [i]n",     icon = { icon = "󰔟", color = "green" } },
                { "<leader>oko", desc = "Clock [o]ut",    icon = { icon = "󰔞", color = "red" } },
                { "<leader>okc", desc = "Clock [c]ancel", icon = { icon = "󰜺", color = "grey" } },
                -- Refile
                { "<leader>or", desc = "[r]efile", icon = { icon = "", color = "orange" } },
                -- python
                { "<leader>w", group = "Python Send", icon = { icon = "", color = "yellow" } },
            },
        },
    },
    -- }}}
})
-- }}}

-- {{{ colorscheme
local term_sign = vim.uv.os_getenv("MYSIGN")

-- 设置 Catppuccin 背景透明状态
if vim.fn.has('gui_running') == 1 then
    vim.g.transparent = false
else   -- 终端
    vim.g.transparent = true
end

if vim.fn.has('gui_running') == 1 then
    local colorscheme_list = {
        'catppuccin-frappe',
        -- 'catppuccin-latte',
    }
    local randomIndex_CS = math.random(1,#colorscheme_list)
    vim.cmd('colorscheme ' .. colorscheme_list[randomIndex_CS])
else
    if term_sign == "wt_sign" then                     -- windows-terminal
        vim.cmd.colorscheme("catppuccin-frappe")
        -- vim.cmd.colorscheme("catppuccin-latte")
    elseif term_sign == "alacritty_sign" then          -- alacritty
        vim.cmd.colorscheme("catppuccin-frappe")
    elseif term_sign == "wezterm_sign" then            -- wezterm
        vim.cmd.colorscheme("catppuccin-frappe")
    else
        vim.cmd.colorscheme("catppuccin-frappe")
    end
end
-- }}}

-- {{{ highlihgt (origin neovim & plugins)
if vim.o.background == "dark" then
    -- search color
    vim.api.nvim_set_hl(0, "Search", { fg = "#ccd0da", bg = "#228b22" })

    -- multicursor
    vim.api.nvim_set_hl(0, "MCursor", { reverse = true, bold = true })

    -- cuc cul color
    vim.api.nvim_set_hl(0, "CursorLine",   { bg = "#3C4452" })
    vim.api.nvim_set_hl(0, "Cursorcolumn", { bg = "#3C4452" })

    -- folded color
    vim.api.nvim_set_hl(0, "Folded", { fg = "#9a9cc9", bg = "#414559", bold = true, italic = true, })

    -- blink border
    vim.api.nvim_set_hl(0, "BlinkCmpMenuBorder", { fg = "#8b949e", })
    vim.api.nvim_set_hl(0, "BlinkCmpDocBorder",  { fg = "#8b949e", bg = "NONE", })

    -- blink color
    vim.api.nvim_set_hl(0, "BlinkCmpLabelMatch", { fg = "#e7828e", bg = nil, bold = true })  -- #9CDCFE
    vim.api.nvim_set_hl(0, "PmenuSel",           { fg = nil, bg = "#3c4452"})  -- cmp 选中行背景颜色
    vim.api.nvim_set_hl(0, "BlinkCmpDoc", { bg = "NONE", })
    vim.api.nvim_set_hl(0, "BlinkCmpDocSeparator", { link = "Normal", })

    -- blink 菜单
    vim.api.nvim_set_hl(0, "Pmenu",                   { fg = "#5b678f", bg = nil })  -- blink documentation font color
    vim.api.nvim_set_hl(0, "BlinkCmpLabel",           { fg = "#949cbb", bg = nil })  -- #abb2bf
    vim.api.nvim_set_hl(0, "BlinkCmpLabelDeprecated", { fg = "#7E8294", bg = nil, strikethrough = true })
    vim.api.nvim_set_hl(0, "BlinkCmpSource",          { fg = "#C792EA", bg = nil, italic = true })  -- #ef9f76

    -- snacks.picker
    vim.api.nvim_set_hl(0, "SnacksPickerMatch", { fg = "#e7828e", bold = true })

    -- Diagnostics Highlights
    vim.api.nvim_set_hl(0, "DiagnosticError", { fg = "#ff3939" })
    vim.api.nvim_set_hl(0, "DiagnosticWarn",  { fg = "#ffa500" })
    vim.api.nvim_set_hl(0, "DiagnosticHint",  { fg = "#1d6a70" })
    vim.api.nvim_set_hl(0, "DiagnosticInfo",  { fg = "#FFCC66" })

    vim.api.nvim_set_hl(0, "DiagnosticsDefaultError",    { bg = nil })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextError", { fg = "#ff3939", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextWarn",  { fg = "#ffa500", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextHint",  { fg = "#1d6a70", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextInfo",  { fg = "#FFCC66", bg = nil, italic = true })

    vim.api.nvim_set_hl(0, "DiagnosticFloatingError", { fg = "#ff3939", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticFloatingWarn",  { fg = "#ffa500", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticFloatingHint",  { fg = "#1d6a70", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticFloatingInfo",  { fg = "#FFCC66", bg = nil, italic = true })

    vim.api.nvim_set_hl(0, "DiagnosticSignError", { fg = "#ff3939" })
    vim.api.nvim_set_hl(0, "DiagnosticSignWarn",  { fg = "#ffa500" })
    vim.api.nvim_set_hl(0, "DiagnosticSignHint",  { fg = "#1d6a70" })
    vim.api.nvim_set_hl(0, "DiagnosticSignInfo",  { fg = "#FFCC66" })

    -- diff color (original neovim)
    vim.api.nvim_set_hl(0, "DiffAdd",    { fg = "#00cc00", bg = "#005500" })
    vim.api.nvim_set_hl(0, "DiffDelete", { fg = "#cc0000", bg = "#550000" })
    vim.api.nvim_set_hl(0, "DiffChange", { fg = "#000000", bg = "#7A7A7A" })
    vim.api.nvim_set_hl(0, "DiffText",   { fg = "#00cc00", bg = "#005500" })

else
    -- search color
    vim.api.nvim_set_hl(0, "Search", { fg = "#e1e2e7", bg = "#40a02b" })

    -- cuc cul color
    vim.api.nvim_set_hl(0, "CursorLine",   { bg = "#c6cbd9" })
    vim.api.nvim_set_hl(0, "Cursorcolumn", { bg = "#c6cbd9" })

    -- folded color
    vim.api.nvim_set_hl(0, "Folded", { fg = "#9c4a67", bg = "#d9d3dc", bold = true, italic = true })

    -- blink border
    vim.api.nvim_set_hl(0, "BlinkCmpMenuBorder", { fg = "#7c7f93", })
    vim.api.nvim_set_hl(0, "BlinkCmpDocBorder",  { fg = "#7c7f93", })

    -- blink color
    vim.api.nvim_set_hl(0, "BlinkCmpLabelMatch", { fg = "#c04a50", bg = nil, bold = true })
    vim.api.nvim_set_hl(0, "PmenuSel",           { fg = nil, bg = "#ccd0da"}) -- blink 选中行背景颜色

    -- blink 菜单
    vim.api.nvim_set_hl(0, "Pmenu",                   { fg = "#6c6f85", bg = nil })
    vim.api.nvim_set_hl(0, "BlinkCmpLabel",           { fg = "#5c5f77", bg = nil })
    vim.api.nvim_set_hl(0, "BlinkCmpLabelDeprecated", { fg = "#9ca0b0", bg = nil, strikethrough = true })
    vim.api.nvim_set_hl(0, "BlinkCmpSource",          { fg = "#8839ef", bg = nil, italic = true })

    -- snacks.picker
    vim.api.nvim_set_hl(0, "SnacksPickerMatch", { fg = "#c04a50", bold = true })  --#d3366f c04a50

    -- Diagnostics Highlights
    vim.api.nvim_set_hl(0, "DiagnosticError", { fg = "#d20f39" })
    vim.api.nvim_set_hl(0, "DiagnosticWarn",  { fg = "#a8650a" })
    vim.api.nvim_set_hl(0, "DiagnosticHint",  { fg = "#179299" })
    vim.api.nvim_set_hl(0, "DiagnosticInfo",  { fg = "#1e66f5" })

    vim.api.nvim_set_hl(0, "DiagnosticsDefaultError",    { bg = nil })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextError", { fg = "#d20f39", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextWarn",  { fg = "#a8650a", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextHint",  { fg = "#179299", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticVirtualTextInfo",  { fg = "#1e66f5", bg = nil, italic = true })

    vim.api.nvim_set_hl(0, "DiagnosticFloatingError", { fg = "#d20f39", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticFloatingWarn",  { fg = "#a8650a", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticFloatingHint",  { fg = "#179299", bg = nil, italic = true })
    vim.api.nvim_set_hl(0, "DiagnosticFloatingInfo",  { fg = "#1e66f5", bg = nil, italic = true })

    vim.api.nvim_set_hl(0, "DiagnosticSignError", { fg = "#d20f39" })
    vim.api.nvim_set_hl(0, "DiagnosticSignWarn",  { fg = "#a8650a" })
    vim.api.nvim_set_hl(0, "DiagnosticSignHint",  { fg = "#179299" })
    vim.api.nvim_set_hl(0, "DiagnosticSignInfo",  { fg = "#1e66f5" })

    -- diff color
    vim.api.nvim_set_hl(0, "DiffAdd",    { bg = "#cfe8c4" })
    vim.api.nvim_set_hl(0, "DiffDelete", { fg = "#d20f39", bg = "#f4c9d0" })
    vim.api.nvim_set_hl(0, "DiffChange", { bg = "#d3dcf2" })
    vim.api.nvim_set_hl(0, "DiffText",   { bg = "#aebff0", bold = true })
end

-- blink completion item kinds
local kind_colors

if vim.o.background == "dark" then
    -- Catppuccin Frappe: 保留原有深色配色
    kind_colors = {
        Variable      = "#ef9f76",
        File          = "#8caaee",

        Field         = "#B5585F",
        Property      = "#93a9ed",
        Event         = "#B5585F",

        Text          = "#9FBD73",
        Enum          = "#9FBD73",
        Keyword       = "#ca9ee6",

        Constant      = "#D4BB6C",
        Constructor   = "#D4BB6C",
        Reference     = "#D4BB6C",

        Function      = "#A377BF",
        Struct        = "#A377BF",
        Class         = "#A377BF",
        Module        = "#A377BF",
        Operator      = "#A377BF",

        Unit          = "#D4A959",
        Snippet       = "#D4A959",
        Folder        = "#8ec07c",

        Method        = "#6C8ED4",
        Value         = "#6C8ED4",
        EnumMember    = "#6C8ED4",

        Interface     = "#58B5A8",
        Color         = "#58B5A8",
        TypeParameter = "#58B5A8",
    }
else
    -- Catppuccin Latte: 高对比度浅色配色
    kind_colors = {
        Variable      = "#b45f06",
        File          = "#1e66f5",

        Field         = "#b42345",
        Property      = "#1e66f5",
        Event         = "#b42345",

        Text          = "#287a20",
        Enum          = "#287a20",
        Keyword       = "#6941a5",

        Constant      = "#9a6700",
        Constructor   = "#9a6700",
        Reference     = "#9a6700",

        Function      = "#8839ef",
        Struct        = "#8839ef",
        Class         = "#8839ef",
        Module        = "#8839ef",
        Operator      = "#8839ef",

        Unit          = "#a8650a",
        Snippet       = "#a8650a",
        Folder        = "#347d26",

        Method        = "#1e66f5",
        Value         = "#1e66f5",
        EnumMember    = "#1e66f5",

        Interface     = "#087f8c",
        Color         = "#087f8c",
        TypeParameter = "#087f8c",
    }
end

-- 统一设置补全类型高亮
for kind, color in pairs(kind_colors) do
    vim.api.nvim_set_hl(0, "BlinkCmpKind" .. kind, {
        fg = color,
        bg = "NONE",
    })
end
-- }}}

-- {{{ GUI&TERM
if vim.g.neovide then -- Neovide

    -- ============================================================
    -- Floating windows：浮动窗口
    -- ============================================================

    -- 启用浮动窗口阴影
    vim.g.neovide_floating_shadow = true

    -- 浮动窗口圆角
    vim.g.neovide_floating_corner_radius = 0.2

    -- 浮动窗口背景模糊
    vim.g.neovide_floating_blur_amount_x = 2.0
    vim.g.neovide_floating_blur_amount_y = 2.0

    -- ============================================================
    -- Cursor VFX：光标粒子特效
    -- ============================================================

    -- 光标粒子效果
    vim.g.neovide_cursor_vfx_mode = "pixiedust"

    -- 粒子生成密度
    vim.g.neovide_cursor_vfx_particle_density = 0.5

    -- 粒子存活时间，单位：秒
    vim.g.neovide_cursor_vfx_particle_lifetime = 0.25

    -- ============================================================
    -- Cursor animation：光标移动动画
    -- ============================================================

    -- 光标拖尾程度，范围：0.0 ~ 1.0
    vim.g.neovide_cursor_trail_size = 0.35

    -- 普通光标移动动画时间，单位：秒
    vim.g.neovide_cursor_animation_length = 0.06

    -- 1~2 个字符的短距离水平移动动画时间
    vim.g.neovide_cursor_short_animation_length = 0.03

    -- Insert 模式关闭光标动画
    vim.g.neovide_cursor_animate_in_insert_mode = false

    -- 编辑区与命令行切换时关闭光标动画
    vim.g.neovide_cursor_animate_command_line = false

    -- ============================================================
    -- Cursor appearance：光标外观
    -- ============================================================

    -- 使用光标所在字符格的颜色
    vim.g.neovide_cursor_cell_color_fallback = false

    -- 光标边缘抗锯齿
    vim.g.neovide_cursor_antialiasing = true

    -- 窗口失去焦点时，光标显示为空心框
    vim.g.neovide_cursor_unfocused_outline_width = 0.125

    -- 设置光标形状
    vim.opt.guicursor =
        "n-v-c:block-Cursor,i-ci:ver25-Cursor,r-cr:hor20-Cursor"

    -- 设置光标颜色
    if vim.o.background == "dark" then
        -- Catppuccin Frappe
        vim.api.nvim_set_hl(0, "Cursor", {
            fg = "#303446",
            bg = "#f2d5cf",
            reverse = false,
        })
    else
        -- Catppuccin Latte
        vim.api.nvim_set_hl(0, "Cursor", {
            fg = "#e1e2e7",
            bg = "#cf7d7a",
            reverse = false,
        })
    end

    -- ============================================================
    -- Scroll animation：滚动动画
    -- ============================================================

    -- 平滑滚动动画时间，单位：秒
    vim.g.neovide_scroll_animation_length = 0.12

    -- 大范围滚动时，仅对最后几行应用动画
    vim.g.neovide_scroll_animation_far_lines = 1

    -- ============================================================
    -- Window animation：窗口动画
    -- ============================================================

    -- 分屏等窗口位置变化的动画时间
    vim.g.neovide_position_animation_length = 0.12

    -- ============================================================
    -- Windows appearance：Windows 窗口外观
    -- ============================================================

    -- 窗口不透明度
    vim.g.neovide_opacity = 1.0

    -- Windows 11 标准圆角
    vim.g.neovide_corner_preference = "round"

    -- 底部背景填充（0.17.2）
    vim.g.neovide_fill_bottom_background = false

    -- ============================================================
    -- Window behavior：窗口行为
    -- ============================================================

    -- 是否全屏启动
    vim.g.neovide_fullscreen = false

    -- 记住上一次退出时的窗口大小
    vim.g.neovide_remember_window_size = true

    -- 关闭时确认未保存的修改
    vim.g.neovide_confirm_quit = true

    -- 输入时自动隐藏鼠标
    vim.g.neovide_hide_mouse_when_typing = true

    -- ============================================================
    -- Transparency：透明度快捷调节
    -- ============================================================

    local function adjust_neovide_opacity(amount)
        vim.g.neovide_opacity = math.min(
            1.0,
            math.max(0.0, vim.g.neovide_opacity + amount)
        )
    end
    neomap({ "n", "i" }, "<C-_>", function() adjust_neovide_opacity(-0.05) end)
    neomap({ "n", "i" }, "<C-+>", function() adjust_neovide_opacity(0.05) end)

    -- ============================================================
    -- Fullscreen：全屏切换
    -- ============================================================
    neomap("n", "<M-CR>", function()
        vim.g.neovide_fullscreen = not vim.g.neovide_fullscreen
    end, { desc = "Toggle fullscreen" })
end
-- }}}








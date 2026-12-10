; ===============================================================
; Navigation + IME Switch(微软拼音)
; 功能：CapsLock 映射 Ctrl；指定软件中使用 Alt + HJKL 导航和选区。
;       UU 远程窗口激活时，Alt + Tab 切换本机的窗口,而不是远程电脑
; 输入法：保留 Win + Space 恢复中文功能，并适配 imeflow.nvim。
; 特点：每 80 ms 检查输入法布局变化，处理 im-select 自动切换中文。
; ===============================================================

#NoEnv
#SingleInstance Force
#UseHook
SetTitleMatchMode, 2

; ============================================================
; 1. 初始化（必须位于所有热键定义之前）
; ============================================================
SetCapsLockState, AlwaysOff
lastLang := GetInputLang()
SetTimer, WatchInputLanguage, 80
return

; ============================================================
; 2. CapsLock 映射为 Ctrl
; ============================================================
CapsLock::Ctrl

; ============================================================
; 3. 指定软件中的 Alt + HJKL 方向键
; ============================================================
#If IsTargetApp()
!h::SendInput, {Left}
!j::SendInput, {Down}
!k::SendInput, {Up}
!l::SendInput, {Right}

!+h::SendInput, +{Left}
!+j::SendInput, +{Down}
!+k::SendInput, +{Up}
!+l::SendInput, +{Right}
#If

; ============================================================
; 4. Win + Space 后恢复微软拼音中文模式
; ============================================================
~#Space Up::
    KeyWait, LWin
    KeyWait, RWin
    Sleep, 180
    RestorePinyinChinese()
    lastLang := GetInputLang()
return

; ============================================================
; 5. Neovim中切换中文时自动为中文，检测 im-select 等程序触发的输入法切换
; ============================================================
WatchInputLanguage:
    lang := GetInputLang()
    if (lang && lang != lastLang) {
        lastLang := lang
        if (lang = 0x0804)
            SetTimer, RestoreAfterSwitch, -100
    }
return

RestoreAfterSwitch:
    if (GetInputLang() = 0x0804)
        RestorePinyinChinese()
return

; ============================================================
; 6. 辅助函数
; ============================================================
IsTargetApp() {
    return WinActive("ahk_class OpusApp")            ; Word
        or WinActive("ahk_class PPTFrameClass")      ; PPT
        or WinActive("ahk_exe POWERPNT.EXE")         ; PPT 演讲者模式标注栏
        or WinActive("ahk_class XLMAIN")             ; Excel
        or WinActive("ahk_class Chrome_WidgetWin_1") ; Chrome
        or WinActive("ahk_exe Weixin.exe")           ; 微信
        or WinActive("ahk_exe Origin64.exe")         ; OriginPro
        or WinActive("ahk_exe Explorer.EXE")         ; Explorer
        or WinActive("ahk_class TTOTAL_CMD")         ; Total Commander
        or WinActive("ahk_class mpv")                ; mpv
        or WinActive("ahk_exe zotero.exe")           ; Zotero
        or WinActive("ahk_exe speedcrunch.exe")      ; SpeedCrunch
        or WinActive("ahk_exe MATLAB.exe")           ; Matlab
        or WinActive("ahk_exe Listary.exe")          ; Listary
        or WinActive("ahk_exe ABQcaeG.exe")         ; Abaqus
        or WinActive("ahk_exe MathType.exe")         ; MathType
        or WinActive("ahk_exe dopus.exe")            ; Directory Opus
}

; 获取当前输入法语言代码
GetInputLang() {
    hwnd := WinExist("A")
    if !hwnd
        return 0

    tid := DllCall("GetWindowThreadProcessId", "Ptr", hwnd, "Ptr", 0, "UInt")
    return DllCall("GetKeyboardLayout", "UInt", tid, "Ptr") & 0xFFFF
}

; 将微软拼音内部模式恢复为中文
RestorePinyinChinese() {
    hwnd := WinExist("A")
    if !hwnd
        return

    tid := DllCall("GetWindowThreadProcessId", "Ptr", hwnd, "Ptr", 0, "UInt")
    if ((DllCall("GetKeyboardLayout", "UInt", tid, "Ptr") & 0xFFFF) != 0x0804)
        return

    ime := DllCall("imm32\ImmGetDefaultIMEWnd", "Ptr", hwnd, "Ptr")
    if !ime
        return

    mode := 0
    ok := DllCall("user32\SendMessageTimeoutW"
        , "Ptr", ime, "UInt", 0x283, "Ptr", 1, "Ptr", 0
        , "UInt", 2, "UInt", 300, "PtrP", mode, "Ptr")

    if (ok && !(mode & 1))
        DllCall("user32\SendMessageTimeoutW"
            , "Ptr", ime, "UInt", 0x283, "Ptr", 2, "Ptr", mode | 1
            , "UInt", 2, "UInt", 300, "Ptr", 0, "Ptr")
}


; ------------------------------------------------------------
; 5. UU 远程：仅当 GameViewer.exe 窗口激活时
; Alt + Tab 切换本机的窗口,而不是远程电脑
; ------------------------------------------------------------
#IfWinActive ahk_exe GameViewer.exe
#q::
    Send, !{Tab}
return
#IfWinActive  ; 关闭条件热键




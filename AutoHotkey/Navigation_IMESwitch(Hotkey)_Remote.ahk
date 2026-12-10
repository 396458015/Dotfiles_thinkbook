; ============================================================
; Navigation + IME Switch(Hotkey) + UU Remote Alt-Tab
; AutoHotkey v1.1.37.02
;
; 功能：
; 1. CapsLock 映射为 Ctrl，并关闭大写锁定
; 2. 指定软件中使用 Alt + HJKL 导航，Alt + Shift + HJKL 选区
; 3. Win + Space 切换到微软拼音后，尝试恢复中文输入模式
; 4. UU 远程窗口激活时，Alt + Tab 切换本机的窗口,而不是远程电脑
; ============================================================

#NoEnv
#SingleInstance Force
#UseHook
SetTitleMatchMode, 2

; ------------------------------------------------------------
; CapsLock 映射为 Ctrl
; ------------------------------------------------------------
SetCapsLockState, AlwaysOff
CapsLock::Ctrl

; ------------------------------------------------------------
; 指定软件中的 Alt + HJKL 导航快捷键
; ------------------------------------------------------------
IsTargetApp() {
    return WinActive("ahk_class OpusApp")            ; Word
        or WinActive("ahk_class PPTFrameClass")      ; PowerPoint
        or WinActive("ahk_exe POWERPNT.EXE")         ; PowerPoint 演讲者模式标注栏
        or WinActive("ahk_class XLMAIN")             ; Excel
        or WinActive("ahk_class Chrome_WidgetWin_1") ; Chrome
        or WinActive("ahk_exe Weixin.exe")           ; 微信
        or WinActive("ahk_exe Origin64.exe")         ; OriginPro
        or WinActive("ahk_exe Explorer.EXE")         ; 文件资源管理器
        or WinActive("ahk_class TTOTAL_CMD")         ; Total Commander
        or WinActive("ahk_class mpv")                ; mpv
        or WinActive("ahk_exe zotero.exe")           ; Zotero
        or WinActive("ahk_exe speedcrunch.exe")      ; SpeedCrunch
        or WinActive("ahk_exe MATLAB.exe")           ; MATLAB
        or WinActive("ahk_exe Listary.exe")          ; Listary
        or WinActive("ahk_exe ABQcaeG.exe")          ; Abaqus
        or WinActive("ahk_exe MathType.exe")         ; MathType
        or WinActive("ahk_exe dopus.exe")            ; Directory Opus
}

#If IsTargetApp()

!h::SendInput, {Left}
!j::SendInput, {Down}
!k::SendInput, {Up}
!l::SendInput, {Right}

!+h::SendInput, +{Left}
!+j::SendInput, +{Down}
!+k::SendInput, +{Up}
!+l::SendInput, +{Right}

#If  ; 关闭条件热键

; ------------------------------------------------------------
; Win + Space 切换微软拼音时，自动恢复中文模式
; ------------------------------------------------------------
~#Space Up::
    KeyWait, LWin
    KeyWait, RWin
    Sleep, 180
    RestorePinyinChinese()
return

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
; UU 远程：仅当 GameViewer.exe 窗口激活时
; Alt + Tab 切换本机的窗口,而不是远程电脑
; ------------------------------------------------------------
#IfWinActive ahk_exe GameViewer.exe
#q::
    Send, !{Tab}
return
#IfWinActive  ; 关闭条件热键




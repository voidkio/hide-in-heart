; ============================================================
;  隐藏任务栏 —— 只做一件事
;  快捷键：Ctrl + Alt + T  切换任务栏 显示/隐藏
;          Ctrl + Alt + H  切换桌面图标 显示/隐藏
;  原理：SHAppBarMessage 切换系统"自动隐藏"状态（不硬隐藏窗口，
;        不动资源管理器，不连带搞坏开始菜单/通知中心）
;  退出：右下角托盘图标 右键 → Exit
; ============================================================

#Requires AutoHotkey v2.0
#SingleInstance Force

; APPBARDATA 结构（x64）：cbSize(4) + pad(4) + hWnd(8) + uCallback(4) + uEdge(4) + rc(16) + lParam(8)
; 偏移：cbSize@0(4) hWnd@8(8) uCallback@16(4) uEdge@20(4) rc@24(16) lParam@40(8)

getAutohide() {
    abd := Buffer(48, 0)
    NumPut("UInt", 48, abd, 0)                         ; cbSize
    state := DllCall("shell32\SHAppBarMessage", "UInt", 0x04, "Ptr", abd, "UInt")
    return (state & 0x01) ? true : false
}

setAutohide(on) {
    abd := Buffer(48, 0)
    NumPut("UInt", 48, abd, 0)                         ; cbSize
    flag := on ? 0x01 : 0x02                           ; ABS_AUTOHIDE : ABS_ALWAYSONTOP
    NumPut("UInt", flag, abd, 40)                      ; lParam
    DllCall("shell32\SHAppBarMessage", "UInt", 0x0A, "Ptr", abd, "UInt")
}

; --- 桌面图标：SHELLDLL_DefView 下的 SysListView32 ---
getDesktopIcons() {
    progman := DllCall("user32\FindWindow", "Str", "Progman", "Ptr", 0, "Ptr")
    defview := DllCall("user32\FindWindowEx", "Ptr", progman, "Ptr", 0, "Str", "SHELLDLL_DefView", "Ptr", 0, "Ptr")
    if !defview {
        worker := 0
        Loop {
            worker := DllCall("user32\FindWindowEx", "Ptr", 0, "Ptr", worker, "Str", "WorkerW", "Ptr", 0, "Ptr")
            if !worker
                break
            defview := DllCall("user32\FindWindowEx", "Ptr", worker, "Ptr", 0, "Str", "SHELLDLL_DefView", "Ptr", 0, "Ptr")
            if defview
                break
        }
    }
    if !defview
        return 0
    return DllCall("user32\FindWindowEx", "Ptr", defview, "Ptr", 0, "Str", "SysListView32", "Ptr", 0, "Ptr")
}

toggleDesktopIcons() {
    hwnd := getDesktopIcons()
    if !hwnd
        return
    visible := DllCall("user32\IsWindowVisible", "Ptr", hwnd, "Int")
    DllCall("user32\ShowWindow", "Ptr", hwnd, "Int", visible ? 0 : 5)   ; SW_HIDE=0 / SW_SHOW=5
}

; --- Ctrl+Alt+T 切换任务栏 ---
^!t:: setAutohide(!getAutohide())

; --- Ctrl+Alt+H 切换桌面图标 ---
^!h:: toggleDesktopIcons()

; --- 托盘图标右键菜单 ---
A_TrayMenu.Delete()
A_TrayMenu.Add("切换任务栏 (Ctrl+Alt+T)", (*) => setAutohide(!getAutohide()))
A_TrayMenu.Add("切换桌面图标 (Ctrl+Alt+H)", (*) => toggleDesktopIcons())
A_TrayMenu.Add()
A_TrayMenu.Add("退出", (*) => ExitApp())
A_TrayMenu.Default := "切换任务栏 (Ctrl+Alt+T)"

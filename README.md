# hide-in-heart

一个极小的 AutoHotkey v2 脚本，给 Windows 加两个「一键隐藏」快捷键。Windows 本身没有原生的任务栏显隐切换键，也没有桌面图标切换键，这个脚本补上这两个缺口。

## 功能

| 快捷键 | 作用 |
|---|---|
| `Ctrl + Alt + T` | 切换任务栏 显示 / 隐藏 |
| `Ctrl + Alt + H` | 切换桌面图标 显示 / 隐藏 |

托盘图标右键菜单也能触发这两个操作，并有「退出」。

## 为什么不用现成工具

- 任务栏：走系统 `SHAppBarMessage(ABM_SETSTATE)` 切换原生「自动隐藏」状态。不硬隐藏窗口、不杀资源管理器、不连带搞坏开始菜单和通知中心。
- 桌面图标：定位 `SHELLDLL_DefView` 下的 `SysListView32` 窗口，用 `ShowWindow(SW_HIDE/SW_SHOW)` 切换。不删图标、不改注册表，切回来一切照旧。

两个操作都不需要管理员权限。

## 使用

1. 安装 [AutoHotkey v2](https://www.autohotkey.com/download/2.0/)（脚本需要 v2，不兼容 v1）。
2. 下载本仓库的 `hide_in-heart.ahk`，双击运行。托盘出现图标即生效。
3. 想开机自启：把脚本的快捷方式放进 shell:startup，或写一条注册表 Run 项指向 `AutoHotkey64.exe "脚本绝对路径"`。

要改键位，编辑脚本末尾两行即可。`^` = Ctrl，`!` = Alt，`#` = Win。例如把 `^!h::` 改成 `^!d::` 就是 Ctrl+Alt+D。

## 兼容

Windows 10 / 11，AutoHotkey v2.0。`#Requires AutoHotkey v2.0` 会在版本不符时直接报错退出。

## 许可

MIT

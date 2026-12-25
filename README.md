# Magic Power

探索 Apple Magic Mouse 通过 Bluetooth 连接 Windows 时的双向滚动。现在是可行性实验，尚无可安装的驱动或滚动工具。

**第一个问题**　仅使用 Windows 自带的鼠标和 HID 栈，普通用户态程序能否连续读出这只鼠标的触点轨迹，并将它与鼠标本体移动区分开？

用户真正想完成的操作和技术假设可以分开讨论。即使能读取触点，仍需验证应用内的水平、垂直滚动和断连恢复。

## 在 Windows 11 x64 上开始

准备 Git、Rust stable MSVC、Visual Studio Build Tools 的 C++ 桌面开发工作负载和 Windows SDK。将鼠标蓝牙配对后，在普通 PowerShell 中执行以下命令。

```powershell
git clone https://github.com/BobcGn/magic-power.git
Set-Location magic-power
.\scripts\preflight.ps1
```

[预检脚本](scripts/preflight.ps1)只列出环境信息和候选 PnP 节点。没有匹配项、工具未安装、无法读取某个属性都不等同于触控不可用。

在仓库根目录打开 Codex，发送这段话。

> 读 AGENTS.md 和 experiments/01-user-mode-hid/CODEX.md。先和我聊一次具体的滚动体验，找出最值得验证的假设。我说开始实现后，你负责写探针和自动化测试，给我操作命令。产品文档我们一起写，实机测试和实验记录由我完成。

- [讨论与协作方式](AGENTS.md)
- [第一轮实验的完整 Codex 提示词](experiments/01-user-mode-hid/CODEX.md)
- [可自由删改的空白记录模板](experiments/01-user-mode-hid/TEMPLATE.md)

## 两台机器怎样配合

实验机用于开发和首次实测。第二台机器只需同一版本的可执行程序，先用同一只鼠标断电重连后复测。两台机器的现象由操作者本人记录。用 Git 同步工具和文档，原始报告与个人记录留在各自的 `.local/` 下。

需要记录时可自行复制模板。以下命令保留已有笔记。

```powershell
New-Item -ItemType Directory -Force .local | Out-Null
if (-not (Test-Path .local/notes.md)) {
    Copy-Item experiments/01-user-mode-hid/TEMPLATE.md .local/notes.md
}
```

## 技术参考

- [Windows HID Architecture](https://learn.microsoft.com/en-us/windows-hardware/drivers/hid/hid-architecture) 说明不同 Collection 的访问模式。
- [RAWINPUT](https://learn.microsoft.com/en-us/windows/win32/api/winuser/ns-winuser-rawinput) 区分鼠标事件与 HID 报告。
- [Initializing HID Reports](https://learn.microsoft.com/en-us/windows-hardware/drivers/hid/initializing-hid-reports) 介绍报告长度与初始化。
- [Linux hid-magicmouse.c](https://github.com/torvalds/linux/blob/master/drivers/hid/hid-magicmouse.c) 提供型号、触控启用和报告格式的参考，Windows 可访问性需要独立验证。

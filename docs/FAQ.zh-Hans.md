# Silver Palace Mac 启动器：常见问题

[English](FAQ.en.md) · [한국어](FAQ.ko.md) · [日本語](FAQ.ja.md) · **简体中文** · [繁體中文](FAQ.zh-Hant.md) · [ไทย](FAQ.th.md) · [Français](FAQ.fr.md) · [Deutsch](FAQ.de.md) · [Español](FAQ.es.md) · [Русский](FAQ.ru.md) · [Português (Brasil)](FAQ.pt-BR.md) · [Bahasa Indonesia](FAQ.id.md)

常见问题及解决方法。如果这里没有解决，请从启动器发送报告，或在 [Discord](https://discord.gg/y9mxJv2ctT) 提问。

### 1. 第一次打开时 macOS 阻止了 App

从“应用程序”中打开。该 App 未经公证，所以第一次打开时 macOS 会阻止它。请在 **系统设置 > 隐私与安全性** 中点按一次 **仍要打开**。

### 2. 游戏窗口不出现，内存一直增长

会在 macOS 26.2 及更早版本（15 也一样）上出现。把 macOS 更新到 27 后游戏就能打开了。

### 3. 登录后显示“认证失败”

游戏登录会在默认浏览器中打开。默认浏览器为 Safari 时会失败，把 Chrome 等其他浏览器设为默认后就成功了。

### 4. 游戏内登录窗口是黑的

这是 DX11 引起的。请把 设置 > 游戏 > DirectX 改成自动或 DX12。

### 5. 树木、头发、柱子等物体上出现黑点或破洞

这是 DXMT 引擎的已知问题。请在 **设置 > 图形** 的图形引擎中把引擎改为 **D3DMetal**（默认），然后重新启动游戏。详情：[#10](https://github.com/SELCORE/silver-palace-launcher/issues/10)

### 6. 游戏画面发黑或看起来卡住了

请点按游戏窗口，把它移到最前面。被其他窗口遮挡时，游戏会停止绘制。

### 7. 在 4K 显示器上游戏以 8K 渲染

请在 设置 > 图形 中关闭“Retina 分辨率”。从 0.3.21 起，macOS 显示缩放为 1 倍时会自动关闭。

### 8. 手柄识别不到，或按键提示在手柄和键盘之间来回切换

请在 设置 > Wine 中确认运行环境是 sp11 或更新版本，然后重新连接手柄。如果仍然出现，请发送报告。

### 9. 用的是 DualSense，却显示 Xbox 按键（Y A X）

在 设置 > 游戏 > 手柄 > 按键图标 中选择 PlayStation。游戏关闭时生效。

### 10. 聊天时韩文要按空格才显示

仍在修复中。按 Enter 前先按一次空格，最后一个字也会输入进去。

### 11. 内存少于 16GB，游戏卡顿或退出

游戏建议 16GB 以上内存。游戏时请关闭其他应用，并试试在 设置 > Wine 中选择低配。

### 仍然无法解决？

- 请通过 **设置 > 高级 > 报告问题…** 发送报告。用中文写也可以。
- 在 [Discord 社区](https://discord.gg/y9mxJv2ctT) 提问。
- 已知问题和其他报告：[GitHub Issues](https://github.com/SELCORE/silver-palace-launcher/issues)

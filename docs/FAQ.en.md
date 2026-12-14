# Silver Palace Launcher for Mac: FAQ

**English** · [한국어](FAQ.ko.md) · [日本語](FAQ.ja.md) · [简体中文](FAQ.zh-Hans.md) · [繁體中文](FAQ.zh-Hant.md) · [ไทย](FAQ.th.md) · [Français](FAQ.fr.md) · [Deutsch](FAQ.de.md) · [Español](FAQ.es.md) · [Русский](FAQ.ru.md) · [Português (Brasil)](FAQ.pt-BR.md) · [Bahasa Indonesia](FAQ.id.md)

Common problems and how to fix them. If nothing here helps, send a report from the launcher or ask on [Discord](https://discord.gg/y9mxJv2ctT).

### 1. macOS won't open the app the first time

Open it from Applications. The app is not notarized, so macOS blocks the first launch: open **System Settings > Privacy & Security** and click **Open Anyway** once.

### 2. The game window never shows up and memory keeps growing

It happens on macOS 26.2 and older (15 too). After updating macOS to 27 the game opened.

### 3. Logging in ends in "Authentication failed"

The game's login opens in your default browser. With Safari as the default it failed; setting another browser such as Chrome as the default made it work.

### 4. The in-game login window is black

It happens with DX11. Set Settings > Game > DirectX to Auto or DX12.

### 5. Black spots or holes on trees, hair, pillars and other objects

This is a known problem with the DXMT engine. In **Settings > Graphics**, set Graphics Engine > Engine to **D3DMetal** (the default) and start the game again. Details: [#10](https://github.com/SELCORE/silver-palace-launcher/issues/10)

### 6. The game screen is black or looks frozen

Click the game window to bring it to the front. When other windows cover it, the game stops drawing.

### 7. On a 4K monitor the game renders at 8K

Turn off "Retina resolution" in Settings > Graphics. Since 0.3.21 it turns itself off when macOS display scaling is 1x.

### 8. The controller isn't detected, or the button prompts keep switching between pad and keyboard

Check in Settings > Wine that the runtime is sp11 or newer, then reconnect the controller. If it still happens, please send a report.

### 9. I use a DualSense but see Xbox buttons (Y A X)

Choose PlayStation in Settings > Advanced > Controller > Button icons. It applies while the game is closed.

### 10. In chat, Korean letters only show after pressing Space

Still being fixed. Press Space once before Enter and the last letter goes in too.

### 11. Less than 16 GB of memory, and the game stutters or quits

The game recommends 16 GB or more. Close other apps while playing, and try Low-spec in Settings > Wine.

### Still not fixed?

- Send a report from **Settings > Advanced > Report a Problem…**. Any language is fine.
- Ask in the [Discord community](https://discord.gg/y9mxJv2ctT).
- Known problems and other reports: [GitHub Issues](https://github.com/SELCORE/silver-palace-launcher/issues).

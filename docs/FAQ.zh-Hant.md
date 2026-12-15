# Silver Palace Mac 啟動器：常見問題

[English](FAQ.en.md) · [한국어](FAQ.ko.md) · [日本語](FAQ.ja.md) · [简体中文](FAQ.zh-Hans.md) · **繁體中文** · [ไทย](FAQ.th.md) · [Français](FAQ.fr.md) · [Deutsch](FAQ.de.md) · [Español](FAQ.es.md) · [Русский](FAQ.ru.md) · [Português (Brasil)](FAQ.pt-BR.md) · [Bahasa Indonesia](FAQ.id.md)

常見問題與解決方法。如果這裡沒有解決，請從啟動器傳送報告，或到 [Discord](https://discord.gg/y9mxJv2ctT) 發問。

### 1. 第一次打開時 macOS 阻擋了 App

從「應用程式」打開。這個 App 未經公證，第一次打開時 macOS 會阻擋。請到 **系統設定 > 隱私權與安全性** 按一次 **強制打開**。

### 2. 遊戲視窗不出現，記憶體一直增加

會在 macOS 26.2 及更早版本（15 也一樣）上發生。把 macOS 更新到 27 後遊戲就能開啟了。

### 3. 登入後顯示「認證失敗」

遊戲登入會在預設瀏覽器中開啟。預設瀏覽器為 Safari 時會失敗，把 Chrome 等其他瀏覽器設為預設後就成功了。

### 4. 遊戲內登入視窗是黑的

這是 DX11 造成的。請把 設定 > 遊戲 > DirectX 改成自動或 DX12。

### 5. 樹木、頭髮、柱子等物件上出現黑點或破洞

這是 DXMT 引擎的已知問題。請在 **設定 > 圖形** 的圖形引擎中把引擎改為 **D3DMetal**（預設），然後重新啟動遊戲。詳情：[#10](https://github.com/SELCORE/silver-palace-launcher/issues/10)

### 6. 遊戲畫面變黑或看似卡住

請按一下遊戲視窗，把它移到最前面。被其他視窗遮住時，遊戲會停止繪製。

### 7. 在 4K 顯示器上遊戲以 8K 繪製

請在 設定 > 圖形 中關閉「Retina 解析度」。從 0.3.21 起，macOS 顯示縮放為 1 倍時會自動關閉。

### 8. 手把偵測不到，或按鍵提示在手把和鍵盤之間來回切換

請在 設定 > Wine 中確認執行環境是 sp11 或更新版本，然後重新連接手把。如果仍然發生，請送出回報。

### 9. 用的是 DualSense，卻顯示 Xbox 按鍵（Y A X）

在 設定 > 遊戲 > 手把 > 按鍵圖示 中選擇 PlayStation。遊戲關閉時生效。

### 10. 聊天時韓文要按空白鍵才顯示

仍在修正中。按 Enter 前先按一次空白鍵，最後一個字也會輸入進去。

### 11. 記憶體少於 16GB，遊戲卡頓或退出

遊戲建議 16GB 以上記憶體。遊戲時請關閉其他 App，並試試在 設定 > Wine 中選擇低配。

### 仍無法解決？

- 請透過 **設定 > 進階 > 回報問題…** 傳送報告。用中文寫也可以。
- 到 [Discord 社群](https://discord.gg/y9mxJv2ctT) 發問。
- 已知問題與其他回報：[GitHub Issues](https://github.com/SELCORE/silver-palace-launcher/issues)

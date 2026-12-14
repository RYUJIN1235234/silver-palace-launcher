# Silver Palace Launcher für Mac: FAQ

[English](FAQ.en.md) · [한국어](FAQ.ko.md) · [日本語](FAQ.ja.md) · [简体中文](FAQ.zh-Hans.md) · [繁體中文](FAQ.zh-Hant.md) · [ไทย](FAQ.th.md) · [Français](FAQ.fr.md) · **Deutsch** · [Español](FAQ.es.md) · [Русский](FAQ.ru.md) · [Português (Brasil)](FAQ.pt-BR.md) · [Bahasa Indonesia](FAQ.id.md)

Häufige Probleme und ihre Lösungen. Hilft nichts davon, sende einen Bericht aus dem Launcher oder frag auf [Discord](https://discord.gg/y9mxJv2ctT).

### 1. macOS blockiert die App beim ersten Öffnen

Öffne die App aus dem Ordner „Programme“. Sie ist nicht notarisiert, daher blockiert macOS den ersten Start: Öffne **Systemeinstellungen > Datenschutz & Sicherheit** und klicke einmal auf **Dennoch öffnen**.

### 2. Das Spielfenster erscheint nie und der Speicher wächst immer weiter

Das passiert unter macOS 26.2 und älter (auch 15). Nach dem Update auf macOS 27 startete das Spiel.

### 3. Die Anmeldung endet mit „Authentifizierung fehlgeschlagen“

Die Anmeldung zum Spiel öffnet sich im Standardbrowser. Mit Safari als Standard schlug sie fehl; mit einem anderen Standardbrowser wie Chrome klappte es.

### 4. Das Anmeldefenster im Spiel ist schwarz

Das passiert mit DX11. Stelle Einstellungen > Spiel > DirectX auf Automatisch oder DX12.

### 5. Schwarze Flecken oder Löcher an Bäumen, Haaren, Säulen und anderen Objekten

Das ist ein bekanntes Problem der DXMT-Engine. Stelle unter **Einstellungen > Grafik** bei Grafik-Engine > Engine **D3DMetal** (Standard) ein und starte das Spiel neu. Details: [#10](https://github.com/SELCORE/silver-palace-launcher/issues/10)

### 6. Der Spielbildschirm ist schwarz oder scheint eingefroren

Klick auf das Spielfenster, um es nach vorn zu holen. Wird es von anderen Fenstern verdeckt, hört das Spiel auf zu zeichnen.

### 7. Auf einem 4K-Monitor rendert das Spiel in 8K

Schalte „Retina-Auflösung“ unter Einstellungen > Grafik aus. Seit 0.3.21 schaltet sie sich bei 1x-Skalierung von selbst aus.

### 8. Der Controller wird nicht erkannt oder die Tastenhinweise wechseln ständig zwischen Pad und Tastatur

Prüfe unter Einstellungen > Wine, ob die Laufzeit sp11 oder neuer ist, und verbinde den Controller neu. Wenn es weiter passiert, schick bitte einen Bericht.

### 9. Ich nutze einen DualSense, sehe aber Xbox-Tasten (Y A X)

Wähle PlayStation unter Einstellungen > Erweitert > Controller > Tastensymbole. Das gilt, wenn das Spiel geschlossen ist.

### 10. Im Chat erscheint Koreanisch erst nach der Leertaste

Wird noch behoben. Drück vor Enter einmal die Leertaste, dann kommt auch der letzte Buchstabe mit.

### 11. Weniger als 16 GB Speicher, und das Spiel ruckelt oder beendet sich

Das Spiel empfiehlt 16 GB oder mehr. Schließe beim Spielen andere Apps und probiere Schwache Hardware unter Einstellungen > Wine.

### Immer noch nicht gelöst?

- Sende einen Bericht über **Einstellungen > Erweitert > Problem melden …**. Du kannst auf Deutsch schreiben.
- Frag in der [Discord-Community](https://discord.gg/y9mxJv2ctT).
- Bekannte Probleme und andere Berichte: [GitHub Issues](https://github.com/SELCORE/silver-palace-launcher/issues)

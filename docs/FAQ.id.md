# Silver Palace Launcher untuk Mac: FAQ

[English](FAQ.en.md) · [한국어](FAQ.ko.md) · [日本語](FAQ.ja.md) · [简体中文](FAQ.zh-Hans.md) · [繁體中文](FAQ.zh-Hant.md) · [ไทย](FAQ.th.md) · [Français](FAQ.fr.md) · [Deutsch](FAQ.de.md) · [Español](FAQ.es.md) · [Русский](FAQ.ru.md) · [Português (Brasil)](FAQ.pt-BR.md) · **Bahasa Indonesia**

Masalah umum dan cara mengatasinya. Jika tidak ada yang membantu, kirim laporan dari launcher atau tanya di [Discord](https://discord.gg/y9mxJv2ctT).

### 1. macOS memblokir aplikasi saat pertama kali dibuka

Buka dari folder Aplikasi. Aplikasi ini belum dinotarisasi, jadi macOS memblokir pembukaan pertama: buka **Pengaturan Sistem > Privasi & Keamanan**, lalu klik **Tetap Buka** sekali.

### 2. Jendela game tidak pernah muncul dan memori terus bertambah

Terjadi di macOS 26.2 dan yang lebih lama (15 juga). Setelah macOS diperbarui ke 27, game bisa terbuka.

### 3. Login berakhir dengan "Autentikasi gagal"

Login game terbuka di browser default. Dengan Safari sebagai default login gagal; setelah browser lain seperti Chrome dijadikan default, berhasil.

### 4. Jendela login di dalam game hitam

Terjadi dengan DX11. Ubah Pengaturan > Game > DirectX ke Otomatis atau DX12.

### 5. Bintik hitam atau lubang pada pohon, rambut, pilar, dan objek lain

Ini masalah yang sudah diketahui pada engine DXMT. Di **Pengaturan > Grafis**, ubah Engine grafis > Engine menjadi **D3DMetal** (bawaan), lalu buka game lagi. Detail: [#10](https://github.com/SELCORE/silver-palace-launcher/issues/10)

### 6. Layar game hitam atau tampak macet

Klik jendela game untuk membawanya ke depan. Saat tertutup jendela lain, game berhenti menggambar.

### 7. Di monitor 4K game dirender di 8K

Matikan "Resolusi Retina" di Pengaturan > Grafis. Sejak 0.3.21 fitur ini mati sendiri saat skala layar macOS 1x.

### 8. Kontroler tidak terdeteksi, atau petunjuk tombol terus berganti antara kontroler dan keyboard

Periksa di Pengaturan > Wine bahwa runtime-nya sp11 atau lebih baru, lalu sambungkan ulang kontroler. Jika masih terjadi, kirim laporan.

### 9. Pakai DualSense tapi yang muncul tombol Xbox (Y A X)

Pilih PlayStation di Pengaturan > Lanjutan > Kontroler > Ikon tombol. Berlaku saat game ditutup.

### 10. Di chat, huruf Korea baru muncul setelah menekan Spasi

Masih diperbaiki. Tekan Spasi sekali sebelum Enter agar huruf terakhir ikut masuk.

### 11. Memori kurang dari 16 GB, dan game patah-patah atau tertutup

Game merekomendasikan 16 GB atau lebih. Tutup aplikasi lain saat bermain, dan coba Spesifikasi rendah di Pengaturan > Wine.

### Masih belum beres?

- Kirim laporan lewat **Pengaturan > Lanjutan > Laporkan masalah…**. Boleh ditulis dalam bahasa Indonesia.
- Tanya di [komunitas Discord](https://discord.gg/y9mxJv2ctT).
- Masalah yang sudah diketahui dan laporan lain: [GitHub Issues](https://github.com/SELCORE/silver-palace-launcher/issues)

# Silver Palace Launcher untuk Mac (tidak resmi, eksperimental)

[English](../README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [ไทย](README.th.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Русский](README.ru.md) · [Português (Brasil)](README.pt-BR.md) · **Bahasa Indonesia**

Pertanyaan dan masalah: gabung ke [komunitas Discord](https://discord.gg/y9mxJv2ctT).

Launcher untuk menjalankan Silver Palace versi PC di Mac dengan chip Apple menggunakan Wine dan D3DMetal (Apple GPTK).
Proyek tidak resmi dan tidak berafiliasi dengan Elementa Games, Apple, atau CodeWeavers. Segala risiko terhadap akun game Anda menjadi tanggung jawab Anda sendiri.

## Yang dibutuhkan

| | |
|---|---|
| Chip | Chip Apple (M1 atau lebih baru). Mac Intel tidak didukung |
| macOS | Disarankan 27. Game terbukti bisa dibuka di 26.6 atau yang lebih baru. Di macOS 26.2 jendela game tidak pernah muncul dan memorinya terus bertambah ([#6](https://github.com/SELCORE/silver-palace-launcher/issues/6)); Mac yang sama bisa membuka game setelah diperbarui ke macOS 27. 26.3 sampai 26.5 belum diuji. Launcher sendiri bisa dibuka mulai 14 Sonoma dan, di bawah 27, menyarankan pembaruan sekali sebelum main |
| Rosetta 2 | Wajib. Di Terminal: `softwareupdate --install-rosetta --agree-to-license` |
| Ruang disk | 115 GB untuk game (persyaratan resmi PC, sekitar 124 GB menurut hitungan macOS) dan sekitar 1 GB untuk Wine. Launcher memeriksa ruang kosong sebelum mengunduh game |
| Apple GPTK | Disarankan (lihat [D3DMetal](#d3dmetal-apple-gptk) di bawah) |

### Perkiraan spesifikasi Mac (estimasi)

Ini perkiraan, bukan batas yang sudah diuji: sejauh ini baru satu Mac yang diuji, dan hanya sampai layar judul (server dibuka 14 Desember 2026). Game ini adalah game PC Windows yang berjalan lewat Wine dan Rosetta 2, jadi Mac butuh lebih dari yang disebut spesifikasi Windows resmi (minimum GTX 1060 dan RAM 12 GB, rekomendasi RTX 3060 dan 16 GB). Laporan dari Mac lain sangat diterima.

| | Minimum (estimasi) | Rekomendasi (estimasi) | Diuji |
|---|---|---|---|
| Chip | M1 Pro, M2 Pro, M3, atau M4 | M3 Max, M4 Pro, M5 Pro atau lebih baru | M5 Pro (GPU 16 inti) |
| Memori | 16 GB (Mac 8 GB diperkirakan tidak lancar) | 24 GB atau lebih | |
| macOS | 26.6 | 27 atau lebih baru | 27 |
| Ruang kosong | 115 GB untuk game + sekitar 1 GB untuk Wine | Sama, plus ruang untuk patch | |
| Silver Wine | Ringan (unduhan sekitar 56 MB, sekitar 1 GB lebih hemat disk; tidak lebih cepat) | Standar | Keduanya |
| Pengaturan | Kualitas rendah, upscaler aktif, batas 30 FPS | Kualitas tinggi, DLSS (MetalFX), 60 FPS | Layar judul 3600x2338, kualitas tinggi: 60 FPS pada 60 Hz (GPU sekitar 12 ms per frame); 107-120 FPS pada 120 Hz dengan DLSS (MetalFX). Pada 60 FPS game memakai sekitar 2,2-2,8 GB memori dan 1,5-2,5 inti CPU |

## Instalasi

1. Unduh `SilverPalaceLauncher.dmg` dari [Releases](https://github.com/SELCORE/silver-palace-launcher/releases/latest).
2. Buka image disk, lalu seret **Silver Palace Launcher** ke folder **Aplikasi**.
3. Buka dari folder Aplikasi. Aplikasi ini belum dinotarisasi, jadi macOS memblokir pembukaan pertama: buka **Pengaturan Sistem > Privasi & Keamanan**, lalu klik **Tetap Buka** sekali.

## Memulai

Saat pertama kali dibuka, launcher akan menanyakan bahasa. Anda bisa memilih dari 12 bahasa yang didukung game dan menggantinya nanti di **Pengaturan > Launcher**.

Tombol besar di kanan bawah menunjukkan langkah berikutnya. Cukup tekan sesuai urutan.

1. **Siapkan**: mengunduh Wine yang dibuat untuk Silver Palace (Silver Wine) dan membuat lingkungan Windows.
2. **Unduh**: mengunduh penginstal PC dari [situs resmi](https://silverpalace.elementagames.com), menjalankannya di Wine untuk memasang launcher resmi, lalu langsung lanjut ke langkah 3. Ikuti sendiri langkah-langkah di jendela penginstal, termasuk menyetujui ketentuan.
3. **Unduh game**: launcher resmi mengunduh game (sekitar 42 GB) di latar belakang dengan jendela tersembunyi. Progresnya tampil di kartu sebelah kiri.
4. **Main**: launcher resmi yang tersembunyi menjalankan game. Game hanya bisa berjalan jika dijalankan oleh launcher resmi, jadi launcher ini menekan tombol mulai milik launcher resmi untuk Anda. Login akun dilakukan di dalam game.

Pembaruan game juga dilakukan oleh launcher resmi di latar belakang. Untuk melihat layarnya, tekan **Tampilkan launcher**.

## D3DMetal (Apple GPTK)

Silver Palace adalah game Unreal Engine 5, jadi mesin grafis bawaannya adalah D3DMetal yang mendukung DirectX 12. D3DMetal tidak boleh didistribusikan ulang, jadi Anda perlu mengunduhnya sendiri: di [developer.apple.com](https://developer.apple.com/download/all/?q=Evaluation%20environment%20for%20Windows%20games), unduh "Evaluation environment for Windows games" dengan akun Apple Anda lalu impor di **Pengaturan > Grafis**. Tanpa itu, game berjalan dalam mode DirectX 11 dengan DXMT.

## Pengaturan (⌘,)

- **Game**: game dan launcher resmi yang terpasang, pemeriksaan folder game, DirectX (otomatis/DX11/DX12), argumen game
- **Wine**: Wine yang sedang dipakai, winecfg, terminal Wine, drive C
- **Grafis**: D3DMetal/DXMT, MetalFX, impor D3DMetal, Retina, Metal HUD, Mode Game macOS
- **Launcher**: bahasa, tindakan setelah game selesai, ikon di bar menu dan pintasan, waktu bermain, latar belakang, pembaruan
- **Lanjutan**: input, pemecahan masalah, anti-cheat, folder data, pembersihan, pencopotan

**Kompatibilitas tpshell** di **Lanjutan > Anti-cheat** mati pada instalasi baru (sejak 0.3.27; pengaturan yang sudah ada tidak berubah). Fitur ini memberi shell pelindung Tencent pengganti untuk dua fungsi ntdll; jika anti-cheat menganggapnya sebagai perusakan, akun bisa diblokir.

## Fitur praktis

- **Ikon di bar menu**: status dan waktu bermain hari ini, Main, tangkapan layar, paksa keluar, laporkan masalah
- **Pintasan**: ⌘⇧9 menangkap jendela game (disimpan di Gambar > Silver Palace), ⌃⌥⌘G memaksa keluar game, launcher resmi, dan Wine
- **Saat bermain**: jendela launcher turun ke Dock dan muncul lagi saat game selesai (bisa diubah)
- **Waktu bermain**: hari ini, 7 hari terakhir, dan total. Hanya disimpan di Mac ini
- **Deteksi macet**: memberi tahu jika jendela game tidak merespons lebih dari 30 detik, dan jika Anda mau, menutup game setelah satu menit lagi
- **Penjaga memori**: sampai jendela game muncul, launcher menjumlahkan memori semua proses Wine yang dijalankannya (game, launcher resmi, layanan Wine), dihitung seperti di Monitor Aktivitas. Jika melewati 70% memori Mac (40% saat tekanan memori kritis) dan game masih belum punya jendela, launcher menjeda game, menyimpan laporan memori untuk laporan masalah, lalu menutup game sebelum macOS mulai menjeda aplikasi. Game yang sudah menampilkan jendelanya tidak pernah ditutup karena pemakaian memorinya
- **Log diagnostik dan pemeriksaan grafis**: jika jendela game tidak pernah muncul, aktifkan Pengaturan > Lanjutan > Log diagnostik lalu tekan Main sekali. Launcher mencatat apa yang dilakukan Wine dan mesin grafis (galat, fitur yang belum ada, DLL yang dimuat, exception) dalam log yang ukurannya dibatasi. Setiap laporan masalah juga menjalankan pemeriksaan grafis singkat tanpa game (apakah jam GPU menjawab, apa yang dilaporkan mesin grafis) dan diawali ringkasan baris-baris terpenting, agar tetap ada saat laporan dipendekkan untuk tautan GitHub. File game tidak disentuh.
- **Laporkan masalah**: membuat laporan berbahasa Inggris dengan data pribadi disembunyikan untuk dikirim sebagai issue GitHub. Deskripsinya boleh ditulis dalam bahasa Indonesia
- **Perbaikan input teks**: mencegah teks Korea, Jepang, dan Tionghoa yang diketik di game terpecah
- **Penyimpanan**: memindahkan folder data (Wine, lingkungan Windows, game) ke SSD eksternal, membersihkan, atau mencopot pemasangan

## Pembaruan launcher

Saat dibuka, launcher memeriksa versi baru; jika ada, launcher menampilkan perubahannya lalu memperbarui diri. File yang diunduh diperiksa checksum dan tanda tangannya, dan versi sebelumnya disimpan sehingga bisa dikembalikan di **Pengaturan > Launcher**.

## Jika ada masalah

- Jika layar game hitam atau tampak macet, klik jendela game untuk membawanya ke depan. Saat tertutup jendela lain, game berhenti menggambar.
- Jika masih bermasalah, kirim laporan lewat **Pengaturan > Lanjutan > Laporkan masalah…**
- Detail teknis (baris perintah, build, runtime Wine) ada di [README bahasa Inggris](../README.md).

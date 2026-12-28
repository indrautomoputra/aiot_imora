# AIOT IMORA

[![Rilis terbaru](https://img.shields.io/github/v/release/indrautomoputra/aiot_imora?label=rilis)](https://github.com/indrautomoputra/aiot_imora/releases/latest)
[![Windows 11](https://img.shields.io/badge/Windows-11-0078D4)](#mulai-cepat)
[![Lisensi MIT](https://img.shields.io/github/license/indrautomoputra/aiot_imora?label=lisensi)](LICENSE)
[![Bintang](https://img.shields.io/github/stars/indrautomoputra/aiot_imora?label=bintang)](https://github.com/indrautomoputra/aiot_imora)
[![Kunjungan](https://hits.sh/github.com/indrautomoputra/aiot_imora.svg?label=kunjungan)](https://hits.sh/github.com/indrautomoputra/aiot_imora/)

**Bahasa Indonesia** | [English](README.en.md)

**Siapkan laptop Windows 11 dari satu jendela, dalam bahasa Indonesia.** Pasang aplikasi, hapus aplikasi bawaan, optimalkan Windows, atur update, dan buat USB bootable. Gratis dan open source.

*All-in-one Windows 11 setup tool: install apps, remove bloatware, apply tweaks, and create bootable USBs. Available in Indonesian and English.*

- **Sekali klik:** satu profil menerapkan tweak dan memasang aplikasinya sekaligus.
- **Lebih dari 240 aplikasi:** dipasang lewat WinGet atau Chocolatey.
- **Ada jalan kembali:** profil membuat titik pemulihan, dan sebagian besar tweak bisa dibatalkan.
- **Tanpa instalasi:** cukup satu perintah di terminal.

| Terang | Gelap |
|---|---|
| ![Beranda tema terang](assets/preview/home-light.png) | ![Beranda tema gelap](assets/preview/home-dark.png) |

## Mulai cepat

1. Klik kanan tombol Start, lalu pilih **Terminal (Admin)** atau **PowerShell (Admin)**.
2. Jalankan perintah ini:

   ```powershell
   irm https://imora.site/win | iex
   ```

3. Di **Beranda**, pilih profil yang sesuai, atau pilih aplikasi sendiri.

Perintah ini selalu menjalankan rilis terbaru. Hak administrator diperlukan karena alat ini mengubah pengaturan sistem.

## Profil sekali klik

Setiap profil membuat titik pemulihan, menerapkan tweak standar, lalu memasang aplikasinya secara otomatis.

| Profil | Aplikasi yang dipasang |
|---|---|
| **Kantor IM** | QGIS (LTR), JOSM, Power BI Desktop, Claude, Antigravity, Everything, Filee |
| **Laptop Pribadi** | Claude, Antigravity, Python 3, Everything, Filee, ArtCraft |

Isi profil bisa diubah di [config/preset.json](config/preset.json), pada bagian `KantorIM` dan `Pribadi`.

## Isi menu

| Menu | Kegunaan |
|---|---|
| **Install aplikasi** | Memasang, memperbarui, atau menghapus banyak aplikasi sekaligus |
| **Aplikasi bawaan** | Menghapus aplikasi bawaan Windows, atau memasangnya kembali |
| **Tweak** | Mengatur privasi, performa, dan tampilan Windows |
| **Config** | Menyalakan fitur Windows, memperbaiki masalah umum, dan memasang skill AI |
| **Update Windows** | Menunda, mengembalikan, atau mematikan update |
| **Backup** | Mencadangkan driver, menyimpan profil PC, dan memeriksa kesehatan disk |
| **ISO & USB** | Membuat USB bootable dan menyesuaikan ISO Windows 11 |

### Install aplikasi

| Terang | Gelap |
|---|---|
| ![Install aplikasi tema terang](assets/preview/install-light.png) | ![Install aplikasi tema gelap](assets/preview/install-dark.png) |

- Pilih dari lebih dari 240 aplikasi, lalu pasang semuanya sekaligus lewat **WinGet** atau **Chocolatey**.
- Cari dengan `Ctrl+F` atau saring per kategori.
- Sudut hijau pada kartu menandakan aplikasi gratis dan open source.

### Tweak

- Mulai dari pilihan **Standar**, **Minimal**, atau **Lanjutan**, lalu ubah centangnya sesuai kebutuhan.
- Untuk mengembalikan tweak, centang lalu klik **Batalkan tweak dipilih**.
- Penghapusan widget, Disk Cleanup, dan penghapusan file sementara tidak bisa dibatalkan dengan tombol itu.

### Config

- **Fitur Windows:** WSL, Hyper-V, Windows Sandbox, .NET Framework, dan lainnya.
- **Perbaikan:** jaringan, Windows Update, WinGet, sinkronisasi jam, dan file sistem.
- **Pintasan:** Control Panel, koneksi jaringan, opsi daya, dan panel lama lainnya.

### Skill AI untuk ngoding

Skill adalah panduan tambahan untuk alat AI, misalnya cara mendesain tampilan atau menulis tes. Kartunya ada di menu **Config**.

| Terang | Gelap |
|---|---|
| ![Pencarian skill tema terang](assets/preview/skills-light.png) | ![Pencarian skill tema gelap](assets/preview/skills-dark.png) |

- **Cari di skills.sh:** cari di katalog [skills.sh](https://skills.sh), centang yang diinginkan, lalu pasang sekaligus.
- **Tombol cepat:** Ponytail, UI UX Pro Max, Codebase Memory MCP, Superpowers, Frontend Design, serta React dan panduan web.

Skill dipasang ke alat AI yang terdeteksi di PC, seperti Claude Code, Codex, dan Cursor. Buka alat AI minimal sekali sebelum memasang skill. Node.js dan Git ikut dipasang jika diperlukan dan belum ada.

> [!WARNING]
> Skill dibuat pihak ketiga dan berjalan dengan izin alat AI Anda. Klik nama skill untuk memeriksa isinya sebelum memasang.

### Update Windows

| Pilihan | Efek |
|---|---|
| **Aman dan stabil** (disarankan) | Update fitur ditunda 365 hari dan update kualitas 4 hari. Driver tidak ikut diperbarui. |
| **Bawaan Windows** | Update kembali ke pengaturan Windows. |
| **Matikan update** | PC tidak menerima perbaikan keamanan selama pilihan ini aktif. |

### ISO & USB

- **USB bootable:** untuk Windows, Ubuntu, Fedora, Debian, Linux Mint, dan OS lain.
- **Kustomisasi ISO Windows 11:** membuat ISO yang sudah disesuaikan. File ISO asli tidak diubah.

> [!CAUTION]
> Menulis ke USB menghapus seluruh isinya. Pastikan USB yang dipilih sudah benar.

### Pengaturan lain

- Ganti bahasa (Indonesia atau Inggris), tema, dan ukuran tulisan dari bagian atas jendela.
- Ekspor pilihan ke file untuk dipakai lagi di PC lain.
- Ekspor laporan kondisi PC tanpa mengubah apa pun.

## Menjalankan tanpa jendela

Preset tweak bisa diterapkan langsung dari terminal admin:

```powershell
& ([ScriptBlock]::Create((irm https://imora.site/win))) -Preset Standard
```

Pilihannya `Standard`, `Minimal`, dan `Advanced`. Profil Kantor IM dan Laptop Pribadi hanya tersedia di Beranda.

## Jika ada masalah

1. Buka folder log dengan menempelkan `%LocalAppData%\aiot-imora\logs` di File Explorer.
2. Buat laporan di [Issues](https://github.com/indrautomoputra/aiot_imora/issues) dan jelaskan langkah yang dilakukan.
3. Sertakan log terbaru. Periksa dulu dan hapus informasi pribadi di dalamnya.

## Dukung proyek ini

Jika AIOT IMORA membantu, beri ⭐ di [halaman repo](https://github.com/indrautomoputra/aiot_imora) supaya lebih mudah ditemukan orang lain. Saran fitur bisa dikirim lewat [Issues](https://github.com/indrautomoputra/aiot_imora/issues/new/choose).

## Untuk pengembang

```powershell
.\Compile.ps1        # menghasilkan aiot-imora.ps1
.\Compile.ps1 -Run   # menghasilkan, lalu membuka aplikasinya
```

Ubah file sumbernya, bukan `aiot-imora.ps1`, karena file itu dibuat otomatis. Struktur proyek dijelaskan di [SPEC.md](SPEC.md), dan cara berkontribusi di [CONTRIBUTING.md](.github/CONTRIBUTING.md).

## Lisensi

Berlisensi [MIT](LICENSE). Dikembangkan dari [WinUtil](https://github.com/ChrisTitusTech/winutil) karya Chris Titus Tech.

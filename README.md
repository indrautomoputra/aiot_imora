# AIOT (All In One Tools) IMORA  

Alat Windows untuk menyiapkan laptop kantor atau pribadi sekali jalan: pasang banyak aplikasi sekaligus, bersihkan aplikasi bawaan, terapkan optimasi, dan atur pembaruan Windows.

---

## Cara menjalankan

> Jalankan sebagai **Administrator**, karena alat ini mengubah pengaturan sistem.

Buka PowerShell atau Terminal sebagai admin, lalu jalankan:

```ps1
irm https://imora.site/win | iex
```

Membuka terminal admin: klik kanan Start lalu pilih *Terminal (Admin)*, atau tekan `Windows`, ketik `Terminal`, lalu `Ctrl + Shift + Enter`.

---

## Preview

| Beranda (terang) | Beranda (gelap) |
|---|---|
| ![Beranda terang](assets/preview/home-light.png) | ![Beranda gelap](assets/preview/home-dark.png) |

| Install aplikasi (terang) | Install aplikasi (gelap) |
|---|---|
| ![Install terang](assets/preview/install-light.png) | ![Install gelap](assets/preview/install-dark.png) |

## Fitur

### Beranda: profil sekali klik
Pilih profil, lalu tinggal menunggu. Satu klik akan:
1. membuat titik pemulihan sistem,
2. menerapkan optimasi Windows standar,
3. memasang semua aplikasi profil secara berurutan dan tanpa klik "Next".

| Profil | Isi |
|---|---|
| **Kantor IM** | QGIS (LTR), JOSM, Power BI Desktop, Claude, Antigravity, Everything, Filee |
| **Laptop Pribadi** | Claude, Antigravity, Python 3, Everything, Filee, ArtCraft |
| **Pilih sendiri** | Buka daftar lengkap dan pilih aplikasi satu per satu |

Isi profil bisa diubah di [config/preset.json](config/preset.json) (`KantorIM`, `Pribadi`).

### Ringkasan menu

| Menu | Untuk apa | Contoh yang bisa dilakukan |
|---|---|---|
| **Install aplikasi** | Memasang banyak aplikasi sekaligus | Browser, LibreOffice, QGIS, Power BI, Python |
| **Aplikasi bawaan** | Menghapus aplikasi bawaan Windows | Aplikasi promosi, Bing, Xbox, Solitaire |
| **Tweak** | Optimasi dan privasi Windows | Matikan telemetri, hapus file sementara |
| **Config** | Fitur dan perbaikan Windows | WSL, Hyper-V, Sandbox, reset jaringan |
| **Update Windows** | Mengatur Windows Update | Ditunda agar stabil, bawaan, atau dimatikan |
| **Backup** | Menyelamatkan data sebelum install ulang | Backup driver, cek kesehatan disk |
| **ISO & USB** | Membuat USB bootable | Windows, Ubuntu, Fedora, Debian, Mint |

### Install aplikasi
- **Pilih banyak sekaligus:** centang aplikasi, lalu klik **Install**. Semua dipasang berurutan tanpa klik "Next".
- **Cari cepat:** pakai chip kategori atau kolom pencarian (`Ctrl+F`).
- **Perbarui dan uninstall:** tombol **Perbarui semua aplikasi** dan **Uninstall** ada di bilah bawah.
- **Sumber paket:** pilih **WinGet** atau **Chocolatey**.
- **Tanda hijau** di sudut kartu = aplikasi gratis dan open source.

### Aplikasi bawaan
- Centang aplikasi bawaan Windows yang tidak dipakai, lalu hapus sekaligus.
- Cocok untuk aplikasi promosi dan aplikasi yang jarang digunakan.

### Tweak
- **Preset:** Standar, Minimal, atau Lanjutan, tinggal pilih satu.
- **Isi tweak:** privasi (telemetri, iklan), performa (layanan, file sementara), dan tampilan.
- **Bisa dibatalkan:** pilih tweak, lalu klik **Batalkan tweak dipilih**.

### Config
- **Fitur Windows:** WSL, Hyper-V, Windows Sandbox, .NET Framework.
- **Perbaikan:** reset jaringan, perbaiki Windows Update, perbaiki WinGet.
- **Pintasan:** panel pengaturan lama (Control Panel, Network, Power, Sound, dan lainnya).
- **Skill AI untuk ngoding:** pasang Ponytail, UI UX Pro Max, Codebase Memory MCP, Superpowers, dan lainnya sekali klik, atau cari di seluruh katalog [skills.sh](https://skills.sh) dan pasang yang dicentang. Otomatis terpasang ke Claude Code, Codex, Cursor, dan alat AI lain yang ada di PC. Node.js dan Git ikut dipasang jika belum ada.

### Update Windows
| Pilihan | Artinya |
|---|---|
| **Aman dan stabil** (disarankan) | Update fitur ditunda 365 hari, update kualitas 4 hari, driver tidak ikut diperbarui |
| **Bawaan Windows** | Windows Update kembali berjalan seperti biasa |
| **Matikan update** | Update otomatis dimatikan (tidak disarankan untuk jangka panjang) |

### Backup
- **Cek kesehatan disk** sebelum install ulang.
- **Backup dan restore driver** ke folder atau USB.
- **Simpan profil PC** (aplikasi dan pengaturan) ke file.

### ISO & USB bootable
| Mode | Cara kerja |
|---|---|
| **USB bootable (semua OS)** | Pilih ISO → pilih USB → Tulis. ISO Linux ditulis langsung (mode DD). ISO Windows disalin ke USB FAT32, dan `install.wim` di atas 4 GB dipecah otomatis. |
| **Kustomisasi ISO Windows 11** | Buat ISO Windows 11 yang sudah disesuaikan dari ISO resmi. |

> Menulis ke USB akan **menghapus seluruh isi USB**. Pastikan USB yang dipilih benar.

### Lainnya
- **Bahasa:** Indonesia dan English (tombol **ID/EN** di header).
- **Tampilan:** tema terang/gelap dan ukuran tulisan yang bisa diatur.
- **Ekspor/impor pilihan:** konfigurasi yang sama bisa dipakai di laptop lain.
- **Laporan kondisi PC:** diekspor tanpa mengubah apa pun.

## Menjalankan preset tanpa GUI

```powershell
& ([ScriptBlock]::Create((irm https://imora.site/win))) -Preset Standard
```

Preset yang tersedia: `Standard`, `Minimal`, `Advanced` (lihat [config/preset.json](config/preset.json)). Profil *Kantor IM* dan *Laptop Pribadi* dijalankan dari Beranda di GUI.

## Build dari source

```powershell
.\Compile.ps1        # menghasilkan aiot-imora.ps1
.\Compile.ps1 -Run   # build lalu buka GUI (sebagai Administrator)
```

---

## Disclaimer

Project ini terinspirasi dari dan dikembangkan dari [WinUtil](https://github.com/ChrisTitusTech/winutil) karya Chris Titus Tech, dirilis dengan lisensi MIT. Lihat [LICENSE](LICENSE).

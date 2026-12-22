# AIOT IMORA — All In One Tools

Alat Windows untuk menyiapkan laptop kantor atau pribadi sekali jalan: pasang banyak aplikasi sekaligus, bersihkan aplikasi bawaan, terapkan optimasi, dan atur pembaruan Windows.

---

## Cara menjalankan

> Jalankan sebagai **Administrator**, karena alat ini mengubah pengaturan sistem.

Buka PowerShell atau Terminal sebagai admin, lalu jalankan:

```ps1
irm https://github.com/indrautomoputra/aiot_imora/releases/latest/download/aiot-imora.ps1 | iex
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

### Install aplikasi
- Ratusan aplikasi dikelompokkan per kategori: Browser, Komunikasi, Pemrograman, Dokumen, Multimedia, Alat Microsoft, Alat Pro, dan lainnya.
- Saring dengan chip kategori atau cari lewat kolom pencarian (`Ctrl+F`).
- Pasang, perbarui, atau uninstall banyak aplikasi sekaligus lewat **WinGet** atau **Chocolatey**.
- Sudut hijau di kartu menandai aplikasi gratis dan open source.

### Aplikasi bawaan
Hapus aplikasi bawaan Windows yang tidak dipakai, misalnya aplikasi promosi dan aplikasi yang jarang digunakan.

### Tweak
Optimasi dan privasi Windows: matikan telemetri, hapus file sementara, atur layanan, dan lainnya. Tweak bisa dibatalkan dengan tombol *Batalkan tweak dipilih*.

### Config
Fitur Windows (WSL, Hyper-V, Sandbox, .NET), perbaikan jaringan dan Windows Update, serta pintasan ke panel pengaturan lama.

### Update Windows
Atur cara Windows Update berjalan: bawaan, hanya pembaruan keamanan, atau dimatikan.

### Backup
Cek kesehatan disk, backup dan restore driver, serta simpan profil PC (aplikasi dan pengaturan) ke file.

### ISO & USB bootable
- **USB bootable untuk semua OS:** pilih ISO (Windows, Ubuntu, Fedora, Debian, Linux Mint, dan lainnya), pilih USB, lalu tulis. ISO Linux ditulis langsung ke USB (mode DD); ISO Windows disalin ke USB berformat FAT32, dan `install.wim` di atas 4 GB dipecah otomatis.
- **Kustomisasi ISO Windows 11:** buat ISO Windows 11 yang sudah disesuaikan dari ISO resmi.

### Lainnya
- Bahasa Indonesia dan English (tombol **ID/EN** di header), tema terang dan gelap, serta ukuran tulisan yang bisa diatur.
- Ekspor/impor pilihan agar konfigurasi yang sama bisa dipakai di laptop lain.
- Ekspor laporan kondisi PC tanpa mengubah apa pun.

## Menjalankan preset tanpa GUI

```powershell
& ([ScriptBlock]::Create((irm https://github.com/indrautomoputra/aiot_imora/releases/latest/download/aiot-imora.ps1))) -Preset Standard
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

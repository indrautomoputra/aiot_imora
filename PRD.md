# PRD: Instalka

Status: draft, 22 Desember 2026. "Instalka" adalah nama sementara, diambil dari nama folder.

## 1. Ringkasan

Tool Windows pribadi untuk menyiapkan, memulihkan, dan merawat PC dari satu aplikasi. Fiturnya setara WinUtil, dengan UI yang lebih mudah dipakai serta tambahan backup, profil PC, dan pemulihan setelah instal ulang.

**Masalah:** setelah instal ulang Windows, driver, aplikasi, dan setelan harus dipulihkan satu per satu. WinUtil membantu memasang aplikasi dan tweak, tetapi tidak memindahkan isi PC lama.

**Pengguna:** pemilik proyek, di PC miliknya sendiri.

**Target:** PC yang baru diinstal ulang kembali siap pakai dengan sesedikit mungkin langkah manual.

## 2. Keputusan

| Hal | Keputusan |
|---|---|
| Teknologi | Windows PowerShell 5.1 + WPF |
| Sistem | Windows 11 64-bit; Windows 10 tidak diuji |
| Sumber aplikasi | WinGet dan Chocolatey (bawaan WinUtil) |
| Distribusi | Repo GitHub public + Releases, satu file `.ps1` |
| Backend | Tidak ada |
| Bahasa UI | Indonesia, lewat `winutil/locale/id.json` yang digabung saat build |
| Dasar kode | Clone utuh WinUtil di folder `winutil/` (MIT, file LICENSE dipertahankan); fitur baru ditambahkan di atasnya |
| Data pribadi | Hanya di disk lokal atau USB, tidak pernah di repo |

## 3. Fitur per versi

Seluruh fitur WinUtil sudah tersedia sejak awal karena kodenya dipakai utuh. Pembagian versi di bawah menentukan urutan fitur tambahan dan UI baru.

**Status 22 Desember 2026**

- [x] Fitur bawaan WinUtil (kode utuh)
- [x] Backup dan restore driver (belum diuji dengan driver sungguhan)
- [x] Simpan profil PC: aplikasi di katalog dan setelan; dipulihkan lewat Import
- [x] Kesehatan SSD (belum diuji sebagai administrator)
- [x] Pintasan ke halaman startup Windows
- [ ] Profil: daftar aplikasi di luar katalog, Wi-Fi, wallpaper, VS Code, Git
- [x] UI baru: sidebar, tema, dan label berbahasa Indonesia
- [ ] Terjemahan halaman ISO, kotak dialog, pesan progres, dan deskripsi aplikasi
- [ ] Undo ke nilai sebelumnya, mode simulasi, cek tweak, mode PC baru
- [ ] Installer sendiri, backup file pribadi, analisis disk, USB Ventoy, spesifikasi, baterai, dan TBW

### V1: pulihkan PC

**Aplikasi**
- Daftar aplikasi dengan pencarian, kategori, dan tanda "terpasang".
- Install, update, dan uninstall beberapa aplikasi sekaligus, dijalankan satu per satu.
- Status per item: menunggu, berjalan, berhasil, gagal beserta alasannya. Item gagal bisa diulang.
- Jika WinGet belum ada, tool menawarkan untuk memasangnya.

**Profil PC**
- Ekspor dan impor daftar aplikasi terpasang serta preferensi Windows dasar: tema, taskbar, ekstensi file, file tersembunyi.
- Sebelum impor, pengguna melihat isi profil dan memilih item yang dipulihkan.
- Aplikasi yang tidak ada di WinGet dicatat dalam profil sebagai "pasang manual".

**Driver**
- Backup semua driver pihak ketiga ke folder pilihan, lalu pasang kembali dari folder itu.

### V2: setel dan rawat

- **Tweak**: tweak dasar, lanjutan, preferensi, DNS, O&O ShutUp10++, Ultimate Performance, dan preset. Ada penjelasan, label risiko, serta undo ke nilai sebelumnya.
- **Mode simulasi**: tampilkan perubahan tanpa menjalankannya.
- **Aplikasi bawaan Windows**: hapus atau pasang kembali.
- **Perbaikan**: Windows Update, jaringan, WinGet, file sistem, NTP.
- **Fitur Windows**: WSL, Hyper-V, Sandbox, .NET, NFS, OpenSSH, media lama (WMP, DirectPlay), backup registry harian, boot recovery F8, AutoLogon, profil PowerShell, pintasan panel lama.
- **Cek tweak**: tandai tweak yang dikembalikan oleh Windows Update, lalu tawarkan untuk menerapkannya lagi.
- **Mode otomatis**: jalankan profil lewat perintah, tanpa memilih di GUI.
- **Windows Update**: default, hanya security, atau nonaktif.
- **Aplikasi**: dukungan Chocolatey dan installer sendiri (`.exe`/`.msi`).
- **Profil PC**: tambah Wi-Fi, wallpaper, serta setelan VS Code dan Git.
- **Mode PC baru**: pulihkan driver, aplikasi, dan setelan berurutan, lalu lanjut setelah restart.

### V3: alat tambahan

- **Kesehatan PC**: spesifikasi, baterai, dan SSD (status, sisa umur, suhu, jam pakai, error). TBW memakai `smartctl`.
- **Startup**: lihat dan matikan program startup.
- **Analisis disk**: tampilkan folder dan file terbesar.
- **Backup file pribadi**: Documents, Desktop, Downloads, atau folder pilihan.
- **USB bootable**: USB multi-ISO Windows dan Linux memakai Ventoy.
- **ISO Windows**: modifikasi ISO dan tulis ke USB. Dikerjakan paling akhir.
- **Laporan sistem**: ekspor kondisi PC dan log ke file.
- **Tampilan**: pilihan tema dan skala font.

### Tidak dibuat

Registry cleaner, RAM booster, updater driver otomatis, aktivator, pemindahan password atau sesi browser, dan penyalinan penuh `C:\Users\Nama`.

## 4. UI

Sidebar kiri, isi di kanan, panel progres di bawah. Menu hanya muncul jika fiturnya sudah ada.

```text
+--------------+------------------------------------------+
| Aplikasi     | [Cari aplikasi...]        [Kategori v]   |
| Profil PC    |                                          |
| Driver       | [x] Firefox      Browser      Terpasang  |
|              | [ ] VLC          Multimedia              |
|              | [x] VS Code      Development             |
|              |                                          |
|              | 2 dipilih     [Uninstall] [Install]      |
+--------------+------------------------------------------+
| Memasang VS Code (1 dari 2)                 [Batalkan] |
+--------------------------------------------------------+
```

- Satu tombol utama per halaman.
- Ringkasan muncul sebelum setiap perubahan.
- Pesan error memakai bahasa biasa; detail teknis ada di log.
- "Batalkan" menghentikan antrean setelah item yang sedang berjalan selesai.
- Semua fungsi bisa dipakai dengan keyboard, dan status tidak hanya dibedakan lewat warna.

## 5. Alur utama

**Sebelum instal ulang:** buka tool, ekspor profil, backup driver, simpan keduanya ke USB.

**Setelah instal ulang:** pasang driver dari USB (termasuk Wi-Fi), buka tool, impor profil, periksa pilihan, jalankan, lihat laporan hasil.

Karena internet mungkin belum aktif, file `.ps1` juga disimpan di USB agar pemulihan driver bisa berjalan offline.

## 6. Keamanan dan data

- Tool berjalan sebagai administrator dan meminta izin UAC saat dibuka.
- Restore point dibuat sebelum tweak. Jika gagal, pengguna diberi tahu dan memilih lanjut atau batal.
- Nilai asli disimpan ke disk **sebelum** tweak diubah. Tindakan tanpa undo, seperti menghapus file, diberi label jelas.
- File profil diperiksa saat impor. Profil hanya berisi data dan tidak boleh menjalankan perintah.
- Ekspor password Wi-Fi mati secara default, dan pengguna diperingatkan bahwa password tersimpan tanpa enkripsi.
- Mematikan BitLocker dan Windows Update berlabel "hati-hati" dan tidak masuk preset.
- Pembuatan USB hanya menampilkan disk USB, menunjukkan nama dan ukurannya, lalu meminta konfirmasi karena seluruh isinya akan dihapus.
- Data SSD yang tidak terbaca ditulis "tidak tersedia", bukan "sehat".
- Akun GitHub memakai 2FA karena script berjalan dengan hak admin.

## 7. Teknis

```text
instalka/
  PRD.md
  winutil/        clone WinUtil + fitur tambahan
    config/       aplikasi, tweak, fitur (JSON)
    functions/    logika per fitur
    xaml/         tampilan
    pester/       tes
    Compile.ps1   gabungkan menjadi satu winutil.ps1
```

- Proses berat berjalan di background agar jendela tetap responsif.
- Log disimpan di `%LocalAppData%\winutil\logs`, mengikuti WinUtil.
- Driver memakai `pnputil`; data SSD memakai `Get-PhysicalDisk` dan `Get-StorageReliabilityCounter`.
- Tidak ada service background atau telemetri. Mode PC baru memakai satu scheduled task sementara, yang dihapus setelah selesai.

## 8. V1 selesai jika

- [ ] Jendela terbuka dalam 5 detik di PC utama, di luar waktu unduh dan UAC.
- [ ] Jendela tetap bisa digerakkan selama proses install.
- [ ] Satu aplikasi yang gagal tidak menghentikan aplikasi berikutnya.
- [ ] Profil dari satu PC bisa dipulihkan di Windows 11 yang baru diinstal (diuji di VM).
- [ ] Profil rusak ditolak tanpa mengubah apa pun.
- [ ] Driver berhasil di-backup dan dipasang kembali di PC fisik.
- [ ] Pemulihan driver berjalan tanpa internet.
- [ ] Tes lulus untuk validasi profil dan pembacaan hasil WinGet.

## 9. Risiko

| Risiko | Penanganan |
|---|---|
| ID WinGet berubah atau hilang | Tampilkan gagal per item; ID diperbaiki di JSON |
| Tweak rusak setelah update Windows | Uji di VM, undo per item, restore point |
| Antivirus mencurigai script | Kode tetap terbuka, tanpa obfuscation |
| Cakupan terlalu besar | V2 dimulai setelah V1 dipakai pada satu instal ulang nyata |

## 10. Perlu dikonfirmasi

1. Nama akhir tool.
2. Apakah ada PC yang masih memakai Windows 10?

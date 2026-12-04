# Sistem Informasi Bengkel Motor AG (SIM AG)

Aplikasi PHP Native + PDO + MySQL/InnoDB yang dibangun berdasarkan makalah SRS dan PPT Kelompok 5. Tujuh tabel utama ERD dipertahankan; tabel tambahan `pengaturan_kontak` mendukung BR-10.

## Persyaratan

- PHP 8.1+ (disarankan 8.2 atau lebih baru) dengan ekstensi `pdo_mysql`, `fileinfo`, dan `gd`/dukungan image info yang sesuai.
- MySQL 8.0.16+ (agar CHECK constraint ditegakkan) atau versi kompatibel.
- Apache dengan `mod_rewrite` dan `AllowOverride All` untuk aturan `.htaccess`.
- XAMPP pada Windows dapat digunakan.

## Instalasi XAMPP

1. Ekstrak folder `sim-ag` ke `C:\xampp\htdocs\sim-ag`.
2. Jalankan Apache dan MySQL dari XAMPP Control Panel.
3. Buka phpMyAdmin dan buat database kosong bernama `sim_ag`, atau impor `database/sim_ag.sql` yang sudah membuat database tersebut. **File SQL berisi DROP TABLE untuk instalasi bersih; jangan impor ulang ke database berisi data penting.**
4. Periksa `app/config.php`: host `127.0.0.1`, database `sim_ag`, user `root`, password kosong sesuai konfigurasi XAMPP standar.
5. Jalankan seeding akun Pemilik melalui XAMPP Shell/Command Prompt:

   ```bat
   C:\xampp\php\php.exe C:\xampp\htdocs\sim-ag\database\seed.php
   ```

6. Buka `http://localhost/sim-ag/public/`.
7. Login awal: username `pemilik`, password `GantiPassword123!`. Segera ubah kredensial sesuai kebijakan operasional.

Folder `database` sengaja diblokir dari akses HTTP. Jangan menjalankan `seed.php` melalui URL.

## Akun dan peran

- Pemilik: akses seluruh modul termasuk Barang & Stok, Akun Pengelola, dan Kontak WhatsApp.
- Pengelola: akses Dashboard, Servis, Pesanan, Penjualan, dan Nota.
- Pelanggan: menggunakan halaman publik tanpa akun.

## Fitur yang diimplementasikan

- Beranda publik, katalog dengan foto, pencarian dan filter kategori.
- Cek status servis tanpa login, kode 12 karakter, polling 10 detik, dan penanganan koneksi.
- Pencatatan servis dan pencarian berdasarkan kode cek, nomor polisi, atau nama pelanggan.
- Kelola barang, edit, arsip/hapus sesuai riwayat, upload foto JPG/PNG/WebP maksimum 2 MB dan 4096 px per sisi.
- Saldo awal positif dicatat sebagai stok masuk; riwayat stok dan filter Habis/Menipis.
- Pemesanan tanpa akun untuk satu jenis barang; Ambil atau Kirim; validasi alamat serta tautan Google Maps atau koordinat yang dikonversi menjadi tautan Maps; kode pesanan; pilihan kontak dan draf WhatsApp. Pesanan tidak mengurangi stok.
- Pencarian pesanan; pembatalan hanya saat Menunggu; penyelesaian melalui penjualan setelah petugas mengonfirmasi pembayaran di chat.
- Penjualan langsung multi-item dan penjualan dari pesanan; `SELECT ... FOR UPDATE`, transaksi InnoDB, cek stok, snapshot nama/satuan/harga, token idempotensi penjualan langsung, dan nota cetak.
- Pengelolaan akun Pengelola: tambah, ubah, reset password, aktif/nonaktif; versi sesi mengakhiri sesi lama.
- Konfigurasi satu atau dua kontak WhatsApp bengkel; slot kontak 1 dan 2 dibatasi pada skema database.

## Catatan implementasi yang mengikuti SRS

- Tujuh tabel utama: `akun`, `servis`, `barang`, `stok_masuk`, `pesanan`, `penjualan`, `detail_penjualan`. Tabel tambahan `pengaturan_kontak` hanya untuk konfigurasi kontak WhatsApp BR-10.
- Penjualan langsung menyimpan `id_pesanan = NULL`. `id_pesanan` UNIQUE nullable menjamin satu pesanan paling banyak menghasilkan satu penjualan.
- Stok tidak dialokasikan ketika pesanan dibuat. Stok dikurangi hanya dalam transaksi penjualan setelah pembayaran diterima dan stok diperiksa kembali.
- Ongkos kirim dan opsi pembayaran dikonfirmasi petugas melalui WhatsApp; aplikasi tidak menghitung atau memproses pembayaran otomatis. Pin Kirim dapat berupa tautan Google Maps atau koordinat latitude, longitude yang dikonversi menjadi tautan Maps.
- Katalog publik hanya menampilkan label Tersedia/Habis; panel Pemilik menampilkan Menipis juga.
- Barang yang punya riwayat stok, pesanan, atau penjualan tidak dihapus permanen. Satuan terkunci setelah ada riwayat.
- Satu penjualan minimal memiliki satu detail dijamin oleh alur aplikasi di dalam transaksi. MySQL tidak menyediakan deferred constraint untuk memaksa relasi minimal ini sebelum commit; jangan menulis langsung ke tabel transaksi menggunakan SQL manual.
- Kode cek dan kode pesanan dibuat acak 12 karakter dan dicek unik; constraint UNIQUE tetap menjadi perlindungan akhir terhadap benturan.

## Keamanan dan publikasi

- Prepared statements PDO, password hashing, session regeneration, strict session mode, cookie HttpOnly/SameSite, pemeriksaan role di server, CSRF token pada POST, output escaping, dan validasi upload.
- Folder `app`, `database`, dan `storage` diblokir dari akses HTTP pada konfigurasi Apache yang mengizinkan `.htaccess`. Folder upload menolak eksekusi PHP.
- Untuk hosting, arahkan DocumentRoot ke folder `public`, aktifkan HTTPS, matikan `display_errors`, atur permission upload secara terbatas, gunakan kredensial database khusus (bukan root), dan lakukan backup database.
- Atur `upload_max_filesize` minimal 2M dan `post_max_size` minimal 3M pada `php.ini`.

## Pengujian

Ikuti `docs/manual-pengujian.md` untuk skenario AT-01 sampai AT-10. Matriks FR/NFR/BR tersedia pada `docs/traceability.md`. Pengujian integrasi harus dilakukan di XAMPP/MySQL; paket ini belum dapat menyatakan seluruh AT lolos hanya dari pemeriksaan sintaks.

## Struktur folder

- `app/`: konfigurasi database, bootstrap, autentikasi, helper.
- `public/`: front controller, endpoint API, aset, upload.
- `database/`: skema SQL dan seeding akun Pemilik (CLI saja).
- `docs/`: matriks keterlacakan dan panduan uji penerimaan.

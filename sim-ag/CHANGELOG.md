# Changelog SIM AG

## Versi 2.0 – penyempurnaan kesesuaian SRS

- Mempertahankan tujuh tabel utama ERD dan relasi penjualan langsung/pesanan.
- Menambahkan tabel konfigurasi kontak dengan slot database maksimum dua nomor untuk BR-10.
- Menambahkan pencarian servis dan pesanan.
- Menambahkan filter stok Habis/Menipis/Arsip dan pencarian barang.
- Menambahkan stok awal saat pembuatan barang dan mencatatnya ke `stok_masuk`.
- Menambahkan edit identitas akun Pengelola dan validasi username.
- Memperketat validasi pesanan, metode penerimaan, nomor WA, tautan Maps, dan koordinat.
- Memastikan transaksi penjualan mengunci stok, melakukan rollback saat gagal, dan mengubah status pesanan dalam transaksi yang sama.
- Menambahkan token idempotensi untuk pengiriman ulang form penjualan langsung.
- Menambahkan perlindungan sesi, header keamanan, perlindungan upload, dan penolakan akses web ke skrip seeding.
- Menambahkan matriks keterlacakan FR/NFR/BR dan panduan uji AT-01 sampai AT-10.

## Catatan pengujian

Pemeriksaan sintaks PHP dan JavaScript dilakukan pada paket ini. Integrasi MySQL/XAMPP dan sepuluh skenario AT tetap perlu dijalankan di lingkungan pengguna karena runtime pembuatan paket ini tidak menyediakan server MySQL maupun driver PDO.

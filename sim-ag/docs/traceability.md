# Matriks Keterlacakan SRS SIM AG

Dokumen ini memetakan kebutuhan pada makalah dan PPT Kelompok 5 ke modul aplikasi. Istilah FR, NFR, BR, AT, dan nama tabel mengikuti dokumen SRS.

## Functional Requirements

| ID | Kebutuhan SRS | Lokasi implementasi utama |
|---|---|---|
| FR-01 | Login dan logout; sesi dan peran di server | `app/bootstrap.php`, `public/index.php` (login/logout, route guard) |
| FR-05 | Catat servis dan buat kode unik 12 karakter | `public/index.php` (service_add), tabel `servis` |
| FR-07 | Cari servis dan perbarui status serta waktu | `public/index.php` (services, service_status) |
| FR-22 | Cek status publik dengan kode dan waktu | `public/api.php`, halaman `check`, `public/assets/js/app.js` |
| FR-09 | Tambah, ubah, arsip/hapus barang, catat stok masuk | `public/index.php` (products, product_save, stock_add, archive/delete) |
| FR-10 | Saldo, riwayat, filter Habis dan Menipis | `public/index.php` (products, dashboard) |
| FR-18 | Katalog publik: foto, kategori, nama, harga, satuan, ketersediaan, cari/filter | `public/index.php` (catalog) |
| FR-23 | Unggah/ganti foto | `public/index.php` (product_save), `public/uploads/` |
| FR-24 | Pesan satu jenis barang; data pelanggan dan penerimaan | `public/index.php` (order), tabel `pesanan` |
| FR-25 | Kode dan draf WhatsApp, pilih kontak | `public/index.php` (order_done), `app.js` |
| FR-26 | Cari/tangani/detail/batalkan pesanan Menunggu | `public/index.php` (orders, order_cancel) |
| FR-20 | Penjualan langsung/dari pesanan; validasi dan pengurangan stok | `public/index.php` (sale), tabel `penjualan`, `detail_penjualan` |
| FR-11 | Nota dan cetak | `public/index.php` (receipt, sales) |
| FR-16 | Tambah, ubah, reset sandi, aktif/nonaktif Pengelola | `public/index.php` (users, user_save, user_reset, user_toggle) |

## Non-Functional Requirements

| ID | Ketentuan | Implementasi |
|---|---|---|
| NFR-01 | Polling status setiap 10 detik; status terakhir dipertahankan saat koneksi terganggu | `public/assets/js/app.js`, `public/api.php` |
| NFR-02 | Pemeriksaan sesi/peran server, password hash, CSRF untuk POST internal, HTTPS saat publikasi | `app/bootstrap.php`, seluruh form POST, `README.md` |
| NFR-03 | Penjualan dan saldo stok atomik; pesanan selesai memiliki satu penjualan; rollback saat gagal | Transaksi InnoDB pada handler `sale`; UNIQUE `penjualan.id_pesanan`; detail minimal satu dipastikan oleh handler aplikasi |
| NFR-04 | Form adaptif dan pesan validasi | Form pemesanan, JavaScript, validasi backend dan flash message |
| NFR-05 | JPG/PNG/WebP, 2 MB, 4096 px per sisi, MIME dan nama acak | Handler `product_save`, `public/uploads/.htaccess` |

## Business Rules

| ID | Ketentuan | Implementasi utama |
|---|---|---|
| BR-01 | Kode servis acak unik 12 karakter; status awal Belum Siap; bisa berubah dua arah | `code12()`, `service_add`, `service_status` |
| BR-02 | Habis = 0; Menipis = positif sampai minimum; Tersedia di atas minimum; katalog tampil Tersedia/Habis | `stock_label()`, `catalog`, `products` |
| BR-03 | Stok masuk positif; saldo awal positif dicatat sebagai stok masuk; penjualan mengurangi stok | `product_save`, `stock_add`, `sale` |
| BR-04 | Barang tanpa riwayat dapat dihapus; barang ber-riwayat diarsipkan; arsip keluar dari katalog/jual; satuan terkunci | `product_delete`, `product_archive`, `product_save`, query katalog/jual |
| BR-05 | Catat setelah pembayaran; snapshot nama/satuan/harga; nota dibuka ulang tanpa pengurangan stok | Handler `sale`, `receipt`, token idempotensi `kunci_simpan` |
| BR-06 | Username unik; reset/nonaktif mengakhiri sesi lama | `akun.username` UNIQUE, `versi_sesi`, `user_reset`, `user_toggle` |
| BR-07 | Satu barang per pesanan; jumlah positif; Ambil tanpa alamat/pin; Kirim wajib keduanya | Handler `order`, tabel `pesanan` |
| BR-08 | Pesanan Menunggu tanpa alokasi; selesai setelah penjualan; batal tidak mengubah stok | Handler `order`, `sale`, `order_cancel` |
| BR-09 | Konfirmasi stok/penerimaan/ongkir/opsi pembayaran melalui chat; penjualan dicatat setelah pembayaran | Draf WA pelanggan dan tindakan petugas `Catat dibayar`; ongkir/pembayaran manual via chat |
| BR-10 | Minimal satu, maksimal dua kontak WhatsApp; pelanggan memilih | Tabel tambahan `pengaturan_kontak`, halaman `contacts`, `order_done` |

## Tabel database

Tujuh tabel utama dari kamus data dipertahankan: `akun`, `servis`, `barang`, `stok_masuk`, `pesanan`, `penjualan`, `detail_penjualan`. `pengaturan_kontak` merupakan tabel teknis tambahan untuk menyimpan maksimal dua nomor WhatsApp sesuai BR-10.

Relasi penting: `penjualan.id_pesanan` nullable dan UNIQUE sehingga penjualan langsung tidak terhubung ke pesanan, sedangkan satu pesanan maksimal menghasilkan satu penjualan. `detail_penjualan` memiliki PK gabungan (`id_penjualan`, `id_barang`).

## Catatan batasan database

MySQL tidak mendukung deferred constraint untuk memaksa setiap header `penjualan` memiliki setidaknya satu `detail_penjualan` sebelum commit. Aplikasi memastikan detail minimal satu dibuat di dalam transaksi yang sama dan rollback jika tidak. Jangan mengubah data penjualan langsung melalui SQL manual.

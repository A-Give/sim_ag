# Panduan Pengujian Penerimaan SIM AG

Gunakan database uji baru. Siapkan satu akun Pemilik, satu akun Pengelola, satu barang aktif dengan stok 10 dan foto, minimal satu kontak WhatsApp uji, serta dua sesi browser terpisah untuk AT-10. Jangan gunakan data produksi.

| AT | Langkah uji | Hasil yang diharapkan |
|---|---|---|
| AT-01 | Login sebagai Pengelola; coba buka `?page=products`, `?page=users`, `?page=contacts` dan kirim POST ke action khusus Pemilik. Ulangi sebagai Pemilik. | Pengelola mendapat 403/ditolak dan data tidak berubah. Pemilik dapat membuka modul. Logout mengakhiri sesi. |
| AT-02 | Catat servis; cek kode benar dan salah di halaman publik; ubah status ketika halaman pelanggan terbuka. | Kode benar menampilkan status dan waktu; kode salah mendapat pesan; perubahan tampil pada polling 10 detik berikutnya. |
| AT-03 | Pastikan barang habis; Pemilik tambah stok 5; periksa riwayat; coba hapus barang yang punya riwayat. | Saldo bertambah 5 dan riwayat stok masuk muncul; barang ber-riwayat tidak dihapus, hanya diarsipkan. |
| AT-04 | Unggah JPG valid; buka katalog publik; coba unggah file teks yang diganti ekstensi .jpg. | Foto valid tampil; file tidak valid ditolak dan foto lama tetap tersimpan. Uji juga batas ukuran dan dimensi. |
| AT-05 | Pesan 2 unit dengan Ambil di bengkel; simpan dan buka draf WhatsApp. | Kode tampil, status Menunggu, alamat/pin NULL, stok tidak berubah, draf memuat barang/jumlah/metode. |
| AT-06 | Pesan dengan Kirim tanpa alamat, lalu tanpa pin, lalu lengkapi keduanya. | Dua percobaan pertama ditolak dengan validasi; setelah lengkap pesanan tersimpan dan draf berisi alamat serta tautan Maps. |
| AT-07 | Cari kode pesanan; konfirmasi pembayaran di chat; klik Catat dibayar; buka nota berulang kali. | Pesanan Selesai, stok turun dari 10 ke 8, hanya satu penjualan/nota; membuka nota tidak mengubah stok lagi. |
| AT-08 | Buat pesanan saat stok cukup; lakukan penjualan langsung lain sampai stok kurang; coba selesaikan pesanan; batalkan pesanan. | Penyelesaian ditolak, transaksi rollback dan pesanan tetap Menunggu; pembatalan menjadi Batal tanpa mengubah stok. |
| AT-09 | Catat penjualan langsung; ubah harga barang; buka nota lama. | Nota menampilkan harga/nama/satuan saat transaksi; `id_pesanan` pada penjualan langsung NULL. |
| AT-10 | Login sebagai Pengelola di browser A; Pemilik menonaktifkannya di browser B; buat akun Pengelola pengganti. | Permintaan berikutnya dari browser A mengakhiri sesi lama; akun baru dapat login; riwayat tetap menyimpan FK pencatat lama. |

## Pemeriksaan tambahan

- Uji form jumlah kosong, nol, negatif, desimal, dan teks.
- Uji nomor WhatsApp di luar 9–15 digit dan duplikat kontak.
- Uji pemesanan Kirim dengan URL bukan Google Maps.
- Uji dua transaksi bersamaan pada stok terakhir. Hanya transaksi dengan stok cukup yang boleh berhasil.
- Uji dua klik cepat pada penjualan langsung dengan token form yang sama; harus kembali ke nota yang sama dan stok tidak berkurang dua kali.
- Uji arsip barang: tidak tampil di katalog maupun daftar pilihan penjualan.
- Uji Pengelola tidak dapat mengubah barang, stok, kontak, atau akun melalui URL maupun POST langsung.

**Catatan:** pengujian integrasi perlu dilakukan di lingkungan XAMPP/MySQL. Pemeriksaan sintaks PHP dan JavaScript saja tidak membuktikan skenario database berhasil.

-- SIM AG schema based on the seven main SRS tables plus contact configuration.
-- Import into a NEW / disposable database: the DROP statements below replace existing tables.
CREATE DATABASE IF NOT EXISTS sim_ag CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sim_ag;
SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS detail_penjualan, penjualan, pesanan, stok_masuk, servis, barang, akun, pengaturan_kontak;
SET FOREIGN_KEY_CHECKS=1;
CREATE TABLE akun (
 id_akun BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 username VARCHAR(60) NOT NULL UNIQUE,
 nama VARCHAR(100) NOT NULL,
 password_hash VARCHAR(255) NOT NULL,
 peran ENUM('PEMILIK','PENGELOLA') NOT NULL,
 aktif BOOLEAN NOT NULL DEFAULT TRUE,
 versi_sesi INT NOT NULL DEFAULT 1,
 dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
CREATE TABLE servis (
 id_servis BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_akun_pencatat BIGINT UNSIGNED NOT NULL,
 kode_cek CHAR(12) NOT NULL UNIQUE,
 nomor_polisi VARCHAR(16) NULL,
 nama_pelanggan VARCHAR(100) NOT NULL,
 tipe_motor VARCHAR(100) NOT NULL,
 keluhan TEXT NOT NULL,
 status ENUM('BELUM_SIAP','SIAP_DIAMBIL') NOT NULL DEFAULT 'BELUM_SIAP',
 dicatat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 diperbarui_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CONSTRAINT fk_servis_akun FOREIGN KEY (id_akun_pencatat) REFERENCES akun(id_akun),
 INDEX idx_servis_nomor_polisi (nomor_polisi), INDEX idx_servis_status (status)
) ENGINE=InnoDB;
CREATE TABLE barang (
 id_barang BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 kode_barang VARCHAR(32) NOT NULL UNIQUE,
 nama_barang VARCHAR(120) NOT NULL,
 kategori VARCHAR(40) NOT NULL,
 satuan VARCHAR(20) NOT NULL,
 foto VARCHAR(80) NULL,
 harga_jual DECIMAL(14,2) NOT NULL DEFAULT 0,
 stok INT NOT NULL DEFAULT 0,
 stok_minimum INT NOT NULL DEFAULT 0,
 aktif BOOLEAN NOT NULL DEFAULT TRUE,
 dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CHECK (harga_jual >= 0), CHECK (stok >= 0), CHECK (stok_minimum >= 0),
 INDEX idx_barang_aktif_nama (aktif,nama_barang), INDEX idx_barang_kondisi (aktif,stok,stok_minimum)
) ENGINE=InnoDB;
CREATE TABLE stok_masuk (
 id_stok_masuk BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_barang BIGINT UNSIGNED NOT NULL,
 id_akun_pencatat BIGINT UNSIGNED NOT NULL,
 jumlah INT NOT NULL,
 dicatat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CHECK (jumlah > 0),
 CONSTRAINT fk_stok_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang),
 CONSTRAINT fk_stok_akun FOREIGN KEY (id_akun_pencatat) REFERENCES akun(id_akun)
) ENGINE=InnoDB;
CREATE TABLE pesanan (
 id_pesanan BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_barang BIGINT UNSIGNED NOT NULL,
 kode_pesanan CHAR(12) NOT NULL UNIQUE,
 jumlah INT NOT NULL,
 nama_barang_saat_pesan VARCHAR(120) NOT NULL,
 nama_pelanggan VARCHAR(100) NOT NULL,
 no_wa VARCHAR(15) NOT NULL,
 metode ENUM('AMBIL','KIRIM') NOT NULL,
 status ENUM('MENUNGGU','SELESAI','BATAL') NOT NULL DEFAULT 'MENUNGGU',
 waktu_pesan TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 alamat VARCHAR(300) NULL,
 tautan_maps VARCHAR(500) NULL,
 catatan VARCHAR(200) NULL,
 CHECK (jumlah > 0),
 CHECK ((metode='AMBIL' AND alamat IS NULL AND tautan_maps IS NULL) OR (metode='KIRIM' AND alamat IS NOT NULL AND tautan_maps IS NOT NULL)),
 CONSTRAINT fk_pesanan_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang),
 INDEX idx_pesanan_status_waktu (status,waktu_pesan), INDEX idx_pesanan_pelanggan (nama_pelanggan), INDEX idx_pesanan_wa (no_wa)
) ENGINE=InnoDB;
CREATE TABLE penjualan (
 id_penjualan BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_akun_pencatat BIGINT UNSIGNED NOT NULL,
 id_pesanan BIGINT UNSIGNED NULL UNIQUE,
 kunci_simpan CHAR(36) NOT NULL UNIQUE,
 waktu_jual TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_penjualan_akun FOREIGN KEY (id_akun_pencatat) REFERENCES akun(id_akun),
 CONSTRAINT fk_penjualan_pesanan FOREIGN KEY (id_pesanan) REFERENCES pesanan(id_pesanan),
 INDEX idx_penjualan_waktu (waktu_jual)
) ENGINE=InnoDB;
CREATE TABLE detail_penjualan (
 id_penjualan BIGINT UNSIGNED NOT NULL,
 id_barang BIGINT UNSIGNED NOT NULL,
 nama_saat_jual VARCHAR(120) NOT NULL,
 satuan_saat_jual VARCHAR(20) NOT NULL,
 jumlah INT NOT NULL,
 harga_satuan DECIMAL(14,2) NOT NULL,
 PRIMARY KEY (id_penjualan,id_barang),
 CHECK (jumlah > 0), CHECK (harga_satuan >= 0),
 CONSTRAINT fk_detail_penjualan FOREIGN KEY (id_penjualan) REFERENCES penjualan(id_penjualan),
 CONSTRAINT fk_detail_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang)
) ENGINE=InnoDB;
CREATE TABLE pengaturan_kontak (
 id_kontak TINYINT UNSIGNED PRIMARY KEY,
 label VARCHAR(40) NOT NULL,
 nomor_wa VARCHAR(15) NOT NULL UNIQUE,
 aktif BOOLEAN NOT NULL DEFAULT TRUE,
 CHECK (id_kontak IN (1,2))
) ENGINE=InnoDB;

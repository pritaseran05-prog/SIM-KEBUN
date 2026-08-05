-- =========================================================
-- Sistem Informasi Manajemen Kebun & Hasil Panen
-- CodeIgniter 4 | Siap diimport ke InfinityFree / cPanel
-- =========================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ---------------------------------------------------------
-- Tabel: ci_sessions (WAJIB untuk session CodeIgniter)
-- Dibutuhkan karena Session driver menggunakan DatabaseHandler
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `ci_sessions`;
CREATE TABLE `ci_sessions` (
    `id`         VARCHAR(128) NOT NULL,
    `ip_address` VARCHAR(45) NOT NULL,
    `timestamp`  INT(10) UNSIGNED DEFAULT 0 NOT NULL,
    `data`       BLOB NOT NULL,
    KEY `ci_sessions_timestamp` (`timestamp`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------
-- Tabel: users (untuk login)
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `username` VARCHAR(50) NOT NULL UNIQUE,
    `password` VARCHAR(255) NOT NULL,
    `nama_lengkap` VARCHAR(100) NOT NULL,
    `role` VARCHAR(20) NOT NULL DEFAULT 'admin',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Username: admin | Password: admin123 (bcrypt $2y$ PHP-compatible)
INSERT INTO `users` (`username`, `password`, `nama_lengkap`, `role`) VALUES
('admin', '$2y$10$uQQlkKfXjgnPO6UBdz/q8uuBE0k/c8XZuLpFIr8e9Jt5n2AoqGL3m', 'Administrator', 'admin');

-- ---------------------------------------------------------
-- Tabel: kebun (Data Kebun)
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `kebun`;
CREATE TABLE `kebun` (
    `id_kebun` INT AUTO_INCREMENT PRIMARY KEY,
    `kode_kebun` VARCHAR(20) NOT NULL UNIQUE,
    `nama_kebun` VARCHAR(100) NOT NULL,
    `lokasi` VARCHAR(150) NOT NULL,
    `luas_lahan` DECIMAL(10,2) NOT NULL COMMENT 'dalam hektar',
    `tahun_tanam` YEAR NOT NULL,
    `keterangan` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------
-- Tabel: blok_kebun (Data Blok Kebun)
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `blok_kebun`;
CREATE TABLE `blok_kebun` (
    `id_blok` INT AUTO_INCREMENT PRIMARY KEY,
    `kebun_id` INT NOT NULL,
    `kode_blok` VARCHAR(20) NOT NULL,
    `nama_blok` VARCHAR(100) NOT NULL,
    `luas_blok` DECIMAL(10,2) NOT NULL COMMENT 'dalam hektar',
    `jumlah_pohon` INT NOT NULL DEFAULT 0,
    `status_blok` ENUM('Aktif','Sedang Panen','Tidak Aktif') NOT NULL DEFAULT 'Aktif',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_blok_kebun` FOREIGN KEY (`kebun_id`) REFERENCES `kebun`(`id_kebun`) ON DELETE CASCADE,
    UNIQUE KEY `unique_kode_blok_per_kebun` (`kebun_id`, `kode_blok`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------
-- Tabel: hasil_panen (Data Hasil Panen)
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `hasil_panen`;
CREATE TABLE `hasil_panen` (
    `id_panen` INT AUTO_INCREMENT PRIMARY KEY,
    `kebun_id` INT NOT NULL,
    `blok_id` INT NOT NULL,
    `jumlah_panen` DECIMAL(10,2) NOT NULL COMMENT 'dalam kg',
    `tanggal_panen` DATE NOT NULL,
    `keterangan` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_panen_kebun` FOREIGN KEY (`kebun_id`) REFERENCES `kebun`(`id_kebun`) ON DELETE CASCADE,
    CONSTRAINT `fk_panen_blok` FOREIGN KEY (`blok_id`) REFERENCES `blok_kebun`(`id_blok`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- =========================================================
-- DATA CONTOH (opsional, boleh dihapus)
-- =========================================================

INSERT INTO `kebun` (`kode_kebun`, `nama_kebun`, `lokasi`, `luas_lahan`, `tahun_tanam`, `keterangan`) VALUES
('KB001', 'Kebun Sawit Aimas',   'Distrik Aimas, Sorong',   12.50, 2018, 'Kebun kelapa sawit utama'),
('KB002', 'Kebun Kakao Klamono', 'Distrik Klamono, Sorong',  8.00, 2019, 'Kebun kakao rakyat'),
('KB003', 'Kebun Pala Mayamuk',  'Distrik Mayamuk, Sorong',  5.25, 2020, 'Kebun pala varietas lokal');

INSERT INTO `blok_kebun` (`kebun_id`, `kode_blok`, `nama_blok`, `luas_blok`, `jumlah_pohon`, `status_blok`) VALUES
(1, 'A1', 'Blok Utara',    4.00, 480, 'Aktif'),
(1, 'A2', 'Blok Selatan',  3.50, 420, 'Sedang Panen'),
(1, 'A3', 'Blok Timur',    5.00, 600, 'Aktif'),
(2, 'B1', 'Blok Depan',    4.00, 350, 'Aktif'),
(2, 'B2', 'Blok Belakang', 4.00, 340, 'Tidak Aktif'),
(3, 'C1', 'Blok Induk',    5.25, 210, 'Sedang Panen');

INSERT INTO `hasil_panen` (`kebun_id`, `blok_id`, `jumlah_panen`, `tanggal_panen`, `keterangan`) VALUES
(1, 1, 1250.50, '2026-06-11', 'Panen perdana musim ini'),
(1, 2,  980.00, '2026-07-01', NULL),
(1, 1, 1100.75, '2026-07-16', 'Hasil meningkat dari sebelumnya'),
(2, 4,  340.00, '2026-07-06', NULL),
(2, 5,  210.50, '2026-05-22', NULL),
(3, 6,  150.00, '2026-07-19', 'Panen perdana blok C1');

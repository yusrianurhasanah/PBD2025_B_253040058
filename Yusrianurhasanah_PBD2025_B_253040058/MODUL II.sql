USE master;
GO

IF DB_ID('TokoRetailDB') IS NOT NULL
BEGIN
    -- Putuskan koneksi aktif
    ALTER DATABASE TokoRetailDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE TokoRetailDB;
END
GO

/* Buat database baru */
CREATE DATABASE TokoRetailDB;
GO

/* Gunakan database tersebut */
USE TokoRetailDB;
GO

PRINT 'Database TokoRetailDB berhasil dibuat dan digunakan.';
GO

-- 1. Buat tabel KategoriProduk
CREATE TABLE KategoriProduk (
    KategoriID INT IDENTITY(1,1) PRIMARY KEY,
    NamaKategori VARCHAR(100) NOT NULL UNIQUE
);
GO

-- 2. Buat tabel Produk (Perhatikan IDENTITY: 1001, 1)
CREATE TABLE Produk (
    ProdukID INT IDENTITY (1001, 1) PRIMARY KEY,
    SKU VARCHAR(20) NOT NULL UNIQUE,
    NamaProduk VARCHAR(150) NOT NULL,
    Harga DECIMAL(10, 2) NOT NULL,
    Stok INT NOT NULL,
    KategoriID INT NULL, -- Boleh NULL jika belum dikategorikan
    CONSTRAINT CHK_HargaPositif CHECK (Harga >=0),
    CONSTRAINT CHK_StokPositif CHECK (Stok >=0),
    CONSTRAINT FK_Produk_Kategori
        FOREIGN KEY (KategoriID)
        REFERENCES KategoriProduk (KategoriID)
);
GO

-- 3. Buat tabel Pelanggan
CREATE TABLE Pelanggan (
    PelangganID INT IDENTITY(1,1) PRIMARY KEY,
    NamaDepan VARCHAR(50) NOT NULL,
    NamaBelakang VARCHAR(50) NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    NoTelepon VARCHAR(20) NULL,
    TanggalDaftar DATE DEFAULT GETDATE()
);
GO

-- 4. Buat tabel PesananHeader (Perhatikan IDENTITY: 50001, 1)
CREATE TABLE PesananHeader (
    PesananID INT IDENTITY (50001, 1) PRIMARY KEY,
    PelangganID INT NOT NULL,
    TanggalPesanan DATETIME2 DEFAULT GETDATE(),
    StatusPesanan VARCHAR(20) NOT NULL,
    CONSTRAINT CHK_StatusPesanan CHECK (StatusPesanan IN ('Baru', 'Proses', 'Selesai', 'Batal')),
    CONSTRAINT FK_Pesanan_Pelanggan
        FOREIGN KEY (PelangganID)
        REFERENCES Pelanggan (PelangganID)
        ON DELETE NO ACTION -- (Default)
);
GO

-- 5. Buat tabel PesananDetail
CREATE TABLE PesananDetail (
    PesananDetailID INT IDENTITY(1,1) PRIMARY KEY,
    PesananID INT NOT NULL,
    ProdukID INT NOT NULL,
    Jumlah INT NOT NULL,
    HargaSatuan DECIMAL(10, 2) NOT NULL,
    CONSTRAINT CHK_JumlahPositif CHECK (Jumlah > 0),
    CONSTRAINT FK_Detail_Header
        FOREIGN KEY (PesananID)
        REFERENCES PesananHeader(PesananID)
        ON DELETE CASCADE, -- Jika Header dihapus, detail ikut terhapus
    CONSTRAINT FK_Detail_Produk
        FOREIGN KEY (ProdukID)
        REFERENCES Produk (ProdukID)
);
GO

PRINT 'Database TokoRetailDB dan semua tabel berhasil dibuat.';
GO

/* 1. Memasukkan data Pelanggan (Sintaks eksplisit) */
INSERT INTO Pelanggan (NamaDepan, NamaBelakang, Email, NoTelepon)
VALUES
('Budi', 'Santoso', 'budi.santoso@email.com', '081234567890'), [cite: 1186]
('Citra', 'Lestari', 'citra.lestari@email.com', NULL); [cite: 1186]
GO

/* 2. Memasukkan data Kategori (Multi-row values) */
INSERT INTO KategoriProduk (NamaKategori)
VALUES
('Elektronik'), [cite: 1189]
('Pakaian'), [cite: 1189]
('Buku'); [cite: 1190]
GO

/* 3. Verifikasi Data */
PRINT 'Data Pelanggan:';
SELECT * FROM Pelanggan; [cite: 1192]
GO

PRINT 'Data Kategori:';
SELECT * FROM KategoriProduk; [cite: 1194]
GO

/* Masukkan data Produk yang merujuk ke KategoriID */
INSERT INTO Produk (SKU, NamaProduk, Harga, Stok, KategoriID)
VALUES
-- KategoriID 1 = Elektronik
('ELEC-001', 'Laptop Pro 14 inch', 15000000.00, 50, 1), 
-- KategoriID 2 = Pakaian
('PAK-001', 'Kaos Polos Putih', 75000.00, 200, 2), 
-- KategoriID 3 = Buku
('BUK-001', 'Dasar-Dasar SQL', 120000.00, 100, 3);
GO

/* Verifikasi Data */
PRINT 'Data Produk:';

-- Menggunakan JOIN untuk menampilkan Nama Kategori (seperti yang diminta modul)
SELECT 
    P.ProdukID, 
    P.SKU, 
    P.NamaProduk, 
    P.Harga, 
    P.Stok,
    K.NamaKategori -- Nama Kategori dari tabel KategoriProduk
FROM Produk AS P
JOIN KategoriProduk AS K 
    ON P.KategoriID = K.KategoriID;
GO

/* 1. Pelanggaran UNIQUE Constraint */
PRINT 'Uji Coba Error 1 (UNIQUE):';
-- Error: Mencoba mendaftarkan email yang SAMA dengan Budi Santoso (cite: 884)
INSERT INTO Pelanggan (NamaDepan, Email)
VALUES ('Dedi', 'budi.santoso@email.com');
GO

/* 2. Pelanggaran FOREIGN KEY Constraint */
PRINT 'Uji Coba Error 2 (FOREIGN KEY):';
-- Error: Mencoba memasukkan produk dengan KategoriID 99 (tidak ada di tabel KategoriProduk) (cite: 890-891)
INSERT INTO Produk (SKU, NamaProduk, Harga, Stok, KategoriID)
VALUES ('XXX-001', 'Produk Aneh', 1000, 10, 99);
GO

/* 3. Pelanggaran CHECK Constraint */
PRINT 'Uji Coba Error 3 (CHECK):';
-- Error: Mencoba memasukkan harga negatif (melanggar CHK_HargaPositif) (cite: 897)
INSERT INTO Produk (SKU, NamaProduk, Harga, Stok, KategoriID)
VALUES ('NGT-001', 'Produk Minus', -50000, 10, 1);
GO

/* Cek data SEBELUM di-update */
PRINT 'Data Citra SEBELUM Update:';
SELECT * FROM Pelanggan WHERE PelangganID = 2;
GO

---------------------------------------------------
-- MEMULAI TRANSAKSI (Zona Aman)
---------------------------------------------------
BEGIN TRANSACTION; 

-- Perintah UPDATE
UPDATE Pelanggan
SET NoTelepon = '085566778899'
WHERE PelangganID = 2; -- Klausa WHERE sangat penting! [cite: 918]

/* Cek data SETELAH di-update (masih di dalam transaksi) */
PRINT 'Data Citra SETELAH Update (Belum di-COMMIT):';
SELECT * FROM Pelanggan WHERE PelangganID = 2;
GO

-- Menyimpan perubahan secara permanen (Jika sudah yakin)
COMMIT TRANSACTION; 
-- Jika hasilnya salah, kita bisa menggunakan ROLLBACK TRANSACTION; [cite: 736]

PRINT 'Data Citra setelah di-COMMIT:';
SELECT * FROM Pelanggan WHERE PelangganID = 2;
GO

PRINT 'Data Elektronik SEBELUM Update:';
-- Cek produk dengan KategoriID 1
SELECT * FROM Produk WHERE KategoriID = 1;
GO

BEGIN TRANSACTION; -- Selalu mulai transaksi sebagai jaring pengaman

UPDATE Produk
-- Melakukan operasi aritmatika: Harga = Harga * 1.10
SET Harga = Harga * 1.10 
WHERE KategoriID = 1; -- Kriteria sangat penting untuk menghindari bencana!

PRINT 'Data Elektronik SETELAH Update (Belum di-COMMIT):';
SELECT * FROM Produk WHERE KategoriID = 1;
GO

-- Cek apakah ada kesalahan? Jika tidak, jadikan permanen.
COMMIT TRANSACTION;
GO

/* Cek data Produk SEBELUM Delete */
PRINT 'Data Produk SEBELUM Delete:';
SELECT * FROM Produk WHERE SKU = 'BUK-001';
GO

BEGIN TRANSACTION; -- Memulai zona aman

DELETE FROM Produk
WHERE SKU = 'BUK-001'; -- Klausa WHERE sangat penting!

/* Cek data Produk SETELAH Delete (Harusnya kosong/tidak ada) */
PRINT 'Data Produk SETELAH Delete (Belum di-COMMIT):';
SELECT * FROM Produk WHERE SKU = 'BUK-001';
GO

COMMIT TRANSACTION; -- Menyimpan perubahan secara permanen
GO

/* Cek data stok SEBELUM Bencana. */
PRINT 'Data Stok SEBELUM Bencana:';
SELECT SKU, NamaProduk, Stok FROM Produk;
GO

----------------------------------------------------
-- BEGIN TRANSACTION WAJIB! Ini adalah jaring pengaman kita.
----------------------------------------------------
BEGIN TRANSACTION; 

-- BENCANA TERJADI: Lupa klausa WHERE! (cite: 963)
UPDATE Produk
SET Stok = 0; -- Semua baris terpengaruh!

/* Cek data setelah bencana. SEMUA STOK JADI 0! */
PRINT 'Data Stok SETELAH Bencana (PANIK!):';
SELECT SKU, NamaProduk, Stok FROM Produk;
GO

----------------------------------------------------
-- JANGAN COMMIT! BATALKAN!
----------------------------------------------------
PRINT 'Melakukan ROLLBACK...';
ROLLBACK TRANSACTION; -- Membatalkan semua perubahan sejak BEGIN TRAN (cite: 736)

/* Cek data setelah diselamatkan */
PRINT 'Data Stok SETELAH di-ROLLBACK (AMAN):';
SELECT SKU, NamaProduk, Stok FROM Produk;
GO

/* 1. Buat 1 pesanan untuk Budi */
PRINT 'Membuat pesanan baru untuk Budi (PelangganID 1)...';
INSERT INTO PesananHeader (PelangganID, StatusPesanan)
VALUES (1, 'Baru');
GO

PRINT 'Data Pesanan Budi:';
SELECT * FROM PesananHeader WHERE PelangganID = 1;
GO

/* 2. Coba hapus Pelanggan Budi (PelangganID 1) */
PRINT 'Mencoba menghapus Budi... (Perintah ini akan GAGAL!)';

BEGIN TRANSACTION; -- Memulai transaksi

DELETE FROM Pelanggan
WHERE PelangganID = 1;

-- Perintah ini akan GAGAL karena adanya FK di PesananHeader (FK_Pesanan_Pelanggan) [cite: 997, 999]

ROLLBACK TRANSACTION; -- Batalkan (Walaupun sudah gagal, ini adalah praktik yang baik)
GO

/*
* Diskusi: Kenapa GAGAL? Karena CONSTRAINT FK_Pesanan_Pelanggan di tabel PesananHeader 
* (DDL) mencegah kita menghapus "induk" (Pelanggan) jika masih ada "anak" (PesananHeader) 
* yang merujuk padanya[cite: 999].
*/

/* 1. Buat tabel arsip (DDL) */
CREATE TABLE ProdukArsip (
    -- Tanpa IDENTITY karena data disalin (cite: 1014)
    ProdukID INT PRIMARY KEY,
    SKU VARCHAR(20) NOT NULL,
    NamaProduk VARCHAR(150) NOT NULL,
    Harga DECIMAL (10, 2) NOT NULL,
    TanggalArsip DATE DEFAULT GETDATE()
);
GO

BEGIN TRANSACTION; -- Memulai transaksi untuk semua operasi DML

/* 2. Habiskan stok Kaos (SKU PAK-001) */
UPDATE Produk 
SET Stok = 0 
WHERE SKU = 'PAK-001';
GO

/* 3. Salin data dari Produk ke ProdukArsip (INSERT... SELECT) */
INSERT INTO ProdukArsip (ProdukID, SKU, NamaProduk, Harga)
SELECT ProdukID, SKU, NamaProduk, Harga
FROM Produk
WHERE Stok = 0;
GO

/* 4. Hapus data yang sudah diarsip dari tabel Produk */
DELETE FROM Produk
WHERE Stok = 0;
GO

/* Verifikasi */
PRINT 'Cek Produk Aktif (Kaos harus hilang):';
SELECT * FROM Produk;
GO

PRINT 'Cek Produk Arsip (Kaos harus ada):';
SELECT * FROM ProdukArsip;
GO

-- Jika yakin, commit
COMMIT TRANSACTION;
GO
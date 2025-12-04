USE TokoRetailDB;
GO

PRINT 'Data Produk Aktif (Setelah arsip Kaos):';
SELECT * FROM Produk;
GO

PRINT 'Data Pelanggan Aktif:';
SELECT * FROM Pelanggan;
GO

-- Latihan 3.1 - Bagian A
SELECT * FROM Pelanggan;
GO

-- Latihan 3.1 - Bagian B
SELECT NamaProduk, Harga 
FROM Produk;
GO

-- Latihan 3.1 - Bagian C
SELECT NamaProduk, Stok 
FROM Produk
WHERE Stok < 100;
GO

-- Latihan 3.1 - Bagian D
SELECT * FROM Produk
ORDER BY Harga DESC; -- DESC = Descending (tertinggi ke terendah)
GO

-- Latihan 3.2 - Bagian A
-- Jika ada dua produk dengan stok 50, hanya 50 yang akan ditampilkan sekali.
SELECT DISTINCT Stok 
FROM Produk;
GO

-- Latihan 3.2 - Bagian B
SELECT 
    COUNT(ProdukID) AS JumlahTotalProduk, -- Hitung semua baris
    AVG(Harga) AS RataRataHarga,
    MAX(Harga) AS HargaTermahal,
    MIN(Harga) AS HargaTermurah
FROM Produk;
GO

-- Latihan 3.3 - Bagian A.1: Nama depan dimulai dengan 'C'
SELECT NamaDepan, NamaBelakang 
FROM Pelanggan
WHERE NamaDepan LIKE 'C%';
GO

-- Latihan 3.3 - Bagian A.2: Nama produk mengandung 'Pro'
SELECT NamaProduk
FROM Produk
WHERE NamaProduk LIKE '%Pro%';
GO

-- Latihan 3.3 - Bagian B.1: PelangganID IN (1, 2)
SELECT NamaDepan, PelangganID
FROM Pelanggan
WHERE PelangganID IN (1, 2);
GO

-- Latihan 3.3 - Bagian B.2: Harga di antara 50.000 dan 100.000
-- (Asumsikan Kaos Polos adalah 75000 * 1.10 = 82500)
SELECT NamaProduk, Harga
FROM Produk
WHERE Harga BETWEEN 50000 AND 100000; 
GO

-- Latihan 3.3 - Bagian C: Mencari data yang belum terisi (NULL)
SELECT NamaDepan, NoTelepon
FROM Pelanggan
WHERE NoTelepon IS NULL;
GO

-- Latihan 3.4
-- Kita hanya akan melihat produk yang harganya di atas 100.000.

SELECT * FROM Produk  -- Langkah 1: FROM (Ambil data dari Produk)
WHERE Harga > 100000; -- Langkah 2: WHERE (Filter baris yang harganya di atas 100.000)
GO

-- Latihan 3.5 - Bagian A: GROUP BY
SELECT 
    TanggalDaftar, 
    COUNT(PelangganID) AS JumlahPelanggan
FROM Pelanggan
GROUP BY TanggalDaftar;
GO

-- Latihan 3.5 - Bagian B: HAVING
SELECT 
    TanggalDaftar, 
    COUNT(PelangganID) AS JumlahPelanggan
FROM Pelanggan
GROUP BY TanggalDaftar
HAVING COUNT(PelangganID) > 1; -- Filter kelompok yang jumlahnya > 1
GO

-- Latihan 3.5 - Bagian C: Full LQP (GROUP BY & HAVING)
SELECT 
    KategoriID, 
    AVG(Stok) AS RataRataStok
FROM Produk -- 1. FROM (Tabel sumber)
WHERE Stok > 0 -- 2. WHERE (Filter baris yang stoknya 0, jika ada)
GROUP BY KategoriID -- 3. GROUP BY (Kelompokkan berdasarkan kategori)
HAVING AVG(Stok) < 150 -- 4. HAVING (Filter kelompok rata-rata < 150)
ORDER BY RataRataStok DESC; -- 6. ORDER BY (Urutkan hasil akhir)
GO

-- Latihan 3.6 - Bagian A: INNER JOIN (Hanya menampilkan data yang match di kedua sisi)
SELECT 
    P.NamaProduk, 
    P.Harga, 
    K.NamaKategori  -- Ambil nama dari tabel KategoriProduk
FROM Produk AS P -- Alias P untuk Produk
INNER JOIN KategoriProduk AS K -- Alias K untuk KategoriProduk
    ON P.KategoriID = K.KategoriID;
GO

-- Latihan 3.6 - Bagian B: LEFT JOIN

-- Persiapan (jika belum ada kategori baru):
INSERT INTO KategoriProduk (NamaKategori) VALUES ('Peralatan Dapur');
GO

SELECT 
    K.NamaKategori, 
    P.NamaProduk -- Kolom ini akan NULL jika kategori tidak punya produk
FROM KategoriProduk AS K -- Tabel Kiri (LEFT) adalah Kategori, semua harus tampil
LEFT JOIN Produk AS P
    ON K.KategoriID = P.KategoriID;
GO

-- Latihan 3.7: Subquery
SELECT 
    NamaProduk, 
    Harga
FROM Produk
WHERE Harga > (
    -- Subquery: Menghitung rata-rata harga
    SELECT AVG(Harga) FROM Produk
);
GO

-- Latihan 3.8: OFFSET dan FETCH
SELECT 
    KategoriID, 
    NamaKategori
FROM KategoriProduk
ORDER BY KategoriID ASC -- OFFSET/FETCH wajib menggunakan ORDER BY
OFFSET 2 ROWS          -- Lewati 2 baris pertama
FETCH NEXT 1 ROWS ONLY; -- Ambil 1 baris setelahnya
GO

-- Tugas Mandiri 1: Produk Termahal di Seluruh Toko

SELECT 
    P.NamaProduk,
    P.Harga,
    K.NamaKategori
FROM Produk AS P
INNER JOIN KategoriProduk AS K ON P.KategoriID = K.KategoriID
WHERE P.Harga = (
    -- Subquery: Cari harga tertinggi dari seluruh tabel Produk
    SELECT MAX(Harga) FROM Produk
);
GO

-- Tugas Mandiri 2: Total Stok per Kategori (< 100)

SELECT
    K.NamaKategori,
    SUM(P.Stok) AS TotalStok
FROM KategoriProduk AS K
INNER JOIN Produk AS P ON K.KategoriID = P.KategoriID
GROUP BY K.NamaKategori
HAVING SUM(P.Stok) < 100 -- Filter kelompok yang total stoknya < 100
ORDER BY TotalStok DESC;
GO

SELECT TOP 10
ProductID,
SUM(LineTotal) AS TotalUlang
FROM Sales.SalesOrderDetail
WHERE OrderQty >= 2
GROUP BY ProductID
HAVING SUM(LineTotal) > 50000
ORDER BY TotalUlang DESC; 
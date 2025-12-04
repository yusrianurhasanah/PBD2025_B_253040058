USE TokoRetailDB;
GO

PRINT 'Mencoba menghapus Pelanggan... (Harusnya Gagal)';
-- DROP TABLE Pelanggan;
GO

PRINT 'Mencoba menghapus PesananHeader... (Harusnya Gagal)';
-- DROP TABLE PesananHeader;
GO


-- 3. Hapus tabel secara berurutan (dari anak ke induk - BERHASIL)

-- Hapus anak paling bawah: PesananDetail
PRINT 'Menghapus PesananDetail (tabel anak) terlebih dahulu...';
DROP TABLE PesananDetail;
GO

-- Hapus induk PesananDetail: PesananHeader
PRINT 'Menghapus PesananHeader (tabel induk dari detail)...';
DROP TABLE PesananHeader;
GO

-- Hapus induk PesananHeader: Pelanggan
PRINT 'Menghapus Pelanggan (tabel induk dari header)...';
DROP TABLE Pelanggan;
GO

-- Anda juga bisa menghapus tabel Produk dan Kategori Produk jika diperlukan
PRINT 'Menghapus Produk dan KategoriProduk...';
DROP TABLE Produk;
DROP TABLE KategoriProduk;
GO

PRINT 'Semua tabel pesanan, pelanggan, dan produk berhasil dihapus.';
GO
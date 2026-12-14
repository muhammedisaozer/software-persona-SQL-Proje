/* =====================================================================
   PROJE   : NovaStore E-Ticaret Veri Yönetim Sistemi
   HAZIRLAYAN: Muhammed İsa Özer
   DBMS    : Microsoft SQL Server (T-SQL)
   İÇERİK  : Bölüm 1 - Veri Tabanı Tasarımı (DDL)
             Bölüm 2 - Veri Girişi (DML - INSERT)
             Bölüm 3 - Sorgulama ve Analiz (SELECT / JOIN)
             Bölüm 4 - İleri Seviye Nesneler (VIEW / BACKUP)
   NOT     : Script baştan sona tek seferde çalıştırılabilir.
             Hocanın kuralı gereği nesne ve takma adlarda Türkçe karakter yok.
             Tekrar çalıştırıldığında veri tabanını silip yeniden kurar.
   ===================================================================== */


/* =====================================================================
   BÖLÜM 1: VERİ TABANI TASARIMI (DDL)
   ===================================================================== */

-- ---------------------------------------------------------------------
-- 1.1 Veri Tabanı Oluşturma: NovaStoreDB
-- (Varsa önce kapatılıp silinir; Türkçe karakterler için Turkish_CI_AS)
-- ---------------------------------------------------------------------
USE master;
GO

IF DB_ID('NovaStoreDB') IS NOT NULL
BEGIN
    ALTER DATABASE NovaStoreDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NovaStoreDB;
END
GO

CREATE DATABASE NovaStoreDB COLLATE Turkish_CI_AS;
GO

USE NovaStoreDB;
GO

-- ---------------------------------------------------------------------
-- 1.2 Tablolar
-- Sıra önemli: önce ana tablolar (Categories, Customers),
-- sonra bağımlı tablolar (Products, Orders, OrderDetails).
-- ---------------------------------------------------------------------

-- A. Categories (Kategoriler)
CREATE TABLE Categories
(
    CategoryID   INT IDENTITY(1,1) NOT NULL,
    CategoryName VARCHAR(50)       NOT NULL,
    CONSTRAINT PK_Categories PRIMARY KEY (CategoryID)
);
GO

-- C. Customers (Müşteriler)
CREATE TABLE Customers
(
    CustomerID INT IDENTITY(1,1) NOT NULL,
    FullName   VARCHAR(50),
    City       VARCHAR(20),
    Email      VARCHAR(100),
    CONSTRAINT PK_Customers       PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customers_Email UNIQUE (Email)
);
GO

-- B. Products (Ürünler)
CREATE TABLE Products
(
    ProductID   INT IDENTITY(1,1) NOT NULL,
    ProductName VARCHAR(100)      NOT NULL,
    Price       DECIMAL(10,2),
    Stock       INT               CONSTRAINT DF_Products_Stock DEFAULT 0,
    CategoryID  INT,
    CONSTRAINT PK_Products            PRIMARY KEY (ProductID),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID)
        REFERENCES Categories (CategoryID)
);
GO

-- D. Orders (Siparişler)
CREATE TABLE Orders
(
    OrderID     INT IDENTITY(1,1) NOT NULL,
    CustomerID  INT,
    OrderDate   DATETIME          CONSTRAINT DF_Orders_OrderDate DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2),
    CONSTRAINT PK_Orders           PRIMARY KEY (OrderID),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID)
        REFERENCES Customers (CustomerID)
);
GO

-- E. OrderDetails (Sipariş Detayları - Ara Tablo)
CREATE TABLE OrderDetails
(
    DetailID  INT IDENTITY(1,1) NOT NULL,
    OrderID   INT,
    ProductID INT,
    Quantity  INT,
    CONSTRAINT PK_OrderDetails          PRIMARY KEY (DetailID),
    CONSTRAINT FK_OrderDetails_Orders   FOREIGN KEY (OrderID)
        REFERENCES Orders (OrderID),
    CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductID)
        REFERENCES Products (ProductID)
);
GO


/* =====================================================================
   BÖLÜM 2: VERİ GİRİŞİ (DML - INSERT)
   ===================================================================== */

-- ---------------------------------------------------------------------
-- Görev 1: 5 adet Kategori
-- ---------------------------------------------------------------------
INSERT INTO Categories (CategoryName) VALUES
(N'Elektronik'),     -- 1
(N'Giyim'),          -- 2
(N'Kitap'),          -- 3
(N'Kozmetik'),       -- 4
(N'Ev ve Yaşam');    -- 5
GO

-- ---------------------------------------------------------------------
-- Görev 2: Her kategoriye ait toplam 12 Ürün
-- (Bazı ürünlerin stoğu bilerek 20'nin altında: Bölüm 3 / Soru 1 için)
-- ---------------------------------------------------------------------
INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES
(N'Akıllı Telefon',          24999.90,  15, 1),  -- 1
(N'Kablosuz Kulaklık',        1899.00,  45, 1),  -- 2
(N'Dizüstü Bilgisayar',      42999.00,   8, 1),  -- 3
(N'Erkek Kot Pantolon',        899.90,  60, 2),  -- 4
(N'Kadın Mont',               2499.00,  12, 2),  -- 5
(N'Spor Ayakkabı',            1999.90,  30, 2),  -- 6
(N'Suç ve Ceza',               149.90, 100, 3),  -- 7
(N'Simyacı',                   119.50,  18, 3),  -- 8
(N'Nemlendirici Krem',         349.90,  50, 4),  -- 9
(N'Parfüm',                   1599.00,   9, 4),  -- 10
(N'Kahve Makinesi',           3499.00,  14, 5),  -- 11
(N'Nevresim Takımı',           799.90,  25, 5);  -- 12
GO

-- ---------------------------------------------------------------------
-- Görev 3: 6 adet Müşteri
-- (Elif Şahin'in hiç siparişi yok: LEFT JOIN farkını göstermek için)
-- ---------------------------------------------------------------------
INSERT INTO Customers (FullName, City, Email) VALUES
(N'Ahmet Yılmaz',  N'İstanbul',  'ahmet.yilmaz@example.com'),   -- 1
(N'Ayşe Demir',    N'Ankara',    'ayse.demir@example.com'),     -- 2
(N'Mehmet Kaya',   N'İzmir',     'mehmet.kaya@example.com'),    -- 3
(N'Zeynep Çelik',  N'Bursa',     'zeynep.celik@example.com'),   -- 4
(N'Can Öztürk',    N'Antalya',   'can.ozturk@example.com'),     -- 5
(N'Elif Şahin',    N'Eskişehir', 'elif.sahin@example.com');     -- 6
GO

-- ---------------------------------------------------------------------
-- Görev 4a: Farklı tarihlerde 11 Sipariş
-- TotalAmount önce 0 girilir, detaylar eklendikten sonra
-- detaylardan hesaplanarak güncellenir (Görev 4c).
-- Son sipariş tarihi verilmeden girilir: DEFAULT GETDATE() devreye girer.
-- ---------------------------------------------------------------------
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES
(1, '2026-09-05 10:15:00', 0),  -- 1  Ahmet Yılmaz
(2, '2026-09-18 14:40:00', 0),  -- 2  Ayşe Demir
(3, '2026-10-02 09:05:00', 0),  -- 3  Mehmet Kaya
(1, '2026-10-15 19:30:00', 0),  -- 4  Ahmet Yılmaz
(4, '2026-10-28 11:20:00', 0),  -- 5  Zeynep Çelik
(5, '2026-11-04 16:45:00', 0),  -- 6  Can Öztürk
(2, '2026-11-12 13:10:00', 0),  -- 7  Ayşe Demir
(3, '2026-11-20 20:00:00', 0),  -- 8  Mehmet Kaya
(4, '2026-12-01 08:50:00', 0),  -- 9  Zeynep Çelik
(1, '2026-12-08 17:25:00', 0);  -- 10 Ahmet Yılmaz

INSERT INTO Orders (CustomerID, TotalAmount) VALUES
(5, 0);                         -- 11 Can Öztürk (tarih = GETDATE())
GO

-- ---------------------------------------------------------------------
-- Görev 4b: Sipariş Detayları
-- ---------------------------------------------------------------------
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES
(1,  1, 1), (1,  2, 1),   -- Akıllı Telefon + Kablosuz Kulaklık
(2,  5, 1), (2,  9, 2),   -- Kadın Mont + 2 Nemlendirici Krem
(3,  3, 1),               -- Dizüstü Bilgisayar
(4,  7, 2), (4,  8, 1),   -- 2 Suç ve Ceza + Simyacı
(5, 10, 1), (5,  9, 1),   -- Parfüm + Nemlendirici Krem
(6, 11, 1), (6, 12, 2),   -- Kahve Makinesi + 2 Nevresim Takımı
(7,  6, 1), (7,  4, 2),   -- Spor Ayakkabı + 2 Kot Pantolon
(8,  2, 2),               -- 2 Kablosuz Kulaklık
(9, 12, 1), (9,  7, 3),   -- Nevresim Takımı + 3 Suç ve Ceza
(10, 11, 1),              -- Kahve Makinesi
(11,  8, 2);              -- 2 Simyacı
GO

-- ---------------------------------------------------------------------
-- Görev 4c: Siparişlerin TotalAmount değerini detaylardan hesapla
-- (Toplam = Σ Adet × Birim Fiyat)
-- ---------------------------------------------------------------------
UPDATE o
SET    o.TotalAmount = t.Toplam
FROM   Orders AS o
INNER JOIN (
    SELECT od.OrderID, SUM(od.Quantity * p.Price) AS Toplam
    FROM   OrderDetails AS od
    INNER JOIN Products AS p ON p.ProductID = od.ProductID
    GROUP BY od.OrderID
) AS t ON t.OrderID = o.OrderID;
GO

-- Kontrol: girilen veriler
SELECT * FROM Categories;
SELECT * FROM Products;
SELECT * FROM Customers;
SELECT * FROM Orders;
SELECT * FROM OrderDetails;
GO


/* =====================================================================
   BÖLÜM 3: SORGULAMA VE ANALİZ (DQL - SELECT ve JOIN)
   ===================================================================== */

-- ---------------------------------------------------------------------
-- Soru 1 - Temel Listeleme
-- Stok miktarı 20'den az olan ürünlerin adı ve stoğu, stoğa göre AZALAN.
-- ---------------------------------------------------------------------
SELECT ProductName AS UrunAdi,
       Stock       AS Stok
FROM   Products
WHERE  Stock < 20
ORDER BY Stock DESC;
GO

-- ---------------------------------------------------------------------
-- Soru 2 - Veri Birleştirme (INNER JOIN)
-- Hangi müşteri hangi tarihte sipariş vermiş?
-- ---------------------------------------------------------------------
SELECT c.FullName    AS MusteriAdi,
       c.City        AS Sehir,
       o.OrderDate   AS SiparisTarihi,
       o.TotalAmount AS ToplamTutar
FROM   Customers AS c
INNER JOIN Orders AS o ON o.CustomerID = c.CustomerID
ORDER BY o.OrderDate;
GO

-- ---------------------------------------------------------------------
-- Soru 3 - Çoklu Birleştirme ve Detay Raporu
-- "Ahmet Yılmaz" isimli müşterinin aldığı ürünlerin adı, fiyatı, kategorisi.
-- (Customers -> Orders -> OrderDetails -> Products -> Categories)
-- ---------------------------------------------------------------------
SELECT c.FullName     AS MusteriAdi,
       o.OrderDate    AS SiparisTarihi,
       p.ProductName  AS UrunAdi,
       p.Price        AS Fiyat,
       od.Quantity    AS Adet,
       cat.CategoryName AS Kategori
FROM   Customers    AS c
INNER JOIN Orders       AS o   ON o.CustomerID  = c.CustomerID
INNER JOIN OrderDetails AS od  ON od.OrderID    = o.OrderID
INNER JOIN Products     AS p   ON p.ProductID   = od.ProductID
INNER JOIN Categories   AS cat ON cat.CategoryID = p.CategoryID
WHERE  c.FullName = N'Ahmet Yılmaz'
ORDER BY o.OrderDate;
GO

-- ---------------------------------------------------------------------
-- Soru 4 - Gruplama ve Aggregate Fonksiyonlar
-- Hangi kategoride toplam kaç ürün var?
-- LEFT JOIN: ürünü olmayan kategori de 0 ile listelenir.
-- ---------------------------------------------------------------------
SELECT cat.CategoryName   AS Kategori,
       COUNT(p.ProductID) AS UrunSayisi
FROM   Categories AS cat
LEFT JOIN Products AS p ON p.CategoryID = cat.CategoryID
GROUP BY cat.CategoryName
ORDER BY UrunSayisi DESC, cat.CategoryName;
GO

-- ---------------------------------------------------------------------
-- Soru 5 - Ciro Analizi (Zor)
-- Her müşterinin şirkete kazandırdığı toplam ciro, en çoktan en aza.
-- LEFT JOIN + ISNULL: hiç siparişi olmayan müşteri 0 ciro ile görünür.
-- ---------------------------------------------------------------------
SELECT c.FullName                        AS MusteriAdi,
       COUNT(o.OrderID)                  AS SiparisSayisi,
       ISNULL(SUM(o.TotalAmount), 0)     AS ToplamCiro
FROM   Customers AS c
LEFT JOIN Orders AS o ON o.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.FullName
ORDER BY ToplamCiro DESC;
GO

-- ---------------------------------------------------------------------
-- Soru 6 - Zaman Analizi
-- Bugünün tarihine göre siparişlerin üzerinden kaç gün geçtiği.
-- ---------------------------------------------------------------------
SELECT o.OrderID                             AS SiparisNo,
       c.FullName                            AS MusteriAdi,
       o.OrderDate                           AS SiparisTarihi,
       DATEDIFF(DAY, o.OrderDate, GETDATE()) AS GecenGun
FROM   Orders AS o
INNER JOIN Customers AS c ON c.CustomerID = o.CustomerID
ORDER BY GecenGun DESC;
GO


/* =====================================================================
   BÖLÜM 4: İLERİ SEVİYE VERİ TABANI NESNELERİ
   ===================================================================== */

-- ---------------------------------------------------------------------
-- 4.1 VIEW: vw_SiparisOzet
-- Müşteri Adı, Sipariş Tarihi, Ürün Adı ve Adet tek tablo gibi.
-- ---------------------------------------------------------------------
CREATE VIEW vw_SiparisOzet
AS
SELECT c.FullName    AS MusteriAdi,
       o.OrderDate   AS SiparisTarihi,
       p.ProductName AS UrunAdi,
       od.Quantity   AS Adet
FROM   Customers    AS c
INNER JOIN Orders       AS o  ON o.CustomerID = c.CustomerID
INNER JOIN OrderDetails AS od ON od.OrderID   = o.OrderID
INNER JOIN Products     AS p  ON p.ProductID  = od.ProductID;
GO

-- View'in kullanımı
SELECT *
FROM   vw_SiparisOzet
ORDER BY SiparisTarihi;
GO

-- ---------------------------------------------------------------------
-- 4.2 BACKUP: NovaStoreDB -> C:\Yedek\
-- Not: C:\Yedek klasörü önceden oluşturulmuş olmalı ve SQL Server
-- servis hesabının bu klasöre yazma izni bulunmalıdır.
-- ---------------------------------------------------------------------
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak'
WITH FORMAT,
     INIT,
     NAME = 'NovaStoreDB - Full Backup',
     STATS = 10;
GO

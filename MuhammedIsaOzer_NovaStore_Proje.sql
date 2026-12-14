-- NovaStore E-Ticaret Veri Yönetim Sistemi
-- Muhammed İsa Özer

-- Bölüm 1 veritabanı ve tablolar

-- 1.1 veritabanını oluşturma (varsa önce siliyor)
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

-- 1.2 tablolar
-- Categories
CREATE TABLE Categories
(
    CategoryID   INT IDENTITY(1,1) NOT NULL,
    CategoryName VARCHAR(50)       NOT NULL,
    CONSTRAINT PK_Categories PRIMARY KEY (CategoryID)
);
GO

-- Customers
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

-- Products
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

-- Orders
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

-- OrderDetails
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

-- Bölüm 2 veri girişi

-- Görev 1 kategoriler
INSERT INTO Categories (CategoryName) VALUES
(N'Elektronik'),
(N'Giyim'),
(N'Kitap'),
(N'Kozmetik'),
(N'Ev ve Yaşam');
GO

-- Görev 2 ürünler
INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES
(N'Akıllı Telefon',          24999.90,  15, 1),
(N'Kablosuz Kulaklık',        1899.00,  45, 1),
(N'Dizüstü Bilgisayar',      42999.00,   8, 1),
(N'Erkek Kot Pantolon',        899.90,  60, 2),
(N'Kadın Mont',               2499.00,  12, 2),
(N'Spor Ayakkabı',            1999.90,  30, 2),
(N'Suç ve Ceza',               149.90, 100, 3),
(N'Simyacı',                   119.50,  18, 3),
(N'Nemlendirici Krem',         349.90,  50, 4),
(N'Parfüm',                   1599.00,   9, 4),
(N'Kahve Makinesi',           3499.00,  14, 5),
(N'Nevresim Takımı',           799.90,  25, 5);
GO

-- Görev 3 müşteriler
INSERT INTO Customers (FullName, City, Email) VALUES
(N'Ahmet Yılmaz',  N'İstanbul',  'ahmet.yilmaz@example.com'),
(N'Ayşe Demir',    N'Ankara',    'ayse.demir@example.com'),
(N'Mehmet Kaya',   N'İzmir',     'mehmet.kaya@example.com'),
(N'Zeynep Çelik',  N'Bursa',     'zeynep.celik@example.com'),
(N'Can Öztürk',    N'Antalya',   'can.ozturk@example.com'),
(N'Elif Şahin',    N'Eskişehir', 'elif.sahin@example.com');
GO

-- Görev 4 siparişler (tutarları sonra hesaplıyorum)
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES
(1, '2026-09-05 10:15:00', 0),
(2, '2026-09-18 14:40:00', 0),
(3, '2026-10-02 09:05:00', 0),
(1, '2026-10-15 19:30:00', 0),
(4, '2026-10-28 11:20:00', 0),
(5, '2026-11-04 16:45:00', 0),
(2, '2026-11-12 13:10:00', 0),
(3, '2026-11-20 20:00:00', 0),
(4, '2026-12-01 08:50:00', 0),
(1, '2026-12-08 17:25:00', 0);

INSERT INTO Orders (CustomerID, TotalAmount) VALUES
(5, 0);
GO

-- Görev 4 sipariş detayları
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES
(1,  1, 1), (1,  2, 1),
(2,  5, 1), (2,  9, 2),
(3,  3, 1),
(4,  7, 2), (4,  8, 1),
(5, 10, 1), (5,  9, 1),
(6, 11, 1), (6, 12, 2),
(7,  6, 1), (7,  4, 2),
(8,  2, 2),
(9, 12, 1), (9,  7, 3),
(10, 11, 1),
(11,  8, 2);
GO

-- Görev 4 sipariş tutarlarını adet * fiyat ile güncelleme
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

-- Görev 1-4 kontrol
SELECT * FROM Categories;
SELECT * FROM Products;
SELECT * FROM Customers;
SELECT * FROM Orders;
SELECT * FROM OrderDetails;
GO

-- Bölüm 3 sorgular

-- Soru 1 stoğu 20den az olan ürünler
SELECT ProductName AS UrunAdi,
       Stock       AS Stok
FROM   Products
WHERE  Stock < 20
ORDER BY Stock DESC;
GO

-- Soru 2 müşteri ve sipariş tarihleri
SELECT c.FullName    AS MusteriAdi,
       c.City        AS Sehir,
       o.OrderDate   AS SiparisTarihi,
       o.TotalAmount AS ToplamTutar
FROM   Customers AS c
INNER JOIN Orders AS o ON o.CustomerID = c.CustomerID
ORDER BY o.OrderDate;
GO

-- Soru 3 Ahmet Yılmazın aldığı ürünler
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

-- Soru 4 kategorilere göre ürün sayısı
SELECT cat.CategoryName   AS Kategori,
       COUNT(p.ProductID) AS UrunSayisi
FROM   Categories AS cat
LEFT JOIN Products AS p ON p.CategoryID = cat.CategoryID
GROUP BY cat.CategoryName
ORDER BY UrunSayisi DESC, cat.CategoryName;
GO

-- Soru 5 müşterilerin toplam cirosu
SELECT c.FullName                        AS MusteriAdi,
       COUNT(o.OrderID)                  AS SiparisSayisi,
       ISNULL(SUM(o.TotalAmount), 0)     AS ToplamCiro
FROM   Customers AS c
LEFT JOIN Orders AS o ON o.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.FullName
ORDER BY ToplamCiro DESC;
GO

-- Soru 6 siparişten bu yana geçen gün
SELECT o.OrderID                             AS SiparisNo,
       c.FullName                            AS MusteriAdi,
       o.OrderDate                           AS SiparisTarihi,
       DATEDIFF(DAY, o.OrderDate, GETDATE()) AS GecenGun
FROM   Orders AS o
INNER JOIN Customers AS c ON c.CustomerID = o.CustomerID
ORDER BY GecenGun DESC;
GO

-- Bölüm 4 view ve yedek

-- 4.1 view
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

-- 4.1 view kontrol
SELECT *
FROM   vw_SiparisOzet
ORDER BY SiparisTarihi;
GO

-- 4.2 yedek alma
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak'
WITH FORMAT,
     INIT,
     NAME = 'NovaStoreDB - Full Backup',
     STATS = 10;
GO

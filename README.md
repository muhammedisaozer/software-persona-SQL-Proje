# NovaStore E-Ticaret Veri Yönetim Sistemi

Software Persona / TNC Group **Veri Tabanı ve SQL** eğitimi kapsamında hazırlanan proje.
"NovaStore" adlı bir e-ticaret sitesi için ürün, müşteri ve siparişlerin tutulduğu ilişkisel
bir veri tabanı tasarlanmış ve yönetim raporları T-SQL ile hazırlanmıştır.

**Hazırlayan:** Muhammed İsa Özer · **DBMS:** Microsoft SQL Server (T-SQL)

## Dosyalar

| Dosya | İçerik |
|---|---|
| [`MuhammedIsaOzer_NovaStore_Proje.sql`](MuhammedIsaOzer_NovaStore_Proje.sql) | Tüm adımlar tek script'te: tablo oluşturma, veri girişi, sorgular, view ve yedekleme |
| [`MuhammedIsaOzer_NovaStore_Proje.docx`](MuhammedIsaOzer_NovaStore_Proje.docx) | Rapor: kodlar, açıklamalar ve sorgu sonuçlarının ekran görüntüleri |
| [`MuhammedIsaOzer_NovaStore_Proje.png`](MuhammedIsaOzer_NovaStore_Proje.png) | Tabloların ilişkisel yapısı |

![Veri tabanı ilişki diyagramı](MuhammedIsaOzer_NovaStore_Proje.png)

## Veri Tabanı Yapısı

- **Categories** → **Products** (1–N, `CategoryID`)
- **Customers** → **Orders** (1–N, `CustomerID`)
- **Orders** → **OrderDetails** ← **Products** (Orders–Products arasındaki N–N ilişki ara tablo ile)

Kısıtlar: `IDENTITY(1,1)` birincil anahtarlar, `FOREIGN KEY`, `NOT NULL`, `UNIQUE (Email)`,
`DEFAULT 0 (Stock)`, `DEFAULT GETDATE() (OrderDate)`.

## İçerik

1. **DDL:** `NovaStoreDB` ve 5 tablo
2. **DML:** 5 kategori, 12 ürün, 6 müşteri, 11 sipariş ve 18 sipariş detayı. Sipariş tutarları detaylardan (adet × fiyat) hesaplanır.
3. **Sorgular:**
   1. Stoğu 20'den az ürünler (`WHERE`, `ORDER BY DESC`)
   2. Müşteri–sipariş listesi (`INNER JOIN`)
   3. Bir müşterinin aldığı ürünler ve kategorileri (5 tablolu `JOIN`)
   4. Kategori başına ürün sayısı (`LEFT JOIN`, `GROUP BY`, `COUNT`)
   5. Müşteri bazında toplam ciro (`SUM`, `GROUP BY`, `ORDER BY`)
   6. Siparişlerin üzerinden geçen gün (`DATEDIFF`, `GETDATE`)
4. **View:** `vw_SiparisOzet` · **Backup:** `BACKUP DATABASE ... TO DISK = 'C:\Yedek\NovaStoreDB.bak'`

## Çalıştırma

Script SQL Server Management Studio'da (veya herhangi bir SQL Server istemcisinde) baştan sona tek
seferde çalıştırılabilir; tekrar çalıştırıldığında veri tabanını silip yeniden kurar.
Yedekleme adımı için `C:\Yedek` klasörünün önceden oluşturulmuş olması gerekir.

Script ayrıca çevrim içi bir SQL Server 2022 ortamında test edilmiştir:
[dbfiddle.uk/8UOUW6Lb](https://dbfiddle.uk/8UOUW6Lb) (bu ortamda yedek, `C:\Yedek` yerine sunucunun
varsayılan yedek klasörüne alınmıştır).

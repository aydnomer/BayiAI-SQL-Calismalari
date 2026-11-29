/* =====================================================================
   BayiAI SQL Çalışmaları · 1. GÜN (24 Kasım, Salı)
   Konu: SELECT, WHERE, ORDER BY, TOP, DISTINCT, LIKE, NULL
   PDF: SQL 0 + SQL 1 · Cevaplar: Ek C, Gün 1
   Nasıl: Her sorunun altındaki boşluğa sorguyu kendin yaz, F5 ile dene.
          Bitince dosyayı kaydet ve GitHub'a yükle.
   HATIRLATMA: Tablo/kolon adlarında Türkçe karakter YOK (Urun, StokMiktari).
               Türkçe metinlerin başına N koy: N'İç Anadolu'       
   ===================================================================== */
USE BayiAI;
GO

-- 0) HAZIRLIK (bir kez): 03_pratik_veri.sql dosyasını çalıştırdın mı?
--    Kontrol: aşağıdaki sorgu 8 dönmeli. 0 dönerse önce o dosyayı çalıştır.
SELECT COUNT(*) AS SiparisSayisi FROM Siparis;


-- 1) Tüm bölgeleri listele.

select *from Bolge;

-- 2) Ürünlerin kodunu, adını ve liste fiyatını en pahalıdan en ucuza sırala.
select UrunKodu, Ad, ListeFiyati
from Urun order by ListeFiyati
desc; 


-- 3) Her ürünün adını, liste fiyatını ve KDV dahil fiyatını KdvDahilFiyat adıyla göster.
select Ad, ListeFiyati, ListeFiyati * (1+KdvOrani/100) as KdvDahilFiyat
from Urun

-- 4) Stok miktarı kritik stoğun altında olan ürünleri bul.
select Ad, StokMiktari, kritikStok
from Urun where StokMiktari < KritikStok;

-- 5) İskonto oranı 10 ile 15 arasında (ikisi dahil) olan bayileri listele.
select BayiKodu, Unvan, IskontoOrani
from Bayi where IskontoOrani between 10 and 15;

-- 6) Unvanında "Gıda" geçen bayileri bul.
select BayiKodu, Unvan
from Bayi
where Unvan like N'%Gıda%';
-- 7) E-posta adresi girilmemiş bayilerin kodunu ve unvanını listele. (= NULL değil!)
select BayiKodu, Unvan from Bayi
where Eposta is null ;

-- 8) Durumu 1 (Beklemede) veya 2 (Onaylandı) olan siparişleri en yeniden eskiye sırala. IN kullan.
select SiparisNo, SiparisTarihi, Durum
from Siparis where Durum in (1,2)
order by SiparisTarihi desc;

-- 9) Ekim 2026'da verilen siparişler. (BETWEEN tuzağına düşme: >= ve < kullan)
select SiparisNo, SiparisTarihi 
from Siparis
where SiparisTarihi>='2026-10-01' and SiparisTarihi< '2026-11-01';
-- 10) En pahalı 3 ürün.
select top 3 Ad,ListeFiyati
from Urun
order by ListeFiyati desc;

-- 11) Kullanicilar: aktif kullanıcıların ad soyadını ve kullanıcı adını, ada göre A→Z sırala.
select AdSoyad, KullaniciAdi,AktifMi
from Kullanici
where AktifMi=1
order by AdSoyad;

-- 12) Kullanicilar: Rol'ü 2 (Satış) veya 4 (Muhasebe) olanlar.

select AdSoyad, Rol
from Kullanici
Where Rol in (2,4);
-- 13) Kullanicilar: hiç giriş yapmamış olanlar (SonGirisTarihi boş olanlar).
select AdSoyad, KullaniciAdi
from Kullanici
where SonGirisTarihi is null ;

-- 14) NumaraSerisi tablosunun tamamını listele. Kaç belge türü var, önekleri ne?
select * from NumaraSerisi;

-- 15) NumaraSerisi: Kod'u 'SIP' veya 'FTR' olan satırların Onek ve SonNumara kolonları.
select Kod, Onek, SonNumara
from NumaraSerisi
where Kod in ('SIP','FTR');

-- BONUS) Siparişleri tarih sırasıyla 3'erli sayfalara böl, 3. sayfayı getir (OFFSET/FETCH).
select SiparisNo, SiparisTarihi
from Siparis
order by SiparisTarihi OFFSET 6
rows fetch next 3 rows only;

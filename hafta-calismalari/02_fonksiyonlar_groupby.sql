/* =====================================================================
   BayiAI SQL Çalışmaları · 2. GÜN (25 Kasım, Çarşamba)
   Konu: Metin/tarih/sayı fonksiyonları, CASE, COUNT/SUM/AVG, GROUP BY, HAVING
   PDF: SQL 2 · Cevaplar: Ek C, Gün 2
   Kural: SELECT'te aggregate (SUM, COUNT...) olmayan her kolon GROUP BY'da olmalı.
          WHERE satırları, HAVING grupları süzer.
   ===================================================================== */
USE BayiAI;
GO

-- 1) Kaç ürün var, toplam stok kaç koli, toplam stok değeri (StokMiktari * ListeFiyati)? Tek sorgu.
select count(*) as UrunSayisi,
sum(StokMiktari) as ToplamStok,
sum(StokMiktari*ListeFiyati) as StokDegeri
from Urun;
-- 2) Ürünlerin ortalama (2 haneye yuvarlanmış), en düşük ve en yüksek liste fiyatı.
select round(avg(ListeFiyati),2) as Ortalama,
min(ListeFiyati) as EnDüşük,
max(ListeFiyati) as EnYüksek
From Urun;

-- 3) Durum bazında sipariş sayısı ve toplam tutar; durumu CASE ile adıyla göster
--    (1 Beklemede, 2 Onaylandı, 3 Sevk Edildi, 4 Teslim Edildi, 5 İptal).
select case Durum
when 1 then N'Beklemede'
when 2 then N'Onayladı'
when 3 then N'Sevk Edildi'
when 4 then N'Teslim Edildi'
when 5 then N'İptal'
end as DurumAdi,
count(*) as SiparisSayisi,
sum(GenelToplam) as ToplamTutar
from Siparis
group by Durum;
-- 4) Her bayinin (BayiId) iptal hariç toplam sipariş tutarı, büyükten küçüğe.
select BayiId,
sum(GenelToplam) as Ciro
from Siparis
where Durum <> 5
group by BayiId
order by Ciro desc;

-- 5) İptal hariç cirosu 20.000 TL'yi geçen bayiler (HAVING).
select BayiId,
       sum(GenelToplam) as Ciro
from Siparis
where Durum <> 5
group by BayiId
having sum(GenelToplam) > 20000;

-- 6) Ay ay sipariş sayısı ve ciro (yıl ve ay ayrı kolon).
select year(SiparisTarihi) as Yil,
       month(SiparisTarihi) as Ay,
       count(*) as SiparisSayisi,
       sum(GenelToplam) as Ciro
from Siparis
where Durum <> 5
group by year(SiparisTarihi), month(SiparisTarihi)
order by Yil, Ay;

-- 7) Ürünleri "Tükendi / Kritik / Yeterli" diye sınıflandır (CASE).
select Ad,
       StokMiktari,
       KritikStok,
       case
           when StokMiktari = 0 then N'Tükendi'
           when StokMiktari < KritikStok then N'Kritik'
           else N'Yeterli'
       end as StokDurumu
from Urun;

-- 8) Bayilerin unvanını BÜYÜK harfle, bayi numarasını (B-0004 → 4, sayı) ve telefon alan kodunu göster.
select upper(Unvan) as UnvanBuyuk,
       cast(right(BayiKodu, 4) as int) as BayiNo,
       left(Telefon, 4) as AlanKodu
from Bayi;

-- 9) Her fatura için vadeye kalan gün; vadesi geçenlere "Gecikmiş", diğerlerine "Normal".
select FaturaNo,
       VadeTarihi,
       datediff(day, getdate(), VadeTarihi) as KalanGun,
       case
           when VadeTarihi < getdate() then N'Gecikmiş'
           else N'Normal'
       end as Durum
from Fatura;

-- 10) Kullanicilar: Rol'e göre kaç kullanıcı var? Rol numarası yerine adını yaz
--     (1 Admin, 2 Satış, 3 Depo, 4 Muhasebe).
select case Rol
           when 1 then N'Admin'
           when 2 then N'Satış'
           when 3 then N'Depo'
           when 4 then N'Muhasebe'
       end as RolAdi,
       count(*) as KullaniciSayisi
from Kullanici
group by Rol;

-- 11) Kullanicilar: KullaniciAdi'nın uzunluğu ve AdSoyad'ın ilk kelimesi (ipucu: LEFT + CHARINDEX).
select KullaniciAdi,
       len(KullaniciAdi) as Uzunluk,
       left(AdSoyad, charindex(' ', AdSoyad) - 1) as IlkKelime
from Kullanici;

-- 12) NumaraSerisi: bir sonraki belge numarasının nasıl görüneceğini SQL ile üret.
--     Örn. Onek 'FTR', Yil 2026, SonNumara 0, Uzunluk 6 → 'FTR2026000001'
--     İpucu: CONCAT(Onek, Yil, RIGHT(REPLICATE('0', Uzunluk) + CAST(SonNumara + 1 AS VARCHAR(10)), Uzunluk))
select Kod,
       concat(Onek,
              Yil,
              right(replicate('0', Uzunluk) + cast(SonNumara + 1 as varchar(10)), Uzunluk)
       ) as SonrakiNumara
from NumaraSerisi;

-- BONUS) KategoriId'ye göre: ürün sayısı ve stok değeri; sadece stok değeri 50.000'den büyük olanlar.
select KategoriId,
       count(*) as UrunSayisi,
       sum(StokMiktari * ListeFiyati) as StokDegeri
from Urun
group by KategoriId
having sum(StokMiktari * ListeFiyati) > 50000;

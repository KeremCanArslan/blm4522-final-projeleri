-- Proje 5 - ETL: Veri Kalitesi Raporu
-- Temizleme oncesi/sonrasi metrikler ve temiz verinin kalite gostergeleri.
\c etl_db

\echo '==================== VERI KALITESI RAPORU ===================='

\echo ''
\echo '--- 1) GENEL OZET (oncesi / sonrasi) ---'
SELECT 'Ham kayit (staging)'        AS metrik, count(*)::text AS deger FROM staging_musteriler
UNION ALL
SELECT 'Temiz kayit (yuklenen)',     count(*)::text FROM temiz_musteriler
UNION ALL
SELECT 'Reddedilen (bos ad)',        count(*)::text FROM etl_red_kayitlar
UNION ALL
SELECT 'Silinen yinelenen (duplicate)',
       ( (SELECT count(*) FROM staging_musteriler)
       - (SELECT count(*) FROM temiz_musteriler)
       - (SELECT count(*) FROM etl_red_kayitlar) )::text;

\echo ''
\echo '--- 2) TEMIZ VERIDEKI EKSIK/STANDART DISI ALANLAR ---'
SELECT 'Eksik e-posta (gecersiz -> NULL)' AS gosterge, count(*)::text AS adet
       FROM temiz_musteriler WHERE email IS NULL
UNION ALL
SELECT 'Eksik telefon (gecersiz -> NULL)', count(*)::text
       FROM temiz_musteriler WHERE telefon IS NULL
UNION ALL
SELECT 'Sehri bilinmeyen', count(*)::text
       FROM temiz_musteriler WHERE sehir = 'Bilinmiyor'
UNION ALL
SELECT 'Tarihi gecersiz (-> NULL)', count(*)::text
       FROM temiz_musteriler WHERE kayit_tarihi IS NULL
UNION ALL
SELECT 'Harcamasi 0 (negatif/hatali -> 0)', count(*)::text
       FROM temiz_musteriler WHERE harcama = 0;

\echo ''
\echo '--- 3) SEHIRE GORE DAGILIM (standartlastirma sonrasi) ---'
SELECT sehir, count(*) AS musteri_sayisi, round(sum(harcama), 2) AS toplam_harcama
FROM temiz_musteriler
GROUP BY sehir
ORDER BY musteri_sayisi DESC, sehir;

\echo ''
\echo '--- 4) OZET ISTATISTIKLER ---'
SELECT count(*)                AS musteri,
       round(avg(harcama), 2)  AS ort_harcama,
       round(sum(harcama), 2)  AS toplam_harcama,
       min(kayit_tarihi)       AS ilk_kayit,
       max(kayit_tarihi)       AS son_kayit
FROM temiz_musteriler;

-- Proje 5 - ETL: Transform (donustur/temizle) ve Load (yukle)
-- Once guvenli donusum fonksiyonlari, sonra hedef tablolar, en son ETL boru hatti.
\c etl_db

-- ============================================================
-- 1) YARDIMCI FONKSIYONLAR (hatali veride cokmek yerine NULL doner)
-- ============================================================

-- Karisik tarih formatlarini guvenle DATE'e cevirir, gecersizse NULL
CREATE OR REPLACE FUNCTION guvenli_tarih(t TEXT) RETURNS DATE AS $$
BEGIN
    IF t IS NULL OR btrim(t) = '' THEN RETURN NULL; END IF;
    RETURN replace(replace(btrim(t), '.', '-'), '/', '-')::date;
EXCEPTION WHEN others THEN
    RETURN NULL;   -- ornegin 2025-02-30 gibi gecersiz tarih
END;
$$ LANGUAGE plpgsql;

-- Virgullu/hatali sayilari guvenle NUMERIC'e cevirir, gecersizse NULL
CREATE OR REPLACE FUNCTION guvenli_sayi(t TEXT) RETURNS NUMERIC AS $$
BEGIN
    IF t IS NULL OR btrim(t) = '' THEN RETURN NULL; END IF;
    RETURN replace(btrim(t), ',', '.')::numeric;
EXCEPTION WHEN others THEN
    RETURN NULL;   -- ornegin 'abc'
END;
$$ LANGUAGE plpgsql;

-- Telefonu rakama indirger, 11 haneli 0xxx... formatina getirir, gecersizse NULL
CREATE OR REPLACE FUNCTION temiz_telefon(t TEXT) RETURNS TEXT AS $$
DECLARE d TEXT;
BEGIN
    d := regexp_replace(coalesce(t, ''), '\D', '', 'g');   -- sadece rakamlar
    IF length(d) = 10 THEN d := '0' || d; END IF;          -- basina 0 ekle
    IF length(d) = 11 AND left(d, 1) = '0' THEN RETURN d; END IF;
    RETURN NULL;                                           -- gecersiz numara
END;
$$ LANGUAGE plpgsql;

-- ============================================================
-- 2) HEDEF TABLOLAR
-- ============================================================
DROP TABLE IF EXISTS temiz_musteriler;
CREATE TABLE temiz_musteriler (
    musteri_id   SERIAL PRIMARY KEY,
    ad_soyad     VARCHAR(80) NOT NULL,
    email        VARCHAR(120),
    telefon      VARCHAR(15),
    sehir        VARCHAR(40),
    kayit_tarihi DATE,
    harcama      NUMERIC(12,2) DEFAULT 0,
    kaynak_satir INT
);

DROP TABLE IF EXISTS etl_red_kayitlar;
CREATE TABLE etl_red_kayitlar (
    satir_no     INT,
    ham_ad_soyad TEXT,
    sebep        TEXT
);

-- ============================================================
-- 3) TRANSFORM: her satiri temizle, gecici ara tabloya yaz
-- ============================================================
DROP TABLE IF EXISTS _temiz_ara;
CREATE TEMP TABLE _temiz_ara AS
WITH d1 AS (
    SELECT
        satir_no,
        ad_soyad AS ham_ad,
        NULLIF(initcap(regexp_replace(btrim(ad_soyad), '\s+', ' ', 'g')), '') AS ad,
        CASE WHEN lower(btrim(email)) ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'
             THEN lower(btrim(email)) ELSE NULL END AS email,
        temiz_telefon(telefon) AS tel,
        lower(translate(btrim(coalesce(sehir, '')),
              'İıÇĞÖŞÜçğöşü', 'IiCGOSUcgosu')) AS sehir_norm,
        guvenli_tarih(kayit_tarihi) AS tarih,
        CASE WHEN guvenli_sayi(harcama) IS NULL OR guvenli_sayi(harcama) < 0
             THEN 0 ELSE guvenli_sayi(harcama) END AS harcama
    FROM staging_musteriler
)
SELECT d1.satir_no, d1.ham_ad, d1.ad, d1.email, d1.tel,
       COALESCE(s.standart, NULLIF(initcap(d1.sehir_norm), ''), 'Bilinmiyor') AS sehir,
       d1.tarih, d1.harcama
FROM d1
LEFT JOIN sehir_sozluk s ON s.ham_kod = d1.sehir_norm;

-- ============================================================
-- 4) RED: ad-soyadi bos/gecersiz olan kayitlar reddedilir
-- ============================================================
INSERT INTO etl_red_kayitlar (satir_no, ham_ad_soyad, sebep)
SELECT satir_no, ham_ad, 'Ad-soyad bos veya gecersiz'
FROM _temiz_ara
WHERE ad IS NULL;

-- ============================================================
-- 5) LOAD: gecerli kayitlari TEKILLESTIREREK hedefe yukle
--    Ayni kisi (ad + telefon) birden fazla satirda ise, e-postasi
--    gecerli olani (yoksa ilk goruleni) tutariz.
-- ============================================================
INSERT INTO temiz_musteriler (ad_soyad, email, telefon, sehir, kayit_tarihi, harcama, kaynak_satir)
SELECT ad, email, tel, sehir, tarih, harcama, satir_no
FROM (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY ad, tel
               ORDER BY (email IS NOT NULL) DESC, satir_no
           ) AS rn
    FROM _temiz_ara
    WHERE ad IS NOT NULL
) q
WHERE rn = 1;

-- ============================================================
-- 6) Sonuclari goster
-- ============================================================
\echo '--- TEMIZLENMIS MUSTERILER ---'
SELECT musteri_id, ad_soyad, email, telefon, sehir, kayit_tarihi, harcama
FROM temiz_musteriler ORDER BY musteri_id;

\echo '--- REDDEDILEN KAYITLAR ---'
SELECT * FROM etl_red_kayitlar;

-- Proje 2 - Yedekleme ve Felaketten Kurtarma
-- finans_yedek_db: subeler, hesaplar ve islemler tablolari + ornek veri

CREATE DATABASE finans_yedek_db;
\c finans_yedek_db;

CREATE TABLE subeler (
    sube_id   SERIAL PRIMARY KEY,
    sube_adi  VARCHAR(50) NOT NULL,
    sehir     VARCHAR(30) NOT NULL
);

CREATE TABLE hesaplar (
    hesap_id      SERIAL PRIMARY KEY,
    hesap_no      VARCHAR(20) UNIQUE NOT NULL,
    musteri_adi   VARCHAR(60) NOT NULL,
    sube_id       INT REFERENCES subeler(sube_id),
    bakiye        DECIMAL(15,2) DEFAULT 0,
    para_birimi   VARCHAR(3) DEFAULT 'TRY',
    acilis_tarihi DATE DEFAULT CURRENT_DATE
);

CREATE TABLE islemler (
    islem_id     SERIAL PRIMARY KEY,
    hesap_id     INT REFERENCES hesaplar(hesap_id),
    islem_tarihi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    tutar        DECIMAL(15,2) NOT NULL,
    islem_tipi   VARCHAR(20),
    aciklama     VARCHAR(100)
);

-- Subeler
INSERT INTO subeler (sube_adi, sehir) VALUES
    ('Kizilay Subesi', 'Ankara'),
    ('Kadikoy Subesi', 'Istanbul'),
    ('Konak Subesi', 'Izmir'),
    ('Nilufer Subesi', 'Bursa'),
    ('Merkez Sube', 'Ankara');

-- 2000 hesap
INSERT INTO hesaplar (hesap_no, musteri_adi, sube_id, bakiye)
SELECT
    'TR' || LPAD(g::text, 16, '0'),
    'Musteri ' || g,
    (random() * 4 + 1)::int,
    (random() * 100000)::decimal(15,2)
FROM generate_series(1, 2000) AS g;

-- 50000 islem
INSERT INTO islemler (hesap_id, islem_tarihi, tutar, islem_tipi, aciklama)
SELECT
    (random() * 1999 + 1)::int,
    NOW() - (random() * (interval '180 days')),
    (random() * 20000)::decimal(15,2),
    CASE WHEN random() < 0.5 THEN 'Para Yatirma' ELSE 'Para Cekme' END,
    'Otomatik uretilen islem'
FROM generate_series(1, 50000);

-- Kayit sayilari (yedek oncesi referans)
SELECT 'subeler' AS tablo, count(*) FROM subeler
UNION ALL SELECT 'hesaplar', count(*) FROM hesaplar
UNION ALL SELECT 'islemler', count(*) FROM islemler;

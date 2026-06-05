-- Proje 5 - ETL: Kaynak (ham/kirli) veri
-- Gercek hayatta CSV'den gelmis gibi: tum kolonlar TEXT, veri "kirli".
-- Bilincli olarak su sorunlar var: bosluklar, tutarsiz buyuk/kucuk harf,
-- gecersiz e-posta, farkli telefon formatlari, gecersiz tarih, negatif/hatali
-- tutar, NULL degerler, sehir kisaltmalari ve YINELENEN (duplicate) kayitlar.

CREATE DATABASE etl_db;
\c etl_db;

CREATE TABLE staging_musteriler (
    satir_no     SERIAL PRIMARY KEY,
    ad_soyad     TEXT,
    email        TEXT,
    telefon      TEXT,
    sehir        TEXT,
    kayit_tarihi TEXT,
    harcama      TEXT
);

INSERT INTO staging_musteriler (ad_soyad, email, telefon, sehir, kayit_tarihi, harcama) VALUES
('  ahmet yilmaz ', 'AHMET@MAIL.COM',      '0532 111 22 33',    'istanbul', '2025-01-15', '1500.50'),
('AHMET YILMAZ',    'ahmet@mail.com',      '05321112233',       'ISTANBUL', '15.01.2025', '1500,50'),
('Ayse  Kaya',      'ayse.kaya@mail',      '532-444-5566',      'ankara',   '2025/02/20', '2300'),
('ayse kaya',       'ayse.kaya@mail.com',  '0532 444 55 66',    'Ankara',   '2025-02-21', '2300.00'),
('mehmet   demir',  '',                    '0(533) 777 88 99',  'ANKARA',   '2025-02-30', '-50'),
('Fatma Sahin',     'fatma@mail.com',      '0533 000 11 22',    'izmir',    '2025-03-01', '900.00'),
('   ',             'bos@mail.com',        '500',               'Bursa',    '2025-03-05', 'abc'),
('Ali Veli',        'ali@mail.com',        '0535 123 45 67',    'ist',      '2025-03-10', '4500.75'),
('Zeynep Ak',       NULL,                  '0536 222 33 44',    NULL,       '2025-04-01', '0'),
('Can Oz',          'can@mail.com',        '0537 888 99 00',    'izmir',    '2025-04-12', '12000.00'),
('Ali Veli',        'ali@mail.com',        '05351234567',       'Istanbul', '2025-03-10', '4500.75'),
('Elif Yildiz',     'elif@mail.com',       '0538 121 21 21',    'Antalya',  '2025-05-01', '755.20');

-- Sehir standartlastirma sozlugu (ham kod -> standart ad)
CREATE TABLE sehir_sozluk (
    ham_kod  TEXT PRIMARY KEY,
    standart TEXT NOT NULL
);
INSERT INTO sehir_sozluk (ham_kod, standart) VALUES
('istanbul', 'Istanbul'), ('ist', 'Istanbul'),
('ankara', 'Ankara'),
('izmir', 'Izmir'),
('bursa', 'Bursa'),
('antalya', 'Antalya');

SELECT 'Ham kayit sayisi:' AS bilgi, count(*) FROM staging_musteriler;

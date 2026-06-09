# BLM4522 Final Projeleri

Ankara Universitesi - Bilgisayar Muhendisligi
Ag Tabanli Paralel Dagitim Sistemleri (BLM4522)

Ogrenci: Kerem Can Arslan
Numara: 19291092
Danisman: Ogr. Gor. Enver BAGCI
Platform: PostgreSQL 16

## Video Linkleri

Proje 2: https://youtu.be/84x5exAyHHo
Proje 4: https://www.youtube.com/watch?v=5lANkfSdW3s
Proje 5: https://www.youtube.com/watch?v=WkMynsFM13Y

## Icerik

Proje 2 - Veritabani Yedekleme ve Felaketten Kurtarma
Mantiksal (pg_dump) ve fiziksel (pg_basebackup) yedekleme, otomatik yedek + retention,
yanlislikla silinen tablonun yedekten kurtarilmasi ve test-restore ile yedek dogrulama.

Proje 4 - Veritabani Yuk Dengeleme ve Dagitik Yapilar
Akis tabanli (streaming) replikasyon ile ana/yedek sunucu mimarisi, canli veri cogaltimi,
salt-okunur yedekle okuma yuku dagitimi ve ana sunucu coktugunde failover (devralma).

Proje 5 - Veri Temizleme ve ETL Surecleri
Kirli kaynak veriden staging tablosu, guvenli donusum fonksiyonlari, alan bazli temizleme,
sehir standartlastirma, tekrar eden kayitlarin ayiklanmasi ve veri kalitesi raporu (ETL).

## Kurulum ve Calistirma

Proje 2:
    cd proje2
    psql -d postgres -f sql/01_schema.sql
    bash scripts/02_yedek_al.sh
    bash scripts/05_fiziksel_yedek.sh
    bash scripts/03_felaket_kurtarma.sh
    bash scripts/04_yedek_dogrula.sh

Proje 4:
    cd proje4
    bash scripts/01_ana_sunucu_kur.sh
    bash scripts/02_yedek_sunucu_kur.sh
    bash scripts/03_replikasyon_test.sh
    bash scripts/04_failover.sh
    bash scripts/09_temizlik.sh

Proje 5:
    cd proje5
    psql -d postgres -f sql/01_kaynak_veri.sql
    psql -d postgres -f sql/02_temizleme.sql
    psql -d postgres -f sql/03_kalite_raporu.sql

## Yapi

    proje2/   - yedekleme ve felaketten kurtarma (sql, scripts, screenshots)
    proje4/   - yuk dengeleme / replikasyon (scripts, screenshots)
    proje5/   - veri temizleme ve ETL (sql, screenshots)
    docs/     - proje raporlari (PDF)

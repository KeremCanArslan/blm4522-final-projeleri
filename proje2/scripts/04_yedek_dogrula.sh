#!/bin/bash
# Proje 2 - Yedek dogrulama (test restore)
# Yedek bozuk mu? Gecici bir veritabanina geri yukleyip kayit sayilarini karsilastirir.
# Kullanim: bash 04_yedek_dogrula.sh

DB="finans_yedek_db"
TEST_DB="finans_yedek_test_db"
YEDEK_DIR="$HOME/Desktop/blm4522-final-projeleri/proje2/yedekler"
SON_YEDEK=$(ls -1t "$YEDEK_DIR"/${DB}_*.dump 2>/dev/null | head -1)

echo "==> Dogrulanacak yedek: $(basename "$SON_YEDEK")"

echo "==> Gecici test veritabani olusturuluyor: $TEST_DB"
dropdb --if-exists "$TEST_DB"
createdb "$TEST_DB"

echo "==> Yedek test veritabanina geri yukleniyor..."
pg_restore -d "$TEST_DB" "$SON_YEDEK"

echo ""
echo "==> KARSILASTIRMA (orijinal vs yedekten geri yuklenen):"
for T in subeler hesaplar islemler; do
    ORJ=$(psql -d "$DB" -t -A -c "SELECT count(*) FROM $T;")
    YDK=$(psql -d "$TEST_DB" -t -A -c "SELECT count(*) FROM $T;")
    if [ "$ORJ" = "$YDK" ]; then DURUM="OK"; else DURUM="FARKLI!"; fi
    printf "  %-10s orijinal=%-8s yedek=%-8s  -> %s\n" "$T" "$ORJ" "$YDK" "$DURUM"
done

echo ""
echo "==> Test veritabani temizleniyor..."
dropdb "$TEST_DB"
echo "DOGRULAMA TAMAMLANDI."

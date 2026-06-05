#!/bin/bash
# Proje 2 - Felaketten kurtarma senaryosu
# Senaryo: islemler tablosu yanlislikla silinir, en son yedekten geri getirilir.
# Kullanim: bash 03_felaket_kurtarma.sh

DB="finans_yedek_db"
YEDEK_DIR="$HOME/Desktop/blm4522-final-projeleri/proje2/yedekler"
SON_YEDEK=$(ls -1t "$YEDEK_DIR"/${DB}_*.dump 2>/dev/null | head -1)

if [ -z "$SON_YEDEK" ]; then
    echo "HATA: Once 02_yedek_al.sh ile yedek almalisin."
    exit 1
fi

echo "==> Felaket oncesi islem sayisi:"
psql -d "$DB" -t -c "SELECT count(*) AS islem_sayisi FROM islemler;"

echo ""
echo ">>> FELAKET! islemler tablosu yanlislikla siliniyor..."
psql -d "$DB" -c "DROP TABLE islemler CASCADE;"

echo "==> Silindikten sonra tablolar (islemler yok):"
psql -d "$DB" -c "\dt"

echo ""
echo ">>> KURTARMA: en son yedekten sadece islemler tablosu geri yukleniyor"
echo "    Yedek: $(basename "$SON_YEDEK")"
pg_restore -d "$DB" --table=islemler "$SON_YEDEK"

echo ""
echo "==> Kurtarma sonrasi islem sayisi (geri geldi mi?):"
psql -d "$DB" -t -c "SELECT count(*) AS islem_sayisi FROM islemler;"
echo "KURTARMA TAMAMLANDI."

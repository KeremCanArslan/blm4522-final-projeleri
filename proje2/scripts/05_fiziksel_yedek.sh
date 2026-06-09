#!/bin/bash
# Proje 2 - Fiziksel (physical) tam yedek - pg_basebackup
# Mantiksal yedekten farki: tum cluster'in birebir kopyasini (data dizini) alir.
# Bu yedek + WAL arsivi = Point-in-Time Recovery (PITR) temelidir.
# Kullanim: bash 05_fiziksel_yedek.sh

YEDEK_DIR="$HOME/Desktop/blm4522-final-projeleri/proje2/yedekler"
TARIH=$(date +%Y%m%d_%H%M%S)
HEDEF="$YEDEK_DIR/fiziksel_${TARIH}"

mkdir -p "$HEDEF"

echo "==> Fiziksel tam yedek aliniyor (tum cluster, tar + gzip)..."
pg_basebackup -D "$HEDEF" -Ft -z -P -X stream -c fast

echo ""
echo "==> Olusan fiziksel yedek dosyalari:"
ls -lh "$HEDEF"
echo ""
echo "Aciklama:"
echo "  base.tar.gz       -> veritabani dosyalarinin tam kopyasi"
echo "  pg_wal.tar.gz     -> yedek aninda gereken WAL (islem gunlugu) kayitlari"
echo "  backup_manifest   -> dogrulama icin dosya listesi + saglama (checksum)"
echo ""
echo "FIZIKSEL YEDEK TAMAMLANDI: $HEDEF"

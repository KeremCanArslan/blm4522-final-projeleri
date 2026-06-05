#!/bin/bash
# Proje 2 - Otomatik mantiksal yedekleme + retention (eski yedekleri temizleme)
# Kullanim: bash 02_yedek_al.sh
set -e

DB="finans_yedek_db"
YEDEK_DIR="$HOME/Desktop/blm4522-final-projeleri/proje2/yedekler"
TARIH=$(date +%Y%m%d_%H%M%S)
DOSYA="$YEDEK_DIR/${DB}_${TARIH}.dump"
SAKLANACAK=5   # son 5 yedek tutulur, gerisi silinir

mkdir -p "$YEDEK_DIR"

echo "==> [1/4] Mantiksal yedek aliniyor (custom format, sikistirilmis)..."
pg_dump -Fc -d "$DB" -f "$DOSYA"

echo "==> [2/4] Yedek dosyasi olusturuldu:"
ls -lh "$DOSYA"

echo "==> [3/4] Yedek icerigi (icindeki nesneler):"
pg_restore -l "$DOSYA" | grep -E "TABLE DATA|TABLE " | head

echo "==> [4/4] Retention: en yeni $SAKLANACAK yedek disindakiler siliniyor..."
ls -1t "$YEDEK_DIR"/${DB}_*.dump 2>/dev/null | tail -n +$((SAKLANACAK + 1)) | xargs -r rm -v

echo ""
echo "TAMAMLANDI. Mevcut yedekler:"
ls -1t "$YEDEK_DIR"/${DB}_*.dump

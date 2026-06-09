#!/bin/bash
# Proje 4 - Yedek (standby) sunucu kurulumu
# Ana sunucudan canli kopya alir ve salt-okunur standby olarak baslatir (port 5434).
set -e

BASE="$HOME/blm4522_repl_demo"
STANDBY="$BASE/standby"
PPORT=5433   # ana sunucu
SPORT=5434   # yedek sunucu

echo "==> [0] Onceki standby temizleniyor..."
pg_ctl -D "$STANDBY" stop -m immediate 2>/dev/null || true
rm -rf "$STANDBY"

echo "==> [1] Ana sunucudan taban yedek aliniyor (pg_basebackup)..."
pg_basebackup -h 127.0.0.1 -p $PPORT -U replikator -D "$STANDBY" -Fp -Xs -P -R -c fast

echo "==> [2] Standby portu $SPORT ayarlaniyor..."
# pg_basebackup -R zaten standby.signal ve primary_conninfo olusturdu
cat >> "$STANDBY/postgresql.conf" <<EOF

# --- Standby ayarlari ---
port = $SPORT
hot_standby = on
EOF

echo "==> [3] Yedek sunucu baslatiliyor (port $SPORT)..."
pg_ctl -D "$STANDBY" -l "$BASE/standby.log" start
sleep 2

echo ""
echo "YEDEK SUNUCU HAZIR (port $SPORT)."
echo "Salt-okunur (recovery) modda mi? (t = evet):"
psql -p $SPORT -d postgres -t -c "SELECT pg_is_in_recovery();"

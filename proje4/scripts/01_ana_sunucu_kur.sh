#!/bin/bash
# Proje 4 - Ana (primary) sunucu kurulumu
# Ana makinedeki 5432 portundaki cluster'a DOKUNMAZ; yeni bir cluster kurar (port 5433).
set -e

BASE="$HOME/blm4522_repl_demo"
PRIMARY="$BASE/primary"
PORT=5433

echo "==> [0] Onceki demo varsa temizleniyor..."
pg_ctl -D "$PRIMARY" stop -m immediate 2>/dev/null || true
rm -rf "$PRIMARY"; mkdir -p "$PRIMARY"

echo "==> [1] Ana sunucu initdb ile olusturuluyor (auth=trust)..."
initdb -D "$PRIMARY" -A trust -U "$USER" >/dev/null

echo "==> [2] Replikasyon ayarlari yaziliyor (port, wal_level, wal_senders)..."
cat >> "$PRIMARY/postgresql.conf" <<EOF

# --- Proje 4 replikasyon ayarlari ---
port = $PORT
listen_addresses = 'localhost'
wal_level = replica
max_wal_senders = 5
wal_keep_size = 128MB
hot_standby = on
EOF

echo "==> [3] Ana sunucu baslatiliyor (port $PORT)..."
pg_ctl -D "$PRIMARY" -l "$BASE/primary.log" start
sleep 2

echo "==> [4] Replikasyon kullanicisi ve ornek magaza veritabani olusturuluyor..."
psql -p $PORT -d postgres -q -c "CREATE ROLE replikator WITH REPLICATION LOGIN;"
psql -p $PORT -d postgres -q -c "CREATE DATABASE magaza_db;"
psql -p $PORT -d magaza_db -q <<SQL
CREATE TABLE urunler (
    urun_id  SERIAL PRIMARY KEY,
    urun_adi VARCHAR(60),
    fiyat    DECIMAL(10,2),
    stok     INT,
    eklenme  TIMESTAMP DEFAULT now()
);
INSERT INTO urunler (urun_adi, fiyat, stok)
SELECT 'Urun ' || g, (random()*1000)::decimal(10,2), (random()*100)::int
FROM generate_series(1,1000) g;
SQL

echo ""
echo "ANA SUNUCU HAZIR (port $PORT). Urun sayisi:"
psql -p $PORT -d magaza_db -t -c "SELECT count(*) FROM urunler;"

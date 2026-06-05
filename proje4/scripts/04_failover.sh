#!/bin/bash
# Proje 4 - Failover (devralma) senaryosu
# Ana sunucu coktugunde, yedek sunucu ana sunucuya terfi eder ve hizmet kesilmez.
BASE="$HOME/blm4522_repl_demo"
PRIMARY="$BASE/primary"
STANDBY="$BASE/standby"
PPORT=5433   # ana
SPORT=5434   # yedek

echo "==> [1] FELAKET: Ana sunucu (port $PPORT) cokuyor / durduruluyor..."
pg_ctl -D "$PRIMARY" stop -m fast
sleep 1
echo "    Ana sunucuya baglanma denemesi (basarisiz olmali):"
psql -p $PPORT -d magaza_db -c "SELECT 1;" 2>&1 | head -1

echo ""
echo "==> [2] FAILOVER: Yedek sunucu ana sunucuya TERFI ettiriliyor (promote)..."
pg_ctl -D "$STANDBY" promote
sleep 2
echo "    Hala recovery modunda mi? (f = artik tam yetkili ana sunucu):"
psql -p $SPORT -d magaza_db -t -c "SELECT pg_is_in_recovery();"

echo ""
echo "==> [3] Terfi eden sunucu artik YAZILABILIR mi? (eskiden salt-okunurdu):"
psql -p $SPORT -d magaza_db -c \
  "INSERT INTO urunler (urun_adi, fiyat, stok) VALUES ('FAILOVER SONRASI YAZILDI', 1.00, 1) RETURNING urun_id, urun_adi;"

echo ""
echo "FAILOVER BASARILI: Ana sunucu coktu ama yedek devraldi, hizmet kesilmedi."

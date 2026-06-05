#!/bin/bash
# Proje 4 - Replikasyonun calistigini kanitlama
# Ana sunucuya yazilan veri otomatik olarak yedek sunucuya akiyor mu?
PPORT=5433   # ana
SPORT=5434   # yedek

echo "==> [1] Ana sunucudaki urun sayisi:"
psql -p $PPORT -d magaza_db -t -c "SELECT count(*) FROM urunler;"
echo "==> [2] Yedek sunucudaki urun sayisi (ayni olmali):"
psql -p $SPORT -d magaza_db -t -c "SELECT count(*) FROM urunler;"

echo ""
echo ">>> Ana sunucuya YENI bir urun ekleniyor..."
psql -p $PPORT -d magaza_db -c \
  "INSERT INTO urunler (urun_adi, fiyat, stok) VALUES ('CANLI REPLIKASYON URUNU', 999.99, 42);"
sleep 1

echo "==> [3] Aynı kayit yedek sunucuda otomatik olusmus mu?"
psql -p $SPORT -d magaza_db -c \
  "SELECT urun_id, urun_adi, fiyat, stok FROM urunler WHERE urun_adi = 'CANLI REPLIKASYON URUNU';"

echo ""
echo ">>> Yedek sunucu SALT-OKUNUR mu? Yazma deneniyor (HATA vermeli):"
psql -p $SPORT -d magaza_db -c "INSERT INTO urunler (urun_adi) VALUES ('olmaz');" 2>&1 | head -2

echo ""
echo "==> [4] Ana sunucuda replikasyon durumu (kim baglanmis, ne kadar gecikme):"
psql -p $PPORT -d magaza_db -x -c \
  "SELECT client_addr, state, sync_state, sent_lsn, replay_lsn FROM pg_stat_replication;"

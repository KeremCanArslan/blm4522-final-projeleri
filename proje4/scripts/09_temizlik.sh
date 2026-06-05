#!/bin/bash
# Proje 4 - Demo cluster'larini durdur ve sil (ana 5432 cluster'ina dokunmaz)
BASE="$HOME/blm4522_repl_demo"
pg_ctl -D "$BASE/primary" stop -m immediate 2>/dev/null || true
pg_ctl -D "$BASE/standby" stop -m immediate 2>/dev/null || true
rm -rf "$BASE"
echo "Demo cluster'lari temizlendi: $BASE"

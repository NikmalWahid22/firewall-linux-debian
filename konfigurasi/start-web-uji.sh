#!/usr/bin/env bash
# start-web-uji.sh
# Menjalankan web uji di port 8080 sebagai user "nobody" (hak akses minimal).
# Layanan ini bersifat sementara dan hilang setiap VM di-restart,
# jadi jalankan lagi setelah VM dinyalakan.
#
# Pemakaian:
#   sudo bash start-web-uji.sh

set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Jalankan dengan sudo: sudo bash $0" >&2
  exit 1
fi

mkdir -p /srv/uji
echo "Web uji port 8080" > /srv/uji/index.html

if systemctl is-active --quiet uji8080; then
  echo "uji8080 sudah aktif."
else
  # Bersihkan sisa unit yang gagal, kalau ada
  systemctl reset-failed uji8080 2>/dev/null || true
  systemd-run --unit=uji8080 --uid=nobody \
    /usr/bin/python3 -m http.server 8080 --directory /srv/uji
fi

# Tunggu sampai port 8080 benar-benar mendengarkan (maksimal 5 detik).
# Tanpa jeda ini, ss bisa berjalan sebelum Python selesai membuka port,
# sehingga hanya header tabel yang tampil.
listening=0
for _ in $(seq 1 10); do
  if [[ "$(ss -tln)" == *":8080 "* ]]; then
    listening=1
    break
  fi
  sleep 0.5
done

systemctl is-active uji8080
ss -tlnp | grep -E 'State|:8080 ' || true

if [[ $listening -ne 1 ]]; then
  echo "PERINGATAN: port 8080 belum mendengarkan. Cek: journalctl -u uji8080" >&2
  exit 1
fi

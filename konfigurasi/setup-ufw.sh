#!/usr/bin/env bash
# setup-ufw.sh
# Menerapkan aturan firewall UFW untuk proyek Kelompok 9.
#
# Pemakaian:
#   sudo bash setup-ufw.sh IP_LAPTOP [--reset] [--force]
#
#   IP_LAPTOP : IP laptop penguji di jaringan Host-only (contoh 192.168.56.1)
#   --reset   : hapus semua aturan UFW yang ada sebelum menerapkan aturan baru
#   --force   : lewati pemeriksaan sesi SSH (hati-hati, bisa terkunci)

set -euo pipefail

LAPTOP_IP=""
DO_RESET=0
FORCE=0

for arg in "$@"; do
  case "$arg" in
    --reset) DO_RESET=1 ;;
    --force) FORCE=1 ;;
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
    -*) echo "Opsi tidak dikenal: $arg" >&2; exit 1 ;;
    *) LAPTOP_IP="$arg" ;;
  esac
done

valid_ip() {
  local ip="$1" octet
  [[ "$ip" =~ ^([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})$ ]] || return 1
  for octet in "${BASH_REMATCH[@]:1}"; do
    (( 10#$octet <= 255 )) || return 1
  done
}

if [[ $EUID -ne 0 ]]; then
  echo "Jalankan dengan sudo: sudo bash $0 IP_LAPTOP" >&2
  exit 1
fi

if [[ -z "$LAPTOP_IP" ]]; then
  echo "IP laptop belum diisi. Contoh: sudo bash $0 192.168.56.1" >&2
  exit 1
fi

if ! valid_ip "$LAPTOP_IP"; then
  echo "IP tidak valid: $LAPTOP_IP" >&2
  exit 1
fi

if ! command -v ufw >/dev/null 2>&1; then
  echo "UFW belum terpasang. Jalankan: apt install -y ufw" >&2
  exit 1
fi

# Cegah terkunci: kalau skrip dijalankan lewat SSH dari IP selain IP_LAPTOP,
# aturan SSH di bawah tidak akan mengizinkan sesi yang sedang dipakai.
SESSION_IP="$(who -m 2>/dev/null | grep -oE '\(([0-9]{1,3}\.){3}[0-9]{1,3}\)' | tr -d '()' || true)"
if [[ -n "$SESSION_IP" && "$SESSION_IP" != "$LAPTOP_IP" && $FORCE -eq 0 ]]; then
  echo "Sesi SSH ini berasal dari $SESSION_IP, bukan $LAPTOP_IP." >&2
  echo "Mengaktifkan UFW sekarang akan memutus sesi ini." >&2
  echo "Pakai IP $SESSION_IP, atau jalankan dari jendela VM di VirtualBox." >&2
  echo "Untuk tetap lanjut: tambahkan --force." >&2
  exit 1
fi

if [[ $DO_RESET -eq 1 ]]; then
  echo "[1/5] Reset aturan UFW"
  ufw --force reset
else
  echo "[1/5] Reset dilewati (pakai --reset untuk menghapus aturan lama)"
fi

echo "[2/5] Kebijakan default"
ufw default deny incoming
ufw default allow outgoing

echo "[3/5] Aturan (SSH dimasukkan sebelum UFW diaktifkan)"
ufw allow from "$LAPTOP_IP" to any port 22 proto tcp comment 'SSH hanya dari laptop'
ufw allow 80/tcp comment 'Web Apache'
ufw deny log 8080/tcp comment 'Web uji ditutup'

echo "[4/5] Aktifkan UFW"
ufw --force enable

echo "[5/5] Status"
ufw status verbose

# tes-firewall.ps1
# Tes konektivitas dari laptop Windows (PowerShell) ke VM Debian.
# Jalankan SEBELUM dan SESUDAH UFW aktif, lalu screenshot hasilnya.
#
# Pemakaian:
#   powershell -ExecutionPolicy Bypass -File .\tes-firewall.ps1 -VmIp 192.168.56.101
#
# Catatan: pakai curl.exe (bukan curl), karena di PowerShell "curl" adalah alias
# Invoke-WebRequest. Tes SSH bersifat interaktif, jalankan manual:
#   ssh NAMA_USER@192.168.56.101

param(
    [string]$VmIp = "192.168.56.101"
)

Write-Host ""
Write-Host "=== Ping $VmIp ==="
ping $VmIp

foreach ($port in 80, 8080, 3128) {
    Write-Host ""
    Write-Host "=== curl port $port ==="
    curl.exe -I -m 5 "http://${VmIp}:$port"
}

Write-Host ""
Write-Host "Selesai. Timeout (curl: (28)) pada port yang ditolak firewall adalah hasil yang diharapkan."

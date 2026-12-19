# Implementasi Firewall dan Keamanan Jaringan Linux (UFW pada Debian)

Proyek mata kuliah Sistem Operasi (Linux), **Kelompok 9**.

Proyek ini menerapkan aturan firewall **UFW** pada VM **Debian 13** di **Oracle VirtualBox**: mengizinkan dan menolak port tertentu, menguji konektivitas sebelum dan sesudah firewall aktif, serta menjelaskan prinsip **least privilege** dan dampak aturan firewall.

## Lingkungan

| Komponen | Keterangan |
|---|---|
| VM | Debian GNU/Linux 13 (trixie), versi 13.8 |
| Virtualisasi | Oracle VirtualBox |
| Jaringan VM | Adapter 1: NAT (internet), Adapter 2: Host-only (pengujian) |
| Firewall | UFW |
| Penguji | Laptop Windows (PowerShell, `curl.exe`, `ssh`) |

## Skenario

```
Laptop Windows (penguji)  192.168.56.1
        |
        |  jaringan Host-only VirtualBox
        v
VM Debian 13  192.168.56.101  [UFW]
   22/tcp    SSH
   80/tcp    Web Apache
   8080/tcp  Web uji (Python http.server, jalan sebagai user nobody)
   3128/tcp  Proxy Squid  (layanan bawaan VM, tidak diizinkan)
   53        DNS BIND     (layanan bawaan VM, tidak diizinkan)
```

IP di atas adalah contoh dari VM pertama. IP VM didapat lewat DHCP dan bisa berbeda. Cek dengan `ip -br a`.

## Aturan firewall

| Aturan | Tujuan |
|---|---|
| `default deny incoming` | Semua koneksi masuk ditolak kecuali diizinkan |
| `default allow outgoing` | Koneksi keluar tetap boleh (untuk `apt` dan update) |
| `allow from <IP laptop> to any port 22 proto tcp` | SSH hanya dari laptop penguji |
| `allow 80/tcp` | Web server boleh diakses |
| `deny log 8080/tcp` | Web uji ditutup dan dicatat di log |

## Hasil pengujian (VM contoh)

| Tes | Sebelum UFW | Sesudah UFW |
|---|---|---|
| Ping | Reply, 0% loss | Reply, 0% loss |
| Port 80 (Apache) | `200 OK` | `200 OK` |
| Port 8080 (Python) | `200 OK` | Timeout, ada log `UFW BLOCK` |
| Port 3128 (Squid) | `400 Bad Request` (port terbuka) | Timeout, ada log `UFW BLOCK` |
| SSH dari laptop | Bisa login | Bisa login |
| SSH, aturan izin dihapus sementara | - | Timeout, ada log `UFW BLOCK` `DPT=22` |

Timeout pada port yang ditolak adalah hasil yang diharapkan: `deny` membuang paket tanpa membalas, sementara layanannya sendiri tetap `active`.

## Struktur repo

```
.
├── README.md
├── docs/
│   └── Panduan-Firewall-Langkah-1-6.md   Panduan langkah demi langkah + error yang dialami
├── konfigurasi/
│   ├── enp0s8                            Konfigurasi interface Host-only
│   ├── setup-ufw.sh                      Menerapkan aturan UFW
│   ├── start-web-uji.sh                  Menjalankan web uji port 8080
│   └── tes-firewall.ps1                  Tes ping dan curl dari Windows
├── bukti/                                Screenshot dan log (lihat bukti/README.md)
└── laporan/                              Kerangka dan berkas laporan (lihat laporan/README.md)
```

## Cara menjalankan ulang

Ikuti detail di [`docs/Panduan-Firewall-Langkah-1-6.md`](docs/Panduan-Firewall-Langkah-1-6.md). Ringkasnya:

1. Siapkan VM dan dua adapter jaringan (Langkah 1). Salin `konfigurasi/enp0s8` ke `/etc/network/interfaces.d/enp0s8` kalau adapter Host-only masih `DOWN`.
2. Pasang layanan uji: `sudo apt install -y openssh-server apache2 python3 curl`.
3. Di VM, ambil repo ini (`sudo apt install -y git`, lalu `git clone ...`) atau salin berkas `konfigurasi/` lewat cara lain.
4. Jalankan web uji: `sudo bash konfigurasi/start-web-uji.sh`
5. Tes **sebelum** firewall dari Windows: `powershell -ExecutionPolicy Bypass -File .\konfigurasi\tes-firewall.ps1`
6. Terapkan firewall: `sudo bash konfigurasi/setup-ufw.sh 192.168.56.1 --reset` (ganti dengan IP laptop kamu)
7. Tes **sesudah** firewall dengan perintah yang sama seperti langkah 5.

Skrip dijalankan dengan `bash`, jadi tidak perlu `chmod +x`.

## Anggota dan pembagian tugas

| Nama | NIM | Tugas |
|---|---|---|
| (isi) | (isi) | (isi) |
| (isi) | (isi) | (isi) |

## Status

- [x] Langkah 1: VM dan jaringan
- [x] Langkah 2: Layanan uji
- [x] Langkah 3: Uji sebelum firewall
- [x] Langkah 4: Konfigurasi UFW
- [x] Langkah 5: Uji sesudah firewall
- [x] Langkah 6: Analisis least privilege dan dampak aturan
- [ ] Langkah 7: Laporan, diagram, presentasi, demo, refleksi individu

## Catatan

- **Jangan commit** password, kunci SSH, atau screenshot yang menampilkan password. Repo sebaiknya **Private** sampai dikumpulkan.
- Penggunaan alat bantu AI mengikuti ketentuan dosen. Semua anggota harus memahami isi proyek dan bisa menjelaskannya saat presentasi. Tuliskan penggunaan AI yang sebenarnya di laporan.
- Proyek ini hanya untuk lab lokal (VM sendiri). Jangan terapkan pengujian ke jaringan atau mesin milik orang lain.

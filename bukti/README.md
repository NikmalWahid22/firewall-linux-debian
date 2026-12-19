# Bukti pengujian

Taruh screenshot dan log di folder ini, dengan nama berurutan seperti di bawah. Setiap screenshot harus menampilkan **prompt, perintah, dan hasilnya**.

Tanda terminal: **[VM]** = Debian (jendela VM atau SSH), **[PS]** = PowerShell Windows, **[VBox]** = jendela VirtualBox.

| Berkas | Terminal | Isi |
|---|---|---|
| `01-vbox-adapter1.png` | [VBox] | Settings, Network, Adapter 1 (NAT) |
| `02-vbox-adapter2.png` | [VBox] | Settings, Network, Adapter 2 (Host-only) |
| `03-versi-dan-ip.png` | [VM] | `cat /etc/os-release` dan `ip -br a` |
| `04a-layanan-aktif.png` | [VM] | `systemctl is-active ssh apache2 uji8080 squid` |
| `04b-port-listen.png` | [VM] | `ss -tlnp` (port 22, 80, 8080, 3128) |
| `05-ping-laptop.png` | [PS] | `ping 192.168.56.101` |
| `06-ufw-nonaktif.png` | [VM] | `sudo ufw disable` lalu `sudo ufw status` |
| `07-tes-sebelum.png` | [PS] | `ping` dan `curl.exe -I -m 5` ke port 80, 8080, 3128 |
| `08-ssh-sebelum.png` | [PS] | `ssh`, `echo $SSH_CLIENT`, `exit` |
| `09-ufw-reset-default.png` | [VM] | `ufw reset` dan kebijakan default |
| `10-ufw-aturan.png` | [VM] | Tiga perintah aturan (`Rule added`) |
| `11-ufw-aktif.png` | [VM] | `ufw enable` dan `ufw status verbose` |
| `12-tes-sesudah.png` | [PS] | Tes yang sama dengan nomor 07 (8080 dan 3128 timeout) |
| `13-ssh-sesudah.png` | [PS] | SSH tetap bisa login |
| `14-log-block.png` | [VM] | Log `UFW BLOCK` untuk port 8080 dan 3128 |
| `15-ssh-aturan-dihapus.png` | [VM] | `ufw delete ...` lalu `ufw status` (baris 22 hilang) |
| `16-ssh-timeout.png` | [PS] | `ssh -o ConnectTimeout=5 ...` (timeout) |
| `17-log-dpt22.png` | [VM] | Log `UFW BLOCK` dengan `DPT=22` |
| `18a-ssh-aturan-dikembalikan.png` | [VM] | `ufw allow ...` lalu `ufw status` |
| `18b-ssh-login-kembali.png` | [PS] | SSH bisa login lagi |

## Screenshot error asli (untuk bagian troubleshooting)

Pakai screenshot asli dari pengerjaan. Jangan membuat ulang error dengan sengaja, karena itu sama dengan bukti palsu. Nama yang disarankan: `err-01-enp0s8-down.png`, `err-02-nginx-port80.png`, dan seterusnya, sesuai yang benar-benar dialami (lihat label **Dialami** di panduan).

## Sebelum commit

- Pastikan tidak ada password yang terlihat.
- Kalau berkas gambar besar, kompres dulu (PNG biasanya cukup kecil).

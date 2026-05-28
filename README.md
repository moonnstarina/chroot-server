# Chroot Server Backup

Backup konfigurasi server Debian chroot (aarch64) — momon.qzz.io

## Isi Backup

| Path | Deskripsi |
|------|-----------|
| `etc/nginx/` | Konfigurasi Nginx (sites, proxy, SSL) |
| `etc/apt/` | Sources.list APT |
| `root/startserver.sh` | Script startup semua service |
| `root/.cloudflared/` | **Kritis** — Tunnel credential + cert Cloudflare |
| `root/.ssh/` | **Kritis** — SSH keys |
| `root/.config/` | OpenCode AGENTS.md, code-server, starship |
| `root/.n8n/` | n8n workflows & database |
| `root/.memory/` | Catatan sesi OpenCode |
| `root/.filebrowser/` | FileBrowser config & database |
| `root/filebrowser.db` | FileBrowser database |
| `root/.zshrc`, `.bashrc`, `.zshenv` | Shell config |
| `usr/local/bin/` | Binary custom aarch64 (filebrowser, nvim, yazi, ttyd, dll) |
| `apt-packages.txt` | Daftar paket apt terinstall |
| `npm-global-packages.txt` | Daftar global npm packages |

## Cara Restore di HP Baru

### 1. Setup chroot Debian
```bash
# Install termux + Debootstrap, buat chroot, masuk
tsu
/data/local/startDebian.sh
```

### 2. Clone repo & restore
```bash
cd /
apt update
apt install $(cat ~/server-backup/apt-packages.txt | awk '{print $1}')
```

### 3. Restore config
```bash
cp -r ~/server-backup/etc/nginx /etc/
cp -r ~/server-backup/root/.cloudflared ~/
cp -r ~/server-backup/root/.ssh ~/
cp ~/server-backup/root/startserver.sh ~/
# dan seterusnya...
```

### 4. Restore binary
```bash
cp ~/server-backup/usr/local/bin/* /usr/local/bin/
```

### 5. Install global npm packages
```bash
npm install -g n8n openclaw serve
```

### 6. Jalankan server
```bash
~/startserver.sh
```

## Catatan

- Project files (moonchat, library/portfolio laravel, portfolio Next.js) **tidak** termasuk dalam backup ini
- Node.js binary tidak dibackup — install via nvm atau download manual untuk aarch64
- Pastikan `chmod -R a+rX` untuk file web setelah restore

#!/bin/bash

printf '\033[2mstarting services...\033[0m\n\n'

# Nginx
if pgrep -x nginx > /dev/null; then
    nginx -s reload
    printf '\033[0;36m*\033[0m nginx (reloaded)\n'
else
    nginx
    printf '\033[0;36m*\033[0m nginx\n'
fi

# PHP-FPM (restart to fix stale connections)
if pgrep -x php-fpm8.2 > /dev/null; then
    pkill php-fpm8.2
    sleep 1
fi
rm -f /run/php/php8.2-fpm.sock
php-fpm8.2
printf '\033[0;36m*\033[0m php-fpm\n'

# MariaDB
if ! pgrep -x mariadbd > /dev/null; then
    nohup mariadbd-safe --datadir=/var/lib/mysql >/var/log/mariadb.log 2>&1 &
    printf '\033[0;36m*\033[0m mariadb\n'
else
    printf '\033[0;36m*\033[0m mariadb (already running)\n'
fi

# FileBrowser (port 8071, nginx proxied from 8070)
if ! pgrep -x filebrowser > /dev/null; then
    nohup filebrowser -a 0.0.0.0 -p 8071 -r / --username momon --password dude.21122008 >/var/log/filebrowser.log 2>&1 &
    printf '\033[0;36m*\033[0m filebrowser\n'
else
    printf '\033[0;36m*\033[0m filebrowser (already running)\n'
fi

# n8n
if ! pgrep -x n8n > /dev/null; then
    nohup n8n start >/var/log/n8n.log 2>&1 &
    printf '\033[0;36m*\033[0m n8n\n'
else
    printf '\033[0;36m*\033[0m n8n (already running)\n'
fi

# ttyd (replaces gotty)
if ! ss -tlnp | grep -q :9090; then
    nohup ttyd -p 9090 -i 127.0.0.1 -c momon:211208 -W bash >/var/log/ttyd.log 2>&1 &
    printf '\033[0;36m*\033[0m ttyd (bash)\n'
else
    printf '\033[0;36m*\033[0m ttyd (bash already running)\n'
fi

# OpenCode Web (port 4096)
if ! pgrep -f "opencode web" > /dev/null; then
    nohup opencode web --port 4096 --hostname 127.0.0.1 >/var/log/opencode-web.log 2>&1 &
    printf '\033[0;36m*\033[0m opencode web\n'
else
    printf '\033[0;36m*\033[0m opencode web (already running)\n'
fi

# OpenCode Serve (headless, port 4097)
if ! pgrep -f "opencode serve" > /dev/null; then
    nohup opencode serve --port 4097 --hostname 127.0.0.1 >/var/log/opencode-serve.log 2>&1 &
    printf '\033[0;36m*\033[0m opencode serve\n'
else
    printf '\033[0;36m*\033[0m opencode serve (already running)\n'
fi

# Code-Server (VS Code Web, port 8083)
if ! pgrep -xf "code-server" > /dev/null; then
    nohup code-server >/var/log/code-server.log 2>&1 &
    printf '\033[0;36m*\033[0m code-server\n'
else
    printf '\033[0;36m*\033[0m code-server (already running)\n'
fi

# Cloudflare Tunnel
if ! pgrep -f "cloudflared tunnel" > /dev/null; then
    nohup cloudflared tunnel run homeserver >/var/log/cloudflared.log 2>&1 &
    printf '\033[0;36m*\033[0m cloudflared\n'
else
    printf '\033[0;36m*\033[0m cloudflared (already running)\n'
fi

# Portfolio deploy (momon.qzz.io)
if [ -d /var/www/portofolio ]; then
    cd /var/www/portofolio && npm run build >/dev/null 2>&1
    rsync -a out/ /var/www/html/ --delete --exclude=files/ --exclude=adminer.php
    chmod -R a+rX /var/www/html/
    printf '\033[0;36m*\033[0m portfolio (deployed)\n'
fi

printf '\n\033[0;36mall services started!\033[0m\n'

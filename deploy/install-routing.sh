#!/bin/sh
set -eu
cat > /etc/systemd/system/legal-debate-frpc.service <<'UNIT'
[Unit]
Description=Legal Debate FRP routing
After=network-online.target frps.service
[Service]
ExecStart=/bin/sh /opt/legal-debate-agents/deploy/start-frpc.sh
Restart=always
RestartSec=3
[Install]
WantedBy=multi-user.target
UNIT
cat > /etc/systemd/system/legal-debate-acme.service <<'UNIT'
[Unit]
Description=Legal Debate ACME webroot
After=network.target
[Service]
ExecStart=/usr/bin/python3 -m http.server 18112 --bind 127.0.0.1 --directory /var/lib/xhelp-xhs/acme-webroot
Restart=always
[Install]
WantedBy=multi-user.target
UNIT
install -d /etc/letsencrypt/renewal-hooks/deploy
cat > /etc/letsencrypt/renewal-hooks/deploy/legal-debate-reload <<'HOOK'
#!/bin/sh
systemctl restart legal-debate-tls.service
HOOK
chmod 755 /etc/letsencrypt/renewal-hooks/deploy/legal-debate-reload
cat > /etc/systemd/system/legal-debate-cert-renew.service <<'UNIT'
[Unit]
Description=Renew Legal Debate TLS certificate
[Service]
Type=oneshot
ExecStart=/opt/xhelp-xhs/acme-venv/bin/certbot renew --cert-name agent.nonsoft.com --quiet
UNIT
cat > /etc/systemd/system/legal-debate-cert-renew.timer <<'UNIT'
[Unit]
Description=Check Legal Debate TLS certificate renewal
[Timer]
OnCalendar=*-*-* 03:17:00
RandomizedDelaySec=30m
Persistent=true
[Install]
WantedBy=timers.target
UNIT
systemctl daemon-reload
systemctl enable legal-debate-frpc.service legal-debate-acme.service
systemctl enable --now legal-debate-cert-renew.timer

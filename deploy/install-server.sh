#!/bin/sh
set -eu
cd /opt/legal-debate-agents
install -d -m 700 /var/lib/legal-debate
if [ ! -f /var/lib/legal-debate/access.env ]; then
  umask 077
  printf 'LEGAL_DEBATE_ACCESS_TOKEN=%s\n' "$(openssl rand -hex 32)" > /var/lib/legal-debate/access.env
fi
cat > /etc/systemd/system/legal-debate-api.service <<'UNIT'
[Unit]
Description=Legal Debate API
After=network.target
[Service]
WorkingDirectory=/opt/legal-debate-agents
EnvironmentFile=/var/lib/legal-debate/access.env
Environment=AUTHORITY_STORE_PATH=/var/lib/legal-debate/authorities.json
Environment=EVIDENCE_STORE_PATH=/var/lib/legal-debate/evidence
Environment=AUDIT_STORE_PATH=/var/lib/legal-debate/audit
ExecStartPre=/opt/legal-debate-agents/.venv/bin/python -m app.bootstrap
ExecStart=/opt/legal-debate-agents/.venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 18114
Restart=on-failure
[Install]
WantedBy=multi-user.target
UNIT
cat > /etc/systemd/system/legal-debate-tls.service <<'UNIT'
[Unit]
Description=Legal Debate TLS proxy
After=network.target legal-debate-api.service
[Service]
ExecStart=/usr/bin/socat OPENSSL-LISTEN:18113,bind=127.0.0.1,reuseaddr,fork,cert=/etc/letsencrypt/live/agent.nonsoft.com/fullchain.pem,key=/etc/letsencrypt/live/agent.nonsoft.com/privkey.pem,verify=0 TCP:127.0.0.1:18114
Restart=on-failure
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now legal-debate-api.service legal-debate-tls.service

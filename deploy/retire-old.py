from pathlib import Path
import subprocess
import shutil
from datetime import datetime

cfg = Path('/opt/job-safety-assistant/deploy/Caddyfile')
old = cfg.read_text()
block = '''\t\t@legal_debate_api path /legal-debate-api /legal-debate-api/*
\t\treverse_proxy @legal_debate_api legal-debate-api:8000

\t\t@legal_debate path /legal-debate /legal-debate/ /legal-debate/*
\t\thandle @legal_debate {
\t\t\ttry_files {path} {path}.html {path}/index.html /legal-debate/index.html
\t\t\tfile_server
\t\t}
'''
if old.count(block) != 1:
    raise SystemExit('Expected old routing block not found exactly once; no changes made')
backup = cfg.with_name(cfg.name + '.legal-debate-retired-' + datetime.now().strftime('%Y%m%d%H%M%S'))
shutil.copy2(cfg, backup)
cfg.write_text(old.replace(block, ''))
try:
    subprocess.run(['docker','exec','deploy-caddy-1','caddy','validate','--config','/etc/caddy/Caddyfile','--adapter','caddyfile'], check=True)
    subprocess.run(['docker','exec','deploy-caddy-1','caddy','reload','--config','/etc/caddy/Caddyfile','--adapter','caddyfile'], check=True)
except Exception:
    shutil.copy2(backup, cfg)
    raise
subprocess.run(['docker','stop','deploy-legal-debate-api-1'], check=True)
print('Old routes removed; container stopped; data and configuration backup retained:', backup)

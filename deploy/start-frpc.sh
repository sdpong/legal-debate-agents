#!/bin/sh
set -eu
XHELP_FRP_TOKEN="$(python3 -c 'import tomllib; print(tomllib.load(open("/etc/frps.toml", "rb"))["auth"]["token"])')"
export XHELP_FRP_TOKEN
exec /opt/xhelp-xhs/frpc -c /opt/legal-debate-agents/deploy/frpc-agent.toml

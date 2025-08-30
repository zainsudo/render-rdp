#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'

XRDP_USER="${XRDP_USER:-app}"
XRDP_PASS="${XRDP_PASS:-123456}"
NGROK_AUTHTOKEN="${NGROK_AUTHTOKEN:-}"
PORT="${PORT:-10000}"

printf "${GREEN}[init] User: %s${NC}\n" "$XRDP_USER"

# Ensure user exists
if ! id "$XRDP_USER" >/dev/null 2>&1; then
  useradd -m -s /bin/bash "$XRDP_USER"
fi

# Set password
echo "$XRDP_USER:$XRDP_PASS" | chpasswd
usermod -aG sudo "$XRDP_USER"

# Start XRDP services
service xrdp-sesman start || true
service xrdp start || true

python3 -m http.server "$PORT" >/dev/null 2>&1 &

printf "${GREEN}[ok] XRDP started on tcp/3389${NC}\n"

# Configure ngrok
if [[ -n "$NGROK_AUTHTOKEN" ]]; then
  mkdir -p /root/.ngrok2
  echo "authtoken: $NGROK_AUTHTOKEN" > /root/.ngrok2/ngrok.yml || true
  while true; do
    printf "${YELLOW}[ngrok] starting tcp tunnel to 3389...${NC}\n"
    /usr/local/bin/ngrok tcp 3389 --log=stdout || true
    printf "${RED}[ngrok] tunnel ended; restarting in 5s...${NC}\n"
    sleep 5
  done
else
  printf "${YELLOW}[warn] NGROK_AUTHTOKEN missing; skipping tunnel.${NC}\n"
fi

sleep infinity

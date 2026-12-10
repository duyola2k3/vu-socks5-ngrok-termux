#!/usr/bin/env bash
# Vu SOCKS5 qua Ngrok - Termux, xem dia chi public (link moi nhat sau khi tu doi)
cd "$(dirname "$0")" || exit 0
[ -f config.env ] && { set -a; . ./config.env; set +a; }
SOCKS_PORT="${SOCKS_PORT:-1080}"
ROTATE_MINUTES="${ROTATE_MINUTES:-5}"

echo "SOCKS5 local: 127.0.0.1:$SOCKS_PORT"
pgrep -f "socks5.py" >/dev/null 2>&1 && echo "socks5.py: dang chay" || echo "socks5.py: khong chay"
pgrep -f "ngrok.sh" >/dev/null 2>&1 && echo "ngrok:   dang chay (tu doi link cu ${ROTATE_MINUTES} phut)" || echo "ngrok:   khong chay"
pgrep -f "bin/ngrok" >/dev/null 2>&1 && echo "ngrok tunnel: dang noi" || echo "ngrok tunnel: chua noi"

ADDR=""
# Cach 1: file link moi nhat do ngrok.sh ghi
[ -f logs/dia-chi-hien-tai.txt ] && ADDR="$(cat logs/dia-chi-hien-tai.txt)"
# Cach 2: hoi API local cua ngrok
if [ -z "$ADDR" ]; then
  ADDR="$(curl -fsSL --max-time 5 http://127.0.0.1:4040/api/tunnels 2>/dev/null | python3 -c "import json,sys
try:
    d=json.load(sys.stdin)
    print(next((t['public_url'] for t in d.get('tunnels',[]) if t.get('public_url','').startswith('tcp://')),''))
except Exception:
    pass" 2>/dev/null)"
fi

if [ -n "$ADDR" ]; then
  echo ""
  echo "SOCKS5:  $ADDR"
  echo "User:    ${SOCKS_USER:-vu}"
  echo "Pass:    ${SOCKS_PASS:-<xem trong config.env>}"
  echo "Test:    curl --socks5-hostname $ADDR --proxy-user ${SOCKS_USER:-vu}:<mat-khau> https://ifconfig.me"
  echo "Tu doi:  cu ${ROTATE_MINUTES} phut link tu doi 1 lan - chay lai bash status.sh (hoac bash lay-dia-chi.sh) de lay link moi."
  [ -f logs/link-moi.log ] && { echo "Lich su link:"; tail -3 logs/link-moi.log; }
else
  echo ""
  echo "Chua thay dia chi public. Doi them 10 giay roi chay lai bash status.sh"
  echo "Neu mai khong co: xem log - tail -20 logs/ngrok.log"
  tail -5 logs/ngrok.log 2>/dev/null
fi

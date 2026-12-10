#!/usr/bin/env bash
# Ngrok TCP tunnel: mo cong SOCKS5 1080 ra Internet qua ngrok.
# Can NGROK_AUTHTOKEN trong config.env (lay o dashboard ngrok.com, tai khoan Free).
# Luu y: ban Free cua ngrok gioi han 1GB/thang, dia chi doi moi lan khoi dong,
# va TCP endpoint tren ban Free co the yeu cau the thanh toan da luu trong tai khoan.
# Vong lap: chay ngrok tcp 1080, lay dia chi public tu API local 127.0.0.1:4040,
# het ROTATE_MINUTES thi tat roi mo lai de doi link (mac dinh 5 phut).
# Bien moi truong: NGROK_ONE_SHOT=1 thi chi chay 1 lan roi dung (test-5-phut.sh dung).
set -u
cd "$(dirname "$0")" || exit 0
[ -f config.env ] && { set -a; . ./config.env; set +a; }
mkdir -p logs
: "${ROTATE_MINUTES:=5}"
: "${AUTO_RECONNECT:=1}"
: "${NGROK_ONE_SHOT:=0}"
[ ! -x bin/ngrok ] && { echo "Chua co bin/ngrok - chay bash install.sh truoc."; exit 1; }
[ -z "${NGROK_AUTHTOKEN:-}" ] && { echo "Chua dien NGROK_AUTHTOKEN trong config.env - xem HUONG-DAN.md muc Ngrok."; exit 1; }

# Nap authtoken 1 lan (ngrok luu vao ~/.config/ngrok/ngrok.yml)
if [ ! -f ~/.config/ngrok/ngrok.yml ] || ! grep -q authtoken ~/.config/ngrok/ngrok.yml 2>/dev/null; then
  ./bin/ngrok config add-authtoken "$NGROK_AUTHTOKEN" >/dev/null 2>&1 || true
fi

lay_dia_chi() {
  curl -fsSL --max-time 5 http://127.0.0.1:4040/api/tunnels 2>/dev/null \
    | python3 -c "import json,sys
try:
    d=json.load(sys.stdin)
    print(next((t['public_url'] for t in d.get('tunnels',[]) if t.get('public_url','').startswith('tcp://')),''))
except Exception:
    pass" 2>/dev/null
}

while true; do
  echo "Dang mo ngrok tcp 1080 ..."
  ./bin/ngrok tcp 1080 --log=stdout --log-format=json > logs/ngrok.log 2>&1 &
  NGROK_PID=$!
  echo "$NGROK_PID" > logs/ngrok.pid

  # Doi ngrok cap dia chi (toi da 30 giay)
  ADDR_MOI=""; DEM=0
  while [ $DEM -lt 30 ]; do
    sleep 1; DEM=$((DEM+1))
    kill -0 "$NGROK_PID" 2>/dev/null || break
    ADDR_MOI="$(lay_dia_chi)"
    [ -n "$ADDR_MOI" ] && break
  done

  if [ -z "$ADDR_MOI" ]; then
    echo "Ngrok khong cap duoc dia chi. Xem logs/ngrok.log (20 dong cuoi):"
    tail -20 logs/ngrok.log 2>/dev/null
    kill "$NGROK_PID" 2>/dev/null; wait "$NGROK_PID" 2>/dev/null
    [ "$AUTO_RECONNECT" = "1" ] && [ "$NGROK_ONE_SHOT" != "1" ] && { sleep 5; continue; }
    exit 1
  fi

  ADDR_CU="$(cat logs/dia-chi-hien-tai.txt 2>/dev/null || true)"
  if [ "$ADDR_MOI" != "$ADDR_CU" ]; then
    echo "$ADDR_MOI" > logs/dia-chi-hien-tai.txt
    echo "$(date '+%Y-%m-%d %H:%M:%S') $ADDR_MOI" >> logs/link-moi.log
    echo "LINK MOI: $ADDR_MOI (doi lai sau ${ROTATE_MINUTES} phut)"
    IP_THAT="$(curl -fsSL --max-time 10 https://api.ipify.org 2>/dev/null || echo 'khong lay duoc')"
    bash telegram.sh "Vu SOCKS5 Ngrok: LINK MOI
SOCKS5: ${ADDR_MOI}
User: ${SOCKS_USER:-vu}
IP that: ${IP_THAT}
(doi lai sau ${ROTATE_MINUTES} phut)" &
  else
    echo "$ADDR_MOI" > logs/dia-chi-hien-tai.txt
  fi

  if [ "$NGROK_ONE_SHOT" = "1" ]; then
    wait "$NGROK_PID" 2>/dev/null
    exit 0
  fi

  # Cho het ROTATE_MINUTES roi tat ngrok de doi link moi
  sleep $((ROTATE_MINUTES * 60)) 2>/dev/null
  kill "$NGROK_PID" 2>/dev/null; wait "$NGROK_PID" 2>/dev/null
  [ "$AUTO_RECONNECT" != "1" ] && exit 0
  sleep 3
done

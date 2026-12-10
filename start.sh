#!/usr/bin/env bash
# Vu SOCKS5 qua Ngrok - Termux, chay
# Can NGROK_AUTHTOKEN trong config.env (tai khoan Free).
set -u
cd "$(dirname "$0")"
[ -f config.env ] || { echo "Thieu config.env - chay: cp config.env.example config.env roi dien authtoken + mat khau."; exit 1; }
set -a; . ./config.env; set +a
: "${SOCKS_USER:?Chua dien SOCKS_USER trong config.env}"
: "${SOCKS_PASS:?Chua dien SOCKS_PASS trong config.env}"
: "${NGROK_AUTHTOKEN:?Chua dien NGROK_AUTHTOKEN trong config.env}"
SOCKS_PORT="${SOCKS_PORT:-1080}"
ROTATE_MINUTES="${ROTATE_MINUTES:-5}"
mkdir -p bin logs
rm -f logs/stop

# Chua co bin/ngrok thi dung ngay, khoi cho 30 giay vo ich (install.sh tai khong duoc la loi thuong gap).
if [ ! -x bin/ngrok ]; then
  echo "Chua co bin/ngrok (install.sh tai khong duoc) - chay: bash tai-ngrok.sh"
  echo "No se in ro ma loi HTTP tung link: 404 la link khong co, 000 la mang khong noi duoc."
  exit 1
fi

# Giu may khong ngu / khong giet tien trinh nen
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock || true

# Dung ban cu neu con chay
bash stop.sh >/dev/null 2>&1 || true
rm -f logs/stop
sleep 1

# Ham test SOCKS5 local: chi can noi duoc + tra loi SOCKS5, khong can Internet.
test_local() {
  python3 kiem-tra-local.py 127.0.0.1 "$SOCKS_PORT" "$SOCKS_USER" "$SOCKS_PASS" 2>&1
}

# Kiem tra ngrok chay duoc tren Android khong (binary phai la PIE, giong van de gost truoc day).
if [ -x bin/ngrok ] && ! ./bin/ngrok version >/dev/null 2>&1; then
  echo "ngrok chay khong duoc tren Android (binary khong phai PIE) - chay lai bash install.sh de tai lai,"
  echo "neu van loi thi dien thoai nay khong chay duoc ngrok, quay lai ban Pinggy."
  exit 1
fi

echo "== SOCKS5 o 127.0.0.1:$SOCKS_PORT =="
SOCKS_OK=0
echo "Dung socks5.py (Python)"
nohup python3 socks5.py --host 127.0.0.1 --port "$SOCKS_PORT" --user "$SOCKS_USER" --pass "$SOCKS_PASS" >logs/socks5.log 2>&1 &
echo $! > logs/socks5.pid
sleep 2
if test_local; then
  SOCKS_OK=1
else
  echo "CANH BAO: socks5.py khong tra loi - xem logs/socks5.log:"
  tail -5 logs/socks5.log 2>/dev/null
  echo "Chay 'bash chan-doan.sh' roi chup anh gui."
fi

echo "== Ngrok tcp $SOCKS_PORT - tu doi link cu ${ROTATE_MINUTES} phut =="
nohup bash ngrok.sh >logs/ngrok-loop.log 2>&1 &
echo $! > logs/ngrok.pid

echo "Dang doi Ngrok cap dia chi (toi da 30 giay)..."
for i in $(seq 1 30); do
  sleep 1
  bash status.sh 2>/dev/null | grep -q "^SOCKS5:" && break
done
bash status.sh
[ "$SOCKS_OK" = "1" ] || echo "CHU Y: SOCKS5 local chua OK - sua xong hay dung VMOS, khong thi VMOS se bao loi mang."

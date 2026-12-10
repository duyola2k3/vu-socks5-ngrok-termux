#!/usr/bin/env bash
# Vu SOCKS5 qua Ngrok - Termux, cai 1 lan
# Khong can root. Can authtoken ngrok (tai khoan Free duyola.pcb@gmail.com da co).
# Luu y: ban Free cua ngrok gioi han 1GB/thang, dia chi doi moi lan khoi dong,
# va TCP endpoint tren ban Free co the yeu cau the thanh toan da luu trong tai khoan.
# Termux ban F-Droid.
set -u
cd "$(dirname "$0")"
mkdir -p bin logs
# Termux/Android: /tmp cua he thong khong ghi duoc (Permission denied),
# phai dung $TMPDIR ($PREFIX/tmp). Linux thuong thi fallback ve /tmp.
TMPDIR="${TMPDIR:-${PREFIX:+$PREFIX/tmp}}"
TMPDIR="${TMPDIR:-/tmp}"
mkdir -p "$TMPDIR"

echo "== 1. Cap nhat Termux =="
pkg update -y && pkg upgrade -y
pkg install -y wget curl tar unzip python || true
# termux-api la tuy chon (de goi termux-wake-lock), thieu cung khong sao
pkg install -y termux-api 2>/dev/null || true

ARCH="$(uname -m)"
case "$ARCH" in
  aarch64|arm64) A=arm64 ;;
  armv7l|armv6l|arm) A=arm ;;
  x86_64) A=amd64 ;;
  *) echo "CPU chua ho tro: $ARCH"; exit 1 ;;
esac
echo "CPU: $ARCH -> $A"

echo "== 2. SOCKS5 server: dung socks5.py (Python, co san) =="
echo "socks5.py chay bang Python, khong can binary ngoai, du cho SOCKS5 co user/pass."
python3 -m py_compile socks5.py kiem-tra-local.py && echo "socks5.py: OK"

echo "== 3. Tai ngrok (ban v3, linux $A) =="
if [ ! -x bin/ngrok ]; then
  NGROK_URL="https://bin.equinox.io/c/bNyjncSKQh7/ngrok-v3-stable-linux-${A}.tgz"
  echo "Tai: $NGROK_URL"
  if curl -fsSL "$NGROK_URL" -o "$TMPDIR/ngrok.tgz"; then
    tar -xzf "$TMPDIR/ngrok.tgz" -C bin ngrok
    chmod +x bin/ngrok
  else
    echo "CANH BAO: khong tai duoc ngrok. Kiem tra mang roi chay lai bash install.sh"
  fi
fi
if [ -x bin/ngrok ]; then
  if ./bin/ngrok version 2>&1 | head -2; then
    echo "ngrok: OK - chay duoc tren dien thoai nay"
  else
    echo "CANH BAO: file bin/ngrok chay khong duoc tren Android (co the la loi 'unexpected e_type' giong gost truoc day:"
    echo "binary khong phai PIE). Xoa file va dung lai o Pinggy, hoac chay ngrok tren may tinh/VPS thay vi dien thoai."
    rm -f bin/ngrok
  fi
fi

[ -f config.env ] || cp config.env.example config.env
echo ""
echo "== Xong =="
echo "1. Sua config.env:  nano config.env   (dien NGROK_AUTHTOKEN + SOCKS_PASS)"
echo "   Lay authtoken: dang nhap ngrok.com -> Dashboard -> Your Authtoken -> copy."
echo "2. Chay:            bash start.sh"
echo "3. Xem dia chi:     bash status.sh"

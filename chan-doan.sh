#!/usr/bin/env bash
# Chan doan 1 lenh: in het thong tin can biet khi SOCKS5/Ngrok khong chay.
# Chay: bash chan-doan.sh  roi chup anh gui.
set -u
cd "$(dirname "$0")"
[ -f config.env ] && { set -a; . ./config.env; set +a; }
SOCKS_PORT="${SOCKS_PORT:-1080}"
echo "== 1. File ngrok =="
ls -l bin/ 2>&1
echo "== 2. Chay thu ngrok version (neu loi o day thi file ngrok hong/sai CPU/khong phai PIE) =="
./bin/ngrok version 2>&1 | head -3 || echo "ngrok version LOI"
echo "== 3. Authtoken da dien chua? (chi bao co/khong, khong in token) =="
[ -n "${NGROK_AUTHTOKEN:-}" ] && echo "NGROK_AUTHTOKEN: da dien" || echo "NGROK_AUTHTOKEN: CHUA dien"
echo "== 4. Tien trinh dang chay =="
pgrep -af "bin/ngrok" 2>&1 || echo "khong co ngrok"
pgrep -af "socks5.py" 2>&1 || echo "khong co socks5.py"
echo "== 5. Log ngrok (20 dong cuoi) =="
tail -20 logs/ngrok.log 2>&1 || echo "khong co logs/ngrok.log"
echo "== 6. Log socks5.py (20 dong cuoi) =="
tail -20 logs/socks5.log 2>&1 || echo "khong co logs/socks5.log"
echo "== 7. Test SOCKS5 local (khong can Internet) =="
python3 kiem-tra-local.py 127.0.0.1 "$SOCKS_PORT" "${SOCKS_USER:-vu}" "${SOCKS_PASS:-}" 2>&1
echo "== 8. Mat khau co ky tu dac biet khong? (chi dem, khong in mat khau) =="
python3 -c "import sys; p=sys.argv[1]; print('do dai mat khau:', len(p)); print('co @ :', '@' in p, '| co : :', ':' in p, '| co / :', '/' in p)" "${SOCKS_PASS:-}" 2>&1

#!/usr/bin/env bash
# Do toc do that (khong qua proxy) va qua proxy Ngrok, de so sanh.
# Tai file 10MB tu Cloudflare, tinh Mbps. Chay: bash toc-do.sh
cd "$(dirname "$0")" || exit 0
[ -f config.env ] && { set -a; . ./config.env; set +a; }
URL="https://proof.ovh.net/files/10Mb.dat"
do_toc_do() {
  local TEN="$1"; shift
  local B
  B=$(curl -sS --max-time 60 "$@" -o /dev/null -w '%{speed_download}' "$URL" 2>/dev/null) || { echo "$TEN: loi ket noi"; return; }
  [ -z "$B" ] && { echo "$TEN: khong do duoc"; return; }
  awk -v b="$B" 'BEGIN { printf "%s: %.1f Mbps (%.1f MB/s)\n", "'"$TEN"'", b*8/1000000, b/1000000 }'
}
echo "Dang tai file 10MB de do toc do (cho khoang 10-20 giay)..."
do_toc_do "Truc tiep (khong proxy)"
ADDR="$(bash status.sh 2>/dev/null | grep -E '^SOCKS5:' | awk '{print $2}')"
if [ -z "$ADDR" ]; then
  echo "Qua proxy: chua co link - chay bash start.sh truoc."
  exit 0
fi
echo "Dang test qua $ADDR ..."
do_toc_do "Qua proxy Ngrok" --socks5-hostname "$ADDR" --proxy-user "${SOCKS_USER:-vu}:${SOCKS_PASS:-}"
echo "Ghi chu: toc do qua proxy bi gioi han boi mang 4G/WiFi cua dien thoai (nhat la toc do upload),"
echo "cong them do tre cua may chu Ngrok. Muon nhanh hon thi dung mang manh hon, khong phai do proxy."

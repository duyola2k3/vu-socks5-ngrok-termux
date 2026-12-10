#!/usr/bin/env bash
# Tai rieng file ngrok (khi install.sh tai khong duoc).
# In ro ma HTTP tung link de biet loi do sai CPU (404) hay do mang (000).
# Chay: bash tai-ngrok.sh
set -u
cd "$(dirname "$0")" || exit 0
mkdir -p bin logs
TMPDIR="${TMPDIR:-${PREFIX:+$PREFIX/tmp}}"
TMPDIR="${TMPDIR:-/tmp}"
mkdir -p "$TMPDIR"

ARCH="$(uname -m)"
case "$ARCH" in
  aarch64|arm64) A=arm64 ;;
  armv7l|armv6l|arm) A=arm ;;
  x86_64) A=amd64 ;;
  *) echo "CPU chua ho tro: $ARCH"; exit 1 ;;
esac
echo "CPU: $ARCH -> $A"

OK=0; URL_OK=""
for URL in "https://bin.equinox.io/c/bNyjncSKQh7/ngrok-v3-stable-linux-${A}.tgz" "https://bin.equinox.io/c/bNyjncSKQh7/ngrok-v3-stable-linux-${A}.zip"; do
  echo "Thu: $URL"
  HTTP_CODE="$(curl -L -s -o "$TMPDIR/ngrok-dl" -w '%{http_code}' --max-time 60 "$URL" 2>/dev/null)"
  echo "  -> HTTP ${HTTP_CODE:-000}"
  if [ "$HTTP_CODE" = "200" ] && [ -s "$TMPDIR/ngrok-dl" ]; then
    OK=1; URL_OK="$URL"; break
  fi
done

if [ "$OK" != "1" ]; then
  echo ""
  echo "Khong tai duoc ngrok tu link nao."
  echo "- Neu toan HTTP 404: CPU $ARCH khong co ban ngrok chinh thuc (may 32-bit ARM thuong khong co) -> quay lai ban Pinggy."
  echo "- Neu toan HTTP 000: mang khong noi duoc bin.equinox.io -> doi sang WiFi roi chay lai bash tai-ngrok.sh,"
  echo "  hoac tai file tren may tinh (link o tren) roi chep file ngrok vao thu muc bin/, chay: chmod +x bin/ngrok"
  exit 1
fi

echo "Giai nen: $URL_OK"
case "$URL_OK" in
  *.tgz) tar -xzf "$TMPDIR/ngrok-dl" -C bin ngrok ;;
  *.zip) unzip -o "$TMPDIR/ngrok-dl" -d bin ngrok ;;
esac
chmod +x bin/ngrok
rm -f "$TMPDIR/ngrok-dl"
if ./bin/ngrok version 2>&1 | head -2; then
  echo "ngrok: OK - chay duoc tren dien thoai nay. Chay tiep: bash start.sh"
else
  echo "CANH BAO: file bin/ngrok chay khong duoc tren Android (co the la loi 'unexpected e_type' giong gost truoc day:"
  echo "binary khong phai PIE). Xoa file va dung lai o Pinggy."
  rm -f bin/ngrok
  exit 1
fi

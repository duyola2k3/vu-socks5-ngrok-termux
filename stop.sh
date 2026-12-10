#!/usr/bin/env bash
# Vu SOCKS5 qua Ngrok - Termux, dung
cd "$(dirname "$0")" || exit 0
mkdir -p logs
touch logs/stop
for f in logs/ngrok.pid logs/socks5.pid logs/ngrok-loop.pid; do
  [ -f "$f" ] && kill "$(cat "$f")" 2>/dev/null || true
  rm -f "$f"
done
pkill -f "bin/ngrok" 2>/dev/null || true
pkill -f "ngrok.sh" 2>/dev/null || true
pkill -f "socks5.py" 2>/dev/null || true
sleep 1
rm -f logs/stop
echo "Da dung socks5.py + tunnel Ngrok (khong doi link nua)"
echo "Muon tha wake-lock: chay  termux-wake-unlock"

# Vu SOCKS5 qua Ngrok — bản Termux

SOCKS5 chạy trên điện thoại Android bằng Termux, đẩy ra Internet qua tunnel ngrok TCP. Cần authtoken ngrok (tài khoản Free). Không cần mở port router, không cần Docker.

```
Tool / máy khác
-> tcp://x.tcp.ngrok.io:xxxxx
-> Ngrok TCP tunnel
-> socks5.py ở 127.0.0.1:1080 trên điện thoại
-> Internet bằng IP mạng của điện thoại (WiFi / 4G)
```

Lưu ý: ngrok Free giới hạn 1GB/tháng, địa chỉ đổi mỗi lần nối lại tunnel, và TCP endpoint trên bản Free có thể yêu cầu thẻ thanh toán đã lưu trong tài khoản.

## Tự đổi link mới cứ 5 phút

Mặc định cứ 5 phút tự cắt tunnel cũ, mở tunnel mới, ngrok cấp địa chỉ mới. Lấy link mới nhất bằng `bash status.sh` hoặc `bash lay-dia-chi.sh`. Đổi chu kỳ trong `config.env`: `ROTATE_MINUTES=10`, hoặc `0` để tắt tự đổi.

## Chạy

Termux bản F-Droid, không cần root:

```bash
bash install.sh
cp config.env.example config.env
nano config.env  # điền NGROK_AUTHTOKEN + SOCKS_PASS
bash start.sh
bash status.sh   # lấy địa chỉ Ngrok
bash test.sh     # test IP ra ngoài
```

Test nhanh 5 phút rồi tự tắt: `bash test-5-phut.sh`. Dừng hẳn: `bash stop.sh`. Đo tốc độ: `bash toc-do.sh`.

Chi tiết đầy đủ trong [HUONG-DAN.md](HUONG-DAN.md).

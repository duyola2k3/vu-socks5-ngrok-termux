# Vu SOCKS5 qua Ngrok — bản Termux (chạy trên điện thoại)

Điện thoại làm máy chủ SOCKS5, ngrok đẩy ra Internet. Cần authtoken ngrok (tài khoản Free).

```
Tool / máy khác
-> tcp://x.tcp.ngrok.io:xxxxx (địa chỉ public ngrok cấp)
-> Ngrok TCP tunnel
-> socks5.py ở 127.0.0.1:1080 trên điện thoại
-> Internet bằng IP mạng của điện thoại (WiFi / 4G của máy đó)
```

## Điều kiện — đọc trước khi cài

1. **Termux phải là bản F-Droid**, không phải bản Play Store (bản Play đã cũ, lỗi `pkg`). Tải ở f-droid.org, gói `com.termux`.
2. **Cần NGROK_AUTHTOKEN**: đăng nhập [ngrok.com](https://ngrok.com) bằng tài khoản Free của bạn (duyola.pcb@gmail.com) → Dashboard → Your Authtoken → copy.
3. **Ngrok Free giới hạn 1GB/tháng**, địa chỉ đổi mỗi lần nối lại tunnel.
4. **TCP endpoint trên bản Free có thể yêu cầu thẻ thanh toán đã lưu trong tài khoản.** Lúc kiểm tra ngày 10/12/2026, tài khoản của bạn chưa có thẻ nào, trang TCP Addresses báo cần nâng cấp. Nếu `ngrok tcp` báo lỗi về thẻ/quyền thì phải thêm thẻ hợp lệ vào ngrok mới chạy được TCP — còn không thì quay lại bản Pinggy (không cần thẻ).
5. Chỉ chở TCP. SOCKS5 UDP qua tunnel này không đảm bảo.
6. Không cần mở port router, không cần forward port.

## Cài 1 lần

Chép cả thư mục này vào điện thoại, mở Termux, chạy:

```bash
cd ~/vu-socks5-ngrok-termux
bash install.sh
```

`install.sh` làm: `pkg update`, cài `wget curl tar unzip python`, tự nhận CPU (`aarch64` → arm64, `armv7l` → arm), tải `ngrok` v3 về thư mục `bin/`. Không cần root.

- Tải ngrok dùng `$TMPDIR` (`$PREFIX/tmp`) chứ không ghi `/tmp` hệ thống — lỗi `/tmp/...: Permission denied` ở bản ngrok Termux cũ đã sửa ở đây rồi.
- `install.sh` chạy thử `./bin/ngrok version` ngay sau khi tải: nếu báo lỗi (ví dụ `unexpected e_type`, giống lỗi gost trước đây — binary không phải PIE) thì nó xóa file và báo rõ, khi đó điện thoại này không chạy được ngrok.

## Điền authtoken + mật khẩu lần đầu

```bash
cp config.env.example config.env
nano config.env
```

Đổi 2 dòng:

```
NGROK_AUTHTOKEN=<token copy tu dashboard ngrok.com>
SOCKS_PASS=<đặt mật khẩu dài 12 ký tự trở lên, chỉ chữ + số>
```

**Không gửi authtoken hay mật khẩu qua chat cho ai.** `config.env` chỉ nằm trên điện thoại của bạn.

## Chạy

```bash
bash start.sh
```

Script sẽ:
- Giữ máy không ngủ: `termux-wake-lock`.
- Chạy SOCKS5 ở `127.0.0.1:1080` bằng `socks5.py` (Python), test nhanh local trước.
- Mở tunnel ngrok `ngrok tcp 1080`, chờ tối đa 30 giây rồi in địa chỉ public, ví dụ:

```
SOCKS5:  0.tcp.ngrok.io:12345
User:    vu
Pass:    <mật khẩu bạn đặt>
Test:    curl --socks5-hostname 0.tcp.ngrok.io:12345 --proxy-user vu:<mat-khau> https://ifconfig.me
```

Điền vào tool: **Host/Port** = địa chỉ nó in ra, **Type** = SOCKS5, **User/Pass** = trong `config.env`.

## Tự đổi link mới cứ 5 phút

Mặc định `start.sh` tự đổi link: cứ 5 phút nó cắt tunnel cũ, mở tunnel mới, ngrok cấp địa chỉ mới. Bạn không cần làm gì thêm, chỉ cần lấy link mới khi cần:

```bash
bash status.sh       # xem link mới nhất + lịch sử 3 link gần nhất
bash lay-dia-chi.sh  # chỉ in link mới nhất, 1 dòng
cat logs/link-moi.log  # xem hết lịch sử link đã đổi
```

Link mới nhất luôn ghi sẵn trong file `logs/dia-chi-hien-tai.txt` trên điện thoại.

Muốn đổi chu kỳ khác, sửa trong `config.env`:

```
ROTATE_MINUTES=10   # cứ 10 phút đổi 1 lần
ROTATE_MINUTES=0    # tắt tự đổi, chỉ đổi khi ngrok ngắt
```

Lưu ý: link cũ chết ngay khi đổi sang link mới, nên tool đang chạy phải điền lại link mới. User/pass thì giữ nguyên, không đổi.

Để nguyên Termux mở khi đang dùng. Tắt màn hình vẫn chạy nếu đã wake-lock + đã tắt tối ưu pin cho Termux (xem bên dưới).

Lưu ý về link khi test: `bash test.sh` tự lấy link mới nhất lúc nó chạy, nên địa chỉ nó in ra có thể khác địa chỉ `bash status.sh` in ra trước đó vài phút — đó là đúng, vì link xoay cứ 5 phút. Tin vào địa chỉ `test.sh` in ra ở dòng `Dang test qua ...`.

IP qua proxy bằng đúng IP thật của điện thoại cũng là đúng: proxy chạy trên chính điện thoại này, IP ra ngoài chính là IP 4G/WiFi của máy này. Muốn IP khác thì phải đổi mạng của điện thoại (bật/tắt 4G) hoặc dùng VPN Gate/V2Ray như bản Docker.

## Test nhanh 5 phút rồi tự tắt

```bash
bash test-5-phut.sh
```

Chạy đủ 5 phút, test IP ra ngoài, đếm ngược rồi tự tắt hết. Bản này **không** tự đổi link trong lúc test, hết 5 phút là tắt hẳn. Muốn chạy lâu + tự đổi link thì dùng `bash start.sh` ở trên.

## Xem lại địa chỉ / kiểm tra / dừng

```bash
bash status.sh   # xem địa chỉ public hiện tại + socks5.py/ngrok còn chạy không
bash test.sh     # test qua proxy public xem IP ra ngoài là gì
bash stop.sh     # dừng hết socks5.py + tunnel Ngrok
```

## Đo tốc độ proxy

Chạy:

```bash
bash toc-do.sh
```

Nó tải file 10MB hai lần — một lần trực tiếp, một lần qua proxy Ngrok — rồi in tốc độ Mbps của cả hai để so sánh.

Không có một con số cố định cho tunnel này, vì tốc độ bị giới hạn bởi 3 thứ:

1. **Mạng 4G/WiFi của điện thoại** — đây là nút thắt chính. VMOS tải dữ liệu về phải đi qua đường upload của điện thoại, 4G Viettel thường 10–30 Mbps, tùy sóng và khu vực.
2. **Máy chủ relay Ngrok (bản Free)** — ngrok Free giới hạn 1GB/tháng, độ trễ qua relay cao hơn nối trực tiếp.
3. **socks5.py** — chạy bằng Python, đủ nhanh cho vài chục Mbps, không phải nút thắt.

Muốn nhanh hơn thì dùng mạng mạnh hơn (WiFi tốt thay cho 4G yếu) hoặc đổi IP bằng VPN Gate/V2Ray trên VPS thay vì qua điện thoại.

## Thông báo Telegram khi đổi link + IP thật

Mỗi lần đổi link mới (cứ 5 phút), bot Telegram sẽ nhắn 1 tin: địa chỉ SOCKS5 mới, user, và **IP thật** của điện thoại lúc đó. Không điền token thì tính năng này tắt, proxy vẫn chạy bình thường.

1. Mở Telegram, chat với **@BotFather**, gửi `/newbot`, đặt tên bot, copy token nó trả về.
2. Chat với **@userinfobot**, nó trả về `Id` của bạn — đó là `CHAT_ID`.
3. Trong Termux, sửa `config.env`:

```
BOT_TOKEN=<token BotFather tra ve>
CHAT_ID=<Id userinfobot tra ve>
```

4. Chạy thử:

```bash
bash test-telegram.sh
```

Nếu Telegram nhận được tin test thì xong. Từ giờ mỗi lần đổi link, bot nhắn tin mới cho bạn — lấy link trong tin nhắn đó điền vào VMOS là luôn đúng link mới nhất, khỏi cần chạy `bash status.sh`.

Lưu ý: **không gửi BOT_TOKEN qua chat cho ai.** Token nằm trong `config.env` trên điện thoại của bạn thôi.

## Chẩn đoán khi không chạy

Nếu vẫn không chạy, chỉ cần 1 lệnh rồi chụp ảnh gửi:

```bash
bash chan-doan.sh
```

Nó in 1 màn hình: file `bin/ngrok` có chạy được không, authtoken đã điền chưa (chỉ báo có/không, không in token), tiến trình nào đang chạy, 20 dòng cuối `logs/ngrok.log` và `logs/socks5.log`, test SOCKS5 local, và mật khẩu có chứa `@` `:` `/` không (chỉ báo có/không, không in mật khẩu).

Mật khẩu nên chỉ gồm chữ + số, tránh `@` `:` `/` `?` `#` — các ký tự này làm hỏng URL proxy ở một số tool.

Xem log khi lỗi:

```bash
cat logs/ngrok.log
cat logs/socks5.log
```

## Giữ cho chạy nền (quan trọng trên Android 12+)

Android sẽ giết tiến trình nền sau vài phút tắt màn hình nếu không làm bước này. Làm đủ 3 bước:

1. Trong Termux chạy `termux-wake-lock` trước khi `start.sh` (`start.sh` đã tự gọi, nhưng chạy tay 1 lần cho chắc).
2. Cài đặt → Ứng dụng → Termux → Pin → **Không giới hạn / Unrestricted** (Samsung: cho phép hoạt động nền; Xiaomi: Không hạn chế).
3. Khóa Termux ở màn hình đa nhiệm (bấm giữ icon Termux → Khóa / Lock) để hệ thống không vuốt tắt nó.

Muốn tự chạy lại sau khi khởi động lại máy: cài thêm Termux:Boot (F-Droid), tạo file `~/.termux/boot/start-socks5.sh`:

```bash
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
cd ~/vu-socks5-ngrok-termux
bash start.sh >> logs/boot.log 2>&1 &
```

## Lỗi thường gặp

- `install.sh` báo `khong tai duoc ngrok` → file ngrok chưa tải về nên `start.sh` sẽ dừng ngay, không chờ 30 giây nữa. Chạy riêng lệnh tải để xem rõ lỗi:

```bash
bash tai-ngrok.sh
```

Nó in mã HTTP từng link: **404** là link không có trên máy chủ ngrok (bản v1.0/v1.1 ghi nhầm kênh tải nên toàn 404 — đã sửa link đúng từ v1.2); **000** là mạng không nối được tới `bin.equinox.io` (đổi sang WiFi rồi chạy lại, hoặc tải file trên máy tính rồi chép file `ngrok` vào thư mục `bin/`, chạy `chmod +x bin/ngrok`).
- Ngrok báo lỗi về thẻ/quyền khi mở TCP tunnel → tài khoản Free chưa có thẻ thanh toán đã lưu. Thêm thẻ hợp lệ vào ngrok (Billing → Payment details) rồi chạy lại, hoặc quay lại bản Pinggy không cần thẻ.
- Chưa thấy địa chỉ, log ngrok báo lỗi authtoken → token sai hoặc chưa điền `NGROK_AUTHTOKEN` trong `config.env`. Copy lại token ở dashboard ngrok.com.
- `bin/ngrok` báo `unexpected e_type` → binary ngrok không phải PIE, không chạy được trên Android. Quay lại bản Pinggy.
- Tool báo sai mật khẩu SOCKS5 → user/pass trong tool phải khớp `config.env` lúc chạy.
- Địa chỉ hôm qua dùng được hôm nay không → ngrok Free đổi địa chỉ mỗi lần nối lại, lấy địa chỉ mới bằng `bash status.sh`.
- Proxy tự tắt sau khi tắt màn hình → chưa wake-lock / chưa tắt tối ưu pin cho Termux (xem mục trên).
- `curl: (7) Failed to connect` khi test → tunnel chưa kịp cấp địa chỉ, chờ thêm 10 giây rồi chạy `bash status.sh` lại.

## An toàn

- SOCKS5 này lộ ra Internet qua ngrok nên **user/pass là lớp khóa duy nhất**. Đặt mật khẩu dài, chỉ đưa cho tool/máy của bạn, đổi ngay nếu lộ.
- Ai có đúng user/pass + địa chỉ ngrok là dùng được IP mạng của điện thoại bạn.
- Muốn tắt ngay: `bash stop.sh` — địa chỉ cũ chết ngay.

## Khác gì bản Pinggy Termux

- Cùng luồng `socks5.py`, cùng `config.env`, cùng `start/status/test/stop.sh`, cùng tự đổi link 5 phút và bot Telegram.
- Bản này: tunnel là **ngrok TCP** (`x.tcp.ngrok.io:xxxxx`), cần authtoken, Free giới hạn 1GB/tháng, TCP có thể yêu cầu thẻ đã lưu.
- Bản Pinggy: tunnel là Pinggy SSH `tcp@free.pinggy.io:443`, không cần tài khoản/thẻ/token, dung lượng không giới hạn, tối đa 60 phút/tunnel.

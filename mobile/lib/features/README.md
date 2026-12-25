# features/

Mỗi tính năng: `data/` · `domain/` · `presentation/{screens,widgets,controllers}`. Xem `docs/conventions/mobile.md`.

| Thư mục | Màn hình |
|---|---|
| onboarding | APP-01, 02, 05, 06 |
| auth | APP-03, 04, 48, 49, 50, 52 |
| home | APP-07, 08, 46 |
| missions | APP-09 |
| groups | APP-11 → 16 |
| checkins | APP-17 → 21 |
| passport | APP-22 → 26, 45 |
| leaderboard | APP-27, 28 |
| proposals | APP-29 → 31, 44 |
| notifications | APP-39 |
| profile | APP-40, 41 |
| settings | APP-42, 51 |
| support | APP-43 |
| system_status | APP-47 (lớp phủ toàn app, không có màn riêng) |
| legal | Mở điều khoản, chính sách; dùng chung cho nhiều màn |

APP-01 là màn khởi động, phần xử lý nằm ở `lib/app/launch/`.

**Phát triển sau, chưa có thư mục:** APP-10, APP-34 → 38 (QĐ-65); APP-32, 33 (nhà tài trợ, voucher).

Tạo thư mục tính năng khi bắt đầu code màn hình đầu tiên của tính năng đó.

# Kiến trúc tổng thể

```
┌────────────────────┐        ┌──────────────────────────┐
│ App Flutter        │        │ Web Next.js (admin-web)  │
│ APP-xx             │        │ ADM-xx + /delete-account  │
│ ML Kit đếm mặt     │        │                          │
└─────────┬──────────┘        └────────────┬─────────────┘
          │ HTTPS / JSON (JWT)             │
          ▼                                ▼
┌─────────────────────────────────────────────────────────┐
│ Backend Spring Boot – /api/v1                           │
│   /app/**   /admin/**   /public/**   /auth/**           │
│                                                         │
│  shared/ (security, lỗi, thời gian, lưu file, mail …)   │
│  modules: auth · users · cities · seasons · missions ·  │
│  groups · checkins · stamps · leaderboard · proposals · │
│  sponsors · notifications · moderation · settings ·     │
│  payments (để trống – QĐ-65)                            │
└───────┬───────────────┬───────────────┬─────────────────┘
        ▼               ▼               ▼
   PostgreSQL       Lưu ảnh        Email / FCM push
   (Liquibase)   (local / S3)     (log ở dev)
```

## Nguyên tắc
1. **Feature-first ở cả 3 phần**, tên tính năng giống nhau (`missions`, `groups`, `checkins`…).
2. **3 tầng component**: design system (chỉ giao diện) → component của tính năng (nhận dữ liệu qua tham số) → màn hình / trang (ghép + lấy dữ liệu).
3. **1 nguồn sự thật**: `contracts/openapi` (API) và `contracts/messages/msg-catalog.json` (thông báo). Code sinh tự động nằm trong thư mục `generated/`, không sửa tay.
4. **Truy vết SRS**: đầu file màn hình / controller ghi mã `APP-xx` / `ADM-xx`; test chứa mã `AT-xx`; commit chứa mã `KAN-xx`.
5. **Giới hạn kích thước**: file ≤ 250 dòng; `build()` / component ≤ ~80 dòng.
6. **Cấu hình theo môi trường**, không ghi cứng URL, khóa, giá, bán kính trong code.
7. **Sẵn sàng tách repo**: `backend/`, `admin-web/`, `mobile/` độc lập với nhau.
   - Web và mobile **không import code trực tiếp** từ thư mục của nhau hay của backend; chỉ dùng chung qua `contracts/` (OpenAPI, msg-catalog) và code sinh từ đó.
   - Mọi địa chỉ, cấu hình đọc từ biến môi trường / file env của từng phần, không dùng đường dẫn tương đối sang thư mục khác trong repo lúc chạy.
   - Khi tách: backend làm chủ OpenAPI (springdoc xuất mỗi lần build) và `msg-catalog`; web, mobile tải về để sinh code. Tách bằng `git subtree split` / `git filter-repo` để giữ lịch sử.

## Web admin: mô hình BFF
Trình duyệt **không giữ token admin**. Đăng nhập (ADM-01) do server Next.js gọi backend rồi lưu token vào **cookie httpOnly**; mọi lời gọi từ trình duyệt đi qua route `/api/...` của chính web admin (cùng domain), server Next gắn `Authorization: Bearer` rồi chuyển tiếp sang backend. Backend không cần biết BFF. Vì vậy web admin phải chạy dạng server Node.js (`output: "standalone"`), không xuất file tĩnh; địa chỉ backend đọc từ biến server `API_BASE_URL`.

## Ánh xạ màn hình → tính năng

| Tính năng | Mobile (APP) | Web (ADM) | Module backend |
|---|---|---|---|
| Khởi động, giới thiệu | 01, 02 | | |
| Đăng nhập, đăng ký | 03, 04, 48, 49, 50, 51, 52 | 01, 23 | auth, users |
| Hồ sơ, quyền | 05, 06, 40, 41 | 16 | users |
| Trang chủ, thành phố | 07, 08 | 18 | cities |
| Trạng thái hệ thống | 47 | 22 | settings |
| Nhiệm vụ | 09 (10 phát triển sau) | 03, 04, 05 | missions, seasons |
| Nhóm | 11–16, 46 | 17 | groups |
| Làm nhiệm vụ | 17–21 | 15 | checkins, moderation |
| Hộ chiếu, tem | 22–26, 45 | 20 | stamps |
| Xếp hạng | 27, 28 | 19 | leaderboard, seasons |
| Đề xuất nhiệm vụ | 29–31, 44 | 06, 07 | proposals |
| Voucher, nhà tài trợ | 32, 33 | 08, 09, 10 | sponsors |
| Thông báo | 39 | 21 | notifications |
| Cài đặt, hỗ trợ | 42, 43 | 15, 24, 25, 26 | settings, moderation, users |
| Dashboard | | 02 | (đọc nhiều module) |
| Premium, vé (phát triển sau) | 34–38 | 11–14 | payments |

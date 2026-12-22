# Deploy môi trường dev trên internet (miễn phí, không cần thẻ thanh toán)

**Chỉ dùng cho dev**: cho nhóm dev / test dùng thử qua internet. Prod chưa chốt và sẽ dùng công nghệ
khác; không đưa người dùng thật vào môi trường này. Dựng bằng các gói miễn phí không đòi thẻ. Máy
chủ được phép tắt khi không có người dùng vì backend không còn tác vụ chạy theo giờ (QĐ-82).

| Phần | Dịch vụ | Ghi chú |
|---|---|---|
| Backend | Render Free, khu vực Singapore (`render.yaml`) | 512 MB RAM, 0,1 CPU; tắt sau 15 phút không có request, request đầu mất 1–3 phút để khởi động; 750 giờ chạy / tháng cho cả tài khoản |
| Database | Neon Free, khu vực Singapore | Tự tắt sau 5 phút không dùng; khoảng 1 GB / project |
| Ảnh | Backblaze B2 (S3-compatible) | 10 GB miễn phí; bucket công khai để app đọc ảnh |
| Web admin | Vercel Hobby | Không dùng cho mục đích thương mại: chỉ cho giai đoạn thử |
| Email OTP | Brevo, gửi qua API HTTPS (`MAIL_MODE=brevo`) | Render Free chặn cổng SMTP 25, 465, 587 |
| Push | Firebase project dev (`gotogether-dev`) | Như máy dev |

Backend chạy profile `prod` vì máy chủ mở ra internet (log JSON, tắt Swagger, không có dữ liệu mẫu
`dev-seed`, không có token giả Google / Apple), nhưng là môi trường dev: `APP_ENV=dev` nên
`/public/health` báo `"env":"dev"`. Nhánh `develop` tự deploy lên Render (backend) và Vercel (web
admin).

## 1. Neon (database)

1. Đăng ký https://neon.com, tạo project `gotogether`, khu vực **AWS Asia Pacific (Singapore)**,
   database `gotogether`, **Postgres 19** (cùng bản với máy dev và CI). Chỉ bật dịch vụ Postgres
   database, các dịch vụ khác (Object storage, Functions…) để tắt.
2. **Connect** → tắt **Connection pooling** để lấy địa chỉ **kết nối trực tiếp** (host không có
   `-pooler`). Nút “Dọn dữ liệu” (`pg_try_advisory_lock`) và khóa của Liquibase cần giữ một phiên
   kết nối, không chạy đúng qua pooler.
3. Ghi lại cho Render:
   - `DB_URL` = `jdbc:postgresql://<host>/gotogether?sslmode=require`
   - `DB_USER`, `DB_PASS`

Bảng được Liquibase tạo khi backend khởi động lần đầu.

## 2. Backblaze B2 (ảnh)

1. Đăng ký https://www.backblaze.com/sign-up/s3, tạo bucket (vd `gotogether-dev-media`),
   **Files in Bucket: Public**.
2. **Application Keys** → **Add a New Application Key**, chỉ cho bucket này, quyền Read and Write.
3. Ghi lại cho Render:
   - `S3_ENDPOINT` = Endpoint của bucket, thêm `https://` (vd `https://s3.us-west-004.backblazeb2.com`)
   - `S3_REGION` = phần giữa `s3.` và `.backblazeb2.com` (vd `us-west-004`)
   - `S3_BUCKET` = tên bucket
   - `S3_ACCESS_KEY` = keyID, `S3_SECRET_KEY` = applicationKey (chỉ hiện một lần)
   - `STORAGE_PUBLIC_BASE_URL` = `https://<bucket>.<S3_ENDPOINT không có https://>` (vd
     `https://gotogether-dev-media.s3.us-west-004.backblazeb2.com`)

Kho B2 ở Mỹ / châu Âu nên ảnh tải chậm hơn từ Việt Nam; giai đoạn thử chấp nhận được. Có tên miền
trên Cloudflare thì đặt CDN phía trước rồi đổi `STORAGE_PUBLIC_BASE_URL`.

B2 bắt xác minh email trước khi tạo bucket công khai; tài liệu B2 cũng nhắc “lịch sử thanh toán” khi
tạo bucket. Nếu B2 đòi thẻ, dùng **Supabase Storage** (S3-compatible, không cần thẻ, 1 GB miễn phí;
project miễn phí bị tạm dừng sau 1 tuần không có hoạt động, mở lại trong Dashboard):

- tạo project khu vực Singapore, **Storage** → tạo bucket **Public**;
- **Storage → S3 Connection**: bật, tạo access key;
- `S3_ENDPOINT` = `https://<project-ref>.supabase.co/storage/v1/s3`, `S3_REGION` = khu vực của
  project (vd `ap-southeast-1`), `S3_PATH_STYLE` = `true`;
- `STORAGE_PUBLIC_BASE_URL` = `https://<project-ref>.supabase.co/storage/v1/object/public/<bucket>`.

## 3. Brevo (email OTP)

1. Đăng ký https://www.brevo.com.
2. **Senders, Domains & Dedicated IPs** → **Senders** → thêm và xác minh email người gửi.
3. **SMTP & API** → **API Keys** → tạo khóa.
4. Ghi lại cho Render: `BREVO_API_KEY`, `MAIL_FROM` (email người gửi đã xác minh).

## 4. Render (backend)

1. Đăng ký https://render.com bằng GitHub, cho phép đọc repo `gotogether`.
2. **New** → **Blueprint** → chọn repo; Render đọc `render.yaml` và tạo dịch vụ `gotogether-api`
   (Docker, gói Free, Singapore, nhánh `develop`).
3. Nhập các biến `sync: false`:
   - mục 1, 2, 3 ở trên;
   - `FIREBASE_CREDENTIALS_JSON`: khóa service account của Firebase project dev (dán JSON hoặc base64);
   - `GOOGLE_CLIENT_IDS`: Web client ID mà app dev dùng (`GOOGLE_SERVER_CLIENT_ID` trong `mobile/env/dev.json`);
   - `ADMIN_WEB_BASE_URL`, `CORS_ALLOWED_ORIGINS`: địa chỉ Vercel ở mục 5 (điền sau cũng được).

   `JWT_SECRET`, `BIRTH_DATE_KEY` do Render tự sinh. **Không đổi `BIRTH_DATE_KEY` sau khi đã có
   người dùng**: đổi khóa thì không đọc lại được ngày sinh đã lưu.
4. Chờ deploy xong, mở `https://gotogether-api.onrender.com/api/v1/public/health` → `"status":"UP"`.
   Render có thể thêm hậu tố vào tên nếu `gotogether-api` đã có người dùng: lấy địa chỉ thật ở
   Dashboard và sửa các mục dưới cho khớp.

Image build từ `backend/Dockerfile`; CI (`ci-backend.yml`, job `docker`) kiểm tra image build được.
Máy mạnh hơn thì đổi `JAVA_OPTS` (mặc định dành cho 512 MB RAM).

**Kiểm tra sau lần deploy đầu:** giới hạn theo IP (APP-03 BR-13, APP-04 BR-03) cần IP thật của người
dùng. Xem log một request: nếu mọi request cùng một IP nội bộ của Render, đặt
`SERVER_TOMCAT_REMOTEIP_INTERNAL_PROXIES` cho dải IP proxy của Render.

## 5. Vercel (web admin)

1. Đăng ký https://vercel.com bằng GitHub → **Add New** → **Project** → chọn repo.
2. **Root Directory** = `admin-web`; Framework tự nhận Next.js.
3. **Environment Variables**:
   - `API_BASE_URL` = `https://gotogether-api.onrender.com/api/v1`
   - `NEXT_PUBLIC_APP_ENV` = `dev` (hiện nhãn DEV, để không nhầm với bản thật)
   - `NEXT_PUBLIC_MAP_TILE_URL`, `NEXT_PUBLIC_MAP_ATTRIBUTION`: như `.env.production.example`
4. **Settings → Git → Production Branch** = `develop`.
5. Deploy xong, lấy địa chỉ (vd `https://gotogether-admin.vercel.app`) điền vào `ADMIN_WEB_BASE_URL`
   và `CORS_ALLOWED_ORIGINS` ở Render.

Hàm của Vercel Hobby chờ được tới 300 giây, đủ cho lúc backend đang khởi động.

## 6. Tài khoản Web admin đầu tiên

Profile `prod` không có tài khoản mẫu. Tạo tài khoản Quản trị đầu tiên bằng **SQL Editor** của Neon
(chưa có mật khẩu), rồi đặt mật khẩu qua “Quên mật khẩu” (ADM-01 A1), cách này kiểm tra luôn email:

```sql
INSERT INTO admin_account (email, full_name, role, status, created_by)
VALUES ('<email của bạn>', '<họ tên>', 'ADMIN', 'ACTIVE', 'bootstrap');
```

Mở web admin → **Quên mật khẩu** → nhập email → mở link trong email → đặt mật khẩu. Các tài khoản
admin khác tạo trong ADM-23.

## 7. App (flavor dev gọi bản trên Render)

`mobile/env/dev-render.json` giống `env/dev.json` nhưng trỏ tới Render / Vercel và chờ API tối đa
180 giây (`API_TIMEOUT_SECONDS`) cho lúc máy chủ đang khởi động:

```bash
cd mobile && flutter run --flavor dev --dart-define-from-file=env/dev-render.json
```

Địa chỉ Render / Vercel thật khác mặc định thì sửa `API_BASE_URL`, `WEB_BASE_URL` trong file này.

## Giới hạn cần biết

- Người đầu tiên mở app sau 15 phút không ai dùng phải chờ 1–3 phút. Không dùng dịch vụ ping để giữ
  máy chủ chạy: tốn giờ chạy (750 giờ / tháng) và ngược với QĐ-82.
- Admin vẫn phải bấm “Chốt mùa” (ADM-19) và “Dọn dữ liệu” (ADM-22) theo quy trình vận hành.
- Gói miễn phí có thể đổi điều kiện: xem lại trang giá của từng dịch vụ khi đăng ký.

# Deploy môi trường dev trên internet (miễn phí, không cần thẻ thanh toán)

**Chỉ dùng cho dev**: cho nhóm dev / test dùng thử qua internet. Prod chưa chốt và sẽ dùng công nghệ
khác; không đưa người dùng thật vào môi trường này. Dựng bằng các gói miễn phí không đòi thẻ. Máy
chủ được phép tắt khi không có người dùng vì backend không còn tác vụ chạy theo giờ (QĐ-82).

| Phần | Dịch vụ | Ghi chú |
|---|---|---|
| Backend | Render Free, khu vực Singapore (`render.yaml`) | 512 MB RAM, 0,1 CPU; tắt sau 15 phút không có request, request đầu mất 1–3 phút để khởi động; 750 giờ chạy / tháng cho cả tài khoản |
| Database | Neon Free, khu vực Singapore | Tự tắt sau 5 phút không dùng; khoảng 1 GB / project |
| Ảnh | Neon Object Storage (S3-compatible), cùng project Neon | 5 GB / project; Singapore; bucket công khai để app đọc ảnh, không có CDN |
| Web admin | Vercel Hobby, khu vực Singapore (`admin-web/vercel.json`) | Không dùng cho mục đích thương mại: chỉ cho giai đoạn thử |
| Email OTP | Brevo, gửi qua API HTTPS (`MAIL_MODE=brevo`) | Render Free chặn cổng SMTP 25, 465, 587 |
| Push | Firebase project dev (`gotogether-dev`) | Như máy dev |

Backend chạy profile `prod` vì máy chủ mở ra internet (log JSON, không có dữ liệu mẫu
`dev-seed`, không có token giả Google / Apple), nhưng là môi trường dev: `APP_ENV=dev` nên
`/public/health` báo `"env":"dev"`.

**Swagger bản dev:** `https://<tên service>.onrender.com/api/v1/swagger-ui/index.html`, bật bằng
`SWAGGER_ENABLED=true`. Lấy token: gọi `POST /auth/login` (người chơi) hoặc `POST /auth/admin/login`
(admin), chép `accessToken` vào nút **Authorize**. API gọi thử tác động thẳng vào dữ liệu dev.

**Chỉ deploy khi merge vào `main`**: `develop` để code hằng ngày, không deploy. Muốn cập nhật bản dev
trên internet thì mở PR `develop` → `main` và merge; Render (backend, chỉ khi có thay đổi trong
`backend/`) và Vercel (web admin) tự deploy từ `main`. Cách này giữ phút build miễn phí của Render
(500 phút / tháng, mỗi lần build backend khoảng 5–10 phút).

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

## 2. Neon Object Storage (ảnh)

Kho ảnh nằm trên branch `dev` của chính project Neon ở mục 1 (Singapore), tương thích S3, chỉ hỗ trợ
địa chỉ dạng path-style. Đã thử `S3FileStorage` với kho này (ghi, đọc, đọc công khai không cần khóa,
xóa): chạy đúng, không cần sửa code.

Đã tạo cho môi trường dev (ngày 22/12/2026):

```bash
neon buckets create gotogether-dev-media --access-level public_read --project-id little-moon-79242363 --branch dev
neon credentials create --scope storage:read --scope storage:write --name gotogether-dev-backend --project-id little-moon-79242363 --branch dev
```

- Bucket `public_read`: ai có link cũng đọc được ảnh, ghi phải có khóa. Chỉ chọn được lúc tạo bucket.
- Khóa `gotogether-dev-backend`: chỉ đọc / ghi file trên branch `dev` của project này, không đụng
  database; không hết hạn; thu hồi bằng `neon credentials revoke <token_id>`.

Giá trị cho Render (đã ghi sẵn trong `render.yaml`, trừ khóa):

| Biến | Giá trị |
|---|---|
| `S3_ENDPOINT` | `https://br-tiny-voice-biz5bw71.storage.c-5.ap-southeast-1.aws.neon.tech` |
| `S3_REGION` | `ap-southeast-1` |
| `S3_BUCKET` | `gotogether-dev-media` |
| `S3_PATH_STYLE` | `true` |
| `STORAGE_PUBLIC_BASE_URL` | `https://br-tiny-voice-biz5bw71.storage.c-5.ap-southeast-1.aws.neon.tech/gotogether-dev-media` |
| `S3_ACCESS_KEY`, `S3_SECRET_KEY` | **Nhập tay trên Render.** Neon Console → **Connect** → tab **Storage** → **Reveal credential** (hoặc `neon credentials reveal <token_id>`): `token_id` (`nak_live_…`) là `S3_ACCESS_KEY`, `s3_secret_access_key` (`nsk_live_…`) là `S3_SECRET_KEY` |

Endpoint gắn với branch (`br-…`): tạo lại branch hoặc project thì lấy endpoint mới bằng Neon Console
→ Connect → Storage, hoặc `neon api /projects/<project-id>/branches/<branch-id>/storage`.

Lượng tải ra công khai miễn phí khoảng 5 GB / tháng, dùng chung với database: đủ cho dev.

## 3. Brevo (email OTP)

1. Đăng ký https://www.brevo.com.
2. **Senders, Domains & Dedicated IPs** → **Senders** → thêm và xác minh email người gửi.
3. **SMTP & API** → **API Keys** → tạo khóa.
4. Ghi lại cho Render: `BREVO_API_KEY`, `MAIL_FROM` (email người gửi đã xác minh).

## 4. Render (backend)

1. Đăng ký https://render.com bằng GitHub, cho phép đọc repo `gotogether`.
2. **New** → **Blueprint** → chọn repo; Render đọc `render.yaml` và tạo dịch vụ `gotogether-api-dev`
   (Docker, gói Free, Singapore, nhánh `main`). Lần đầu: `main` phải có `render.yaml`, tức đã merge
   `develop` vào `main`.
3. Nhập các biến `sync: false`:
   - mục 1, 2, 3 ở trên;
   - `FIREBASE_CREDENTIALS_JSON`: khóa service account của Firebase project dev (dán JSON hoặc base64);
   - `GOOGLE_CLIENT_IDS`: Web client ID mà app dev dùng (`GOOGLE_SERVER_CLIENT_ID` trong `mobile/env/dev.json`);
   - `WEB_PROXY_SECRET`: sinh bằng `openssl rand -base64 32`, ghi lại để nhập cùng giá trị ở Vercel (mục 5);
   - `ADMIN_WEB_BASE_URL`, `CORS_ALLOWED_ORIGINS`: địa chỉ Vercel ở mục 5 (điền sau cũng được).

   `JWT_SECRET`, `BIRTH_DATE_KEY` do Render tự sinh. **Không đổi `BIRTH_DATE_KEY` sau khi đã có
   người dùng**: đổi khóa thì không đọc lại được ngày sinh đã lưu.
4. Chờ deploy xong, mở `https://gotogether-api-dev.onrender.com/api/v1/public/health` → `"status":"UP"`.
   Render có thể thêm hậu tố vào tên nếu `gotogether-api-dev` đã có người dùng: lấy địa chỉ thật ở
   Dashboard và sửa các mục dưới cho khớp.

Image build từ `backend/Dockerfile`; CI (`ci-backend.yml`, job `docker`) kiểm tra image build được.
Máy mạnh hơn thì đổi `JAVA_OPTS` (mặc định dành cho 512 MB RAM).

**Kiểm tra IP sau lần deploy đầu (dev và prod):** đăng nhập web admin một lần, mở **Nhật ký thao
tác** và so IP của dòng đăng nhập với IP thật (mở https://ifconfig.me trên cùng trình duyệt). Khác
nhau thì xem log backend có cảnh báo `WEB_PROXY_SECRET` không, và CDN đứng trước backend có phải
Cloudflare không (`CLIENT_IP_EDGE_PROXIES`).

## 5. Vercel (web admin)

1. Đăng ký https://vercel.com bằng GitHub → **Add New** → **Project** → chọn repo.
2. **Root Directory** = `admin-web`; Framework tự nhận Next.js.
3. **Environment Variables**:
   - `API_BASE_URL` = `https://gotogether-api-dev.onrender.com/api/v1`
   - `WEB_PROXY_SECRET` = đúng giá trị đã nhập ở Render (để nhật ký ghi đúng IP người dùng)
   - `NEXT_PUBLIC_APP_ENV` = `dev` (hiện nhãn DEV, để không nhầm với bản thật)
   - `NEXT_PUBLIC_MAP_TILE_URL`, `NEXT_PUBLIC_MAP_ATTRIBUTION`: như `.env.production.example`
   Khu vực chạy đặt ở `admin-web/vercel.json` (`sin1`). Không đặt thì Vercel chạy ở Mỹ (`iad1`), mỗi
   lần gọi API đi vòng Việt Nam → Mỹ → Singapore. Kiểm tra: header `x-vercel-id` có `::sin1::`.
4. **Settings → Git → Production Branch** = `main`. Vercel vẫn tạo bản xem thử (Preview) cho nhánh
   khác; muốn tắt: **Settings → Git → Ignored Build Step** → chọn *Only build production*.
5. Deploy xong, lấy địa chỉ (vd `https://gotogether-admin-dev.vercel.app`) điền vào `ADMIN_WEB_BASE_URL`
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

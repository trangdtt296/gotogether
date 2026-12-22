# Dịch vụ ngoài: đăng ký và cấu hình (KAN-16)

Tài liệu này hướng dẫn đăng ký từng dịch vụ ngoài cho 2 môi trường dev và prod, và chỉ ra giá trị nào đặt vào biến môi trường nào.

**Làm theo thứ tự nào, việc nào miễn phí, cách để bàn giao được:** xem [external-services-setup.md](external-services-setup.md).

**Nguyên tắc chung**
- Mỗi môi trường dùng tài khoản, project, bucket riêng. Đặt tên theo mẫu `gotogether-dev` / `gotogether-prod`.
- Không commit khóa bí mật vào repo. Ở prod, khóa đặt trong biến môi trường của server hoặc GitHub Secrets (environment `production`). Ở dev, mỗi người copy `backend/.env.dev.example` thành `backend/.env.dev` (không commit); profile dev tự đọc file này.
- Không có khóa thì dev vẫn chạy được: email ghi ra log, ảnh lưu thư mục local, push ghi ra log, đăng nhập Google / Apple dùng token giả (`app.auth.dev-stubs`).
- File mẫu biến môi trường: [backend/.env.prod.example](../../backend/.env.prod.example), [backend/.env.dev.example](../../backend/.env.dev.example), [mobile/env/prod.example.json](../../mobile/env/prod.example.json).

## Tổng hợp

| Dịch vụ | Dev (mặc định) | Prod | Biến backend | Khóa mobile (`env/<flavor>.json`) | Khóa bí mật? |
|---|---|---|---|---|---|
| Email OTP, cảnh báo | Ghi log (`MAIL_MODE=log`) | SMTP, hoặc API Brevo (`MAIL_MODE=brevo`) khi máy chủ chặn cổng SMTP | `MAIL_MODE`, `MAIL_FROM`, `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `BREVO_API_KEY` | – | `SMTP_PASS`, `BREVO_API_KEY` |
| Đăng nhập Google | Token giả, hoặc Client ID dev | Client ID prod | `GOOGLE_CLIENT_IDS` | `GOOGLE_SERVER_CLIENT_ID` | Không |
| Đăng nhập Apple (iOS) | Token giả | Sign in with Apple | `APPLE_CLIENT_IDS` | `APPLE_SIGN_IN_ENABLED` | Không |
| Lưu ảnh | Thư mục `./storage-dev` | Kho S3-compatible + CDN | `STORAGE_MODE`, `STORAGE_PUBLIC_BASE_URL`, `STORAGE_MAX_OBJECT_SIZE`, `S3_ENDPOINT`, `S3_REGION`, `S3_BUCKET`, `S3_ACCESS_KEY`, `S3_SECRET_KEY`, `S3_PATH_STYLE` | – | `S3_SECRET_KEY` |
| Push (FCM, APNs) | Ghi log (`PUSH_MODE=log`) | FCM | `PUSH_MODE`, `FIREBASE_CREDENTIALS_JSON` hoặc `FIREBASE_CREDENTIALS_PATH` | `FIREBASE_*` | File service account |
| Tìm địa điểm theo tên (ADM-04) | Nominatim (OpenStreetMap), không cần khóa | Nominatim (mặc định); Goong nếu cần | `PLACES_PROVIDER`, `GOONG_API_KEY` (chỉ khi dùng Goong) | – | `GOONG_API_KEY` (chỉ khi dùng Goong) |
| Bản đồ và vị trí | – | – | – | Làm ở APP-17 / ADM-18 | Tùy nhà cung cấp |
| Đếm khuôn mặt | ML Kit trên máy | ML Kit trên máy | – | – | Không cần đăng ký |

## 1. Gửi email (OTP, cảnh báo)

Code: `shared.mail.SmtpMailSender` (`app.mail.mode=smtp`), `LogMailSender` (dev).

1. Chọn nhà cung cấp SMTP giao dịch, vd Amazon SES, Brevo, Mailgun, SendGrid. Cần gói gửi được tối thiểu số OTP dự kiến mỗi ngày.
2. Xác minh tên miền gửi `gotogether.vn`: thêm bản ghi **SPF**, **DKIM**, **DMARC** vào DNS theo hướng dẫn của nhà cung cấp. Thiếu các bản ghi này thì email OTP dễ vào thư rác.
3. Tạo thông tin đăng nhập SMTP rồi đặt `SMTP_HOST`, `SMTP_PORT` (587, STARTTLS), `SMTP_USER`, `SMTP_PASS`, `MAIL_FROM=no-reply@gotogether.vn`.
4. **Email ẩn của Apple (BR-14 của APP-03):** vào Apple Developer → Certificates, Identifiers & Profiles → Services → *Sign in with Apple for Email Communication*. Đăng ký tên miền `gotogether.vn` và địa chỉ `no-reply@gotogether.vn`. Thiếu bước này thì Apple không chuyển email OTP tới địa chỉ `…@privaterelay.appleid.com`.
5. Dev muốn thử gửi thật: đặt `MAIL_MODE=smtp` và các biến `SMTP_*` của tài khoản dev.
6. Máy chủ chặn cổng SMTP (vd Render Free): đặt `MAIL_MODE=brevo`, `BREVO_API_KEY`, `MAIL_FROM` là email người gửi đã xác minh ở Brevo; email gửi qua API HTTPS (cổng 443). Xem [deploy-render.md](../conventions/deploy-render.md).

## 2. Đăng nhập Google và Apple (QĐ-46)

Code backend: `auth.service.login.DefaultSocialTokenVerifier`, `GoogleIdTokenVerifier`, `AppleIdTokenVerifier`. Code mobile: `features/auth/data/social_sign_in.dart`.

### Google
1. Google Cloud Console, project `gotogether-dev` / `gotogether-prod` → *APIs & Services* → *OAuth consent screen*: điền tên app, email hỗ trợ, tên miền, link điều khoản và chính sách quyền riêng tư.
2. *Credentials* → tạo OAuth Client ID:
   - **Web application**: Client ID này app dùng làm `serverClientId`, và backend kiểm tra `aud` của ID token theo nó. Ghi vào `GOOGLE_SERVER_CLIENT_ID` (mobile) và `GOOGLE_CLIENT_IDS` (backend).
   - **Android**: package `vn.gotogether.app.dev` / `vn.gotogether.app`, kèm SHA-1 của keystore. Dev dùng keystore debug (`keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore`). Prod dùng SHA-1 của khóa ký ứng dụng trên Google Play Console.
   - **iOS**: Bundle ID `vn.gotogether.app.dev` / `vn.gotogether.app`. Khi build iOS thì thêm URL scheme (reversed client ID) vào `Info.plist`.
3. `GOOGLE_CLIENT_IDS` nhận nhiều giá trị, cách nhau bằng dấu phẩy.

### Apple (chỉ iOS)
Cần tài khoản Apple Developer trả phí. ADR-001 ghi giai đoạn hiện tại chưa có tài khoản này, nên trong lúc chờ, dev dùng token giả.
1. Apple Developer → Identifiers → App ID `vn.gotogether.app` và `vn.gotogether.app.dev`: bật capability **Sign in with Apple**.
2. Trên máy Mac, mở Xcode, chọn target Runner → *Signing & Capabilities* → thêm **Sign in with Apple**. Xcode sẽ tạo file `Runner.entitlements`; commit file này.
3. Backend: đặt `APPLE_CLIENT_IDS=vn.gotogether.app` (prod) hoặc `vn.gotogether.app.dev` (dev). Đây là audience của ID token Apple.
4. Mobile: đặt `"APPLE_SIGN_IN_ENABLED": true` trong `env/<flavor>.json`.
5. Bước đăng ký email ở mục 1.4.

## 3. Lưu ảnh: object storage + CDN

Code: `shared.storage.FileStorage`, gồm `S3FileStorage` (`STORAGE_MODE=s3`) và `LocalFileStorage` (dev).

**Dev không cần đăng ký gì:** file nằm ở `backend/storage-dev`, backend tự phát ảnh đại diện và ảnh nhóm qua `/api/v1/public/files/...` (`app.storage.serve-local-files`, chỉ bật ở profile `dev`; đặt `STORAGE_PUBLIC_BASE_URL` thì dùng địa chỉ đó thay thế).

1. Chọn kho **S3-compatible**: AWS S3, Cloudflare R2, Viettel / FPT / VNG Cloud Object Storage hoặc MinIO. Backend dùng AWS SDK nên chạy được với mọi nhà cung cấp hỗ trợ API S3.
2. Tạo bucket riêng cho từng môi trường: `gotogether-dev`, `gotogether-prod`. Để bucket **riêng tư**: không cho đọc công khai, chặn liệt kê file. Bật mã hóa phía máy chủ nếu nhà cung cấp có.
3. Tạo access key **chỉ có quyền trên bucket đó** (`s3:PutObject`, `s3:GetObject`, `s3:DeleteObject`). Đặt `S3_ACCESS_KEY`, `S3_SECRET_KEY`, `S3_BUCKET`, `S3_REGION`, và `S3_ENDPOINT` khi không dùng AWS. Ví dụ R2: `https://<account-id>.r2.cloudflarestorage.com`, `S3_REGION=auto`. MinIO thì đặt thêm `S3_PATH_STYLE=true`. Nếu server chạy trên AWS và có IAM role thì để trống 2 biến khóa.
4. **CDN:** đặt CDN trước bucket (CloudFront + Origin Access Control, hoặc tên miền riêng của R2), vd `https://cdn.gotogether.vn`, rồi ghi vào `STORAGE_PUBLIC_BASE_URL`. `FileStorage.publicUrl(key)` chỉ dùng cho file công khai (poster, hình tem, ảnh nhiệm vụ). Ảnh kép và album nhóm là dữ liệu riêng của nhóm (QĐ-24, NFR-06), nên không đưa ra qua địa chỉ công khai. Tính năng album sẽ chọn cách cấp quyền xem (qua API backend hoặc link có hạn).
5. **Giới hạn dung lượng:**
   - `STORAGE_MAX_OBJECT_SIZE` (mặc định 10MB) là giới hạn kỹ thuật cho 1 file. `spring.servlet.multipart` cũng giới hạn 10MB / file và 25MB / request.
   - Giới hạn nghiệp vụ của từng màn hình kiểm tra riêng, vd APP-29: ảnh minh họa tối đa 10 MB, app nén xuống 1.600 px.
   - Đặt quota và cảnh báo chi phí cho bucket ở nhà cung cấp.
6. **Xóa theo chính sách:**
   - Bucket chỉ cần 1 lifecycle rule: *hủy multipart upload chưa hoàn tất sau 1 ngày*.
   - Việc xóa ảnh theo nghiệp vụ do service của từng module gọi `FileStorage.delete` (không có job theo giờ, QĐ-82), ví dụ:
     - xóa PII (ảnh đại diện) 30 ngày sau khi xác nhận xóa tài khoản (QĐ-30);
     - ảnh kép giữ cho thành viên còn lại (QĐ-30);
     - ảnh bị yêu cầu gỡ thì ẩn, không xóa tem (GT-033).
   - Không đặt lifecycle tự xóa theo tuổi file cho toàn bucket.
7. Đặt khóa file dạng `<loại>/<năm>/<tháng>/<mã ngẫu nhiên>.<đuôi>`, chỉ gồm chữ thường, số và `- _ . /`, không chứa thông tin cá nhân.

## 4. Push notification (APNs, FCM)

Code backend: `notifications.service.push.PushSender`, gồm `FcmPushSender` (`PUSH_MODE=fcm`) và `LogPushSender` (dev). Code mobile: `core/push/push_messaging.dart`.

FCM giờ gửi thẳng tới **Firebase Installation ID (FID)**. API token FCM kiểu cũ (`getToken`, `setToken`) đã bị đánh dấu deprecated. App lấy FID qua `onRegistered` rồi gửi lên máy chủ; FID lưu ở cột `user_device.push_token`.

1. Firebase console: tạo 2 project `gotogether-dev` và `gotogether-prod`.
2. Trong mỗi project, thêm 2 app:
   - Android: package `vn.gotogether.app.dev` / `vn.gotogether.app`;
   - iOS: Bundle ID tương ứng.
3. Vào *Project settings* → *General* → *Your apps*, chép các giá trị vào `env/<flavor>.json`:
   - `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`;
   - `FIREBASE_ANDROID_API_KEY` / `FIREBASE_ANDROID_APP_ID` (app Android);
   - `FIREBASE_IOS_API_KEY` / `FIREBASE_IOS_APP_ID` (app iOS).

   App khởi tạo Firebase bằng các giá trị này nên không cần file `google-services.json` / `GoogleService-Info.plist`. Các giá trị này không phải khóa bí mật. Thiếu thì app vẫn chạy, chỉ không có push.
4. **APNs (iOS), cần tài khoản Apple Developer trả phí:**
   - Apple Developer → *Keys* → tạo khóa **APNs (.p8)**. Ghi lại Key ID và Team ID.
   - Firebase → *Project settings* → *Cloud Messaging* → *Apple app configuration*: tải khóa .p8 lên cả 2 project.
   - Trong Xcode, thêm capability **Push Notifications** và **Background Modes → Remote notifications**, rồi commit `Runner.entitlements`.
5. **Backend:** Firebase → *Project settings* → *Service accounts* → *Generate new private key*.
   - Lưu file JSON **ngoài repo** (vd `D:\secrets\gotogether-dev-firebase-adminsdk.json`, hoặc file secret trên server). `.gitignore` đã chặn `*firebase-adminsdk*.json`.
   - Đặt `PUSH_MODE=fcm` và 1 trong 2: `FIREBASE_CREDENTIALS_PATH` (đường dẫn file, dùng ở máy dev) hoặc `FIREBASE_CREDENTIALS_JSON` (nội dung khóa dạng JSON hoặc base64, dùng cho server và GitHub Secrets; ưu tiên hơn path).
6. Android 13 trở lên phải xin quyền hiện thông báo. Thời điểm xin quyền và banner nhắc bật thông báo làm theo SRS APP-39 / APP-42, không xin ngay lúc mở app.

## 5. Bản đồ và vị trí

- Lấy vị trí (`geolocator`): không cần đăng ký. Khi làm APP-17 thì khai báo quyền vị trí trong `AndroidManifest.xml` (`ACCESS_FINE_LOCATION`) và `Info.plist` (`NSLocationWhenInUseUsageDescription`, câu mô tả tiếng Việt).
- Bản đồ (`flutter_map` trên app, bản đồ vẽ vùng ở ADM-18 trên web): cần nhà cung cấp tile có điều khoản cho phép dùng trong app thương mại, vd MapTiler, Stadia Maps, Mapbox hoặc tile server tự dựng. **Không dùng tile server công cộng `tile.openstreetmap.org`**, vì chính sách sử dụng của OSM không cho app dùng với tải lớn.
  - Đăng ký 1 tài khoản, tạo 2 khóa dev / prod và giới hạn mỗi khóa theo package / Bundle ID / tên miền.
  - Khi làm APP-17 / ADM-18 thì thêm khóa `MAP_TILE_URL` vào `env/<flavor>.json` và `NEXT_PUBLIC_MAP_TILE_URL` vào `.env.*` của web.
  - Ghi chú ghi công (attribution) trên bản đồ theo yêu cầu của nhà cung cấp.

### Tìm địa điểm theo tên (Nominatim, hoặc Goong nếu cần)

- Mặc định dùng Nominatim của OpenStreetMap ở cả dev và prod, không cần khóa. Chỉ admin dùng, tối đa 30 lượt tìm mỗi phút mỗi admin. Điều khoản máy chủ công cộng Nominatim: tối đa 1 request/giây, phải có User-Agent, không dùng nặng; nếu dùng nhiều thì tự dựng Nominatim hoặc đổi sang Goong.
- Muốn dùng Goong: đặt `PLACES_PROVIDER=goong` và `GOONG_API_KEY`; phần dưới mô tả Goong.

- Dùng ở ADM-04 để admin gõ tên quán rồi tự lấy tọa độ. Backend gọi Goong (Place/AutoComplete, Place/Detail), khóa `GOONG_API_KEY` chỉ nằm ở server.
- Đăng ký tài khoản Goong, tạo khóa API và đặt vào biến môi trường. Bảng giá Goong (goong.io/pricing-plans) hiện không có gói miễn phí rõ ràng: gói Lite tối đa 30.000 request/tháng và 240 request/phút, giá ghi "dưới 2.000.000 VND" (chưa rõ giá chính xác); các gói trên là Basic 100.000, Pro 200.000, Business 400.000 request/tháng. Hỏi Goong giá Lite trước khi dùng; hạn mức tính theo khóa, nên mỗi công ty dùng bản triển khai riêng thì đăng ký khóa riêng.
- Máy chủ giới hạn 30 lượt tìm mỗi phút cho mỗi tài khoản admin. Lỗi hoặc hết hạn mức thì form vẫn dùng được bằng cách bấm lên bản đồ.

## 6. Đếm khuôn mặt cho ảnh kép (QĐ-68)

- Chỉ đếm trên app bằng **Google ML Kit Face Detection** (`google_mlkit_face_detection`). Thư viện chạy hoàn toàn trên máy, không cần đăng ký, không cần API key, không gửi ảnh ra ngoài. Thêm vào khi làm APP-18, cài đặt qua interface `core/face/face_counter.dart`.
- Yêu cầu nền tảng của ML Kit: Android `minSdk` ≥ 21 (app đang dùng 24), iOS ≥ 15.5 (app đang ở 15.0, tăng lên khi thêm thư viện). Không lưu dữ liệu sinh trắc học, chỉ gửi số khuôn mặt lên máy chủ (NFR-06).
- Máy chủ chưa đếm lại ở MVP. Service đếm khuôn mặt phía máy chủ để phát triển sau (KAN-99, HOAN X-17).

## Danh sách việc khi đăng ký (người có tài khoản thực hiện)

| # | Việc | dev | prod |
|---|---|---|---|
| 1 | Nhà cung cấp SMTP, xác minh tên miền (SPF / DKIM / DMARC) | ☐ | ☐ |
| 2 | Google Cloud: OAuth consent + Client ID Web / Android / iOS | ☐ | ☐ |
| 3 | Apple Developer (trả phí): Sign in with Apple, đăng ký email gửi, khóa APNs | ☐ | ☐ |
| 4 | Bucket S3-compatible + access key giới hạn bucket + CDN | ☐ | ☐ |
| 5 | Firebase project + app Android / iOS + service account | ☐ | ☐ |
| 6 | Nhà cung cấp tile bản đồ + khóa giới hạn theo app / tên miền | ☐ | ☐ |
| 7 | Đặt khóa vào GitHub Secrets / biến môi trường server; chạy thử | ☐ | ☐ |

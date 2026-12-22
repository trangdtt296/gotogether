# Thiết lập dịch vụ ngoài: lộ trình từng bước (KAN-16)

Đây là danh sách việc theo thứ tự, chia 2 phần: **làm ngay** (miễn phí) và **làm sau** (tốn phí). Chi tiết kỹ thuật của từng dịch vụ (biến môi trường, code) xem ở [external-services.md](external-services.md).

> Giá và hạn mức miễn phí ghi ở đây chỉ để tham khảo, lấy theo thời điểm viết (12/2026). Kiểm tra lại trên trang của nhà cung cấp trước khi đăng ký.

## Nguyên tắc để bàn giao được

1. **Không đăng ký bằng tài khoản cá nhân.** Tạo 1 tài khoản Google dùng riêng cho dự án (gọi là *tài khoản vận hành*), vd `gotogether.ops@gmail.com`. Dùng tài khoản này làm chủ sở hữu mọi dịch vụ: Google Cloud, Firebase, SMTP, bản đồ. Khi có tên miền thì chuyển sang email trên tên miền, vd `ops@gotogether.vn`.
2. **Thêm người, không chia mật khẩu.**
   - Ở mỗi console, thêm tài khoản cá nhân của từng thành viên với vai trò phù hợp (Owner / Editor).
   - Khi bàn giao, chỉ cần thêm người mới và gỡ người cũ.
3. **Có 1 kho mật khẩu chung**, vd Bitwarden (gói tổ chức miễn phí cho 2 người). Lưu vào kho:
   - mật khẩu tài khoản vận hành;
   - mã khôi phục 2FA;
   - mọi khóa bí mật: SMTP, S3, file JSON Firebase, khóa APNs .p8.

   Repo không chứa khóa bí mật nào.
4. **Bật 2FA** cho tài khoản vận hành. Dùng số điện thoại công việc hoặc ứng dụng xác thực, và lưu mã khôi phục vào kho mật khẩu.
5. **Ghi sổ tài khoản**: điền bảng ở cuối tài liệu này (dịch vụ, console, tài khoản chủ, khóa nằm ở đâu). Chỉ ghi *tên mục trong kho mật khẩu*, không ghi khóa.
6. **Mã nguồn:** repo GitHub hiện nằm dưới tài khoản cá nhân. Nên tạo GitHub Organization (miễn phí), vd `gotogether-app`, rồi *Transfer repository* sang đó. Secrets, quyền và CI đi theo repo, sau này bàn giao bằng cách thêm thành viên vào Organization.

## Tổng quan

| # | Việc | Làm ngay (miễn phí) | Làm sau (tốn phí / cần điều kiện) |
|---|---|---|---|
| 0 | Tài khoản vận hành, kho mật khẩu, GitHub Organization | ✅ | |
| 1 | Firebase dev + prod, push Android, khóa service account | ✅ | APNs (cần Apple Developer) |
| 2 | Google OAuth Client ID (Web, Android, iOS) | ✅ dev; ✅ prod Web / iOS | prod Android: SHA-1 của Google Play (25 USD, 1 lần) |
| 3 | SMTP | ✅ dev: Brevo gói miễn phí + người gửi đã xác minh | Tên miền `gotogether.vn` + SPF / DKIM / DMARC; gói trả phí khi lượng gửi lớn |
| 4 | Kho ảnh S3 + CDN | ✅ dev: thư mục local, có thể thêm MinIO trên máy | Cloudflare R2 / AWS S3 (cần thẻ thanh toán) + CDN (cần tên miền) |
| 5 | Apple: Sign in with Apple, email ẩn, APNs | Xin D-U-N-S (miễn phí, mất vài ngày đến vài tuần) | Apple Developer Program 99 USD / năm + máy Mac |
| 6 | Tile bản đồ | ✅ khóa dev miễn phí (khi làm APP-17) | Gói thương mại khi lên prod |
| 7 | GitHub Secrets / biến môi trường server | ✅ tạo sẵn GitHub Environments | Server prod |

---

## Phần A. Làm ngay (miễn phí)

### A0. Tài khoản vận hành và kho mật khẩu (~30 phút)
1. Tạo Gmail mới cho dự án. Google thường bắt xác minh số điện thoại khi tạo tài khoản:
   - Dùng số của dự án / công ty nếu có. Không có thì dùng tạm số cá nhân, chỉ để xác minh lúc tạo.
   - Bật 2FA bằng **ứng dụng xác thực** (Google Authenticator, Microsoft Authenticator…), không dùng SMS. Lưu *khóa thiết lập* (secret key) của ứng dụng xác thực và **mã dự phòng** (backup codes) vào kho mật khẩu, để người khác khôi phục được mà không cần điện thoại của bạn.
   - Sau đó vào *Tài khoản Google → Bảo mật*, gỡ số cá nhân khỏi *Số điện thoại khôi phục* và *Xác minh 2 bước*. Khi bàn giao, người nhận thêm số của họ.
2. Tạo Bitwarden Organization "GoTogether". Tạo các thư mục: `dev`, `prod`, `accounts`. Mời thành viên.
3. Lưu thông tin đăng nhập tài khoản vận hành vào `accounts`.
4. (Nên làm) Tạo GitHub Organization, chuyển repo sang đó: *Settings → General → Danger Zone → Transfer*. Sau khi chuyển, chạy `git remote set-url origin <địa chỉ mới>` ở máy mỗi người.

### A1. Firebase cho push (~45 phút)
Làm 2 lần: một lần cho `gotogether-dev`, một lần cho `gotogether-prod`.

1. Đăng nhập https://console.firebase.google.com bằng tài khoản vận hành → *Add project*.
   - Tên: `gotogether-dev` (lần sau: `gotogether-prod`).
   - **Bật Google Analytics** (KAN-20 dùng Firebase Analytics); chọn tài khoản Analytics của dự án.
   - Gói **Spark** (miễn phí); FCM không tính phí.
2. *Project settings → General → Your apps → Add app → Android*:
   - package `vn.gotogether.app.dev` (prod: `vn.gotogether.app`);
   - **không cần** tải `google-services.json`.
3. *Add app → iOS*: Bundle ID `vn.gotogether.app.dev` (prod: `vn.gotogether.app`). Không cần tải file plist.
4. Chép thông số vào `mobile/env/dev.json`. File này được commit, vì các giá trị Firebase không phải khóa bí mật:
   - `FIREBASE_PROJECT_ID`: *Project ID*
   - `FIREBASE_MESSAGING_SENDER_ID`: *Project number*
   - `FIREBASE_ANDROID_APP_ID`, `FIREBASE_ANDROID_API_KEY`: trong app Android (*App ID*, *Web API Key*)
   - `FIREBASE_IOS_APP_ID`, `FIREBASE_IOS_API_KEY`: trong app iOS

   Với prod: điền vào `mobile/env/prod.json` (không commit), và lưu một bản vào kho mật khẩu mục `prod/mobile-env`.
5. **Khóa backend:** *Project settings → Service accounts → Generate new private key*.
   - Lưu file vào kho mật khẩu (dạng file đính kèm), mục `dev/firebase-service-account`.
   - Trên máy dev, lưu vào thư mục **ngoài repo**, vd `D:\secrets\gotogether-dev-firebase-adminsdk.json`.
6. Thêm thành viên: *Project settings → Users and permissions*. Thêm tài khoản cá nhân của bạn với vai trò Owner.
7. Thử: copy `backend/.env.dev.example` thành `backend/.env.dev`, sửa:
   ```
   PUSH_MODE=fcm
   FIREBASE_CREDENTIALS_PATH=D:/secrets/gotogether-dev-firebase-adminsdk.json
   ```
   Chạy backend: log có dòng `Push FCM: project=gotogether-dev` là được.

> Tạo Firebase project thì cũng tạo luôn một Google Cloud project trùng tên. Bước A2 dùng chính project này.

### A1b. Đo lường và giám sát lỗi: Firebase Analytics, Crashlytics (KAN-20, ~20 phút)
Làm cho cả `gotogether-dev` và `gotogether-prod`. App không cần file cấu hình thêm: dùng chung thông số Firebase trong `mobile/env/<flavor>.json`.

1. Project đã tạo mà chưa bật Analytics: *Project settings → Integrations → Google Analytics → Enable*.
2. *Crashlytics* (menu Run / DevOps) → *Enable Crashlytics*. Crash đầu tiên hiện sau khi chạy bản release (bản debug không gửi).
3. Cảnh báo crash: *Crashlytics → Alerts* (hoặc *Project settings → Integrations*) bật email cho *New fatal issue*, *Regressed issue*, *Velocity alert*; thêm email vận hành.
4. iOS (bản phát hành, làm khi có B5): để Crashlytics đọc được stack trace, tải dSYM lên sau khi build. Thêm Run Script `${BUILD_DIR%/Build/*}/SourcePackages/checkouts/firebase-ios-sdk/Crashlytics/run` vào target Runner, hoặc chạy tay `upload-symbols -gsp <GoogleService-Info.plist> -p ios <thư mục dSYM>`.
5. Android: Gradle plugin `com.google.firebase.crashlytics` đã có trong `mobile/android`; bản phát hành có làm rối mã (obfuscate) thì bật tải mapping khi làm B2.

Nguyên tắc (KAN-20):
- Sự kiện ở mục "Sự kiện đo lường" của SRS: phần xảy ra trên app gửi Firebase Analytics (`AnalyticsTracker`); phần xảy ra trên máy chủ (thao tác Web admin, duyệt vào nhóm, trao huy hiệu) ghi log `event=<tên> …` qua logger `analytics` của backend (`ServerEvents`).
- Không gửi dữ liệu cá nhân (email, tên, số điện thoại, token), không đặt user id; Android tắt thu mã quảng cáo.
- Bản debug không gửi Analytics / Crashlytics, chỉ in log `[analytics] …`.
- Lỗi API: backend ghi lỗi 5xx mức ERROR kèm `requestId`, method, đường dẫn (bản prod log JSON). Khi có server prod (B7), đặt cảnh báo theo log: có dòng `level=ERROR` hoặc tỉ lệ 5xx vượt ngưỡng thì gửi email vận hành.

### A2. Google OAuth Client ID (~45 phút)
`mobile/env/dev.json` đang có sẵn một Web Client ID dev, tạo trong một Google Cloud project của tài khoản cá nhân. Có 2 cách:
- **Cách 1 (nên chọn khi bàn giao):** tạo lại trong project `gotogether-dev` của tài khoản vận hành theo các bước dưới, rồi thay giá trị trong `dev.json` và `GOOGLE_CLIENT_IDS`.
- **Cách 2:** giữ project cũ, vào *IAM & Admin → IAM* và thêm tài khoản vận hành làm **Owner**.

Các bước (làm cho `gotogether-dev`, sau đó `gotogether-prod`):
1. https://console.cloud.google.com, chọn project → *APIs & Services → OAuth consent screen* (Google Auth Platform):
   - Loại người dùng: **External**.
   - Tên app: GoTogether. Email hỗ trợ: tài khoản vận hành.
   - Để trạng thái *Testing* và thêm email người thử vào *Test users*. Bản prod mới cần *Publish app*.
2. *Credentials → Create credentials → OAuth client ID*:
   - **Web application**, tên `gotogether-web-server`. Lấy Client ID ghi vào `GOOGLE_SERVER_CLIENT_ID` (mobile env) và `GOOGLE_CLIENT_IDS` (`backend/.env.dev`).
   - **Android**: package `vn.gotogether.app.dev`, SHA-1 của keystore debug trên máy bạn:
     ```powershell
     keytool -list -v -keystore $env:USERPROFILE\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android
     ```
     Mỗi máy dev có SHA-1 khác nhau, nên mỗi người thêm 1 client Android, hoặc cả nhóm dùng chung 1 keystore debug lưu trong kho mật khẩu.
   - **iOS**: Bundle ID `vn.gotogether.app.dev`. Ghi Client ID vào `GOOGLE_IOS_CLIENT_ID` (mobile env) và ID viết ngược (`com.googleusercontent.apps.xxx`) vào `GOOGLE_IOS_URL_SCHEME` trong `mobile/ios/Flutter/dev*.xcconfig` (prod: `prod*.xcconfig`). Thiếu URL scheme thì app văng khi bấm đăng nhập Google.
3. Thử: chạy app dev trên máy ảo Android → *Đăng nhập bằng Google* → chọn tài khoản test → vào được app.
4. Bản prod: tạo client Web và iOS ngay. Client Android prod làm ở bước B2.

### A3. SMTP cho dev (~20 phút)
Chưa có tên miền thì chỉ gửi thử được. Email gửi từ địa chỉ Gmail qua dịch vụ trung gian dễ vào thư rác, nhưng đủ để thử OTP.
1. Đăng ký **Brevo** (gói Free khoảng 300 email / ngày, không cần thẻ) bằng tài khoản vận hành.
2. *Senders, Domains & Dedicated IPs → Senders → Add a sender*: dùng email của tài khoản vận hành, rồi xác minh qua email.
3. *SMTP & API → SMTP*: tạo **SMTP key** tên `gotogether-dev`. Lưu vào kho mục `dev/smtp`.
4. Điền `backend/.env.dev`:
   ```
   MAIL_MODE=smtp
   SMTP_HOST=smtp-relay.brevo.com
   SMTP_PORT=587
   SMTP_USER=<login SMTP Brevo hiển thị>
   SMTP_PASS=<SMTP key>
   MAIL_FROM=<email người gửi đã xác minh>
   ```
5. Thử: đăng ký tài khoản trên app dev (APP-49) và kiểm tra hộp thư có mã OTP.

Phương án khác: Resend hoặc Mailgun cũng có gói miễn phí. Amazon SES cần thẻ và phải xin ra khỏi sandbox.

### A4. Kho ảnh cho dev
- Mặc định đã chạy với thư mục `backend/storage-dev`, không cần làm gì thêm.
- (Tùy chọn) Muốn thử đường S3 mà chưa tốn phí thì cài **MinIO** bản Windows (file `minio.exe`, không cần Docker):
  1. Chạy `minio.exe server D:\minio-data --console-address :9001`.
  2. Mở http://localhost:9001, tạo bucket `gotogether-dev` và một access key.
  3. Điền `backend/.env.dev`:
     ```
     STORAGE_MODE=s3
     S3_ENDPOINT=http://localhost:9000
     S3_REGION=us-east-1
     S3_BUCKET=gotogether-dev
     S3_ACCESS_KEY=...
     S3_SECRET_KEY=...
     S3_PATH_STYLE=true
     ```

### A5. Apple: chuẩn bị trước, chưa tốn phí
- Nếu đăng ký Apple Developer dưới danh nghĩa **tổ chức** (nên chọn, vì bàn giao được và tên công ty hiện trên App Store), cần số **D-U-N-S**. Xin miễn phí tại https://developer.apple.com/enroll/duns-lookup/. Việc này mất vài ngày đến vài tuần, nên xin sớm.
- Tài khoản cá nhân thì không chuyển nhượng được cho người khác. Không nên dùng cho dự án.

### A6. Tile bản đồ cho dev (làm khi bắt đầu APP-17 / ADM-18)
1. Đăng ký **MapTiler** (gói Free cho phát triển và dùng phi thương mại) bằng tài khoản vận hành.
2. Tạo 2 API key: `gotogether-dev-app` (giới hạn theo package / Bundle ID) và `gotogether-dev-web` (giới hạn theo `http://localhost:3000`).
3. Lưu key vào kho mục `dev/maptiler`. Lúc làm APP-17 thì thêm khóa `MAP_TILE_URL` vào env.

### A7. GitHub Secrets (~15 phút)
1. Repo → *Settings → Environments*: tạo `development` và `production`. Với `production`, bật *Required reviewers* để deploy phải có người duyệt.
2. Chỉ thêm secret khi có pipeline deploy cần dùng. Tên secret trùng tên biến trong `backend/.env.prod.example`, vd `SMTP_PASS`, `S3_SECRET_KEY`. File JSON Firebase thì lưu nội dung (JSON thô hoặc base64) vào secret `FIREBASE_CREDENTIALS_JSON`; backend đọc thẳng biến này, không cần tạo file.
3. CI hiện tại (build, test) không cần secret nào.

---

## Phần B. Làm sau (tốn phí)

### B1. Tên miền `gotogether.vn` (khoảng vài trăm nghìn đồng / năm, đăng ký qua nhà đăng ký tên miền .vn)
Nhiều việc phụ thuộc vào tên miền: SMTP prod, CDN, email hỗ trợ, link điều khoản. Đăng ký dưới tên tổ chức, và lưu tài khoản nhà đăng ký vào kho mục `accounts`.
- Nên trỏ DNS về **Cloudflare** (miễn phí) để quản lý tập trung: bản ghi email, CDN, R2.

### B2. Google Play Console (25 USD, trả 1 lần)
- Đăng ký bằng tài khoản vận hành, loại tổ chức (cần D-U-N-S).
- Sau lần upload đầu, vào *Test and release → App integrity → App signing*, lấy SHA-1 của khóa ký ứng dụng, rồi tạo **OAuth client Android prod** (bước A2.2).

### B3. SMTP prod (cần B1)
1. Thêm tên miền `gotogether.vn` vào Brevo (hoặc nhà cung cấp đã chọn): *Domains → Add domain*.
2. Thêm vào DNS các bản ghi nhà cung cấp đưa ra: **SPF** (TXT), **DKIM** (TXT / CNAME), **DMARC** (TXT, vd `v=DMARC1; p=quarantine; rua=mailto:dmarc@gotogether.vn`).
3. Đổi `MAIL_FROM=no-reply@gotogether.vn`. Tạo SMTP key riêng cho prod, lưu vào `prod/smtp`.
4. Khi lượng OTP vượt hạn mức miễn phí thì nâng gói.

### B4. Kho ảnh + CDN prod (cần thẻ thanh toán và B1)
Khuyên dùng **Cloudflare R2**: có hạn mức miễn phí khoảng 10 GB lưu trữ, không tính phí băng thông tải ra, nhưng phải gắn thẻ thanh toán.
1. Cloudflare → R2 → tạo bucket `gotogether-prod`, để riêng tư. Tạo thêm `gotogether-dev` nếu muốn dev dùng kho thật.
2. *Manage R2 API Tokens*: quyền **Object Read & Write**, giới hạn **chỉ bucket đó**. Lưu Access Key ID và Secret vào `prod/s3`.
3. CDN: *bucket → Settings → Custom Domains* → `cdn.gotogether.vn`. Ghi vào `STORAGE_PUBLIC_BASE_URL`. Chỉ file công khai (poster, hình tem) mới đọc qua đây.
4. *Object lifecycle rules*: thêm luật *Abort incomplete multipart uploads after 1 day*. Không đặt luật tự xóa theo tuổi file.
5. Bật cảnh báo chi phí (*Billing → Notifications*).
6. Biến môi trường prod:
   - `S3_ENDPOINT=https://<account-id>.r2.cloudflarestorage.com`
   - `S3_REGION=auto`
   - `S3_BUCKET`, `S3_ACCESS_KEY`, `S3_SECRET_KEY`

### B5. Apple Developer Program (99 USD / năm, cần máy Mac)
1. Đăng ký dưới tên tổ chức bằng D-U-N-S (bước A5), dùng Apple ID của tài khoản vận hành. Mời thành viên qua *App Store Connect → Users and Access*.
2. *Identifiers*: tạo App ID `vn.gotogether.app` và `vn.gotogether.app.dev`, bật **Sign in with Apple** và **Push Notifications**.
3. *Keys*: tạo 1 khóa có **APNs**. Tải file `.p8` (chỉ tải được 1 lần) và lưu vào kho mục `prod/apns-key`, kèm Key ID và Team ID.
   - Firebase → *Project settings → Cloud Messaging → Apple app configuration*: tải khóa `.p8` lên **cả** `gotogether-dev` và `gotogether-prod`.
4. *Services → Sign in with Apple for Email Communication*: thêm tên miền `gotogether.vn` và địa chỉ `no-reply@gotogether.vn`. Bước này cần SPF đúng (B3). Thiếu bước này thì OTP không tới được email ẩn `…@privaterelay.appleid.com`.
5. Trên Mac, mở `mobile/ios/Runner.xcworkspace` bằng Xcode → target Runner → *Signing & Capabilities*:
   - chọn Team;
   - thêm **Sign in with Apple**, **Push Notifications**, **Background Modes → Remote notifications**.

   Commit file `Runner.entitlements` mà Xcode tạo ra.
6. Bật cấu hình:
   - backend: `APPLE_CLIENT_IDS=vn.gotogether.app` (dev: `vn.gotogether.app.dev`);
   - mobile: `"APPLE_SIGN_IN_ENABLED": true`.

### B6. Bản đồ prod
Chuyển MapTiler (hoặc Stadia Maps / Mapbox) sang gói thương mại trước khi phát hành. Tạo key prod giới hạn theo `vn.gotogether.app` và tên miền web admin.

### B7. Server prod
Khi có server thì đặt các biến trong `backend/.env.prod.example` làm biến môi trường của dịch vụ (systemd `EnvironmentFile=` với quyền `600`, hoặc secret của nền tảng hosting). File JSON Firebase đặt ngoài thư mục ứng dụng.

Đo lường và giám sát lỗi cho prod (KAN-20, chuyển sang đây khi dev đã xong):
- [ ] `gotogether-prod`: bật Google Analytics và Crashlytics (mục A1b, bước 1–2).
- [ ] Bật email cảnh báo Crashlytics cho dev và prod (A1b bước 3), sau khi trang Crashlytics nhận crash đầu tiên từ bản release.
- [ ] iOS: tải dSYM lên Crashlytics khi build bản phát hành (A1b bước 4, cần B5).
- [ ] Backend: đặt cảnh báo theo log (dòng `level=ERROR`, tỉ lệ 5xx) gửi email vận hành.

---

## Sổ tài khoản (điền khi đăng ký; không ghi khóa ở đây)

| Dịch vụ | Console | Tài khoản chủ | Thành viên | Mục trong kho mật khẩu | Gói / chi phí | Ngày gia hạn |
|---|---|---|---|---|---|---|
| Firebase dev | console.firebase.google.com/project/gotogether-dev | Tài khoản vận hành | | `dev/firebase-service-account` | Spark (miễn phí) | – |
| Firebase prod | …/gotogether-prod | Tài khoản vận hành | | `prod/firebase-service-account` | Spark | – |
| Google OAuth | console.cloud.google.com | Tài khoản vận hành | | – (Client ID không bí mật) | Miễn phí | – |
| SMTP | | | | `dev/smtp`, `prod/smtp` | | |
| Kho ảnh + CDN | | | | `prod/s3` | | |
| Apple Developer | developer.apple.com | | | `prod/apns-key` | 99 USD / năm | |
| Google Play | play.google.com/console | | | | 25 USD | – |
| Tên miền | | | | `accounts/domain` | | |
| Bản đồ | | | | `dev/maptiler`, `prod/maptiler` | | |

## Danh sách bàn giao
- [ ] Thêm người nhận vào kho mật khẩu và GitHub Organization.
- [ ] Thêm người nhận làm Owner / Admin ở từng console trong sổ tài khoản.
- [ ] Chuyển 2FA của tài khoản vận hành sang thiết bị của người nhận (hoặc thêm thiết bị).
- [ ] Gỡ quyền của người bàn giao và **đổi** các khóa họ từng giữ trên máy: SMTP key, S3 key, service account Firebase.
- [ ] Người nhận làm theo `backend/.env.dev.example` và chạy thử được backend và app dev.

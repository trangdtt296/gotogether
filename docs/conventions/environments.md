# Môi trường dev và prod

| | **dev** | **prod** |
|---|---|---|
| Mục đích | Code, test ở máy local | Bản chạy thật (dựng khi lên server) |
| Backend | profile `dev` – `application-dev.yml` | profile `prod` – `application-prod.yml` |
| Database | PostgreSQL local, `gotogether_dev` | PostgreSQL server, `gotogether` |
| Email OTP | Ghi ra log (`MAIL_MODE=log`) | SMTP (`app.mail.mode=smtp`) |
| Lưu ảnh | Thư mục `./storage-dev` | Kho S3-compatible + CDN (`STORAGE_MODE=s3`) |
| Push | Ghi ra log (`PUSH_MODE=log`); thử thật bằng Firebase project `gotogether-dev` | FCM, Firebase project `gotogether-prod` (APNs qua FCM) |
| Đăng nhập Google / Apple | Token giả (`app.auth.dev-stubs`) hoặc Client ID dev | `GOOGLE_CLIENT_IDS`, `APPLE_CLIENT_IDS` |
| Log | Text, DEBUG, log SQL | JSON (ECS), INFO |
| Swagger / Actuator | Mở | Swagger tắt (bản dev trên Render bật bằng `SWAGGER_ENABLED=true`); Actuator chỉ `health` |
| Reverse proxy | Không có | Code như nhau ở mọi môi trường, chỉ khác biến: `WEB_PROXY_SECRET` (cùng giá trị ở backend và web admin, mỗi môi trường một khóa) và `CLIENT_IP_EDGE_PROXIES` (dải IP của CDN; không đặt = Cloudflare, không có CDN thì đặt rỗng) |
| Mobile | flavor `dev` – "GoTogether Dev", `vn.gotogether.app.dev` | flavor `prod` – "GoTogether", `vn.gotogether.app` |
| Web | `.env.development`, nhãn DEV trên thanh trên | `.env.production` |
| Web gọi API | Trình duyệt gọi BFF `/api` của web admin; server Next chuyển tiếp tới `API_BASE_URL` (`http://localhost:8088/api/v1`) | `API_BASE_URL` (có thể là địa chỉ nội bộ) |
| API URL | `http://localhost:8088/api/v1` (máy ảo Android: app tự đổi `localhost` thành `10.0.2.2`) | `https://api.gotogether.vn/api/v1` (khi có server) |
| Web công khai (`WEB_BASE_URL` của app: trang `/terms`, `/sensitive-data-policy` của ADM-26) | `http://localhost:3000` (máy ảo Android: tự đổi như trên) | `https://gotogether.vn` (tạm, chốt khi có tên miền) |
| Bí mật | Giá trị giả trong file mẫu | Không commit; biến môi trường / GitHub Secrets |

## File môi trường
| Phần | dev | prod |
|---|---|---|
| backend | `src/main/resources/application-dev.yml`, `.env.dev.example` | `application-prod.yml`, `.env.prod.example` |
| mobile | `env/dev.json`, `lib/main.dart` | `env/prod.example.json` → copy thành `env/prod.json` (không commit), `lib/main.dart` |
| admin-web | `.env.development` | `.env.production.example` → copy thành `.env.production` (không commit) |

## Lệnh
| Phần | dev | prod (build) |
|---|---|---|
| backend | `./gradlew bootRun --args='--spring.profiles.active=dev'` | `./gradlew bootJar` rồi `SPRING_PROFILES_ACTIVE=prod java -jar build/libs/backend-*.jar` |
| Android | `flutter run --flavor dev --dart-define-from-file=env/dev.json` | `flutter build appbundle --flavor prod --dart-define-from-file=env/prod.json` |
| iOS | như Android (Simulator / iPhone, cần Mac) | `flutter build ipa --flavor prod --dart-define-from-file=env/prod.json` |
| web | `npm run dev` | `npm run build && npm start` |

## Nhánh ↔ môi trường
- `develop`: code hằng ngày, chỉ chạy CI, không deploy.
- `main`: merge `develop` vào `main` thì tự deploy bản dev trên internet (Render, Vercel). Prod chưa chốt; khi có thì deploy theo tag `v*`.

## Dev trên internet (Render, miễn phí)
Chỉ dùng cho dev; prod chưa chốt, sẽ dùng công nghệ khác. Merge vào `main` thì tự deploy backend lên Render Free (`render.yaml`, `backend/Dockerfile`, profile `prod`) và web admin lên Vercel Hobby; database và kho ảnh trên Neon (Object Storage), email OTP qua API Brevo (`MAIL_MODE=brevo`, vì Render Free chặn cổng SMTP). App flavor dev gọi bản này bằng `--dart-define-from-file=env/dev-render.json`. Cách dựng từng dịch vụ: [deploy-render.md](deploy-render.md).

## Push iOS: việc cần làm khi có tài khoản Apple Developer
Đã làm sẵn trong code (KAN-16, APP-42): `ios/Runner/Runner.entitlements` (`aps-environment`), `UIBackgroundModes: remote-notification` và `FirebaseMessagingInstallationIdEnabled` trong `Info.plist` (Android: `firebase_messaging_installation_id_enabled` trong `AndroidManifest.xml`), app đăng ký mã máy qua `PUT /app/me/device`. Chưa có tài khoản Apple Developer trả phí thì chỉ thử được hiển thị bằng `xcrun simctl push` (xem cuối mục); gửi qua FCM tới iOS báo `Invalid APNs credential`.

Khi có tài khoản, làm theo thứ tự:

1. **Apple Developer** (web): đăng ký App ID `vn.gotogether.app.dev` và `vn.gotogether.app`, bật capability **Push Notifications** cho cả hai; tạo một **APNs Authentication Key** (`.p8`, tải được một lần, ghi lại Key ID và Team ID). Một khóa dùng chung cho dev và prod.
2. **Firebase Console**: Project settings → Cloud Messaging → APNs Authentication Key → upload `.p8` cùng Key ID, Team ID. Làm ở project dev (`gotogether-dev-8065e`) và project prod. App iOS trong Firebase phải đúng bundle id của flavor.
3. **Xcode**: target Runner → Signing & Capabilities → chọn Team cho cả hai flavor; kiểm tra có **Push Notifications** và **Background Modes → Remote notifications**, khớp với `Runner.entitlements` và `Info.plist`. `aps-environment` để `development`; bản TestFlight / App Store được Xcode đổi sang `production` khi ký.
4. **Backend prod**: `FIREBASE_CREDENTIALS_JSON` là khóa service account của project Firebase prod, đặt bằng biến môi trường trên server, không dùng chung khóa dev, không commit.
5. **Mobile prod**: điền thông số Firebase prod vào `env/prod.json` (mẫu `prod.example.json`, không commit).
6. **Thử**: chạy flavor dev trên iPhone thật, cho phép thông báo, mở APP-42 để đăng ký mã máy, kiểm tra `user_device.push_token`, rồi gửi thử bằng FCM. Trước khi phát hành, thử lại bằng bản TestFlight vì APNs sandbox và production là hai môi trường riêng.
7. **Cùng lúc**: bật lại đăng nhập bằng Apple (`APPLE_SIGN_IN_ENABLED=true`, quyết định hoãn ngày 08/12/2026), vì App Store Guideline 4.8 yêu cầu có lựa chọn này khi app có đăng nhập Google.

Thử hiển thị thông báo trên iOS Simulator (không qua Firebase, chỉ kiểm tra giao diện): app chạy ở nền rồi `xcrun simctl push booted payload.json`, trong file có `"Simulator Target Bundle": "vn.gotogether.app.dev"` và khối `aps` (`alert`, `badge`, `sound`).

## Dịch vụ ngoài
Cách đăng ký Email, Google / Apple, kho ảnh + CDN, push, bản đồ và biến môi trường tương ứng: [architecture/external-services.md](../architecture/external-services.md) (KAN-16).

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
| Swagger / Actuator | Mở | Swagger tắt; Actuator chỉ `health` |
| Reverse proxy | Không có | IP client lấy từ `X-Forwarded-For` của proxy tin cậy (mặc định mạng nội bộ); proxy IP công khai (Cloudflare…) thì đặt `SERVER_TOMCAT_REMOTEIP_INTERNAL_PROXIES` |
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
- `develop` → bản dev; `main` → bản prod (hoặc tag `v*`).

## Dịch vụ ngoài
Cách đăng ký Email, Google / Apple, kho ảnh + CDN, push, bản đồ và biến môi trường tương ứng: [architecture/external-services.md](../architecture/external-services.md) (KAN-16).

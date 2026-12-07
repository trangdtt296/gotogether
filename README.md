# GoTogether

Ứng dụng rủ nhóm bạn đi làm "nhiệm vụ tuần" trong thành phố, sưu tầm tem và leo bảng xếp hạng.

Monorepo gồm 3 phần dùng chung một backend:

| Thư mục | Công nghệ | Nội dung |
|---|---|---|
| [`backend/`](backend/) | Spring Boot 4.1 · Java 25 · PostgreSQL 16 | API cho app, Web admin và trang công khai |
| [`mobile/`](mobile/) | Flutter (iOS + Android) | App người dùng – màn hình `APP-xx` |
| [`admin-web/`](admin-web/) | Next.js · TypeScript | Web admin `ADM-xx` + trang công khai `/delete-account` (ADM-24) |
| [`contracts/`](contracts/) | OpenAPI + JSON | Hợp đồng API, danh mục mã thông báo `MSG-xx-yy`, bảng vai trò / quyền admin |
| [`docs/`](docs/) | Markdown | SRS từng màn hình, quyết định kiến trúc, quy ước |

- SRS đầy đủ: https://claude.ai/artifact/GG1xjE3ffDfizdHQFu8hFH
- Jira: https://gotogether-app.atlassian.net/jira/software/projects/KAN/boards/1
- Tech stack: [`docs/adr/001-tech-stack.md`](docs/adr/001-tech-stack.md)
- Kiến trúc: [`docs/architecture/overview.md`](docs/architecture/overview.md)

---

## 1. Cài công cụ (một lần)

| Công cụ | Phiên bản | Dùng cho |
|---|---|---|
| JDK | 21 trở lên (Gradle tự tải Java 25 khi build) | backend |
| PostgreSQL | 16 | backend |
| DBeaver Community | mới nhất | xem dữ liệu |
| Node.js | 22 LTS | admin-web, scripts |
| Flutter SDK | stable mới nhất | mobile |
| Android Studio | mới nhất | chạy app Android |
| Xcode (chỉ trên Mac) | mới nhất | chạy app iOS |
| Git | mới nhất | |

Chi tiết từng bước cài trên Windows: xem bình luận "Hướng dẫn setup môi trường Backend" ở Jira KAN-11.

## 2. Môi trường

Có 2 môi trường: **dev** (máy local) và **prod** (server thật, dựng sau). Xem [`docs/conventions/environments.md`](docs/conventions/environments.md).

## 3. Chạy ở môi trường dev

### 3.1 Database (một lần)
```sql
-- psql -U postgres
CREATE USER gotogether WITH PASSWORD 'gotogether_dev_pw';
CREATE DATABASE gotogether_dev OWNER gotogether ENCODING 'UTF8';
```

### 3.2 Backend
Windows (PowerShell):
```powershell
cd backend
$env:SPRING_PROFILES_ACTIVE="dev"; .\gradlew.bat bootRun
```
macOS (Terminal):
```bash
cd backend
SPRING_PROFILES_ACTIVE=dev ./gradlew bootRun
```
- Health: http://localhost:8088/api/v1/public/health
- Swagger: http://localhost:8088/api/v1/swagger-ui.html

### 3.3 Web admin
Windows và macOS dùng chung lệnh:
```bash
cd admin-web
npm install
npm run dev
```
Mở http://localhost:3000/login – trang hiện trạng thái kết nối backend.

### 3.4 Mobile
Lần đầu (thư mục `android/`, `ios/` và 2 flavor đã có sẵn trong repo), Windows và macOS dùng chung lệnh:
```bash
cd mobile
flutter pub get
dart run build_runner build -d      # chạy lại mỗi lần pull
```
Chạy:

| Thiết bị | Hệ điều hành máy dev | Lệnh |
|---|---|---|
| Máy ảo Android | Windows, macOS | `flutter run --flavor dev --dart-define-from-file=env/dev.json` |
| iOS Simulator | chỉ macOS | `flutter run --flavor dev --dart-define-from-file=env/dev.ios.json` |

Máy ảo Android gọi backend qua `http://10.0.2.2:8088`, iOS Simulator qua `http://localhost:8088`. Chi tiết: [`mobile/README.md`](mobile/README.md).

## 4. Sinh code từ `contracts/`
```powershell
node scripts/gen-messages.mjs     # mã MSG → Java, Dart, TypeScript
node scripts/gen-permissions.mjs  # vai trò / quyền admin (ADM-23) → Java, TypeScript
node scripts/gen-provinces.mjs    # ranh giới tỉnh (ADM-18), chỉ chạy khi đổi dữ liệu
node scripts/gen-api.mjs          # OpenAPI → kiểu TypeScript cho web admin (--fetch: tải lại từ backend dev)
```
Mobile không sinh client từ OpenAPI: khai báo retrofit + freezed theo `contracts/openapi` ([`docs/conventions/mobile.md`](docs/conventions/mobile.md)).

CI kiểm tra file sinh đã khớp `contracts/` (workflow `CI Contracts`) và OpenAPI khớp backend (`OpenApiContractTest`).

## 5. Kiểm tra trước khi tạo Pull Request
| Phần | Windows (PowerShell) | macOS (Terminal) |
|---|---|---|
| backend | `.\gradlew.bat spotlessApply check` | `./gradlew spotlessApply check` |
| mobile | `dart run build_runner build -d ; dart format lib test ; flutter analyze ; flutter test` | `dart run build_runner build -d && dart format lib test && flutter analyze && flutter test` |
| admin-web | `npm run lint ; npm run typecheck ; npm test ; npm run build` | `npm run lint && npm run typecheck && npm test && npm run build` |

**macOS:** `spotlessApply` lỗi `NoSuchFieldError … endPositions` khi chạy Gradle bằng JDK mới hơn 25. Đặt JDK 25 (Gradle đã tự tải) trước khi chạy:
```bash
export JAVA_HOME=$(find ~/.gradle/jdks -type d -name Home -path '*-25-*' | head -1)
```

Test backend dùng chung database `gotogether_dev` với dev (test tự rollback); đổi bằng biến `TEST_DB_URL`.

## 6. Quy ước làm việc
- Nhánh, commit, Pull Request: [`docs/conventions/git.md`](docs/conventions/git.md)
- Code backend / mobile / web: [`docs/conventions/`](docs/conventions/)
- Khi code 1 chức năng: đọc `docs/srs/GoTogether_00_Quy-tac-chung.md` + file `docs/srs/APP-xx.md` hoặc `ADM-xx.md` tương ứng.
- Màn "Phát triển sau" (QĐ-65) chưa code; đếm khuôn mặt chỉ làm trên app (QĐ-68).

## 7. Cấu trúc thư mục
```
gotogether/
├── backend/        Spring Boot – modular monolith, package theo tính năng
├── mobile/         Flutter – feature-first, design system gt_*
├── admin-web/      Next.js – App Router, features/, components/ui
├── contracts/      openapi/ · messages/msg-catalog.json · permissions/admin-roles.json
├── docs/           srs/ · adr/ · architecture/ · conventions/
├── scripts/        gen-messages.mjs · gen-permissions.mjs · gen-api.mjs · gen-provinces.mjs
└── .github/        workflows CI · PR template
```

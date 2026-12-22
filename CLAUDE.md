# GoTogether – hướng dẫn cho Claude

App khám phá thành phố theo nhóm: mỗi tuần mỗi thành phố có 3 nhiệm vụ (Dễ / Vừa / Khó). Nhóm check-in GPS, chụp ảnh kép, nhận tem vào hộ chiếu, lên bảng xếp hạng mùa (4–52 tuần, mặc định 12 – QĐ-74).
Trả lời người dùng bằng **tiếng Việt**. Người dùng dùng cả **Windows (PowerShell**, source ở `D:\Project\gotogether`) và **macOS**: đưa lệnh theo hệ điều hành đang chạy.

## Monorepo

| Thư mục | Công nghệ | Ghi chú |
|---|---|---|
| `backend/` | Java 25, Spring Boot 4, Spring Modulith, Gradle (Kotlin DSL), PostgreSQL, Liquibase | Package `vn.gotogether.<module>`; `shared` là module mở |
| `admin-web/` | Next.js 16 (App Router), TypeScript, TanStack Query, openapi-fetch (kiểu sinh từ OpenAPI), react-hook-form + zod 4, Radix UI + CSS Modules, MSW | Web admin `ADM-xx` + trang công khai `ADM-24` |
| `mobile/` | Flutter, Riverpod 3 (`@riverpod`), go_router, Dio + retrofit, freezed | App người dùng `APP-xx`; 2 flavor `dev`, `prod`; sau khi pull chạy `dart run build_runner build -d` |
| `contracts/` | `openapi/gotogether-api.yaml`, `messages/msg-catalog.json` (mã MSG), `permissions/admin-roles.json` (vai trò / quyền ADM-23) | Nguồn chung cho cả 3 phần; CI kiểm tra file sinh và OpenAPI khớp |
| `docs/srs/` | SRS từng màn hình `APP-xx.md`, `ADM-xx.md` + `GoTogether_00_Quy-tac-chung.md` | **Đọc trước khi code** |
| `docs/` | `architecture/` (tổng quan, `database-v1.md`), `conventions/` (naming, backend, mobile, web, git, environments), `adr/` | |

Module backend: auth, users, cities, seasons, missions, groups, checkins, stamps, leaderboard, proposals, sponsors, notifications, moderation, settings, payments (payments = phát triển sau, QĐ-65; sponsors = phát triển sau, quyết định ngày 04/12/2026).

## Chạy ở máy dev

Database: PostgreSQL local, 1 database `gotogether_dev` (user `gotogether` / `gotogether_dev_pw`); test dùng chung.

| Phần | Windows (PowerShell) | macOS (Terminal) | Kiểm tra |
|---|---|---|---|
| Backend | `cd backend; $env:SPRING_PROFILES_ACTIVE="dev"; .\gradlew.bat bootRun` | `cd backend && SPRING_PROFILES_ACTIVE=dev ./gradlew bootRun` | http://localhost:8088/api/v1/public/health → `UP` |
| Web admin | `cd admin-web; npm install; npm run dev` | `cd admin-web && npm install && npm run dev` | http://localhost:3000/login |
| App (máy ảo Android) | `cd mobile; flutter run --flavor dev --dart-define-from-file=env/dev.json` | `cd mobile && flutter run --flavor dev --dart-define-from-file=env/dev.json` | Gọi `10.0.2.2:8088` |
| App (iOS Simulator) | không chạy được | `cd mobile && flutter run --flavor dev --dart-define-from-file=env/dev.json` | Gọi `localhost:8088` |

Sinh code (giống nhau trên 2 hệ điều hành): `node scripts/gen-messages.mjs` (MSG → Java/Dart/TS), `node scripts/gen-permissions.mjs` (vai trò / quyền admin → Java/TS), `node scripts/gen-api.mjs` (OpenAPI → kiểu TS cho web; `--fetch` tải lại từ backend), `node scripts/gen-design-tokens.mjs` (`contracts/design/` → token + icon Dart/CSS/TSX), `node scripts/gen-provinces.mjs` (tải ranh giới 34 tỉnh → `backend/src/main/resources/geo/`, chỉ chạy khi đổi dữ liệu)

Cổng backend dev là **8088** (8080 trên máy người dùng bị chiếm), đổi tạm bằng `SERVER_PORT`. Context path `/api/v1`.

## Kiểm tra trước khi push

| Phần | Windows (PowerShell) | macOS (Terminal) |
|---|---|---|
| backend | `.\gradlew.bat spotlessApply check` | `./gradlew spotlessApply check` |
| mobile | `dart run build_runner build -d ; dart format lib test ; flutter analyze ; flutter test` | `dart run build_runner build -d && dart format lib test && flutter analyze && flutter test` |
| admin-web | `npm run lint ; npm run typecheck ; npm test ; npm run build` | `npm run lint && npm run typecheck && npm test && npm run build` |

**macOS:** `spotlessApply` lỗi `NoSuchFieldError … endPositions` khi chạy Gradle bằng JDK mới hơn 25. Đặt JDK 25 (Gradle đã tự tải) trước khi chạy:
```bash
export JAVA_HOME=$(find ~/.gradle/jdks -type d -name Home -path '*-25-*' | head -1)
```

## Quy tắc khi code

- **Đặt tên bằng tiếng Anh:** thư mục, file, route / URL, package, class, hàm, biến, bảng, cột, nhánh git. Tiếng Việt chỉ cho chữ hiển thị, comment, tài liệu. Ví dụ đúng: `(public)/delete-account`, sai: `(public)/xoa-tai-khoan`. Xem `docs/conventions/naming.md` (có bảng thuật ngữ).
- **Web và mobile không import code trực tiếp** từ thư mục của nhau hay của backend, chỉ dùng chung qua `contracts/`. **Mọi địa chỉ và cấu hình lấy từ biến môi trường**, không ghi cứng đường dẫn repo.
- **Làm theo SRS, không tự thêm nghiệp vụ.** Quy trình chi tiết: skill `gotogether-code-from-srs`. Chỗ SRS chưa rõ thì hỏi, ghi lại để BA sửa SRS vào `docs/ba-notes.md`. Quyết định đã chốt trong `docs/ba-notes.md` được ưu tiên hơn SRS: đọc file này cùng SRS trước khi code.
- Ưu tiên khi mâu thuẫn: file màn hình > quy tắc chung; QĐ mới > QĐ cũ. Bỏ qua mục ghi "(đã bỏ)", "(đã thay thế)".
- **Phát triển sau (QĐ-65):** không code Premium, nhiệm vụ bí mật, tem hiếm, bán vé, hoàn tiền. Bảng DB cho phần này đã chừa sẵn, chưa dùng.
- **Phát triển sau (quyết định ngày 04/12/2026):** MVP chưa làm nhà tài trợ và voucher (ADM-08, ADM-09, ADM-10, APP-32, APP-33, vai trò Tài trợ / Nhân viên quán) vì chưa chốt cách quán quét QR voucher để cập nhật DB. Bảng DB, vai trò trong `contracts/permissions` giữ nguyên, chưa dùng.
- **Phát triển sau (quyết định ngày 04/12/2026):** MVP chưa bật xác thực 2 bước Web admin (ADM-01 BR-04, V-04; ADM-23 BR-02). Code TOTP giữ sẵn, tắt bằng `app.admin-auth.two-factor-enabled`.
- **Phát triển sau (quyết định ngày 08/12/2026):** MVP chưa làm đăng nhập bằng Apple. Nút Apple trên iOS ẩn khi `APPLE_SIGN_IN_ENABLED=false`, code giữ sẵn.
- Mọi kiểm tra nghiệp vụ làm ở backend; app / web kiểm tra chỉ để trải nghiệm tốt hơn.
- Lỗi API trả `ProblemDetail` có trường `code` = mã MSG (vd `MSG-17-03`); app / web hiển thị theo `msg-catalog`.
- Tham số (giới hạn, thời gian, bán kính, điểm) đọc từ bảng `system_parameter` (ADM-22), **không ghi cứng**.
- Thời gian lưu UTC; tuần chơi là 7 ngày tính từ ngày bắt đầu mùa, giờ Việt Nam (QĐ-75, thay mốc Thứ Hai – Chủ nhật của QĐ-50).
- Truy vết bằng comment ngắn: `// APP-17 BR-01`, `// QĐ-52`. Test tự động cho mỗi mã AT, tên test bắt đầu bằng mã AT.
- Thao tác quản trị nhạy cảm ghi `admin_audit_log` (ADM-25). Không ghi mật khẩu, OTP, mã voucher, token vào log.
- UI: đóng vai senior designer, lấy wireframe SRS làm điểm xuất phát và cải tiến UI/UX cho hợp lý, đẹp hơn; giữ nguyên thành phần, luồng, MSG; ghi lại điểm khác wireframe (xem skill `gotogether-code-from-srs`). Màu và font chỉ lấy từ design token (`mobile/lib/design_system/tokens`, `admin-web/src/styles/tokens.css`).

## Database (Liquibase)

- Lược đồ v1: `docs/architecture/database-v1.md`.
- File mới: `backend/src/main/resources/db/changelog/<module>/yyyyMMddHHmm-mo-ta.sql` (formatted SQL), thêm vào `master.yaml`, bắt buộc `--rollback`.
- **Không sửa changeset đã chạy**; muốn đổi thì thêm changeset mới. Dữ liệu mẫu dev: thư mục `dev-seed/`, `context:dev`.
- Entity kế thừa `shared.persistence.BaseEntity`; `spring.jpa.hibernate.ddl-auto=validate`.

## Git và Jira

- Quy trình mỗi ticket: skill `gotogether-task-workflow` (nhánh `feature/KAN-xx-...` từ `develop` → PR vào `develop` → merge → Jira Done).
- Commit: `feat(<module>): KAN-xx mô tả (mã SRS)`, xem `docs/conventions/git.md`.
- Jira: https://gotogether-app.atlassian.net, project `KAN`. Comment Jira ngắn, chỉ ghi kết quả.
- Không commit: `.env.*` thật, `mobile/env/prod.json`, `key.properties`, `*.jks`, thư mục build.

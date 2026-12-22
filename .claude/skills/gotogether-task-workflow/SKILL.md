---
name: "gotogether-task-workflow"
description: "Dùng khi bắt đầu, làm hoặc kết thúc một ticket Jira KAN-xx của GoTogether: tạo nhánh, code, chạy thử, push, tạo PR vào develop rồi chờ người dùng review và merge (không tự merge)."
---

# Quy trình làm một task GoTogether

## Thông tin dự án
- Repo: https://github.com/trangdtt296/gotogether (monorepo: `backend/`, `admin-web/`, `mobile/`, `contracts/`, `docs/`)
- Nhánh chính: `develop` (code hằng ngày), `main` (bản ổn định)
- Jira: https://gotogether-app.atlassian.net, project `KAN`
- Trả lời người dùng bằng tiếng Việt. Người dùng dùng Windows (PowerShell, source ở `D:\Project\gotogether`) và macOS: dùng lệnh theo hệ điều hành đang chạy.

## Các bước

### 1. Tạo nhánh từ `develop`
```bash
# đứng ở thư mục gốc repo
git checkout develop
git pull
git checkout -b feature/KAN-xx-mo-ta-ngan
```
- Tên nhánh viết tiếng Anh (vd `feature/KAN-53-checkin-radius`): `feature/KAN-xx-...` cho chức năng, `fix/KAN-xx-...` cho sửa lỗi, `chore/KAN-xx-...` cho việc cấu hình.
- Chuyển ticket KAN-xx sang **In Progress** trên Jira.

### 2. Code và chạy thử trên máy
- Đọc ticket và SRS liên quan trước khi code (dùng skill `gotogether-code-from-srs` nếu code màn hình APP-xx / ADM-xx).
- Chạy thử phần đã sửa:

| Phần | Windows (PowerShell) | macOS (Terminal) | Kiểm tra |
|---|---|---|---|
| Backend | `cd backend; $env:SPRING_PROFILES_ACTIVE="dev"; .\gradlew.bat bootRun` | `cd backend && SPRING_PROFILES_ACTIVE=dev ./gradlew bootRun` | http://localhost:8088/api/v1/public/health → `UP` |
| Web admin | `cd admin-web; npm install; npm run dev` | `cd admin-web && npm install && npm run dev` | http://localhost:3000/login |
| App (máy ảo Android) | `cd mobile; flutter run --flavor dev --dart-define-from-file=env/dev.json` | `cd mobile && flutter run --flavor dev --dart-define-from-file=env/dev.json` | Gọi `10.0.2.2:8088` |
| App (iOS Simulator) | không chạy được | `cd mobile && flutter run --flavor dev --dart-define-from-file=env/dev.json` | Gọi `localhost:8088` |

- **Viết test cùng task (từ 22/12/2026):** mỗi tiêu chí AT-xx của màn hình có ít nhất 1 test tự động, tên bắt đầu bằng mã AT (app: `testWidgets` / `test`; web: Vitest; backend: JUnit, phần máy chủ). Viết trong cùng PR với code. Tiêu chí app chưa đáp ứng được thì không sửa test cho qua: để `skip` / `@Disabled` kèm lý do và ghi `docs/ba-notes.md`.
- **Cập nhật SRS cùng task (từ 22/12/2026):** chỗ nào code khác hoặc làm rõ SRS (luồng, thành phần, MSG, quy tắc, API, điểm UI khác wireframe, cách làm cho chỗ SRS chưa rõ) thì sửa luôn `docs/srs/` trong cùng PR và ghi `docs/ba-notes.md` là "Đã sửa SRS".
- Kiểm tra trước khi push (chạy đủ, gồm cả test):

| Phần | Windows (PowerShell) | macOS (Terminal) |
|---|---|---|
| backend | `.\gradlew.bat spotlessApply check` | `./gradlew spotlessApply check` |
| mobile | `dart run build_runner build -d ; dart format lib test ; flutter analyze ; flutter test` | `dart run build_runner build -d && dart format lib test && flutter analyze && flutter test` |
| admin-web | `npm run lint ; npm run typecheck ; npm test ; npm run build` | `npm run lint && npm run typecheck && npm test && npm run build` |

**macOS:** `spotlessApply` lỗi `NoSuchFieldError … endPositions` khi chạy Gradle bằng JDK mới hơn 25. Đặt JDK 25 (Gradle đã tự tải) trước khi chạy:
```bash
export JAVA_HOME=$(find ~/.gradle/jdks -type d -name Home -path '*-25-*' | head -1)
```

### 3. Push và tạo Pull Request vào `develop`
```bash
git add .
git status            # kiểm tra không có file bí mật (.env.*, env/prod.json, key.properties, *.jks)
git commit -m "feat: KAN-xx mô tả ngắn"
git push -u origin feature/KAN-xx-mo-ta-ngan
```
- Commit message: `feat:` / `fix:` / `chore:` / `docs:` / `test:` + mã ticket + mô tả tiếng Việt.
- Tạo PR trên GitHub: base `develop` ← nhánh feature. Tiêu đề PR có mã KAN-xx, điền theo `.github/PULL_REQUEST_TEMPLATE.md`.
- Chờ CI (ci-backend / ci-mobile / ci-web) xanh.

### 4. Dừng ở PR, chờ người dùng review và merge
- **Không tự merge PR, không tự xoá nhánh feature.** Gửi link PR + kết quả CI + kết quả chạy thử cho người dùng.
- Trên Jira: giữ KAN-xx ở **In Progress**, comment ngắn: link PR + kết quả chạy thử.
- Chỉ khi người dùng báo đã merge (và không còn phần chưa làm): chuyển KAN-xx sang **Done**, rồi `git checkout develop; git pull`.

## Lưu ý
- Không commit thẳng vào `develop` hay `main` cho task chức năng.
- Comment Jira ngắn gọn, chỉ ghi kết quả, không ghi chi tiết xử lý sự cố môi trường máy cá nhân.
- Cổng backend dev là 8088; chỉ dùng 1 database `gotogether_dev` (test dùng chung).
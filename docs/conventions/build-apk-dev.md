# Build APK dev cho tester

APK dev gọi backend và web dev đã deploy (`mobile/env/dev-render.json`). Mọi bản ký bằng **một khóa dev
dùng chung**, nên trên Google Cloud chỉ cần **một** Client ID Android, dù ai build.

## Cách 1: build trên GitHub (nên dùng)

Cần quyền ghi vào repo, không cần cài gì trên máy.

1. GitHub → **Actions** → **Build APK dev** → **Run workflow** → chọn nhánh.
2. Chạy xong, mở lần chạy đó, tải `gotogether-dev-apk` ở mục **Artifacts** (giữ 30 ngày), giải nén lấy file `.apk`.

Số phiên bản tự tăng nên tester cài đè lên bản cũ được. Repo công khai: ai có tài khoản GitHub cũng tải
được file này, vì vậy workflow chỉ dành cho bản dev.

## Cách 2: build trên máy mình

1. Lấy `gotogether-dev.jks` và mật khẩu từ kho mật khẩu của dự án, đặt file vào `mobile/android/`.
2. Tạo `mobile/android/key.properties`:
   ```properties
   storeFile=gotogether-dev.jks
   storePassword=<mật khẩu>
   keyAlias=gotogether-dev
   keyPassword=<mật khẩu>
   ```
3. Build, file nằm ở `mobile/build/app/outputs/flutter-apk/app-dev-release.apk`:
   ```bash
   cd mobile
   dart run build_runner build -d
   flutter build apk --release --flavor dev --target-platform android-arm,android-arm64 --dart-define-from-file=env/dev-render.json
   ```

Hai file trên đã nằm trong `.gitignore`, **không commit**. Máy không có khóa chung vẫn chạy được app, nhưng
nút “Tiếp tục với Google” không hoạt động, và phải gỡ app cũ trước khi cài bản ký bằng khóa khác.

## Khóa dev

| | |
|---|---|
| Package | `vn.gotogether.app.dev` |
| SHA-1 | `DA:85:64:87:29:44:51:10:99:9B:74:00:8C:7F:0C:09:D1:34:5E:E6` |
| GitHub Secrets | `DEV_KEYSTORE_BASE64`, `DEV_KEYSTORE_PASSWORD` |
| Bản gốc | Kho mật khẩu của dự án, mục `dev/android-keystore` |

- Mất khóa hoặc lộ khóa: tạo khóa mới, đổi 2 secret, đổi SHA-1 ở Client ID và `DEV_KEY_SHA1` trong
  `.github/workflows/build-apk-dev.yml`; tester phải gỡ app cũ rồi cài lại.
- Khóa này chỉ cho bản dev. Bản prod dùng khóa riêng, không đưa vào workflow này.

# Chụp màn hình thật cho SRS

Ảnh ở `docs/srs/images/`, chèn vào mục **5.0 Ảnh chụp bản dựng thật** của từng file SRS. Mọi dữ liệu trên ảnh là dữ liệu mẫu (người chơi `@example.com`, ảnh kép vẽ bằng `photo.html`, không có người thật). **Không chụp trên `gotogether_dev`**: database đó có tài khoản thật.

Hướng dẫn dưới đây cho macOS (cần iOS Simulator và Google Chrome).

## 1. Database và backend riêng

```bash
# database trống, chủ sở hữu gotogether (dùng tài khoản superuser của Postgres trên máy)
psql -d postgres -c "create database gotogether_shots owner gotogether"

cd backend
export JAVA_HOME=$(find ~/.gradle/jdks -type d -name Home -path '*-25-*' | head -1)
SPRING_PROFILES_ACTIVE=dev SERVER_PORT=8089 \
  DB_URL=jdbc:postgresql://localhost:5432/gotogether_shots \
  STORAGE_DIR=/tmp/gotogether-shots/storage ./gradlew bootRun
```

## 2. Ảnh kép giả và dữ liệu mẫu

```bash
# 16 ảnh kép giả 900×1200 (cảnh + khung selfie hoạt hình)
mkdir -p /tmp/gotogether-shots/photos
for i in $(seq 1 16); do
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --hide-scrollbars \
    --window-size=900,1200 --screenshot=/tmp/gotogether-shots/photos/p$i.png \
    "file://$PWD/scripts/screenshots/photo.html?seed=$i"
  sips -s format jpeg /tmp/gotogether-shots/photos/p$i.png --out /tmp/gotogether-shots/photos/p$i.jpg
done

SHOTS_API=http://localhost:8089/api/v1 SHOTS_DB=gotogether_shots \
  PHOTO_DIR=/tmp/gotogether-shots/photos node scripts/screenshots/seed.mjs
```

Script chỉ chạy trên database mới (chưa có người dùng); chạy lại thì tạo lại database ở bước 1.

Tạo ra: mùa cũ “Mùa 1” Hà Nội đã kết thúc (có poster), “Mùa 2” đang chạy với lượt hoàn thành ở tuần 1–4, 12 người chơi, 4 nhóm (1 nhóm ở TP.HCM), 3 đề xuất (đã duyệt / cần bổ sung / chờ duyệt), 1 yêu cầu vào nhóm chờ duyệt. Mật khẩu mọi tài khoản `Gotogether@1`; tài khoản chính `minhanh` (trưởng nhóm “Nhóm Đi Đâu Đó”).

## 3. App (iOS Simulator)

```bash
sed 's/localhost:8088/localhost:8089/' mobile/env/dev.json > /tmp/gotogether-shots/env.json
xcrun simctl status_bar booted override --time 9:41 --batteryState charged --batteryLevel 100
xcrun simctl privacy booted grant location vn.gotogether.app.dev

export SHOTS_ENV=/tmp/gotogether-shots/env.json SHOTS_OUT=/tmp/gotogether-shots/app
scripts/screenshots/app.sh "" "APP-02=/onboarding;APP-03=/login"          # chưa đăng nhập
scripts/screenshots/app.sh minhanh "APP-07=/home;APP-15=/groups/1" 3000   # đã đăng nhập, chờ 3 giây mỗi màn
```

`integration_test/screenshots_test.dart` mở app thật, đăng nhập bằng API, đi tới từng đường dẫn bằng go_router rồi chụp. Danh sách đường dẫn: `mobile/lib/app/router/routes.dart`.

## 4. Web admin (Chrome headless)

Chạy một bản Web admin trỏ tới backend 8089 (vd sao chép `admin-web` ra thư mục khác, sửa `API_BASE_URL` trong `.env.development`, `npx next dev -p 3001`), rồi:

```bash
SHOTS_WEB=http://localhost:3001 SHOTS_OUT=/tmp/gotogether-shots/web \
  node scripts/screenshots/web.mjs "ADM-01@public=/login;ADM-03=/missions;ADM-07=/proposals/3"
```

Tên có hậu tố `@public` chụp trước khi đăng nhập; còn lại đăng nhập bằng `admin@gotogether.local` (đổi bằng `SHOTS_ADMIN_EMAIL`, `SHOTS_ADMIN_PASSWORD`).

## 5. Đưa vào SRS

```bash
sips -s format jpeg -s formatOptions 78 -Z 1100 APP-07.png --out docs/srs/images/APP-07.jpg   # app
sips -s format jpeg -s formatOptions 82 ADM-03.png --out docs/srs/images/ADM-03.jpg           # web
```

Thêm ảnh vào mục 5.0 của file SRS (app: thẻ `<img width="250">` đặt cạnh nhau; web: ảnh markdown cả chiều rộng).

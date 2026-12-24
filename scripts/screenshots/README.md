# Chụp màn hình thật cho SRS

Ảnh ở `docs/srs/images/`, chèn vào mục **5.0 Ảnh chụp bản dựng thật** của từng file SRS. Mọi dữ liệu trên ảnh là dữ liệu mẫu (người chơi `@example.com`, ảnh kép vẽ bằng `photo.html`, không có người thật). **Không chụp trên `gotogether_dev`**: database đó có tài khoản thật.

Hướng dẫn dưới đây cho macOS (cần iOS Simulator và Google Chrome).

## 1. Database và backend riêng

```bash
# database trống, chủ sở hữu gotogether (dùng tài khoản superuser của Postgres trên máy)
psql -d postgres -c "create database gotogether_shots owner gotogether"

cd backend
export JAVA_HOME=$(find ~/.gradle/jdks -type d -name Home -path '*-25-*' | head -1)
# MAIL_MODE, PUSH_MODE=log: không gửi email / push thật dù .env.dev đang bật
MAIL_MODE=log PUSH_MODE=log SPRING_PROFILES_ACTIVE=dev SERVER_PORT=8089 \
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

Tạo ra: mùa cũ “Mùa 1” Hà Nội đã kết thúc (có poster), “Mùa 2” đang chạy với lượt hoàn thành ở tuần 1–4, 12 người chơi, 4 nhóm (1 nhóm ở TP.HCM), 3 đề xuất (đã duyệt / cần bổ sung / chờ duyệt), 1 yêu cầu vào nhóm chờ duyệt, tài khoản `lananh` mới đăng ký chưa có hồ sơ (APP-05). Mật khẩu mọi tài khoản `Gotogether@1`; tài khoản chính `minhanh` (trưởng nhóm “Nhóm Đi Đâu Đó”).

## 3. App (iOS Simulator)

```bash
sed 's/localhost:8088/localhost:8089/' mobile/env/dev.json > /tmp/gotogether-shots/env.json
xcrun simctl status_bar booted override --time 9:41 --batteryState charged --batteryLevel 100

export SHOTS_ENV=/tmp/gotogether-shots/env.json SHOTS_OUT=/tmp/gotogether-shots/app
scripts/screenshots/app.sh "" "APP-02=/onboarding;APP-03=/login"          # chưa đăng nhập
scripts/screenshots/app.sh minhanh "APP-07=/home;APP-15=/groups/1" 3000   # đã đăng nhập, chờ 3 giây mỗi màn
```

Mỗi màn: `tên=đường dẫn[@cảnh][!thao tác]`.

- Cảnh: dữ liệu truyền kèm khi mở màn, xem `_extra` trong `screenshots_test.dart`: `otp` (APP-04), `register` (APP-52), `reset` (APP-50), `review` (APP-19), `done` (APP-20), `failed-<mã MSG>` (APP-21).
- Thao tác sau khi mở: `tap:<chữ>` (vd `APP-08=/home!tap:Hà Nội`) hoặc `icon:<tên GtIconName>` (vd `APP-46=/home!icon:swap`).
- Hai màn liền nhau cùng một đường dẫn thì go_router giữ màn cũ: chen một màn khác vào giữa.

```bash
# APP-17 đã tới nơi: vị trí cố định (test tự coi như đã cấp quyền định vị)
SHOTS_POSITION=21.03790,105.84982 scripts/screenshots/app.sh minhanh "APP-17=/missions/2/checkin?groupId=1"
# APP-19, APP-20: ảnh kép mẫu (APP-20 xóa file ảnh khi đóng: dùng bản sao)
cp /tmp/gotogether-shots/photos/p3.jpg /tmp/gotogether-shots/dual.jpg
SHOTS_PHOTO=/tmp/gotogether-shots/dual.jpg scripts/screenshots/app.sh minhanh "APP-19=/missions/2/review@review;APP-20=/missions/2/done@done" 4000
# APP-05: tài khoản chưa có hồ sơ
scripts/screenshots/app.sh lananh "APP-05=/profile-setup"
# APP-47 mất mạng: app trỏ tới cổng không chạy, đăng nhập qua backend thật
sed 's/localhost:8089/localhost:8099/' $SHOTS_ENV > /tmp/gotogether-shots/env-dead.json
SHOTS_ENV=/tmp/gotogether-shots/env-dead.json SHOTS_LOGIN_API=http://localhost:8089/api/v1 \
  scripts/screenshots/app.sh minhanh "APP-47-network=/home" 4000
```

APP-47 bảo trì / cập nhật: đổi `app.maintenance.enabled`, `app.ios.min_version`, `app.ios.latest_version` bằng `PUT /admin/system-parameters` (ADM-22) rồi chụp `/home`; chụp xong trả về giá trị cũ.

`integration_test/screenshots_test.dart` mở app thật, đăng nhập bằng API, đi tới từng đường dẫn bằng go_router rồi chụp. Danh sách đường dẫn: `mobile/lib/app/router/routes.dart`.

## 4. Web admin (Chrome headless)

Chạy một bản Web admin trỏ tới backend 8089 (vd sao chép `admin-web` ra thư mục khác, sửa `API_BASE_URL` trong `.env.development`, `npx next dev -p 3001`), rồi:

```bash
SHOTS_WEB=http://localhost:3001 SHOTS_OUT=/tmp/gotogether-shots/web \
  node scripts/screenshots/web.mjs "ADM-01@public=/login;ADM-03=/missions;ADM-07=/proposals/3"
```

Tên có hậu tố `@public` chụp trước khi đăng nhập; còn lại đăng nhập bằng `admin@gotogether.local` (đổi bằng `SHOTS_ADMIN_EMAIL`, `SHOTS_ADMIN_PASSWORD`).

Thao tác sau khi mở: thêm `!<chữ hoặc aria-label>` để bấm lần lượt, vd `ADM-01-design=/missions!Tài khoản admin!Giao diện`.

Chụp theo bộ giao diện: `SHOTS_DESIGNS=night,soda` (mã trong `contracts/design/themes.json`), dùng được cho cả `web.mjs` và `app.sh`; ảnh thêm hậu tố tên bộ.

## 5. Đưa vào SRS

```bash
sips -s format jpeg -s formatOptions 78 -Z 1100 APP-07.png --out docs/srs/images/APP-07.jpg   # app
sips -s format jpeg -s formatOptions 82 ADM-03.png --out docs/srs/images/ADM-03.jpg           # web
```

Thêm ảnh vào mục 5.0 của file SRS (app: thẻ `<img width="250">` đặt cạnh nhau; web: ảnh markdown cả chiều rộng).

#!/usr/bin/env bash
# Chụp màn hình app trên iOS Simulator bằng integration_test/screenshots_test.dart.
# Dùng: SHOTS_ENV=<file env trỏ tới backend dữ liệu mẫu> SHOTS_OUT=<thư mục ảnh> \
#       scripts/screenshots/app.sh <tài khoản hoặc ""> "APP-07=/home;APP-11=/groups" [thời gian chờ ms]
# Mỗi màn: tên=đường dẫn[@cảnh][!thao tác], vd "APP-04=/otp@otp", "APP-08=/home!tap:Hà Nội".
# Tùy chọn: SHOTS_POSITION="vĩ độ,kinh độ" (APP-17), SHOTS_PHOTO=<ảnh kép mẫu> (APP-19, APP-20),
#           SHOTS_DESIGNS="violet,matcha" (chụp từng bộ giao diện, ảnh thêm hậu tố tên bộ),
#           SHOTS_LOGIN_API=<API để đăng nhập> khi app trỏ tới địa chỉ không chạy (chụp lỗi mạng).
set -euo pipefail
cd "$(dirname "$0")/../../mobile"
user="$1"; pages="$2"; wait_ms="${3:-3000}"
: "${SHOTS_ENV:?Cần SHOTS_ENV}" "${SHOTS_OUT:?Cần SHOTS_OUT}"
log="$(mktemp)"
SHOTS_OUT="$SHOTS_OUT" flutter drive --flavor dev \
  --driver=test_driver/integration_test.dart --target=integration_test/screenshots_test.dart \
  --dart-define-from-file="$SHOTS_ENV" \
  --dart-define=SHOTS_USER="$user" --dart-define=SHOTS_PASSWORD="${SHOTS_PASSWORD:-Gotogether@1}" \
  --dart-define=SHOTS_WAIT_MS="$wait_ms" --dart-define=SHOTS_PAGES="$pages" \
  --dart-define=SHOTS_POSITION="${SHOTS_POSITION:-}" --dart-define=SHOTS_PHOTO="${SHOTS_PHOTO:-}" \
  --dart-define=SHOTS_DESIGNS="${SHOTS_DESIGNS:-}" \
  --dart-define=SHOTS_LOGIN_API="${SHOTS_LOGIN_API:-}" \
  ${SHOTS_DEVICE:+-d "$SHOTS_DEVICE"} > "$log" 2>&1 || true
# Build lỗi thì flutter drive vẫn chạy bản build cũ và báo "All tests passed": coi là lỗi
if grep -q "Error output from Xcode build\|Failure Details" "$log" || ! grep -q "All tests passed" "$log"; then
  grep -A15 "Error\|Failure" "$log" | head -40; exit 1
fi
echo "Đã chụp: $pages"

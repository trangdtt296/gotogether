#!/usr/bin/env bash
# Chụp màn hình app trên iOS Simulator bằng integration_test/screenshots_test.dart.
# Dùng: SHOTS_ENV=<file env trỏ tới backend dữ liệu mẫu> SHOTS_OUT=<thư mục ảnh> \
#       scripts/screenshots/app.sh <tài khoản hoặc ""> "APP-07=/home;APP-11=/groups" [thời gian chờ ms]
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
  ${SHOTS_DEVICE:+-d "$SHOTS_DEVICE"} > "$log" 2>&1 || true
# Build lỗi thì flutter drive vẫn chạy bản build cũ và báo "All tests passed": coi là lỗi
if grep -q "Error output from Xcode build\|Failure Details" "$log" || ! grep -q "All tests passed" "$log"; then
  grep -A15 "Error\|Failure" "$log" | head -40; exit 1
fi
echo "Đã chụp: $pages"

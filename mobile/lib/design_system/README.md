# design_system/

Giao diện dùng chung của app: token, theme và widget `Gt*`. Import một lần:
`import 'package:gotogether/design_system/design_system.dart';`

| Thư mục | Nội dung |
|---|---|
| `tokens/gt_tokens.g.dart` | Màu, chữ, khoảng cách, bo góc, icon. **File sinh**, không sửa tay: `node scripts/gen-design-tokens.mjs` (nguồn `contracts/design/`). |
| `theme/` | `GtTheme`, `context.gt` (màu theo sáng / tối), `context.gtShadows`. |
| `widgets/` | Widget `Gt*`. Widget mới phải được export trong `design_system.dart`. |

## Quy tắc đưa vào đây

- Widget dùng ở **≥ 2 tính năng**. Widget chỉ một tính năng dùng thì để ở `features/<x>/presentation/widgets/`.
- **Không** Riverpod, **không** gọi API, **không** đọc storage, **không** biết mã MSG hay route. Chữ hiển thị nhận qua tham số.
- Màu, chữ, khoảng cách chỉ lấy từ token. Widget nhận `GtTone` / variant, không nhận `Color`.
- Tên class bắt đầu bằng `Gt`, tên file `gt_<tên>.dart`. Có test trong `test/design_system/`.

## Chọn widget nhanh

| Cần | Dùng |
|---|---|
| Banner lỗi mạng / máy chủ đầu màn hình | Banner chung APP-47: controller đặt `state.banner`, màn hình gọi `ref.listenErrorBanner(...)` (vẽ bằng `GtNetworkBanner`) |
| Toast đầu màn hình, tự ẩn | `showGtToast(msg)` – hiện ở `GtToastStack` (app đặt sẵn dưới banner chung) |
| Thông báo nhanh ở dưới (đã lưu, hoàn tác) | `showGtSnackbar` |
| Popup | `showGtDialog` |
| Nút dạng chữ / "Đã có tài khoản? Đăng nhập" | `GtTextLink` |
| Đoạn chữ có cụm gạch chân bấm được | `GtLinkedText` |
| Dòng báo lỗi không gắn với ô nhập | `GtInlineError` |

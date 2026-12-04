# Quy ước đặt tên

**Mọi tên trong code và cấu trúc dự án đặt bằng tiếng Anh.** Tiếng Việt chỉ dùng cho nội dung người dùng đọc.

| Dùng tiếng Anh | Dùng tiếng Việt |
|---|---|
| Thư mục, file, route Next.js, đường dẫn URL / API (`/delete-account`, `/missions/:id/checkin`) | Chữ hiển thị trên giao diện (qua `msg-catalog`, file i18n) |
| Package, class, hàm, biến, enum, hằng số, key cấu hình (`auth.otp.ttl_minutes`) | Comment trong code, Javadoc / dartdoc |
| Bảng, cột, index, changeset Liquibase | Tài liệu `docs/`, nội dung PR, comment Jira |
| Tên nhánh git (`feature/KAN-53-checkin-radius`) | Mô tả trong commit message |

## Ví dụ

| Sai | Đúng |
|---|---|
| `app/(public)/xoa-tai-khoan/` | `app/(public)/delete-account/` |
| `features/nhiem_vu/` | `features/missions/` |
| `app17_checkin_vi_tri_screen.dart` | `app17_checkin_screen.dart` |
| `fix/KAN-61-sai-ban-kinh` | `fix/KAN-61-checkin-radius` |
| `diemThuong`, `soThanhVien` | `bonusPoints`, `memberCount` |

## Quy tắc từng phần

- **Thư mục, file, URL:** chữ thường, nối bằng `-` (web, URL) hoặc `_` (Dart, SQL), theo thói quen của từng ngôn ngữ.
  - Ngoại lệ ở web: thư mục và file **component React** dùng PascalCase theo thói quen React (`components/ui/Badge/Badge.tsx`, `DataTable.module.css`). Các file khác vẫn kebab-case (`lib/list/list-params.ts`); file chứa hook bắt đầu bằng `use-` (`use-list-params.ts`).
  - Thư mục `features/<feature>` (web) và `features/<feature>` (mobile) đặt **trùng tên module backend** (`missions`, `groups`, `proposals`, `moderation`, `users`, `settings`…), số nhiều, kebab-case.
- **Mã màn hình** được giữ làm tiền tố để truy vết: `app17_checkin_screen.dart`, `Routes.app17Checkin`, comment `// ADM-04`.
- **Thuật ngữ nghiệp vụ** dùng thống nhất một từ tiếng Anh:

| Tiếng Việt (SRS) | Trong code |
|---|---|
| Nhiệm vụ | mission |
| Lịch phát hành tuần | mission schedule |
| Nhóm / trưởng nhóm / thành viên | group (bảng `player_group`) / leader / member |
| Check-in, lượt làm nhiệm vụ | checkin, attempt |
| Lượt hoàn thành | completion |
| Tem / hộ chiếu | stamp / passport |
| Huy hiệu | badge |
| Mùa / tuần | season / week |
| Bảng xếp hạng | leaderboard |
| Đề xuất nhiệm vụ | mission proposal |
| Nhà tài trợ / voucher | sponsor / voucher |
| Báo cáo vi phạm | moderation item, report |
| Tham số hệ thống | system parameter |
| Nhật ký quản trị | admin audit log |
| Điều khoản | legal document, terms |
| Xóa tài khoản | delete account, account deletion |

- **Tên test:** hiện quy ước cho phép mô tả không dấu trong tên test để đọc AT dễ hơn (`AT_04_APP17_ngoaiBanKinh_hienMsg17_03`). Thư mục, file, class test vẫn đặt tiếng Anh.

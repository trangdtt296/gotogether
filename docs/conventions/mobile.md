# Quy ước Mobile (Flutter)

## Cấu trúc
```
lib/
├── main_dev.dart · main_prod.dart      điểm vào theo flavor
├── app/                                app, router, env, bootstrap
├── core/                               network, error, messages, storage, face… (không nghiệp vụ)
├── design_system/                      tokens + widget gt_* (chỉ giao diện, không gọi API)
├── l10n/
└── features/<feature>/
    ├── data/           dto, <feature>_api.dart, <feature>_repository_impl.dart
    ├── domain/         model, <feature>_repository.dart (interface)
    └── presentation/
        ├── screens/    appXX_<english_name>_screen.dart – chỉ ghép widget + đọc controller
        ├── widgets/    widget nhỏ của tính năng, nhận dữ liệu qua tham số
        └── controllers/ Riverpod Notifier – trạng thái + lỗi
```

## Quy tắc
- Tên thư mục, file, class, route đặt bằng tiếng Anh ([naming.md](naming.md)): `features/missions/`, `app17_checkin_screen.dart`.
- Màn hình làm **giống wireframe** trong `docs/srs/APP-xx.md`; màu, chữ, bo góc lấy từ `design_system/tokens`, không ghi mã màu trực tiếp.
- Mỗi trạng thái trong wireframe (caption) là 1 state của màn hình.
- Thông báo hiển thị qua mã MSG (`MsgCatalog`), không viết chuỗi thông báo tay.
- File ≤ 250 dòng; `build()` ≤ ~80 dòng, quá thì tách widget.
- Đầu file màn hình: `/// APP-17 Check-in vị trí – docs/srs/APP-17.md`.
- Route đặt tên theo mã màn: `Routes.app17Checkin = '/missions/:id/checkin'`.
- Widget test / unit test tên chứa mã AT.

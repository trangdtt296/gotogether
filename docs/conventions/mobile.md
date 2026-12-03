# Quy ước Mobile (Flutter)

## Cấu trúc
```
lib/
├── main.dart                           điểm vào duy nhất; môi trường theo env/<flavor>.json + --flavor
├── app/                                app, router, env, bootstrap
├── core/                               network, error, messages, storage, face… (không nghiệp vụ)
├── design_system/                      tokens + widget gt_* (chỉ giao diện, không gọi API)
└── features/<feature>/
    ├── data/           <feature>_api.dart (client retrofit @RestApi + provider)
    ├── domain/         model @freezed (+ fromJson)
    └── presentation/
        ├── screens/    appXX_<english_name>_screen.dart – chỉ ghép widget + đọc controller
        ├── widgets/    widget nhỏ của tính năng, nhận dữ liệu qua tham số
        └── controllers/ provider @riverpod / AsyncNotifier – trạng thái + lỗi
```

## Công nghệ (KAN-12 nâng cấp)

| Việc | Dùng | Không dùng |
|---|---|---|
| Trạng thái, DI | Riverpod 3 + `@riverpod` (riverpod_generator) | Khai báo `Provider(...)` tay, `StateProvider`, Bloc, GetX |
| Gọi API | Dio (`dioProvider`) + retrofit `@RestApi` | `dio.get(...)` rải trong code, gói `http` |
| Model, JSON | `@freezed` + json_serializable | `fromJson` / `copyWith` viết tay |
| Đổi lỗi | `guardApi(api.xxx)` → `AppFailure` có mã MSG | Bắt `DioException` ở màn hình |
| Điều hướng | go_router, đường dẫn trong `Routes` | `Navigator.push` |
| Test mock | mocktail, `ProviderContainer.test(retry: noProviderRetry, overrides: [...])` | mockito (cần sinh code) |
| Lint | very_good_analysis | |
| Widget Material | `import 'package:material_ui/material_ui.dart'` (Material tách khỏi SDK từ Flutter 3.47) | `package:flutter/material.dart` (đã bị đánh dấu bỏ) |
| Import trong `lib/` | `package:gotogether/...` | Đường dẫn tương đối `../../` |

Sau khi pull hoặc đổi model / API / provider: `dart run build_runner build -d` (file sinh ra không commit).

### Mẫu một API
```dart
// data/missions_api.dart
@RestApi()
abstract class MissionsApi {
  factory MissionsApi(Dio dio, {String? baseUrl}) = _MissionsApi;
  @GET('/app/missions/{id}')
  Future<MissionDetail> detail(@Path('id') int id);
}

@riverpod
MissionsApi missionsApi(Ref ref) => MissionsApi(ref.watch(dioProvider));

// presentation/controllers/mission_detail_controller.dart
@riverpod
Future<MissionDetail> missionDetail(Ref ref, int id) =>
    guardApi(() => ref.watch(missionsApiProvider).detail(id));
```

### Lưu ý Riverpod 3
- **Tắt tự gọi lại khi lỗi** (`retry: noProviderRetry` đã đặt ở `bootstrap`): lỗi mạng hiện banner MSG-47-01, người dùng bấm "Thử lại" (APP-47 BR-02).
- **Không dùng offline persistence** của Riverpod: app không lưu dữ liệu nghiệp vụ trên máy (QĐ-15, APP-47 BR-13).
- `AsyncValue.valueOrNull` đã bỏ, dùng `.value`.

## Quy tắc
- Tên thư mục, file, class, route đặt bằng tiếng Anh ([naming.md](naming.md)): `features/missions/`, `app17_checkin_screen.dart`.
- Màn hình làm **giống wireframe** trong `docs/srs/APP-xx.md`; màu, chữ, bo góc lấy từ `design_system/tokens`, không ghi mã màu trực tiếp.
  Màu đọc qua `context.gt` (sáng / tối), khoảng cách `GtSpace`, bo góc `GtRadius`, chữ `GtTextStyles`, icon `GtIcon(GtIconName.x)`.
  `gt_tokens.g.dart` sinh từ `contracts/design/` bằng `node scripts/gen-design-tokens.mjs`, không sửa tay. Dùng widget trong `design_system/design_system.dart` trước khi tự viết.
- Mỗi trạng thái trong wireframe (caption) là 1 state của màn hình.
- Thông báo hiển thị qua mã MSG (`MsgCatalog`), không viết chuỗi thông báo tay.
- File ≤ 250 dòng; `build()` ≤ ~80 dòng, quá thì tách widget.
- Đầu file màn hình: `/// APP-17 Check-in vị trí – docs/srs/APP-17.md`.
- Route đặt tên theo mã màn: `Routes.app17Checkin = '/missions/:id/checkin'`.
- Widget test / unit test tên chứa mã AT.

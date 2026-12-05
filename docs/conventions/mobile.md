# Quy ước Mobile (Flutter)

## Cấu trúc
```
lib/
├── main.dart                           điểm vào duy nhất; môi trường theo env/<flavor>.json + --flavor
├── app/                                app, bootstrap, env, launch, router (Routes)
├── core/                               hạ tầng không có nghiệp vụ, không có widget
│   ├── error/                          AppFailure, ErrorBanner (banner MSG-47-01 / 47-08)
│   ├── messages/                       msg_catalog.g.dart (sinh) + msg.dart (msgInfo, msgBody, buttonLabels)
│   ├── network/                        dioProvider, guardApi, AuthInterceptor
│   ├── platform/  time/                ClientPlatform; giờ Việt Nam (QĐ-50)
│   └── storage/  analytics/  push/ …
├── design_system/                      tokens + widget gt_* (chỉ giao diện) – xem design_system/README.md
└── features/<feature>/
    ├── data/           <feature>_api.dart (client retrofit @RestApi + provider)
    ├── domain/         model @freezed (+ fromJson), quy tắc thuần (vd credential_rules.dart)
    └── presentation/
        ├── <feature>_route_args.dart   tham số / kết quả truyền qua `extra` của các màn trong tính năng
        ├── screens/    appXX_<english_name>_screen.dart – chỉ ghép widget + làm theo effect
        ├── widgets/    widget của tính năng, nhận dữ liệu qua tham số
        └── controllers/ appXX_<english_name>_controller.dart – trạng thái, gọi API, analytics
```

Không tạo thêm thư mục `shared/`, `common/`, `utils/`: hạ tầng vào `core/`, giao diện dùng chung vào `design_system/`.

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

- **API danh sách** phân trang `@Query('page') int page` (bắt đầu từ **1**, giống backend và web), `@Query('size')`; response có `items`, `page`, `size`, `totalItems`, `totalPages` (`PageResponse` ở backend).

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
- Đầu file màn hình: `/// APP-17 Check-in vị trí – docs/srs/APP-17.md`.
- Route đặt tên theo mã màn: `Routes.app17Checkin = '/missions/:id/checkin'`.

### Phụ thuộc giữa các tầng
`screen → controller → data (api, storage) → core`. Cụ thể:
- **Màn hình không import file màn hình khác.** Tham số / kết quả điều hướng đặt trong `<feature>_route_args.dart`.
- Màn hình không đọc thẳng storage hay API, không gửi analytics: gọi hàm của controller (vd `controller.trackView(source)`).
- Controller không cầm `BuildContext`. Controller được trả `Routes.*` trong effect (để test được logic chọn màn, vd APP-03 BR-08).

### Chọn kiểu controller
| Màn hình | Dùng |
|---|---|
| Tải dữ liệu để xem | `@riverpod Future<T>`; màn hình `switch` trên `AsyncData` / `AsyncError` / đang tải. Lỗi hiện bằng `ErrorBanner.fromError(e).msg`. |
| Form / thao tác | `@riverpod class XxxController` với state `@freezed` (có `isSubmitting`, `ErrorBanner? banner`). Mỗi thao tác trả `sealed class XxxEffect`; màn hình `switch` trên effect để mở popup / chuyển màn. Mẫu: `app03_login_controller.dart`. |

### Lỗi và thông báo
- Gọi API luôn qua `guardApi`. Lỗi nghiệp vụ: `switch (f.msgCode)` trong controller. Mất mạng / máy chủ lỗi: `state.banner = ErrorBanner.network / server`; màn hình nối vào **banner chung APP-47** bằng `ref.listenErrorBanner(provider.select((s) => s.banner), onRetry: _retry)` – không tự vẽ banner riêng. Banner chung tự ẩn khi chuyển màn; thử lại vẫn lỗi thì kèm MSG-47-06.
- Không viết chuỗi thông báo tay: `msgBody(MsgCode.X, {params})`, `msgInfo(MsgCode.X).title`, nhãn nút `msgInfo(...).buttonLabels`. Không dùng `msgCatalog[...]!`.
- Toast đầu màn hình: `showGtToast(msgBody(...))` – toast mới đẩy toast cũ xuống, nằm dưới banner chung, gọi được trước `context.go`; màn hình không tự giữ Timer.
- Đang gửi (BR-11): mọi nút, link, nút quay lại trên màn hình nhận `null` (mờ, không bấm được), nút quay lại của hệ thống không làm gì. Bấm ra ngoài ô nhập thì ẩn bàn phím; kéo nội dung không ẩn.

### Điều hướng
- Chỉ go_router + `Routes.*`. Route nhận `extra` phải có `redirect: _requireExtra<T>(fallback)` (mở bằng link / app được khôi phục thì về màn bắt đầu luồng, không crash).
- **Phiên đăng nhập:** lưu / xóa phiên qua `sessionRepositoryProvider` (`start`, `clear`), không gọi `TokenStorage` trực tiếp. Phiên hết hạn (làm mới token bị từ chối) thì `AuthInterceptor` báo `sessionExpiryProvider`, `GoTogetherApp` chuyển về APP-03 kèm toast MSG-01-04; màn hình không tự xử lý 401.
- Ngoại lệ có chủ đích được dùng `Navigator`: đóng popup / bottom sheet. Văn bản pháp lý mở trang web công khai bằng trình duyệt trong app (`openLegalDocument`, `url_launcher`, địa chỉ từ `WEB_BASE_URL`). Ngoại lệ mới phải ghi lý do bằng comment.

### Kích thước, dùng lại
- File ≤ 300 dòng; `build()` ≤ ~80 dòng, quá thì tách widget.
- Widget dùng ở ≥ 2 màn của một tính năng → `features/<x>/presentation/widgets/`. Dùng ở ≥ 2 tính năng → `design_system/`.

### Test
- Controller nào có `switch` trên mã MSG thì có unit test cho từng nhánh (`test/features/<feature>/`), override API bằng mocktail.
- Widget test / unit test tên bắt đầu bằng mã AT (không có AT thì mã E / V / BR).
- Model gọi API khai báo tay theo contract: thêm model mới vào `test/core/openapi_contract_test.dart` (so tên trường, giá trị enum với `contracts/openapi`). Trường enum dùng `enum` Dart có `@JsonValue`, không dùng `String`.
- Lỗi 4xx không có MSG (mã `ERR_*`): nhánh cuối của `switch (f.msgCode)` dùng `ErrorBanner.forUnhandled(f)` (toast nội dung `detail` của máy chủ), giống web admin.

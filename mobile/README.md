# Mobile – Flutter

Quy ước: [`../docs/conventions/mobile.md`](../docs/conventions/mobile.md). UI làm giống wireframe trong `docs/srs/APP-xx.md`.

## Lần đầu sau khi clone
Thư mục `android/`, `ios/` và cấu hình 2 flavor dev / prod đã có sẵn trong repo, chỉ cần:
```bash
cd mobile
flutter pub get
dart run build_runner build -d    # sinh code provider, model, client API
```
- **Không** chạy lại `flutter create` hay `dart run flutter_flavorizr`: sẽ ghi đè cấu hình flavor đã commit.
  Chỉ chạy `flutter_flavorizr` khi cố ý đổi cấu hình flavor trong `pubspec.yaml`, rồi xem kỹ diff trước khi commit.

## Sinh code (bắt buộc sau mỗi lần pull)
Provider (`@riverpod`), model (`@freezed`), client API (`@RestApi`) được sinh bởi build_runner; file `*.g.dart`, `*.freezed.dart` **không commit**.
```bash
dart run build_runner build -d     # sinh 1 lần (sau khi pull, đổi model / API / provider)
dart run build_runner watch -d     # tự sinh lại khi đang code
```

## Chạy dev
| Thiết bị | Lệnh |
|---|---|
| Máy ảo Android | `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` |
| iOS Simulator (Mac) | `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.ios.json` |
| Điện thoại thật | sửa `API_BASE_URL` thành IP máy tính trong mạng LAN, ví dụ `http://192.168.1.10:8088/api/v1` |

Màn APP-01 hiện "Backend UP · dev" khi kết nối được backend.

## Build prod
Copy `env/prod.example.json` thành `env/prod.json` (không commit), rồi:
```bash
flutter build appbundle --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
flutter build ipa --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json   # cần Mac
```

## Kiểm tra
```bash
dart run build_runner build -d
dart format lib test     # CI báo lỗi nếu còn file chưa format
flutter analyze
flutter test
```

## Flavor thủ công (tham khảo – khi phải dựng lại flavor mà flutter_flavorizr lỗi)
Android – `android/app/build.gradle.kts`, trong khối `android { }`:
```kotlin
flavorDimensions += "flavor"
productFlavors {
    create("dev") {
        dimension = "flavor"
        applicationIdSuffix = ".dev"
        resValue("string", "app_name", "GoTogether Dev")
    }
    create("prod") {
        dimension = "flavor"
        resValue("string", "app_name", "GoTogether")
    }
}
```
và trong `AndroidManifest.xml` đổi `android:label="@string/app_name"`.
iOS – trong Xcode tạo 2 scheme `dev`, `prod` và các build configuration `Debug-dev`, `Release-dev`, `Debug-prod`, `Release-prod`; bundle id `vn.gotogether.app.dev` / `vn.gotogether.app`.

## Thêm sau (theo task)
- Google ML Kit đếm khuôn mặt (APP-18, QĐ-68): `google_mlkit_face_detection`, `camera`; iOS cần deployment target ≥ 15.5.
- Vị trí, bản đồ (APP-17): `geolocator`, `flutter_map`.
- Push (KAN-16): `firebase_core`, `firebase_messaging` + file cấu hình Firebase theo flavor.

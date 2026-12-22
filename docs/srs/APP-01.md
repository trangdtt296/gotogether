# APP-01 – Màn hình chờ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether.
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bắt đầu và tài khoản
- **Màn hình làm gì:** Hiện ngay khi bấm biểu tượng app (màn khởi động của app: nền kem, logo, tên app, khẩu hiệu); trong lúc đó app đọc dữ liệu trên máy rồi mở thẳng màn hình đầu tiên.
- **Thành phần chính:** Nền kem, logo, tên app, khẩu hiệu.
- **Ghi chú từ danh sách màn hình:** Là màn khởi động của app do iOS / Android hiển thị (QĐ-72). Không gọi API (QĐ-71). Có phiên trên máy thì vào thẳng Trang chủ (hoặc màn hình của link); xác nhận phiên, khóa, chờ xóa, điều khoản, hồ sơ kiểm tra ở APP-07.
- **Phiên bản SRS:** 2.0 · Viết lại theo bản dựng thật (QĐ-72), bỏ hẳn phần không làm · cập nhật 22/12/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Màn khởi động của app: iOS `LaunchScreen.storyboard` (nền kem, ảnh `LaunchImage` ở giữa); Android trước 12 `launch_background.xml` (nền kem, ảnh `launch_lockup` ở giữa); Android 12 trở lên `windowSplashScreen*` (nền kem, ảnh `launch_icon`). Ảnh xuất từ `contracts/design/logos` và font trong `assets/fonts` (BR-14).
- Chọn màn hình đầu tiên theo Bảng điều hướng (BR-05): `resolveLaunchPath` trong `lib/app/launch/app_launch.dart`, gọi từ `bootstrap()` trước khung hình Flutter đầu tiên.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý; quy tắc BR-01, BR-05 tới BR-09, BR-11 tới BR-15.

**Back-end (API, dữ liệu)**

- APP-01 không gọi API (BR-13). Không có việc ở máy chủ.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT).

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-01 |
| Tên màn hình | Màn hình chờ |
| Phân hệ | Bắt đầu và tài khoản |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Mọi người dùng, đã hoặc chưa đăng nhập |
| Màn hình trước | Không có. Đây là màn hình đầu tiên khi mở app. |
| Màn hình tiếp theo | APP-02 Giới thiệu cách chơi, APP-03 Đăng nhập, APP-07 Trang chủ, hoặc màn hình của link |
| Màn hình liên quan | APP-07 Trang chủ (kiểm tra phiên, tài khoản, điều khoản, hồ sơ ngay khi vào app – BR-14 của APP-07), APP-47 Trạng thái hệ thống (cấu hình gọi ngầm sau khi rời APP-01) |

## 2. Mô tả nghiệp vụ

APP-01 là màn hình đầu tiên người dùng thấy khi khởi động app: màn khởi động của app, do hệ điều hành hiển thị ngay khi bấm biểu tượng (QĐ-72). Màn hình gồm nền kem, logo, tên app GoTogether và khẩu hiệu “Tuần này mình đi đâu?”.

Trong lúc APP-01 còn hiện, app đọc dữ liệu lưu trên máy (phiên đăng nhập, cờ đã xem giới thiệu, link đang chờ mở) để chọn màn hình đầu tiên, rồi mở thẳng màn hình đó, không chờ thêm (BR-15). APP-01 không gọi API nào (BR-13, QĐ-71).

Việc xác nhận phiên với máy chủ, kiểm tra tài khoản bị khóa, chờ xóa, điều khoản mới và hồ sơ chưa hoàn tất làm ở APP-07 Trang chủ (hoặc màn hình của link) ngay khi vào (BR-14 của APP-07). Cấu hình hệ thống `/public/app-config` (bảo trì, phiên bản app) gọi ngầm sau khi màn hình đầu tiên đã hiện (BR-11).

Người dùng không thao tác gì trên APP-01 và APP-01 không hiện thông báo nào (BR-12).

**Điều kiện trước**

- App đã được cài trên điện thoại.

**Sự kiện kích hoạt**

- Người dùng bấm biểu tượng app khi app đang tắt.
- Người dùng bấm một thông báo đẩy khi app đang tắt.

**Kết quả sau khi hoàn thành**

- Người dùng ở đúng màn hình theo Bảng điều hướng (BR-05).
- App ghi nhận sự kiện `app_open` và `launch_route`.

## 3. Luồng xử lý

### Luồng chính

1. Người dùng mở app. Hệ điều hành hiện APP-01 ngay lập tức (BR-14).
2. App đọc 3 giá trị lưu trên máy: token phiên đăng nhập, cờ đã xem giới thiệu, link đang chờ mở. Không gọi API (BR-13).
3. App chọn màn hình đầu tiên theo Bảng điều hướng (BR-05).
4. Khi Flutter vẽ xong khung hình đầu tiên, APP-01 biến mất và màn hình đã chọn hiện ra, không chờ thêm (BR-15).
5. Sau khi màn hình đầu tiên đã hiện, app gọi ngầm `/public/app-config` (BR-11). Nếu màn hình đầu tiên là APP-07 hoặc màn hình của link, màn hình đó kiểm tra phiên theo BR-14 của APP-07.

### Luồng thay thế – A1. Mở app từ thông báo đẩy

1. Đường dẫn của thông báo được lưu làm link đang chờ mở trước bước 2.
2. Có phiên trên máy: app mở thẳng màn hình của link; link chỉ dùng một lần. Màn hình đó kiểm tra phiên giống APP-07.
3. Chưa có phiên: app giữ link, đi tới APP-02 hoặc APP-03 theo Bảng điều hướng, và mở link sau khi người dùng đăng nhập, tạo hồ sơ xong.

### Luồng ngoại lệ – E1. Không có mạng

1. APP-01 không cần mạng: app vẫn chọn và mở màn hình đầu tiên như luồng chính. Lỗi mạng (nếu có) hiện ở màn hình đầu tiên theo SRS của màn hình đó.

### Luồng ngoại lệ – E2. Không đọc được dữ liệu trên máy

1. Đọc một giá trị lỗi (ví dụ token không giải mã được sau khi khôi phục điện thoại từ bản sao lưu): app coi như chưa có giá trị đó và đi tiếp theo Bảng điều hướng, không báo lỗi (BR-12).
2. Đọc dữ liệu quá 3 giây (chống treo): app mở APP-03 Đăng nhập.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | APP-01 chỉ hiện khi app khởi động mới. Mở lại app đang chạy nền thì app hiện tiếp màn hình đang dở. |
| BR-05 | Bảng điều hướng: xét lần lượt từ trên xuống, gặp điều kiện đúng đầu tiên thì mở màn hình tương ứng (bảng ngay dưới). Chỉ dùng dữ liệu trên máy. Tài khoản bị khóa, đang chờ xóa, điều khoản mới, hồ sơ chưa hoàn tất và lỗi mạng / máy chủ khi xác nhận phiên xử lý ở APP-07 (BR-14, BR-15 của APP-07). |
| BR-06 | Cờ “đã xem giới thiệu” lưu trên điện thoại. Gỡ app rồi cài lại thì cờ mất, người dùng chưa đăng nhập sẽ thấy lại APP-02. |
| BR-07 | Hồ sơ hoàn tất khi đã có đủ 4 trường bắt buộc của APP-05: tên hiển thị, ngày sinh, giới tính, thành phố chính. Ảnh đại diện không bắt buộc. Việc kiểm tra khi mở app do APP-07 làm (BR-14 của APP-07). |
| BR-08 | Sau khi rời APP-01, người dùng không quay lại APP-01 được bằng nút Back (Android) hay cử chỉ vuốt lùi (iOS). |
| BR-09 | APP-01 luôn dùng nền kem sáng #FFF8EE, không đổi theo giao diện sáng hay tối của điện thoại. |
| BR-11 | Cấu hình hệ thống (`/public/app-config`) gọi ở chế độ nền sau khi màn hình đầu tiên đã hiện, không chặn APP-01. Xử lý kết quả (bảo trì, bắt buộc cập nhật, gợi ý cập nhật) thuộc APP-47. |
| BR-12 | APP-01 không hiện banner, toast hay hộp thoại nào. Mọi thông báo hiện sau khi app đã sang màn hình đầu tiên. |
| BR-13 | APP-01 không gọi API nào, kể cả khi trên máy đã có phiên (QĐ-71). Có token trên máy (token truy cập hoặc token làm mới) là “đã có phiên”; tính hợp lệ của phiên do APP-07 / màn hình của link xác nhận. |
| BR-14 | Nội dung APP-01 theo nền tảng (QĐ-72): iOS và Android trước 12 hiện logo, tên app, khẩu hiệu ở giữa màn hình trên nền kem; Android 12 trở lên hệ thống chỉ cho 1 ảnh tròn đường kính 192dp ở giữa, ảnh này gộp cả logo, tên app, khẩu hiệu. |
| BR-15 | APP-01 không có thời gian hiển thị tối thiểu: hiện tới khi màn hình đầu tiên vẽ xong. Đọc dữ liệu trên máy tối đa 3 giây, quá thì mở APP-03 (E2). |

### Bảng điều hướng

| Thứ tự | Điều kiện | Mở màn hình |
| --- | --- | --- |
| 1 | Chưa có phiên trên máy và chưa xem giới thiệu | APP-02 Giới thiệu cách chơi |
| 2 | Chưa có phiên trên máy và đã xem giới thiệu | APP-03 Đăng nhập |
| 3 | Đã có phiên trên máy và có link đang chờ mở | Màn hình của link (kiểm tra phiên theo BR-14 của APP-07) |
| 4 | Đã có phiên trên máy | APP-07 Trang chủ (kiểm tra phiên, tài khoản, điều khoản, hồ sơ theo BR-14 của APP-07) |

## 5. Thiết kế màn hình

### 5.0 Ảnh chụp bản dựng thật

Dựng từ đúng tài nguyên màn khởi động iOS của app (`LaunchScreen.storyboard`: nền kem, ảnh `LaunchImage` ở giữa), khung iPhone 6,3 inch, ngày 22/12/2026. Màn khởi động do hệ điều hành vẽ trước khi app chạy nên không chụp tự động được bằng integration_test.

<img src="images/APP-01.jpg" width="250" alt="APP-01 – Màn hình chờ (iOS)">

_Màn hình chờ (iOS)_

## 6. Mô tả thành phần

> APP-01 không có ô nhập liệu hay nút. Mọi thành phần chỉ hiển thị, đóng gói sẵn trong app, hiện được khi không có mạng.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nền màn hình | Màu nền | Có | Không | #FFF8EE (kem) | Phủ toàn màn hình (BR-09). |
| 2 | Logo | Ảnh | Có | Không | Logo GoTogether | Ở giữa màn hình, phía trên tên app. |
| 3 | Tên app | Ảnh chữ | Có | Không | “GoTogether” | Ngay dưới logo. |
| 4 | Khẩu hiệu | Ảnh chữ | Có | Không | “Tuần này mình đi đâu?” | Ngay dưới tên app. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Mở app | App đang tắt | Hiện APP-01 và chạy luồng chính. |
| AC-02 | Chạm vào màn hình | Luôn | Không có tác dụng. |

## 8. Kiểm tra dữ liệu

APP-01 không có kiểm tra dữ liệu (không có ô nhập, không gọi API).

## 9. Thông báo

APP-01 không hiện thông báo nào (BR-12). Hai mã dưới mang tiền tố APP-01 nhưng hiện ở APP-03, sau khi APP-07 / màn hình của link kiểm tra phiên.

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-01-04 | Thông báo | Toast trên APP-03, tự ẩn sau 3 giây. Kích hoạt khi API đầu tiên ở APP-07 / màn hình đích (qua `AuthInterceptor`) nhận 401 phiên hết hạn và đẩy về APP-03 (E4 của APP-07). APP-01 không hiện thông báo này. |  | Phiên đăng nhập đã hết hạn. Bạn đăng nhập lại nhé. |  |
| MSG-01-05 | Lỗi | Popup trên APP-03. Kích hoạt khi API đầu tiên ở APP-07 / màn hình đích (qua `AuthInterceptor`) nhận 403 `LOCKED` và đẩy về APP-03 (E5 của APP-07); cũng dùng ở APP-03, 04, 48. | Tài khoản đã bị khóa | Tài khoản của bạn đã bị khóa do vi phạm quy định của GoTogether. Nếu bạn cho rằng đây là nhầm lẫn, liên hệ hotro@gotogether.vn hoặc fanpage GoTogether để được hỗ trợ. | Đã hiểu |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Máy chưa có phiên, chưa xem giới thiệu, đang tắt mạng | Mở app | Mở APP-02; không có lệnh gọi mạng nào khi APP-01 đang hiện; không hiện thông báo lỗi |
| AT-02 | Máy có token phiên (kể cả token đã hết hạn ở máy chủ), không có link đang chờ | Mở app | APP-01 không gọi API, mở APP-07; việc phát hiện phiên hết hạn xảy ra ở APP-07 (AT-01 của APP-07) |
| AT-05 | Máy chưa có phiên, đã xem giới thiệu | Mở app | Mở APP-03 |
| AT-06 | Máy có phiên và có link đang chờ mở | Mở app | Mở màn hình của link; lần mở app sau không mở lại link đó |
| AT-07 | Máy chưa có phiên, có link đang chờ mở | Mở app | Mở APP-02 hoặc APP-03, link vẫn được giữ để mở sau khi đăng nhập |
| AT-08 | Máy chỉ còn token làm mới (token truy cập đã xóa) | Mở app | Coi là có phiên, mở APP-07 |
| AT-09 | Đọc dữ liệu trên máy báo lỗi | Mở app | Vẫn mở được màn hình đầu tiên theo Bảng điều hướng (coi như chưa có giá trị lỗi), không báo lỗi |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Lưu trên điện thoại (APP-01 chỉ đọc) | Token phiên đăng nhập, cờ “đã xem giới thiệu”, link đang chờ mở. Thuộc danh sách thống nhất ở NFR-02 (QĐ-15). |
| Máy chủ | APP-01 không gọi máy chủ (BR-13). |

## 12. Yêu cầu phi chức năng riêng

- APP-01 hiện ngay khi bấm biểu tượng (màn khởi động của hệ điều hành), không bị nháy màn trắng.
- Người dùng rời APP-01 ngay khi màn hình đầu tiên vẽ xong, không phụ thuộc mạng.

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| app_open | Mỗi lần app khởi động mới | `source`: `icon` |
| launch_route | Khi đã chọn màn hình đầu tiên | `target`: màn hình đầu tiên; `durationMs`: thời gian đọc dữ liệu trên máy (ms) |

## 14. Lịch sử thay đổi (Change Request)

### CR-02 – Màn hình chờ là màn khởi động của app (22/12/2026)

| Mục | Nội dung |
| --- | --- |
| Mã CR | CR-02 |
| Ngày | 22/12/2026 |
| Người yêu cầu | TrangDTT59 (BA / PO) |
| Lý do | Màn khởi động của app có giao diện giống màn hình chờ (nền kem, logo, tên app, khẩu hiệu), nên APP-01 vẫn là “Màn hình chờ”, không phải đã bỏ. Viết lại SRS theo bản dựng thật, xóa hẳn phần không làm. |
| Quyết định | QĐ-72 (sửa lại cách ghi), QĐ-71 |
| Thay đổi | Viết lại toàn bộ theo bản dựng thật; xóa hẳn các phần không làm. Sự kiện đo lường theo code (`app_open`, `launch_route`). |

## 15. Màn hình liên quan

- APP-02 – Giới thiệu cách chơi (file `APP-02.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-47 – Trạng thái hệ thống (file `APP-47.md`)

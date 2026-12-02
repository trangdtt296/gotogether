# APP-01 – Màn hình chờ (đã bỏ)

> **ĐÃ BỎ theo QĐ-72 (02/12/2026).** Không code màn hình này. Khi mở app chỉ còn màn khởi động của hệ thống (nền kem, logo, tên app, khẩu hiệu); app đọc dữ liệu trên máy (Bảng điều hướng 4 dòng của QĐ-71 vẫn áp dụng) rồi mở thẳng màn hình đầu tiên, không chờ thêm. Tham số system.splash.* (ADM-22) đã bỏ. Nội dung bên dưới chỉ giữ để truy vết.

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 02/12/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bắt đầu và tài khoản
- **Màn hình làm gì:** Hiện logo tối thiểu 1 giây, đọc dữ liệu trên máy (phiên, cờ đã xem giới thiệu, link đang chờ) và chuyển tới đúng màn hình.
- **Thành phần chính:** Logo, tên app, khẩu hiệu, chỉ báo 3 chấm, số phiên bản.
- **Ghi chú từ danh sách màn hình:** Local-first (QĐ-71): không gọi API nào trên màn chờ. Có phiên trên máy thì vào thẳng Trang chủ (hoặc màn hình đích của link); xác nhận phiên, khóa, chờ xóa, điều khoản, hồ sơ kiểm tra ở APP-07. Cấu hình hệ thống gọi ngầm sau khi đã sang màn hình kế tiếp.
- **Phiên bản SRS:** 1.2 · Cập nhật theo CR-01 (QĐ-71): Local-first, không gọi API trên Splash · cập nhật 02/12/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, BR-11, BR-12, BR-13, V-01, V-02, V-03, V-04, V-05, V-06, V-07.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-02, BR-10, BR-13, V-01, V-07.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-01 |
| Tên màn hình | Màn hình chờ (Splash) |
| Phân hệ | Bắt đầu và tài khoản |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Mọi người dùng, đã hoặc chưa đăng nhập |
| Màn hình trước | Không có. Đây là màn hình đầu tiên khi mở app. |
| Màn hình tiếp theo | APP-02 Giới thiệu cách chơi, APP-03 Đăng nhập, APP-07 Trang chủ, hoặc màn hình đích của link |
| Màn hình liên quan | APP-07 Trang chủ (kiểm tra phiên, tài khoản, điều khoản, hồ sơ ngay khi vào app – BR-14 của APP-07), APP-47 Trạng thái hệ thống (cấu hình gọi ngầm sau khi rời APP-01) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-01 là màn hình đầu tiên mỗi khi người dùng khởi động app. APP-01 theo hướng Local-first (QĐ-71): chỉ hiển thị thương hiệu trong tối thiểu 1 giây và đọc dữ liệu lưu trên máy (phiên đăng nhập, cờ đã xem giới thiệu, link đang chờ mở) để quyết định màn hình tiếp theo. APP-01 không gọi bất kỳ API nào, kể cả khi trên máy đã có phiên đăng nhập (BR-13).

Việc xác nhận phiên với máy chủ, kiểm tra tài khoản bị khóa, chờ xóa, điều khoản mới và hồ sơ chưa hoàn tất chuyển sang APP-07 Trang chủ (hoặc màn hình đích của link) ngay khi vào (BR-14 của APP-07). Cấu hình hệ thống `/public/app-config` (bảo trì, phiên bản app) gọi ngầm sau khi đã rời APP-01 (BR-11).

Người dùng không cần thao tác gì trên màn hình này. APP-01 không hiện thông báo nào (BR-12).

**Điều kiện trước**

- App đã được cài trên điện thoại.

**Sự kiện kích hoạt**

- Người dùng bấm biểu tượng app khi app đang tắt.
- Người dùng bấm một thông báo đẩy khi app đang tắt.
- Người dùng mở link mời nhóm hoặc link chia sẻ của GoTogether khi app đang tắt.

**Kết quả sau khi hoàn thành**

- Người dùng ở đúng màn hình theo Bảng điều hướng (BR-05).
- App ghi nhận một lần mở app (sự kiện app_open) và một lần chuyển màn hình (sự kiện splash_route).

## 3. Luồng xử lý

### Luồng chính

1. Người dùng mở app. App hiển thị APP-01 ngay lập tức: nền kem #FFF8EE, họa tiết trang trí, logo, tên app, khẩu hiệu, chỉ báo 3 chấm (BR-03) và số phiên bản.
2. App đọc 3 giá trị lưu trên máy: token phiên đăng nhập (`TokenStorage`), cờ đã xem giới thiệu (`hasSeenOnboarding`), link đang chờ mở (`pendingDeepLink`). App không gọi API nào ở bước này hay bất kỳ bước nào của APP-01 (BR-13).
3. App xác định màn hình tiếp theo theo Bảng điều hướng (BR-05), chỉ dựa trên 3 giá trị ở bước 2.
4. App chờ đủ thời gian hiển thị tối thiểu 1 giây (`minDisplayMs`, BR-02), rồi chuyển sang màn hình tiếp theo với hiệu ứng mờ dần 200 ms.
5. Sau khi đã sang màn hình tiếp theo, app gọi ngầm `/public/app-config` (BR-11, BR-12). Nếu màn hình tiếp theo là APP-07 hoặc màn hình đích của link, màn hình đó gọi API kiểm tra phiên và xử lý kết quả theo BR-14 của APP-07.

### Luồng thay thế – A1. Mở app từ link hoặc thông báo đẩy

1. Ở bước 2, link (hoặc nội dung thông báo đẩy) được lưu vào `pendingDeepLink` trước khi đọc.
2. Có phiên đăng nhập trên máy: app mở thẳng màn hình đích của link (ví dụ APP-14 Tham gia nhóm, APP-09 Chi tiết nhiệm vụ). Màn hình đích kiểm tra phiên giống APP-07 (BR-14 của APP-07); nếu phiên hết hạn, tài khoản bị khóa hay hồ sơ chưa hoàn tất thì link vẫn được giữ và mở lại sau khi người dùng đăng nhập, tạo hồ sơ xong.
3. Chưa có phiên: app giữ link, đi tiếp tới APP-02 hoặc APP-03 theo Bảng điều hướng, và mở link ngay sau khi người dùng đăng nhập, tạo hồ sơ xong.
4. Nếu link không còn hợp lệ (nhóm đã giải tán, nhiệm vụ đã hết hạn), màn hình đích tự xử lý và báo lỗi theo SRS của màn hình đó.

### Luồng ngoại lệ – E1. Không có mạng và chưa đăng nhập

1. Không có phiên đăng nhập nên APP-01 không gọi máy chủ, do đó không hiện thông báo lỗi mạng.
2. App đi tiếp theo Bảng điều hướng tới APP-02 hoặc APP-03.
3. Người dùng bấm nút đăng nhập ở APP-03 mới thấy báo lỗi mạng của APP-03.

### Luồng ngoại lệ – E2. (đã chuyển sang APP-07) Phiên đăng nhập hết hạn hoặc không hợp lệ

1. APP-01 không còn xác nhận phiên (QĐ-71). Xử lý ở E4 của APP-07: lệnh gọi đầu tiên sau Splash nhận 401 thì `AuthInterceptor` xóa phiên trên máy, chuyển về APP-03 kèm toast MSG-01-04.

### Luồng ngoại lệ – E3. (đã chuyển sang APP-07) Tài khoản bị khóa

1. Xử lý ở E5 của APP-07: lệnh gọi đầu tiên sau Splash nhận 403 `LOCKED` thì app xóa phiên trên máy, chuyển về APP-03 và hiện popup MSG-01-05.

### Luồng ngoại lệ – E4. (đã chuyển sang APP-07) Máy chủ lỗi khi xác nhận phiên

1. Xử lý ở E2 của APP-07: giữ phiên trên máy, hiện banner MSG-47-08, danh sách để rỗng, không khóa app.

### Luồng ngoại lệ – E5. (đã chuyển sang APP-07) Lỗi mạng khi xác nhận phiên

1. Xử lý ở E1 của APP-07: giữ phiên trên máy, hiện banner MSG-47-01, danh sách để rỗng, không khóa app.

### Luồng ngoại lệ – E6. Không đọc được dữ liệu trên máy

1. Ở bước 2, bộ lưu trữ trên máy báo lỗi hoặc token không giải mã được (ví dụ sau khi khôi phục điện thoại từ bản sao lưu): app coi như chưa có phiên, xóa token hỏng và đi tiếp theo dòng 1 hoặc 2 của Bảng điều hướng.
2. APP-01 không hiện thông báo lỗi (BR-12); cờ `hasSeenOnboarding` đọc được thì vẫn dùng bình thường.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | APP-01 chỉ hiện khi app khởi động mới. Khi người dùng mở lại app đang chạy nền, app hiện tiếp màn hình đang dở, không hiện APP-01. |
| BR-02 | APP-01 hiển thị tối thiểu 1 giây (`minDisplayMs` = 1000 ms) để người dùng nhận diện thương hiệu, tính từ lúc APP-01 hiện lên. Giá trị này cố định trong bản app vì APP-01 không gọi máy chủ để lấy cấu hình (QĐ-71). Bỏ phần “xác nhận phiên chờ tối đa 5 giây” vì APP-01 không còn xác nhận phiên. |
| BR-03 | Chỉ báo 3 chấm hiện nhẹ ngay cùng logo trong suốt thời gian APP-01 hiển thị và lúc chuyển màn hình (khớp UI mockup). Không còn điều kiện “chỉ hiện khi kiểm tra quá 1,5 giây”. |
| BR-04 | So sánh phiên bản theo từng phần số: chính.phụ.vá. Ví dụ 1.2.0 nhỏ hơn 1.10.0. Mỗi nền tảng (iOS, Android) có cấu hình phiên bản riêng. |
| BR-05 | Bảng điều hướng: app xét lần lượt từ trên xuống, gặp điều kiện đúng đầu tiên thì chuyển tới màn hình tương ứng (xem bảng ngay dưới). Chỉ dùng dữ liệu trên máy. Các trường hợp tài khoản bị khóa (`LOCKED`), đang chờ xóa (`PENDING_DELETION`), điều khoản mới cần đồng ý lại (`consentRequired`), hồ sơ chưa hoàn tất (`profileCompleted` = false) và lỗi mạng / 5xx khi xác nhận phiên chuyển sang xử lý ngay khi vào APP-07 hoặc màn hình đích (BR-14 của APP-07). |
| BR-06 | Cờ “đã xem giới thiệu” lưu trên điện thoại. Gỡ app rồi cài lại thì cờ mất, người dùng chưa đăng nhập sẽ thấy lại APP-02. |
| BR-07 | Hồ sơ hoàn tất khi đã có đủ 4 trường bắt buộc của APP-05: tên hiển thị, ngày sinh, giới tính, thành phố chính. Ảnh đại diện không bắt buộc. Việc kiểm tra quy tắc này khi mở app do APP-07 làm (BR-14 của APP-07). |
| BR-08 | Sau khi chuyển khỏi APP-01, người dùng không quay lại APP-01 được bằng nút Back (Android) hay cử chỉ vuốt lùi (iOS). |
| BR-09 | APP-01 luôn dùng nền kem sáng #FFF8EE và màu thương hiệu, không đổi theo giao diện sáng hay tối của điện thoại. |
| BR-10 | (đã chuyển sang APP-07) Xử lý khi xác nhận phiên thất bại vì lỗi mạng hoặc máy chủ: xem BR-15 của APP-07 (QĐ-71). |
| BR-11 | Cấu hình hệ thống (`/public/app-config`) được gọi ở chế độ nền sau khi đã sang màn hình tiếp theo, không chặn APP-01. Việc xử lý kết quả (bảo trì, bắt buộc cập nhật, gợi ý cập nhật) thuộc APP-47 Trạng thái hệ thống. |
| BR-12 | APP-01 không hiện banner, toast hay hộp thoại nào (của APP-01 hay APP-47). Mọi thông báo đều hiện sau khi app đã sang màn hình tiếp theo. Mục đích là người dùng luôn thấy app đi tiếp chứ không bị chặn ngay ở màn hình chờ. |
| BR-13 | APP-01 không gọi bất kỳ API nào, kể cả khi trên máy đã có phiên đăng nhập (QĐ-71). APP-01 chỉ đọc `TokenStorage`, `hasSeenOnboarding`, `pendingDeepLink` trên máy. Có token trên máy được coi là “đã có phiên” ở APP-01; tính hợp lệ của phiên do APP-07 / màn hình đích xác nhận. |

### Bảng điều hướng

| Thứ tự | Điều kiện | Chuyển tới |
| --- | --- | --- |
| 1 | Chưa có phiên trên máy và chưa xem giới thiệu (`hasSeenOnboarding` = false) | APP-02 Giới thiệu cách chơi |
| 2 | Chưa có phiên trên máy và đã xem giới thiệu | APP-03 Đăng nhập |
| 3 | Đã có phiên trên máy và có `pendingDeepLink` đang chờ | Màn hình đích của link (kiểm tra phiên theo BR-14 của APP-07) |
| 4 | Đã có phiên trên máy | APP-07 Trang chủ (kiểm tra phiên, tài khoản, điều khoản, hồ sơ theo BR-14 của APP-07) |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: Bình thường (`splash`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><svg style="position:absolute;left:0;top:200px" width="375" height="260" viewBox="0 0 375 260" aria-hidden="true"><circle cx="70" cy="40" r="11" fill="#2ED3A0"/><path d="M316 36l5 10 11 1.6-8 7.8 1.9 11L316 61l-9.9 5.4 1.9-11-8-7.8 11-1.6z" fill="#FFC83A"/><path d="M40 196q10-12 20 0t20 0" fill="none" stroke="#4CB8FF" stroke-width="5" stroke-linecap="round"/><circle cx="318" cy="200" r="10" fill="none" stroke="#FF5A47" stroke-width="5"/><circle cx="96" cy="118" r="4" fill="#FF5A47"/><circle cx="290" cy="128" r="4.5" fill="#4CB8FF"/><circle cx="272" cy="236" r="3.5" fill="#1E2A4A" fill-opacity=".5"/></svg><div style="position:absolute;left:107px;top:250px;transform:rotate(-6deg);line-height:0"><svg width="160" height="160" viewBox="0 0 100 100" role="img" aria-label="Logo GoTogether"><defs><mask id="gt2m"><rect width="100" height="100" fill="#fff"/><g fill="#000"><circle cx="6" cy="6" r="3.4"/><circle cx="6" cy="94" r="3.4"/><circle cx="6" cy="6" r="3.4"/><circle cx="94" cy="6" r="3.4"/><circle cx="14" cy="6" r="3.4"/><circle cx="14" cy="94" r="3.4"/><circle cx="6" cy="14" r="3.4"/><circle cx="94" cy="14" r="3.4"/><circle cx="22" cy="6" r="3.4"/><circle cx="22" cy="94" r="3.4"/><circle cx="6" cy="22" r="3.4"/><circle cx="94" cy="22" r="3.4"/><circle cx="30" cy="6" r="3.4"/><circle cx="30" cy="94" r="3.4"/><circle cx="6" cy="30" r="3.4"/><circle cx="94" cy="30" r="3.4"/><circle cx="38" cy="6" r="3.4"/><circle cx="38" cy="94" r="3.4"/><circle cx="6" cy="38" r="3.4"/><circle cx="94" cy="38" r="3.4"/><circle cx="46" cy="6" r="3.4"/><circle cx="46" cy="94" r="3.4"/><circle cx="6" cy="46" r="3.4"/><circle cx="94" cy="46" r="3.4"/><circle cx="54" cy="6" r="3.4"/><circle cx="54" cy="94" r="3.4"/><circle cx="6" cy="54" r="3.4"/><circle cx="94" cy="54" r="3.4"/><circle cx="62" cy="6" r="3.4"/><circle cx="62" cy="94" r="3.4"/><circle cx="6" cy="62" r="3.4"/><circle cx="94" cy="62" r="3.4"/><circle cx="70" cy="6" r="3.4"/><circle cx="70" cy="94" r="3.4"/><circle cx="6" cy="70" r="3.4"/><circle cx="94" cy="70" r="3.4"/><circle cx="78" cy="6" r="3.4"/><circle cx="78" cy="94" r="3.4"/><circle cx="6" cy="78" r="3.4"/><circle cx="94" cy="78" r="3.4"/><circle cx="86" cy="6" r="3.4"/><circle cx="86" cy="94" r="3.4"/><circle cx="6" cy="86" r="3.4"/><circle cx="94" cy="86" r="3.4"/><circle cx="94" cy="6" r="3.4"/><circle cx="94" cy="94" r="3.4"/><circle cx="6" cy="94" r="3.4"/><circle cx="94" cy="94" r="3.4"/></g></mask></defs><rect x="6" y="6" width="88" height="88" rx="2" fill="#FF5A47" mask="url(#gt2m)"/><rect x="14.5" y="14.5" width="71" height="71" rx="2" fill="none" stroke="#FFFFFF" stroke-opacity=".6" stroke-width="1.3" stroke-dasharray="2.2 2.4"/><path d="M26 79Q28 61 50 59" fill="none" stroke="#FFFFFF" stroke-width="6" stroke-linecap="round" stroke-dasharray="0.1 9.5"/><path d="M74 79Q72 61 50 59" fill="none" stroke="#FFC83A" stroke-width="6" stroke-linecap="round" stroke-dasharray="0.1 9.5"/><circle cx="26" cy="79" r="6.5" fill="#FFFFFF"/><circle cx="74" cy="79" r="6.5" fill="#FFC83A"/><g transform="translate(50 32) scale(.8)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FFFFFF"/><circle r="6.5" fill="#FF5A47"/></g></svg></div><div style="position:absolute;left:0;right:0;top:500px;text-align:center"><span style="font-family:'Nunito',sans-serif;font-weight:900;font-size:42px;letter-spacing:-.02em;line-height:1"><span style="color:#FF5A47">Go</span><span style="color:#1E2A4A">Together</span></span></div><div style="position:absolute;left:0;right:0;top:556px;text-align:center;font-size:18px;font-weight:700;color:#6A7390">Tuần này mình đi đâu?</div><div class="ld" style="position:absolute;left:0;right:0;top:628px"><i></i><i></i><i></i></div><div style="position:absolute;left:0;right:0;top:748px;text-align:center;font-size:13px;font-weight:700;color:#6A7390">Phiên bản 1.0.0</div><div class="hi"></div><span class="pin" style="left:20px;top:96px">1</span><span class="pin" style="left:36px;top:226px">2</span><span class="pin" style="left:92px;top:244px">3</span><span class="pin" style="left:26px;top:506px">4</span><span class="pin" style="left:40px;top:556px">5</span><span class="pin" style="left:112px;top:620px">6</span><span class="pin" style="left:94px;top:746px">7</span></div>
```

## 6. Mô tả thành phần

> APP-01 không có ô nhập liệu. Mọi thành phần đều chỉ hiển thị, người dùng không sửa được.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nền màn hình | Màu nền | Có | Không | #FFF8EE (kem) | Phủ toàn màn hình (BR-09). |
| 2 | Họa tiết trang trí | Ảnh | Có | Không | Các hình nhỏ nhiều màu quanh logo | Chỉ để trang trí, không chứa chữ hay tên thành phố. Trình đọc màn hình bỏ qua. |
| 3 | Logo | Ảnh | Có | Không | Logo GoTogether | Ở giữa màn hình, phía trên tên app. Đóng gói sẵn trong app, hiển thị được khi không có mạng. |
| 4 | Tên app | Text | Có | Không | “GoTogether” | Ngay dưới logo. |
| 5 | Khẩu hiệu | Text | Có | Không | “Tuần này mình đi đâu?” | Ngay dưới tên app. |
| 6 | Chỉ báo đang tải | Hiệu ứng (3 chấm) | Có | Không | Hiện | Hiện nhẹ ngay cùng logo trong suốt thời gian APP-01 hiển thị (BR-03). |
| 7 | Số phiên bản | Text | Có | Không | “Phiên bản 1.0.0” | Lấy từ bản app đang cài. Nằm ở cuối màn hình. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Mở app | App đang tắt | Hiện APP-01 và chạy luồng chính. |
| AC-02 | Chạm vào màn hình | Luôn | Không có tác dụng; APP-01 không có thành phần bấm được. |
| AC-03 | Bấm nút Back (Android) | Luôn | Thoát app. |
| AC-04 | Đưa app xuống nền khi APP-01 đang hiện | Bất kỳ | Khi người dùng mở lại, app chạy lại từ bước 2 (đọc dữ liệu trên máy) và tính lại thời gian tối thiểu 1 giây. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Kết nối mạng | APP-01 không kiểm tra mạng vì không gọi API (BR-13). | Không áp dụng ở APP-01. Lỗi mạng khi xác nhận phiên xử lý ở E1 của APP-07. |
| V-02 | Chế độ bảo trì | Cấu hình bảo trì đang tắt. | MSG-47-02 của APP-47, hiện sau khi đã sang màn hình tiếp theo (BR-11, BR-12) |
| V-03 | Phiên bản tối thiểu | Phiên bản đang cài lớn hơn hoặc bằng phiên bản tối thiểu của nền tảng đó. | MSG-47-03 của APP-47 (BR-11, BR-12) |
| V-04 | Phiên bản mới nhất | Phiên bản đang cài lớn hơn hoặc bằng phiên bản mới nhất. | MSG-47-04 của APP-47 (BR-11, BR-12) |
| V-05 | (đã chuyển sang APP-07) Phiên đăng nhập | Xem V-04 của APP-07. |  |
| V-06 | (đã chuyển sang APP-07) Trạng thái tài khoản | Xem V-05 của APP-07. |  |
| V-07 | (đã bỏ) Thời gian phản hồi | APP-01 không gọi máy chủ nên không còn thời gian chờ 5 giây ở Splash (QĐ-71). |  |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-01-01 | (đã chuyển) | Dùng MSG-47-01 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |
| MSG-01-02 | (đã chuyển) | Chuyển sang MSG-47-03 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |
| MSG-01-03 | (đã chuyển) | Chuyển sang MSG-47-04 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |
| MSG-01-04 | Thông báo | Toast trên APP-03, tự ẩn sau 3 giây. Kích hoạt khi API đầu tiên ở APP-07 / màn hình đích (qua `AuthInterceptor`) nhận 401 phiên hết hạn và đẩy về APP-03 (E4 của APP-07). APP-01 không hiện thông báo này. |  | Phiên đăng nhập đã hết hạn. Bạn đăng nhập lại nhé. |  |
| MSG-01-05 | Lỗi | Popup trên APP-03. Kích hoạt khi API đầu tiên ở APP-07 / màn hình đích (qua `AuthInterceptor`) nhận 403 `LOCKED` và đẩy về APP-03 (E5 của APP-07); cũng dùng ở APP-03, 04, 48. | Tài khoản đã bị khóa | Tài khoản của bạn đã bị khóa do vi phạm quy định của GoTogether. Nếu bạn cho rằng đây là nhầm lẫn, liên hệ hotro@gotogether.vn hoặc fanpage GoTogether để được hỗ trợ. | Đã hiểu |
| MSG-01-06 | (đã chuyển) | Chuyển sang MSG-47-02 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |
| MSG-01-07 | (đã chuyển) | Dùng MSG-47-01 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |
| MSG-01-08 | (đã chuyển) | Chuyển sang MSG-47-05 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Máy chưa có phiên, `hasSeenOnboarding` = false, đang tắt mạng | Mở app | Sau 1–1,2 giây chuyển sang APP-02; không có lệnh gọi mạng nào khi APP-01 đang hiện; không hiện thông báo lỗi mạng |
| AT-02 | Máy có token phiên (kể cả token đã hết hạn ở máy chủ), không có link đang chờ | Mở app | APP-01 không gọi API nào, chuyển sang APP-07 sau tối thiểu 1 giây; việc phát hiện phiên hết hạn xảy ra ở APP-07 (AT-01 của APP-07) |
| AT-03 | Máy có token phiên, app được mở từ link mời nhóm | Mở app | Chuyển thẳng sang APP-14 của nhóm trong link sau tối thiểu 1 giây |
| AT-04 | Máy chưa có phiên, đã xem giới thiệu, có link mời nhóm | Mở app | Chuyển sang APP-03; link được giữ và mở sau khi đăng nhập, tạo hồ sơ xong |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Lưu trên điện thoại (APP-01 chỉ đọc) | Token phiên đăng nhập (`TokenStorage`), cờ “đã xem giới thiệu” (`hasSeenOnboarding`), link đang chờ mở (`pendingDeepLink`). Thuộc danh sách thống nhất ở NFR-02 (QĐ-15). Không lưu dữ liệu nghiệp vụ. |
| Máy chủ | APP-01 không gọi máy chủ (BR-13). Cấu hình `/public/app-config` gọi ngầm sau khi rời APP-01 (BR-11); xác nhận phiên ở APP-07 (BR-14 của APP-07). |

## 12. Yêu cầu phi chức năng riêng

- Từ lúc bấm biểu tượng app tới lúc thấy APP-01 không quá 1 giây. App dùng màn hình khởi động gốc của iOS/Android với cùng nền và logo để không bị nháy màn trắng.
- Đọc 3 giá trị trên máy (bước 2) xong trong thời gian `minDisplayMs`; người dùng mở app luôn rời APP-01 trong khoảng 1–1,2 giây, không phụ thuộc mạng.
- Toàn bộ nội dung hiển thị của APP-01 đóng gói sẵn trong app, hiển thị được khi không có mạng.
- Trình đọc màn hình đọc: “GoTogether. Tuần này mình đi đâu?”, rồi “Đang tải”.

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| app_open | Mỗi lần app khởi động mới | Nguồn mở: biểu tượng, thông báo, link |
| splash_route | Khi APP-01 chuyển màn hình | Màn hình đích, dòng điều hướng (1–4), thời gian ở APP-01 (ms) |
| splash_error | (đã chuyển sang APP-07) Không ghi ở APP-01 vì APP-01 không còn thông báo. Thay bằng session_check_error ở APP-07 / màn hình đích. |  |

## 14. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Khẩu hiệu dùng câu “Tuần này mình đi đâu?” lấy từ ý tưởng ban đầu. Cần xác nhận khi có bộ nhận diện thương hiệu.

## 15. Lịch sử thay đổi (Change Request)

Mẫu CR theo QĐ-64; mã đổi theo QĐ-07 (giữ mã cũ, mã chuyển ghi “(đã chuyển)”, mã bỏ ghi “(đã bỏ)”, không dùng lại mã đã bỏ).

### CR-01 – Màn hình chờ theo hướng Local-first, không gọi API trên Splash

| Mục | Nội dung |
| --- | --- |
| Mã CR | CR-01 |
| Ngày | 02/12/2026 |
| Người yêu cầu | TrangDTT59 (BA / PO) |
| Lý do | Mở app nhanh, ổn định, không phụ thuộc mạng ở màn chờ. Gom việc kiểm tra phiên về một chỗ (APP-07 / màn hình đích, AuthInterceptor). |
| Quyết định | QĐ-71 |
| Màn hình bị ảnh hưởng | APP-01, APP-07, APP-03, APP-05, ADM-26; Quy tắc chung (mục 7, 8, 10, Lịch sử phiên bản) |
| Ảnh hưởng prototype, video | Prototype: không đổi (wireframe splash đã có 3 chấm); luồng 1 ghi “Tự chuyển sau tối thiểu 1 giây (không gọi API)”. Video: không đổi. |
| Rủi ro chấp nhận | Người dùng có phiên đã hết hạn hoặc bị khóa thấy APP-07 (khung chờ) một thoáng rồi mới về APP-03. |
| Người duyệt (PO) | TrangDTT59 – đã duyệt 02/12/2026 |

| Mã | Thay đổi | Nội dung |
| --- | --- | --- |
| Mô tả nghiệp vụ, Luồng chính | Sửa | Chỉ hiển thị thương hiệu tối thiểu 1 giây, đọc TokenStorage, hasSeenOnboarding, pendingDeepLink; không gọi API; gọi ngầm /public/app-config sau khi rời màn hình. |
| A1 | Sửa | Có phiên và có link đang chờ: mở thẳng màn hình đích; màn hình đích kiểm tra phiên giống APP-07. |
| E1 | Giữ nguyên | APP-01 không cần mạng. |
| E2, E3, E4, E5 | Chuyển (đã chuyển sang APP-07) | → E4, E5, E2, E1 của APP-07. |
| E6 | Thêm | Không đọc được dữ liệu trên máy → coi như chưa có phiên, không báo lỗi. |
| BR-02 | Sửa | Chỉ giữ thời gian hiển thị tối thiểu 1 giây (minDisplayMs), cố định trong bản app; bỏ chờ xác nhận phiên tối đa 5 giây. |
| BR-03 | Sửa | Chỉ báo 3 chấm hiện nhẹ ngay cùng logo, bỏ điều kiện “quá 1,5 giây”. |
| BR-05, Bảng điều hướng | Sửa | Còn 4 dòng điều kiện cục bộ; LOCKED, PENDING_DELETION, consentRequired, profileCompleted, lỗi mạng / 5xx chuyển sang APP-07 (BR-14). |
| BR-07, BR-09 | Sửa nhẹ | BR-07 ghi rõ APP-07 kiểm tra khi mở app; BR-09 ghi mã màu nền #FFF8EE. |
| BR-10 | Chuyển (đã chuyển sang APP-07) | → BR-15 của APP-07. |
| BR-11, BR-12 | Sửa | BR-11 ghi rõ /public/app-config; BR-12: APP-01 không hiện thông báo nào. |
| BR-13 | Thêm | APP-01 không gọi bất kỳ API nào, kể cả khi đã có phiên. |
| V-01 | Sửa nhẹ | Không còn kiểm tra mạng ở APP-01; bỏ trỏ sang BR-10 (đã chuyển). |
| V-05, V-06 | Chuyển (đã chuyển sang APP-07) | → V-04, V-05 của APP-07. |
| V-07 | Bỏ (đã bỏ) | Không còn thời gian chờ 5 giây ở Splash. |
| MSG-01-04, MSG-01-05 | Sửa ghi chú | Giữ mã và nội dung; nơi kích hoạt là API đầu tiên ở APP-07 / AuthInterceptor, hiện trên APP-03. |
| Mô tả thành phần STT 1, 6 | Sửa | Nền #FFF8EE; chỉ báo 3 chấm luôn hiện. |
| AC-04 | Sửa nhẹ | Chạy lại từ bước đọc dữ liệu trên máy. |
| AT-01 tới AT-04 | Thêm | Tiêu chí nghiệm thu cho Local-first. |
| Sự kiện splash_error | Chuyển (đã chuyển sang APP-07) | Thay bằng session_check_error ở APP-07; app_open, splash_route giữ nguyên. |
| Đồng bộ màn hình khác | Ghi nhận | APP-07 thêm A7–A9, E4, E5, BR-14, BR-15, V-04–V-07, AT-01–07, session_check_error; sửa E1, E2. APP-03 sửa A5, A10, ghi chú MSG-01-05. APP-05 sửa màn hình trước, kích hoạt, A3. ADM-26 sửa màn hình liên quan, luồng chính bước 3. Quy tắc chung thêm QĐ-71, sửa mục 7, 8. |

## 16. Màn hình liên quan

- APP-02 – Giới thiệu cách chơi (file `APP-02.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-47 – Trạng thái hệ thống (file `APP-47.md`)

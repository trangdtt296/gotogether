# APP-01 – Màn hình chờ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bắt đầu và tài khoản
- **Màn hình làm gì:** Hiện logo khi mở app, đọc phiên đăng nhập và chuyển tới đúng màn hình.
- **Thành phần chính:** Logo, tên app, khẩu hiệu, số phiên bản.
- **Ghi chú từ danh sách màn hình:** Không kiểm tra hay chặn mất mạng tại màn chờ. Cấu hình hệ thống (bảo trì, phiên bản) gọi ngầm sau khi đã sang màn hình kế tiếp. Có phiên mà xác nhận phiên thất bại thì vẫn vào Trang chủ kèm banner MSG-47-01.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-004, GT-007, GT-066) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, BR-11, BR-12, V-01, V-02, V-03, V-04, V-05, V-06, V-07.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-10, V-01, V-05, V-07.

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
| Màn hình tiếp theo | APP-02 Giới thiệu cách chơi, APP-03 Đăng nhập, APP-05 Tạo hồ sơ, APP-07 Trang chủ, hoặc màn hình đích của link |
| Màn hình liên quan | APP-47 Trạng thái hệ thống, ADM-22 Tham số hệ thống (bảo trì, phiên bản app) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-01 là màn hình đầu tiên mỗi khi người dùng khởi động app. Trong lúc hiển thị logo và tên app, app chỉ đọc phiên đăng nhập trên máy và (nếu có phiên) xác nhận phiên, trạng thái hồ sơ với máy chủ, rồi tự chuyển người dùng tới đúng màn hình. APP-01 không kiểm tra hay chặn mất mạng; cấu hình hệ thống (bảo trì, phiên bản app) được gọi ngầm sau khi đã sang màn hình kế tiếp (BR-11).

Người dùng không cần thao tác gì trên màn hình này. Mọi thông báo (mất mạng MSG-47-01, cần cập nhật MSG-47-03/04, tài khoản bị khóa MSG-01-05…) đều hiện ở màn hình kế tiếp, không hiện trên APP-01 (BR-12).

**Điều kiện trước**

- App đã được cài trên điện thoại.

**Sự kiện kích hoạt**

- Người dùng bấm biểu tượng app khi app đang tắt.
- Người dùng bấm một thông báo đẩy khi app đang tắt.
- Người dùng mở link mời nhóm hoặc link chia sẻ của GoTogether khi app đang tắt.

**Kết quả sau khi hoàn thành**

- Người dùng ở đúng màn hình theo Bảng điều hướng (BR-05).
- App ghi nhận một lần mở app (sự kiện app_open).

## 3. Luồng xử lý

### Luồng chính

1. Người dùng mở app. App hiển thị APP-01 ngay lập tức với nền, logo, tên app, khẩu hiệu và số phiên bản.
2. App đọc phiên đăng nhập lưu trên máy.
3. Nếu có phiên đăng nhập: app gửi phiên lên máy chủ để xác nhận còn hiệu lực và lấy trạng thái tài khoản, trạng thái hồ sơ (V-05, V-06). App không kiểm tra trạng thái mạng trước, cứ gọi rồi xử lý theo kết quả.
4. Nếu lần gọi ở bước 3 thất bại vì lỗi mạng hoặc quá 5 giây không phản hồi: app vẫn đi tiếp theo Bảng điều hướng; APP-47 hiện banner MSG-47-01 trên màn hình đích (BR-10).
5. App xác định màn hình tiếp theo theo Bảng điều hướng (BR-05).
6. App chờ đủ thời gian hiển thị tối thiểu 1 giây (BR-02), rồi chuyển sang màn hình tiếp theo với hiệu ứng mờ dần 200 ms.
7. Sau khi đã sang màn hình tiếp theo, app gọi máy chủ lấy cấu hình (chế độ bảo trì, phiên bản tối thiểu bắt buộc, phiên bản mới nhất) ở chế độ nền và xử lý theo BR-11. APP-01 không chờ lần gọi này.

### Luồng thay thế – A1. Mở app từ link hoặc thông báo đẩy

1. Ở bước 5, nếu người dùng đã đăng nhập và hồ sơ hoàn tất, app mở thẳng màn hình đích của link (ví dụ APP-14 Tham gia nhóm, APP-09 Chi tiết nhiệm vụ).
2. Nếu người dùng chưa đăng nhập hoặc chưa hoàn tất hồ sơ, app lưu link lại, đi tiếp theo Bảng điều hướng, và mở link ngay sau khi người dùng đăng nhập, tạo hồ sơ xong.
3. Nếu link không còn hợp lệ (nhóm đã giải tán, nhiệm vụ đã hết hạn), màn hình đích tự xử lý và báo lỗi theo SRS của màn hình đó.

### Luồng ngoại lệ – E1. Không có mạng và chưa đăng nhập

1. Không có phiên đăng nhập nên APP-01 không gọi máy chủ, do đó không hiện thông báo lỗi mạng.
2. App đi tiếp theo Bảng điều hướng tới APP-02 hoặc APP-03.
3. Người dùng bấm nút đăng nhập ở APP-03 mới thấy báo lỗi mạng của APP-03.

### Luồng ngoại lệ – E2. Phiên đăng nhập hết hạn hoặc không hợp lệ

1. Ở bước 3, app xóa phiên đăng nhập trên máy.
2. App chuyển tới APP-03 và hiện toast MSG-01-04.

### Luồng ngoại lệ – E3. Tài khoản bị khóa

1. Ở bước 3, app xóa phiên đăng nhập trên máy và chuyển tới APP-03.
2. MSG-01-05 kèm kênh liên hệ hỗ trợ (M1-12) hiện trên APP-03, không hiện ở APP-01.
3. Người dùng bấm “Đã hiểu”: đóng thông báo, ở lại APP-03.

### Luồng ngoại lệ – E4. Máy chủ lỗi hoặc không phản hồi khi xác nhận phiên

1. Ở bước 3, máy chủ trả lỗi hoặc quá 5 giây không phản hồi: app vẫn chuyển sang APP-07 (BR-10).
2. APP-07 hiện banner MSG-47-08 (máy chủ lỗi) của APP-47; phía dưới là trang chủ với danh sách rỗng vì chưa tải được dữ liệu. Lỗi mạng thì xem E5 (MSG-47-01).

### Luồng ngoại lệ – E5. Gọi xác nhận phiên thất bại vì lỗi mạng

1. Ở bước 3, lệnh gọi thất bại vì lỗi mạng. App vẫn đi tiếp theo Bảng điều hướng, không dừng ở APP-01.
2. APP-07 hiện banner MSG-47-01 của APP-47. Phía dưới trang chủ hiện danh sách rỗng, không có nội dung cũ vì app không lưu dữ liệu trên máy (QĐ-15).

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | APP-01 chỉ hiện khi app khởi động mới. Khi người dùng mở lại app đang chạy nền, app hiện tiếp màn hình đang dở, không hiện APP-01. |
| BR-02 | APP-01 hiển thị tối thiểu 1 giây để người dùng nhận diện thương hiệu. Lần gọi xác nhận phiên chờ tối đa 5 giây, quá thời gian thì đi tiếp và để màn hình đích xử lý lỗi. Hai giá trị này admin chỉnh được trong ADM-22. |
| BR-03 | Chỉ báo đang tải chỉ hiện khi việc kiểm tra kéo dài quá 1,5 giây, để tránh nhấp nháy khi mạng nhanh. |
| BR-04 | So sánh phiên bản theo từng phần số: chính.phụ.vá. Ví dụ 1.2.0 nhỏ hơn 1.10.0. Mỗi nền tảng (iOS, Android) có cấu hình phiên bản riêng. |
| BR-05 | Bảng điều hướng: app xét lần lượt từ trên xuống, gặp điều kiện đúng đầu tiên thì chuyển tới màn hình tương ứng (xem bảng ngay dưới). |
| BR-06 | Cờ “đã xem giới thiệu” lưu trên điện thoại. Gỡ app rồi cài lại thì cờ mất, người dùng chưa đăng nhập sẽ thấy lại APP-02. |
| BR-07 | Hồ sơ hoàn tất khi đã có đủ 4 trường bắt buộc của APP-05: tên hiển thị, ngày sinh, giới tính, thành phố chính. Ảnh đại diện không bắt buộc. |
| BR-08 | Sau khi chuyển khỏi APP-01, người dùng không quay lại APP-01 được bằng nút Back (Android) hay cử chỉ vuốt lùi (iOS). |
| BR-09 | APP-01 luôn dùng nền kem sáng và màu thương hiệu, không đổi theo giao diện sáng hay tối của điện thoại. |
| BR-10 | Lệnh gọi xác nhận phiên thất bại vì lỗi mạng hoặc máy chủ không phản hồi, mà máy có phiên đăng nhập đã lưu: app vẫn vào APP-07, kèm banner MSG-47-01 (lỗi mạng) hoặc MSG-47-08 (máy chủ lỗi, quá 5 giây) của APP-47; trang chủ phía dưới hiện danh sách rỗng. App không lưu dữ liệu nghiệp vụ trên máy nên không có chế độ xem ngoại tuyến (QĐ-15). |
| BR-11 | Cấu hình hệ thống được gọi ở chế độ nền sau khi đã sang màn hình tiếp theo, không chặn APP-01. Việc xử lý kết quả (bảo trì, bắt buộc cập nhật, gợi ý cập nhật) thuộc APP-47 Trạng thái hệ thống; APP-01 chỉ chịu trách nhiệm gọi, không tự hiện thông báo nào trong nhóm này. |
| BR-12 | APP-01 không hiện banner hay hộp thoại nào của APP-47. Mọi trạng thái hệ thống đều hiện sau khi app đã sang màn hình tiếp theo, kể cả khi lệnh gọi xác nhận phiên thất bại. Mục đích là người dùng luôn thấy app đi tiếp chứ không bị chặn ngay ở màn hình chờ. |

### Bảng điều hướng

| Thứ tự | Điều kiện | Chuyển tới |
| --- | --- | --- |
| 1 | Đã đăng nhập, tài khoản bị khóa | APP-03 Đăng nhập, kèm MSG-01-05 |
| 2 | Chưa đăng nhập (hoặc phiên hết hạn) và chưa xem giới thiệu | APP-02 Giới thiệu cách chơi |
| 3 | Chưa đăng nhập (hoặc phiên hết hạn, hoặc tài khoản đang chờ xóa) và đã xem giới thiệu | APP-03 Đăng nhập (tài khoản chờ xóa: phiên bị hủy, đăng nhập lại sẽ được hỏi khôi phục theo A8 của APP-03) |
| 4 | Đã đăng nhập, gọi xác nhận phiên thất bại | APP-07 Trang chủ, kèm banner MSG-47-01 hoặc MSG-47-08 (BR-10). Xét trước dòng 5 vì khi gọi thất bại app chưa biết trạng thái hồ sơ (GT-066). |
| 5 | Đã đăng nhập, điều khoản có phiên bản mới chưa đồng ý | Bảng đồng ý điều khoản A10 của APP-03 (MSG-03-13) hiện trên màn hình đích; chưa đồng ý thì không dùng tiếp được (BR-10 của APP-03) |
| 6 | Đã đăng nhập, hồ sơ chưa hoàn tất | APP-05 Tạo hồ sơ |
| 7 | Đã đăng nhập, hồ sơ hoàn tất, có link đang chờ mở | Màn hình đích của link |
| 8 | Đã đăng nhập, hồ sơ hoàn tất | APP-07 Trang chủ |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: Bình thường (`splash`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><svg style="position:absolute;left:0;top:200px" width="375" height="260" viewBox="0 0 375 260" aria-hidden="true"><circle cx="70" cy="40" r="11" fill="#2ED3A0"/><path d="M316 36l5 10 11 1.6-8 7.8 1.9 11L316 61l-9.9 5.4 1.9-11-8-7.8 11-1.6z" fill="#FFC83A"/><path d="M40 196q10-12 20 0t20 0" fill="none" stroke="#4CB8FF" stroke-width="5" stroke-linecap="round"/><circle cx="318" cy="200" r="10" fill="none" stroke="#FF5A47" stroke-width="5"/><circle cx="96" cy="118" r="4" fill="#FF5A47"/><circle cx="290" cy="128" r="4.5" fill="#4CB8FF"/><circle cx="272" cy="236" r="3.5" fill="#1E2A4A" fill-opacity=".5"/></svg><div style="position:absolute;left:107px;top:250px;transform:rotate(-6deg);line-height:0"><svg width="160" height="160" viewBox="0 0 100 100" role="img" aria-label="Logo GoTogether"><defs><mask id="gt3m"><rect width="100" height="100" fill="#fff"/><g fill="#000"><circle cx="6" cy="6" r="3.4"/><circle cx="6" cy="94" r="3.4"/><circle cx="6" cy="6" r="3.4"/><circle cx="94" cy="6" r="3.4"/><circle cx="14" cy="6" r="3.4"/><circle cx="14" cy="94" r="3.4"/><circle cx="6" cy="14" r="3.4"/><circle cx="94" cy="14" r="3.4"/><circle cx="22" cy="6" r="3.4"/><circle cx="22" cy="94" r="3.4"/><circle cx="6" cy="22" r="3.4"/><circle cx="94" cy="22" r="3.4"/><circle cx="30" cy="6" r="3.4"/><circle cx="30" cy="94" r="3.4"/><circle cx="6" cy="30" r="3.4"/><circle cx="94" cy="30" r="3.4"/><circle cx="38" cy="6" r="3.4"/><circle cx="38" cy="94" r="3.4"/><circle cx="6" cy="38" r="3.4"/><circle cx="94" cy="38" r="3.4"/><circle cx="46" cy="6" r="3.4"/><circle cx="46" cy="94" r="3.4"/><circle cx="6" cy="46" r="3.4"/><circle cx="94" cy="46" r="3.4"/><circle cx="54" cy="6" r="3.4"/><circle cx="54" cy="94" r="3.4"/><circle cx="6" cy="54" r="3.4"/><circle cx="94" cy="54" r="3.4"/><circle cx="62" cy="6" r="3.4"/><circle cx="62" cy="94" r="3.4"/><circle cx="6" cy="62" r="3.4"/><circle cx="94" cy="62" r="3.4"/><circle cx="70" cy="6" r="3.4"/><circle cx="70" cy="94" r="3.4"/><circle cx="6" cy="70" r="3.4"/><circle cx="94" cy="70" r="3.4"/><circle cx="78" cy="6" r="3.4"/><circle cx="78" cy="94" r="3.4"/><circle cx="6" cy="78" r="3.4"/><circle cx="94" cy="78" r="3.4"/><circle cx="86" cy="6" r="3.4"/><circle cx="86" cy="94" r="3.4"/><circle cx="6" cy="86" r="3.4"/><circle cx="94" cy="86" r="3.4"/><circle cx="94" cy="6" r="3.4"/><circle cx="94" cy="94" r="3.4"/><circle cx="6" cy="94" r="3.4"/><circle cx="94" cy="94" r="3.4"/></g></mask></defs><rect x="6" y="6" width="88" height="88" rx="2" fill="#FF5A47" mask="url(#gt3m)"/><rect x="14.5" y="14.5" width="71" height="71" rx="2" fill="none" stroke="#FFFFFF" stroke-opacity=".6" stroke-width="1.3" stroke-dasharray="2.2 2.4"/><path d="M26 79Q28 61 50 59" fill="none" stroke="#FFFFFF" stroke-width="6" stroke-linecap="round" stroke-dasharray="0.1 9.5"/><path d="M74 79Q72 61 50 59" fill="none" stroke="#FFC83A" stroke-width="6" stroke-linecap="round" stroke-dasharray="0.1 9.5"/><circle cx="26" cy="79" r="6.5" fill="#FFFFFF"/><circle cx="74" cy="79" r="6.5" fill="#FFC83A"/><g transform="translate(50 32) scale(.8)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FFFFFF"/><circle r="6.5" fill="#FF5A47"/></g></svg></div><div style="position:absolute;left:0;right:0;top:500px;text-align:center"><span style="font-family:'Nunito',sans-serif;font-weight:900;font-size:42px;letter-spacing:-.02em;line-height:1"><span style="color:#FF5A47">Go</span><span style="color:#1E2A4A">Together</span></span></div><div style="position:absolute;left:0;right:0;top:556px;text-align:center;font-size:18px;font-weight:700;color:#6A7390">Tuần này mình đi đâu?</div><div class="ld" style="position:absolute;left:0;right:0;top:628px"><i></i><i></i><i></i></div><div style="position:absolute;left:0;right:0;top:748px;text-align:center;font-size:13px;font-weight:700;color:#6A7390">Phiên bản 1.0.0</div><div class="hi"></div><span class="pin" style="left:20px;top:96px">1</span><span class="pin" style="left:36px;top:226px">2</span><span class="pin" style="left:92px;top:244px">3</span><span class="pin" style="left:26px;top:506px">4</span><span class="pin" style="left:40px;top:556px">5</span><span class="pin" style="left:112px;top:620px">6</span><span class="pin" style="left:94px;top:746px">7</span></div>
```

## 6. Mô tả thành phần

> APP-01 không có ô nhập liệu. Mọi thành phần đều chỉ hiển thị, người dùng không sửa được.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nền màn hình | Màu nền | Có | Không | Màu nền thương hiệu | Phủ toàn màn hình. |
| 2 | Họa tiết trang trí | Ảnh | Có | Không | Các hình nhỏ nhiều màu quanh logo | Chỉ để trang trí, không chứa chữ hay tên thành phố. Trình đọc màn hình bỏ qua. |
| 3 | Logo | Ảnh | Có | Không | Logo GoTogether | Ở giữa màn hình, phía trên tên app. Đóng gói sẵn trong app, hiển thị được khi không có mạng. |
| 4 | Tên app | Text | Có | Không | “GoTogether” | Ngay dưới logo. |
| 5 | Khẩu hiệu | Text | Có | Không | “Tuần này mình đi đâu?” | Ngay dưới tên app. |
| 6 | Chỉ báo đang tải | Hiệu ứng (3 chấm) | Không | Không | Ẩn | Chỉ hiện khi kiểm tra quá 1,5 giây (BR-03); ẩn khi đang có thông báo. |
| 7 | Số phiên bản | Text | Có | Không | “Phiên bản 1.0.0” | Lấy từ bản app đang cài. Nằm ở cuối màn hình. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Mở app | App đang tắt | Hiện APP-01 và chạy luồng chính. |
| AC-02 | Chạm vào màn hình | Luôn | Không có tác dụng; APP-01 không có thành phần bấm được. |
| AC-03 | Bấm nút Back (Android) | Luôn | Thoát app. |
| AC-04 | Đưa app xuống nền khi đang kiểm tra | Bất kỳ | Khi người dùng mở lại, app chạy lại các bước kiểm tra từ bước 2. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Kết nối mạng | Điện thoại có Wi-Fi hoặc dữ liệu di động và gọi được máy chủ. | Chưa đăng nhập: đi tiếp tới APP-02 hoặc APP-03, không báo lỗi (E1). Đã đăng nhập: đi tiếp tới APP-07 kèm banner MSG-47-01 (BR-10). |
| V-02 | Chế độ bảo trì | Cấu hình bảo trì đang tắt. | MSG-47-02 của APP-47, hiện sau khi đã sang màn hình tiếp theo (BR-11, BR-12) |
| V-03 | Phiên bản tối thiểu | Phiên bản đang cài lớn hơn hoặc bằng phiên bản tối thiểu của nền tảng đó. | MSG-47-03 của APP-47 (BR-11, BR-12) |
| V-04 | Phiên bản mới nhất | Phiên bản đang cài lớn hơn hoặc bằng phiên bản mới nhất. | MSG-47-04 của APP-47 (BR-11, BR-12) |
| V-05 | Phiên đăng nhập | Có phiên đăng nhập lưu trên máy và máy chủ xác nhận còn hiệu lực. | MSG-01-04 (chỉ khi đã có phiên nhưng hết hạn); chưa có phiên thì đi theo BR-05, không báo lỗi. |
| V-06 | Trạng thái tài khoản | Tài khoản đang hoạt động, không bị khóa. | MSG-01-05 |
| V-07 | Thời gian phản hồi | Máy chủ phản hồi lần xác nhận phiên trong tối đa 5 giây. | Đi tiếp theo BR-10; màn hình đích hiện banner MSG-47-01. |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-01-01 | (đã chuyển) | Dùng MSG-47-01 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |
| MSG-01-02 | (đã chuyển) | Chuyển sang MSG-47-03 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |
| MSG-01-03 | (đã chuyển) | Chuyển sang MSG-47-04 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |
| MSG-01-04 | Thông báo | Toast trên APP-03, tự ẩn sau 3 giây |  | Phiên đăng nhập đã hết hạn. Bạn đăng nhập lại nhé. |  |
| MSG-01-05 | Lỗi | Popup trên APP-03 | Tài khoản đã bị khóa | Tài khoản của bạn đã bị khóa do vi phạm quy định của GoTogether. Nếu bạn cho rằng đây là nhầm lẫn, liên hệ hotro@gotogether.vn hoặc fanpage GoTogether để được hỗ trợ. | Đã hiểu |
| MSG-01-06 | (đã chuyển) | Chuyển sang MSG-47-02 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |
| MSG-01-07 | (đã chuyển) | Dùng MSG-47-01 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |
| MSG-01-08 | (đã chuyển) | Chuyển sang MSG-47-05 của APP-47 |  | Xem APP-47 Trạng thái hệ thống. |  |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ (cấu hình, admin chỉnh ở ADM-22) | Chế độ bảo trì (bật/tắt), giờ kết thúc bảo trì, phiên bản tối thiểu và phiên bản mới nhất cho iOS, Android, thời gian hiển thị tối thiểu, thời gian chờ tối đa. |
| Máy chủ (tài khoản) | Phiên đăng nhập còn hiệu lực hay không, trạng thái tài khoản (hoạt động / bị khóa), hồ sơ đã hoàn tất hay chưa. |
| Lưu trên điện thoại | Theo danh sách thống nhất ở NFR-02 (QĐ-15): phiên đăng nhập, cờ “đã xem giới thiệu”, thành phố đang xem, nhóm đang chọn, link đang chờ mở, mốc ẩn banner gợi ý cập nhật. Không lưu dữ liệu nghiệp vụ (QĐ-15). |

## 11. Yêu cầu phi chức năng riêng

- Từ lúc bấm biểu tượng app tới lúc thấy APP-01 không quá 1 giây. App dùng màn hình khởi động gốc của iOS/Android với cùng nền và logo để không bị nháy màn trắng.
- Toàn bộ nội dung hiển thị của APP-01 đóng gói sẵn trong app, hiển thị được khi không có mạng.
- Trình đọc màn hình đọc: “GoTogether. Tuần này mình đi đâu?”, rồi “Đang tải” khi chỉ báo đang tải hiện.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| app_open | Mỗi lần app khởi động mới | Nguồn mở: biểu tượng, thông báo, link |
| splash_route | Khi APP-01 chuyển màn hình | Màn hình đích, thời gian ở APP-01 (ms) |
| splash_error | Khi APP-01 chuyển sang màn hình đích kèm thông báo | Mã thông báo (MSG-01-04, MSG-01-05, MSG-47-01) |

## 13. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Khẩu hiệu dùng câu “Tuần này mình đi đâu?” lấy từ ý tưởng ban đầu. Cần xác nhận khi có bộ nhận diện thương hiệu.

## 14. Màn hình liên quan

- APP-02 – Giới thiệu cách chơi (file `APP-02.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-05 – Tạo hồ sơ (file `APP-05.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-47 – Trạng thái hệ thống (file `APP-47.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)

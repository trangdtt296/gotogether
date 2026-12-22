# APP-49 – Đăng ký – Bước 1: Xác thực email

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bắt đầu và tài khoản
- **Màn hình làm gì:** Bắt đầu tạo tài khoản bằng email: nhận mã OTP xác nhận email.
- **Thành phần chính:** Ô Email, 2 ô tích đồng ý (Điều khoản và quyền riêng tư; Dữ liệu nhạy cảm: vị trí GPS, ảnh khuôn mặt), nút Gửi mã xác nhận, liên kết Đăng nhập.
- **Ghi chú từ danh sách màn hình:** Xác thực email trước, tạo tài khoản sau (QĐ-42): không còn trạng thái “Chưa kích hoạt”. Nhận mọi email hợp lệ, chuẩn hóa Gmail khi kiểm tra trùng (QĐ-43, QĐ-44). 2 ô tích bắt buộc, không chọn sẵn (QĐ-45). Email vừa xóa tài khoản chưa đủ 30 ngày thì không đăng ký mới được.
- **Phiên bản SRS:** 1.2 · Viết lại theo review SRS v1.1 (QĐ-42: xác thực email trước) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, BR-11, BR-12, V-01, V-02, V-03, V-04, V-05, V-06, V-07, V-08, V-09, V-10, V-11, V-12, V-13.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-03, BR-10, V-06, V-09, V-10, V-13.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-49 |
| Tên màn hình | Đăng ký tài khoản – Bước 1: Xác thực email |
| Phân hệ | Bắt đầu và tài khoản |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng chưa có tài khoản, chưa đăng nhập |
| Màn hình trước | APP-03 Đăng nhập (bấm “Đăng ký ngay”), APP-04 (bấm quay lại hoặc “Đổi email” ở luồng 1), APP-52 (popup MSG-52-09 phiên đăng ký hết hạn) |
| Màn hình tiếp theo | APP-04 Nhập mã OTP (luồng 1: xác thực email đăng ký) → APP-52 Tạo tên đăng nhập và mật khẩu; APP-03 Đăng nhập (bấm “Đăng nhập”, hoặc từ popup MSG-49-06); APP-48 Quên mật khẩu (từ popup MSG-49-06) |
| Màn hình liên quan | APP-52 Tạo tên đăng nhập và mật khẩu, ADM-22 Tham số hệ thống (giới hạn gửi mã), ADM-24 Trang web yêu cầu xóa tài khoản |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-49 là bước 1 trong 2 bước đăng ký bằng email (QĐ-42): người dùng nhập Email, tích chọn đồng ý Điều khoản sử dụng và Chính sách dữ liệu nhạy cảm, bấm “Gửi mã xác nhận”. Hệ thống gửi mã OTP 6 số tới email và chuyển sang APP-04 (luồng 1). Nhập đúng mã thì người dùng sang APP-52 để tạo Tên đăng nhập và Mật khẩu (bước 2).

Tài khoản chỉ được tạo khi người dùng hoàn tất APP-52, nên hệ thống không còn trạng thái “Chưa kích hoạt”, không còn bản đăng ký chờ 24 giờ và không còn đăng ký đè (bỏ A3, BR-07, BR-08 cũ). Ở APP-49 máy chủ chỉ lưu một phiên xác thực email tạm (mã OTP), không lưu tên đăng nhập hay mật khẩu.

Nhận mọi địa chỉ email hợp lệ, không chỉ Gmail (QĐ-43). Người dùng cũng có thể đăng ký nhanh bằng Google hoặc Apple ngay ở APP-03.

**Điều kiện trước**

- Người dùng chưa đăng nhập.

**Sự kiện kích hoạt**

- Người dùng bấm “Đăng ký ngay” ở APP-03.
- Người dùng bấm quay lại hoặc “Đổi email” ở APP-04 (luồng 1).
- Người dùng bấm “Đăng ký lại” trong popup MSG-52-09 ở APP-52.

**Kết quả sau khi hoàn thành**

- Gửi mã thành công: máy chủ lưu phiên xác thực email (email chuẩn hóa, mã OTP đã mã hóa, phiên bản điều khoản người dùng vừa tích chọn); người dùng ở APP-04 luồng 1. Chưa có tài khoản nào được tạo.

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị ô Email trống, 2 ô tích đồng ý chưa được chọn (BR-09) và nút “Gửi mã xác nhận”.
2. Người dùng nhập email. Khi rời ô, app kiểm tra định dạng email (V-04).
3. Người dùng tích chọn 2 ô đồng ý: (1) Điều khoản sử dụng và Chính sách quyền riêng tư; (2) Chính sách dữ liệu nhạy cảm (vị trí GPS khi check-in, ảnh có khuôn mặt) (BR-09).
4. Người dùng bấm “Gửi mã xác nhận”. App kiểm tra lại V-01, V-04, V-12 trên máy; có lỗi thì báo ở đúng chỗ lỗi.
5. Hợp lệ: app gửi yêu cầu lên máy chủ. Máy chủ chuẩn hóa email (BR-03), kiểm tra email chưa thuộc tài khoản nào (V-06), không nằm trong thời gian chờ 30 ngày sau khi xóa tài khoản (V-13, BR-12), chưa vượt giới hạn gửi mã (V-09); tạo mã OTP mục đích “đăng ký” và gửi tới email.
6. App chuyển sang APP-04 ở luồng 1, mang theo email.

### Luồng thay thế – A1. Quay lại từ APP-04

1. Người dùng bấm quay lại hoặc “Đổi email” ở APP-04: app về APP-49, giữ email để sửa, giữ trạng thái 2 ô tích.
2. Người dùng bấm “Gửi mã xác nhận” lần nữa: máy chủ gửi mã mới (tính vào giới hạn BR-03 của APP-04); mã cũ của email cũ hết hiệu lực.

### Luồng thay thế – A2. Đã có tài khoản

1. Người dùng bấm “Đã có tài khoản? Đăng nhập”: app về APP-03. Nội dung đã nhập ở APP-49 không được giữ.

### Luồng thay thế – A3. (đã bỏ) Email thuộc một bản đăng ký chưa kích hoạt

1. Đã bỏ theo QĐ-42: không còn trạng thái “Chưa kích hoạt” nên không còn đăng ký đè.

### Luồng thay thế – A4. (đã chuyển) Chọn tên gợi ý

1. Chuyển sang A1 của APP-52.

### Luồng thay thế – A5. Đọc điều khoản

1. Người dùng bấm cụm gạch chân trong ô tích: app mở trang web công khai của phiên bản đang hiệu lực (ADM-26) bằng trình duyệt trong app (QĐ-73, sửa 04/12/2026). “Điều khoản sử dụng” và “Chính sách quyền riêng tư” mở cùng một văn bản (QĐ-45). Đóng lại thì về APP-49, giữ nguyên email và trạng thái ô tích.
2. Trang không tải được thì trình duyệt tự báo lỗi.

### Luồng ngoại lệ – E1. Ô Email trống

1. Bấm “Gửi mã xác nhận” khi ô trống: ô có viền đỏ và MSG-49-01 bên dưới.

### Luồng ngoại lệ – E2. (đã chuyển) Tên đăng nhập sai định dạng

1. Chuyển sang E2 của APP-52.

### Luồng ngoại lệ – E3. (đã chuyển) Tên đăng nhập đã có người dùng

1. Chuyển sang E3 của APP-52.

### Luồng ngoại lệ – E4. Email sai định dạng

1. Hiện MSG-49-04 dưới ô. MSG-49-05 (chỉ nhận Gmail) đã bỏ theo QĐ-43.

### Luồng ngoại lệ – E5. Email đã có tài khoản

1. Email (sau chuẩn hóa) đã thuộc một tài khoản: hiện popup MSG-49-06 với 2 nút “Quên mật khẩu?” (mở APP-48, điền sẵn email) và “Đăng nhập” (về APP-03, điền sẵn email).

### Luồng ngoại lệ – E6. (đã chuyển) Mật khẩu chưa đạt yêu cầu

1. Chuyển sang E4 của APP-52.

### Luồng ngoại lệ – E7. (đã chuyển) Xác nhận mật khẩu không khớp

1. Chuyển sang E5 của APP-52.

### Luồng ngoại lệ – E8. Vượt giới hạn gửi mã

1. Máy chủ báo email này đã vượt BR-03 của APP-04: hiện MSG-49-09 phía trên nút “Gửi mã xác nhận”, không chuyển màn hình.

### Luồng ngoại lệ – E9. Không gửi được email

1. Dịch vụ gửi email lỗi: hiện popup MSG-49-11, người dùng bấm “Thử lại”, hoặc “Đóng” để ở lại màn hình với nội dung đã nhập. Lần lỗi này không tính vào giới hạn gửi mã.

### Luồng ngoại lệ – E10. Mất mạng, máy chủ lỗi

1. Lỗi mạng: banner MSG-49-10 (dùng MSG-47-01); máy chủ lỗi: banner MSG-47-08. Giữ nguyên nội dung đã nhập.

### Luồng ngoại lệ – E11. Chưa tích đồng ý

1. Bấm “Gửi mã xác nhận” khi còn ô tích chưa chọn: ô tích đó có viền đỏ và MSG-49-12 bên dưới. App không gửi yêu cầu. Nếu máy chủ vẫn báo thiếu đồng ý dù 2 ô đã tích, app hiện banner MSG-47-08.

### Luồng ngoại lệ – E12. Email vừa xóa tài khoản chưa đủ 30 ngày

1. Email thuộc một tài khoản đã yêu cầu xóa trong 30 ngày gần nhất (BR-12): hiện popup MSG-49-13 với nút “Đăng nhập để khôi phục” (về APP-03, điền sẵn email, theo A8 của APP-03) và “Đã hiểu”.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Ô Email và 2 ô tích đồng ý đều bắt buộc. Mỗi email chỉ thuộc một tài khoản GoTogether. |
| BR-02 | (đã chuyển) Quy tắc Tên đăng nhập chuyển sang BR-02 của APP-52. |
| BR-03 | Email: nhận mọi địa chỉ email hợp lệ (QĐ-43), tối đa 100 ký tự (QĐ-73); app bỏ khoảng trắng đầu, cuối và đổi về chữ thường. Máy chủ chuẩn hóa email trước khi kiểm tra trùng và khi tra tài khoản (QĐ-44): với tên miền gmail.com và googlemail.com, bỏ mọi dấu chấm ở phần trước @, bỏ phần từ dấu + trở đi ở phần trước @, và coi googlemail.com là gmail.com. Ví dụ minh.anh+go@googlemail.com và minhanh@gmail.com là cùng một email. Email khác giữ nguyên, chỉ đổi chữ thường. Email hiển thị và email nhận mã là email người dùng đã nhập. |
| BR-04 | (đã chuyển) Quy tắc Mật khẩu chuyển sang BR-04 của APP-52. |
| BR-05 | (đã chuyển) Quy tắc Xác nhận mật khẩu chuyển sang BR-05 của APP-52. |
| BR-06 | (đã chuyển) Kiểm tra trùng tên đăng nhập chuyển sang BR-06 của APP-52. |
| BR-07 | (đã bỏ) Trạng thái “Chưa kích hoạt” đã bỏ theo QĐ-42: tài khoản chỉ được tạo khi người dùng hoàn tất APP-52, sau khi email đã được xác thực. |
| BR-08 | (đã bỏ) Không còn bản đăng ký chưa kích hoạt giữ 24 giờ (QĐ-42). Phiên xác thực email chỉ có hiệu lực theo thời hạn mã (BR-01 của APP-04) và phiên đăng ký 30 phút (BR-12 của APP-04). |
| BR-09 | Đồng ý chủ động (QĐ-45): 2 ô tích riêng, mặc định chưa chọn, không gộp với nút bấm. Ô 1: “Tôi đồng ý với Điều khoản sử dụng và Chính sách quyền riêng tư”. Ô 2: “Tôi đồng ý cho GoTogether xử lý dữ liệu nhạy cảm: vị trí GPS khi check-in và ảnh có khuôn mặt khi làm nhiệm vụ”. App gửi kèm yêu cầu trạng thái 2 ô tích; máy chủ ghi phiên bản đang hiệu lực của từng văn bản và thời điểm nhận yêu cầu (giờ máy chủ) vào phiên xác thực email (QĐ-73), rồi lưu vào tài khoản khi tài khoản được tạo ở APP-52 (BR-10 của APP-03). |
| BR-10 | Máy chủ không lưu bất kỳ dữ liệu nào của người đăng ký ngoài phiên xác thực email (email, mã đã mã hóa, phiên bản điều khoản) cho tới khi tài khoản được tạo ở APP-52. Phiên xác thực hết hạn thì không dùng được nữa và bị xóa khi admin chạy “Dọn dữ liệu đến hạn” (BR-06 của ADM-22, QĐ-82). |
| BR-11 | Nút “Gửi mã xác nhận” khóa tạm trong lúc đang xử lý, tránh gửi trùng. |
| BR-12 | Email của tài khoản đã yêu cầu xóa bị khóa đăng ký mới trong 30 ngày kể từ lúc yêu cầu xóa (thời gian chờ xóa, BR-11 của APP-42). Trong thời gian này chủ tài khoản đăng nhập lại để khôi phục (A8 của APP-03). Hết 30 ngày, email được đăng ký lại bình thường: nếu admin chưa chạy “Dọn dữ liệu đến hạn” (ADM-22), máy chủ xóa vĩnh viễn tài khoản cũ ngay trong lần đăng ký này (BR-03 của APP-42) rồi mới tạo tài khoản mới (QĐ-82). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-49.jpg" width="250" alt="APP-49 – Đăng ký – Bước 1">

_Đăng ký – Bước 1_

### 5.1 Trạng thái: Đã điền hợp lệ, đã tích 2 ô đồng ý (`register`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:58px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;top:112px;font-size:13px;font-weight:800;color:#6A7390">Bước 1 trên 2</div><div style="position:absolute;left:24px;right:24px;top:134px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Tạo tài khoản</div><div style="position:absolute;left:24px;right:24px;top:176px;font-size:15px;font-weight:600;line-height:1.45;color:#6A7390">Nhập email của bạn. GoTogether sẽ gửi mã 6 số để xác nhận email.</div><div style="position:absolute;left:24px;top:242px;font-size:14px;font-weight:800;color:#1E2A4A">Email <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:266px;width:327px"><div style="height:54px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #1E2A4A;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="white-space:nowrap;overflow:hidden">minhanh@gmail.com</span><span style="margin-left:auto;width:22px;height:22px;border-radius:50%;background:#E3D8C6;display:grid;place-items:center;flex:none"><svg width="10" height="10" viewBox="0 0 10 10"><path d="M2 2l6 6M8 2l-6 6" stroke="#FFFFFF" stroke-width="1.8" stroke-linecap="round"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:326px;font-size:12.5px;font-weight:700;color:#6A7390">Mã xác nhận sẽ gửi tới email này.</div><div style="position:absolute;left:24px;right:24px;top:370px;display:flex;gap:10px;align-items:flex-start;font-size:13.5px;font-weight:650;line-height:1.45;color:#1E2A4A"><span style="width:22px;height:22px;border-radius:7px;flex:none;display:grid;place-items:center;background:#FF5A47;box-shadow:none"><svg width="13" height="13" viewBox="0 0 14 14"><path d="M2.5 7.3l3 3 6-6.3" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></span><span>Tôi đồng ý với <u style="font-weight:850">Điều khoản sử dụng</u> và <u style="font-weight:850">Chính sách quyền riêng tư</u>.</span></div><div style="position:absolute;left:24px;right:24px;top:446px;display:flex;gap:10px;align-items:flex-start;font-size:13.5px;font-weight:650;line-height:1.45;color:#1E2A4A"><span style="width:22px;height:22px;border-radius:7px;flex:none;display:grid;place-items:center;background:#FF5A47;box-shadow:none"><svg width="13" height="13" viewBox="0 0 14 14"><path d="M2.5 7.3l3 3 6-6.3" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></span><span>Tôi đồng ý cho GoTogether xử lý vị trí GPS khi check-in và ảnh có khuôn mặt khi làm nhiệm vụ (<u style="font-weight:850">Chính sách dữ liệu nhạy cảm</u>).</span></div><div class="btn-p" style="position:absolute;left:24px;top:556px;width:327px">Gửi mã xác nhận</div><div style="position:absolute;left:24px;right:24px;top:632px;text-align:center;font-size:15px;font-weight:700;color:#6A7390">Đã có tài khoản? <b style="color:#E0402F;font-weight:900">Đăng nhập</b></div><div class="hi"></div><span class="pin" style="left:64px;top:62px">1</span><span class="pin" style="left:220px;top:140px">2</span><span class="pin" style="left:8px;top:180px">3</span><span class="pin" style="left:340px;top:278px">5</span><span class="pin" style="left:8px;top:372px">6</span><span class="pin" style="left:8px;top:448px">7</span><span class="pin" style="left:8px;top:570px">10</span><span class="pin" style="left:80px;top:632px">11</span></div>
```

### 5.2 Trạng thái: Lỗi kiểm tra (MSG-49-04, MSG-49-12) (`register-err`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:58px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;top:112px;font-size:13px;font-weight:800;color:#6A7390">Bước 1 trên 2</div><div style="position:absolute;left:24px;right:24px;top:134px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Tạo tài khoản</div><div style="position:absolute;left:24px;right:24px;top:176px;font-size:15px;font-weight:600;line-height:1.45;color:#6A7390">Nhập email của bạn. GoTogether sẽ gửi mã 6 số để xác nhận email.</div><div style="position:absolute;left:24px;top:242px;font-size:14px;font-weight:800;color:#1E2A4A">Email <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:266px;width:327px"><div style="height:54px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="white-space:nowrap;overflow:hidden">minhanh@gmail</span><span style="margin-left:auto;width:22px;height:22px;border-radius:50%;background:#E3D8C6;display:grid;place-items:center;flex:none"><svg width="10" height="10" viewBox="0 0 10 10"><path d="M2 2l6 6M8 2l-6 6" stroke="#FFFFFF" stroke-width="1.8" stroke-linecap="round"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:328px;font-size:12px;line-height:1.25;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Email chưa đúng định dạng. Ví dụ: ten@email.com.</div><div style="position:absolute;left:24px;right:24px;top:370px;display:flex;gap:10px;align-items:flex-start;font-size:13.5px;font-weight:650;line-height:1.45;color:#1E2A4A"><span style="width:22px;height:22px;border-radius:7px;flex:none;display:grid;place-items:center;background:#FF5A47;box-shadow:none"><svg width="13" height="13" viewBox="0 0 14 14"><path d="M2.5 7.3l3 3 6-6.3" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></span><span>Tôi đồng ý với <u style="font-weight:850">Điều khoản sử dụng</u> và <u style="font-weight:850">Chính sách quyền riêng tư</u>.</span></div><div style="position:absolute;left:24px;right:24px;top:446px;display:flex;gap:10px;align-items:flex-start;font-size:13.5px;font-weight:650;line-height:1.45;color:#1E2A4A"><span style="width:22px;height:22px;border-radius:7px;flex:none;display:grid;place-items:center;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47"></span><span>Tôi đồng ý cho GoTogether xử lý vị trí GPS khi check-in và ảnh có khuôn mặt khi làm nhiệm vụ (<u style="font-weight:850">Chính sách dữ liệu nhạy cảm</u>).</span></div><div style="position:absolute;left:24px;right:24px;top:516px;font-size:12px;line-height:1.25;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Bạn cần đồng ý mục này để tạo tài khoản.</div><div class="btn-p" style="position:absolute;left:24px;top:556px;width:327px">Gửi mã xác nhận</div><div style="position:absolute;left:24px;right:24px;top:632px;text-align:center;font-size:15px;font-weight:700;color:#6A7390">Đã có tài khoản? <b style="color:#E0402F;font-weight:900">Đăng nhập</b></div><div class="hi"></div><span class="pin" style="left:340px;top:328px">8</span></div>
```

### 5.3 Trạng thái: MSG-49-06 Email đã có tài khoản (`register-dup`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:58px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;top:112px;font-size:13px;font-weight:800;color:#6A7390">Bước 1 trên 2</div><div style="position:absolute;left:24px;right:24px;top:134px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Tạo tài khoản</div><div style="position:absolute;left:24px;right:24px;top:176px;font-size:15px;font-weight:600;line-height:1.45;color:#6A7390">Nhập email của bạn. GoTogether sẽ gửi mã 6 số để xác nhận email.</div><div style="position:absolute;left:24px;top:242px;font-size:14px;font-weight:800;color:#1E2A4A">Email <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:266px;width:327px"><div style="height:54px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #1E2A4A;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="white-space:nowrap;overflow:hidden">minhanh@gmail.com</span><span style="margin-left:auto;width:22px;height:22px;border-radius:50%;background:#E3D8C6;display:grid;place-items:center;flex:none"><svg width="10" height="10" viewBox="0 0 10 10"><path d="M2 2l6 6M8 2l-6 6" stroke="#FFFFFF" stroke-width="1.8" stroke-linecap="round"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:326px;font-size:12.5px;font-weight:700;color:#6A7390">Mã xác nhận sẽ gửi tới email này.</div><div style="position:absolute;left:24px;right:24px;top:370px;display:flex;gap:10px;align-items:flex-start;font-size:13.5px;font-weight:650;line-height:1.45;color:#1E2A4A"><span style="width:22px;height:22px;border-radius:7px;flex:none;display:grid;place-items:center;background:#FF5A47;box-shadow:none"><svg width="13" height="13" viewBox="0 0 14 14"><path d="M2.5 7.3l3 3 6-6.3" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></span><span>Tôi đồng ý với <u style="font-weight:850">Điều khoản sử dụng</u> và <u style="font-weight:850">Chính sách quyền riêng tư</u>.</span></div><div style="position:absolute;left:24px;right:24px;top:446px;display:flex;gap:10px;align-items:flex-start;font-size:13.5px;font-weight:650;line-height:1.45;color:#1E2A4A"><span style="width:22px;height:22px;border-radius:7px;flex:none;display:grid;place-items:center;background:#FF5A47;box-shadow:none"><svg width="13" height="13" viewBox="0 0 14 14"><path d="M2.5 7.3l3 3 6-6.3" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></span><span>Tôi đồng ý cho GoTogether xử lý vị trí GPS khi check-in và ảnh có khuôn mặt khi làm nhiệm vụ (<u style="font-weight:850">Chính sách dữ liệu nhạy cảm</u>).</span></div><div class="btn-p" style="position:absolute;left:24px;top:556px;width:327px">Gửi mã xác nhận</div><div style="position:absolute;left:24px;right:24px;top:632px;text-align:center;font-size:15px;font-weight:700;color:#6A7390">Đã có tài khoản? <b style="color:#E0402F;font-weight:900">Đăng nhập</b></div><div style="position:absolute;inset:0;background:rgba(31,42,68,.55)"></div><div class="dlg"><div class="dlg-ic"><svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="#FF5A47" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M3.5 7l8.5 6 8.5-6"/></svg></div><div class="dlg-t">Email đã có tài khoản</div><div class="dlg-b">Email này đã được dùng cho một tài khoản GoTogether. Bạn đăng nhập, hoặc đặt lại mật khẩu nếu quên nhé.</div><div class="dlg-acts"><div class="btn-s" style="flex:1;font-size:14.5px;white-space:nowrap;padding:0 6px">Quên mật khẩu?</div><div class="btn-p" style="flex:1">Đăng nhập</div></div></div><div class="hi"></div><span class="pin" style="left:14px;top:300px">12</span></div>
```

## 6. Mô tả thành phần

> APP-49 có 1 ô nhập Email (mục 5) và 2 ô tích đồng ý (mục 6, 7).

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nút quay lại | Nút biểu tượng | Có | Không | Mũi tên quay lại | Về APP-03, không giữ nội dung đã nhập. |
| 2 | Tiêu đề | Text | Có | Không | “Tạo tài khoản” | Kèm nhãn nhỏ “Bước 1 trên 2”. |
| 3 | Mô tả | Text | Có | Không | “Nhập email của bạn. GoTogether sẽ gửi mã 6 số để xác nhận email.” |  |
| 4 | (đã chuyển) Ô “Tên đăng nhập” |  |  |  |  | Chuyển sang mục 4 của APP-52. |
| 5 | Ô “Email” | Ô nhập (input) | Có | Có | Trống; gợi ý mờ “ten@email.com” | Bắt buộc. Bàn phím email. Tối đa 100 ký tự (QĐ-73). Có nút xóa nhanh. Dòng gợi ý dưới ô: “Mã xác nhận sẽ gửi tới email này.” |
| 6 | Ô tích “Điều khoản sử dụng và Chính sách quyền riêng tư” | Ô tích (checkbox) | Có | Có | Chưa chọn | Bắt buộc (BR-09). 2 cụm gạch chân mở trang tương ứng (A5); bấm vào chữ thường thì đổi trạng thái tích. |
| 7 | Ô tích “Dữ liệu nhạy cảm” | Ô tích (checkbox) | Có | Có | Chưa chọn | Bắt buộc (BR-09). Nội dung: “Tôi đồng ý cho GoTogether xử lý vị trí GPS khi check-in và ảnh có khuôn mặt khi làm nhiệm vụ (Chính sách dữ liệu nhạy cảm).” |
| 8 | Dòng báo lỗi | Text | Không | Không | Ẩn | Hiện dưới ô tương ứng (MSG-49-01, 04, 12), thay chỗ dòng gợi ý; ô đổi viền màu báo lỗi. Tự ẩn khi người dùng sửa. |
| 9 | (đã bỏ) Dòng điều khoản |  |  |  |  | Thay bằng 2 ô tích mục 6, 7 (QĐ-45). |
| 10 | Nút “Gửi mã xác nhận” | Nút chính | Có | Không | “Gửi mã xác nhận” | Luôn bấm được (trừ lúc đang xử lý, BR-11). MSG-49-09 hiện ngay phía trên nút. |
| 11 | Liên kết đăng nhập | Nút chữ | Có | Không | “Đã có tài khoản? Đăng nhập” | Về APP-03 (A2). |
| 12 | Thông báo | Popup | Không | Không | Ẩn | MSG-49-06, MSG-49-11, MSG-49-13. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | (đã chuyển) Gõ vào ô Tên đăng nhập |  | Chuyển sang APP-52. |
| AC-02 | (đã chuyển) Rời ô Tên đăng nhập |  | Chuyển sang APP-52. |
| AC-03 | Rời ô Email | Ô có nội dung | Kiểm tra V-04. |
| AC-04 | Bấm vào ô tích | Bất kỳ | Đổi trạng thái tích; ẩn dòng báo lỗi MSG-49-12 của ô đó. |
| AC-05 | Bấm cụm gạch chân trong ô tích | Bất kỳ | Mở trang điều khoản tương ứng (A5), không đổi trạng thái tích. |
| AC-06 | Bấm “Gửi mã xác nhận” | Không đang xử lý | Kiểm tra V-01, V-04, V-12; hợp lệ thì gửi máy chủ theo bước 5 luồng chính; thành công chuyển APP-04; lỗi theo E5, E8 tới E12. |
| AC-07 | (đã chuyển) Bấm một tên gợi ý |  | Chuyển sang APP-52. |
| AC-08 | Bấm “Đã có tài khoản? Đăng nhập” hoặc nút quay lại | Bất kỳ | Về APP-03 (A2). |
| AC-09 | Bấm phím “Xong” trên bàn phím | Đang ở ô Email | Ẩn bàn phím. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Ô Email không trống | Có ít nhất 1 ký tự sau khi bỏ khoảng trắng đầu, cuối. | MSG-49-01 |
| V-02 | (đã chuyển) Định dạng tên đăng nhập | Chuyển sang APP-52. |  |
| V-03 | (đã chuyển) Tên đăng nhập chưa có người dùng | Chuyển sang APP-52. |  |
| V-04 | Định dạng email | Có dạng ten@tenmien.duoi, tối đa 100 ký tự (QĐ-73). | MSG-49-04 |
| V-05 | (đã bỏ) Email là Gmail | Bỏ theo QĐ-43. |  |
| V-06 | Email chưa có tài khoản (máy chủ) | Email chuẩn hóa (BR-03) không thuộc tài khoản nào đang hoạt động hoặc bị khóa. | MSG-49-06 |
| V-07 | (đã chuyển) Mật khẩu hợp lệ | Chuyển sang APP-52. |  |
| V-08 | (đã chuyển) Xác nhận mật khẩu khớp | Chuyển sang APP-52. |  |
| V-09 | Giới hạn gửi mã (máy chủ) | Chưa vượt BR-03 của APP-04 (theo email, theo IP, theo thiết bị; QĐ-73). | MSG-49-09 |
| V-10 | Gửi email thành công (máy chủ) | Dịch vụ email nhận yêu cầu. | MSG-49-11 |
| V-11 | Kết nối mạng | Có mạng khi gửi yêu cầu. | MSG-49-10 |
| V-12 | Đã tích 2 ô đồng ý | Cả 2 ô tích ở trạng thái đã chọn (BR-09). | MSG-49-12 |
| V-13 | Email không trong thời gian chờ xóa (máy chủ) | Không thuộc tài khoản đã yêu cầu xóa chưa đủ 30 ngày (BR-12). | MSG-49-13 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-49-01 | Lỗi | Dòng báo lỗi dưới ô |  | Bạn nhập email nhé. |  |
| MSG-49-02 | (đã chuyển) | Chuyển sang MSG-52-02 của APP-52 |  |  |  |
| MSG-49-03 | (đã chuyển) | Chuyển sang MSG-52-03 của APP-52 |  |  |  |
| MSG-49-04 | Lỗi | Dòng báo lỗi dưới ô |  | Email chưa đúng định dạng. Ví dụ: ten@email.com. |  |
| MSG-49-05 | (đã bỏ) | Bỏ theo QĐ-43: nhận mọi email hợp lệ |  |  |  |
| MSG-49-06 | Lỗi | Popup | Email đã có tài khoản | Email này đã được dùng cho một tài khoản GoTogether. Bạn đăng nhập, hoặc đặt lại mật khẩu nếu quên nhé. | Quên mật khẩu?, Đăng nhập |
| MSG-49-07 | (đã chuyển) | Chuyển sang MSG-52-05 của APP-52 |  |  |  |
| MSG-49-08 | (đã chuyển) | Chuyển sang MSG-52-06 của APP-52 |  |  |  |
| MSG-49-09 | Lỗi | Dòng báo lỗi phía trên nút “Gửi mã xác nhận” |  | Bạn đã yêu cầu mã quá nhiều lần. Thử lại sau {số phút} phút nhé. |  |
| MSG-49-10 | Lỗi | Banner đầu màn hình — dùng MSG-47-01 của APP-47 (không khóa app) | Mất kết nối mạng | Bạn kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại nhé. | Thử lại |
| MSG-49-11 | Lỗi | Popup | Chưa gửi được mã | Hệ thống chưa gửi được email xác nhận. Bạn thử lại sau ít phút nhé. | Đóng, Thử lại |
| MSG-49-12 | Lỗi | Dòng báo lỗi dưới ô tích |  | Bạn cần đồng ý mục này để tạo tài khoản. |  |
| MSG-49-13 | Thông báo | Popup | Tài khoản đang chờ xóa | Email này thuộc một tài khoản đang chờ xóa. Bạn đăng nhập để khôi phục tài khoản, hoặc đăng ký lại sau ngày {ngày xóa vĩnh viễn}. | Đã hiểu, Đăng nhập để khôi phục |

## Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Email chưa có tài khoản, 2 ô đã tích | Bấm “Gửi mã xác nhận” | Gửi mã OTP và chuyển sang APP-04, mang theo email (V-06) |
| AT-02 | minhanh@gmail.com đã có tài khoản đang hoạt động | Nhập Minh.Anh+go@googlemail.com rồi gửi | Hiện MSG-49-06, không gửi mã (V-06, BR-03) |
| AT-03 | Email hợp lệ, còn 1 ô đồng ý chưa tích | Bấm “Gửi mã xác nhận” | Ô đó hiện MSG-49-12, không gửi yêu cầu (V-12) |
| AT-04 | App bị can thiệp, gửi yêu cầu thiếu đồng ý | Máy chủ nhận yêu cầu | Từ chối, không gửi mã (V-12) |
| AT-05 | Gửi mã thành công | Kiểm tra dữ liệu máy chủ | Chỉ có phiên xác thực email (email, mã đã mã hóa, phiên bản điều khoản), chưa có tài khoản (BR-10) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ (phiên xác thực email) | Email người dùng nhập, email chuẩn hóa (BR-03), mã OTP mục đích “đăng ký” đã mã hóa (dùng chung với APP-04), phiên bản điều khoản và thời điểm tích 2 ô đồng ý. Không có bản ghi tài khoản. |
| Máy chủ (tài khoản) | Chỉ đọc: tra email chuẩn hóa để kiểm tra trùng (V-06) và kiểm tra thời gian chờ xóa (V-13). |
| Máy chủ (cấu hình, ADM-22) | Giới hạn gửi mã. |
| Chuyển sang APP-04 | Email, mục đích “đăng ký”, link đang chờ mở (nếu có). |

## 11. Yêu cầu phi chức năng riêng

- Email chứa mã tới hộp thư trong vòng 30 giây trong điều kiện bình thường.
- Trình đọc màn hình đọc rõ trạng thái từng ô tích (“đã chọn” / “chưa chọn”) và nội dung đồng ý đầy đủ.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| register_view | Mở APP-49 | Nguồn (login, otp, register_expired) |
| register_submit | Kết quả bấm “Gửi mã xác nhận” | Kết quả (thành công / lỗi kiểm tra / chưa đồng ý / email đã có / chờ xóa / giới hạn / lỗi gửi / lỗi mạng) |

## 13. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. (Đã chốt – QĐ-73) Không chặn email dùng một lần ở MVP: mã OTP đã xác nhận người dùng có hộp thư, kèm giới hạn gửi mã theo email, IP, thiết bị.

## 14. Màn hình liên quan

- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-04 – Nhập mã OTP (file `APP-04.md`)
- APP-52 – Đăng ký – Bước 2: Tạo tên đăng nhập và mật khẩu (file `APP-52.md`)
- APP-48 – Quên mật khẩu (file `APP-48.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)
- ADM-24 – Yêu cầu xóa tài khoản và dữ liệu (file `ADM-24.md`)

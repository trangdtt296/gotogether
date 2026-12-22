# APP-50 – Đặt mật khẩu mới

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 01/12/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bắt đầu và tài khoản
- **Màn hình làm gì:** Đặt mật khẩu mới sau khi xác thực OTP.
- **Thành phần chính:** Ô Mật khẩu mới, Xác nhận mật khẩu mới (có nút ẩn / hiện), danh sách điều kiện, nút Lưu mật khẩu.
- **Ghi chú từ danh sách màn hình:** Mật khẩu mới khác mật khẩu cũ. Lưu xong: gỡ khóa tạm, đăng xuất mọi thiết bị, gửi email thông báo, về APP-03. Tài khoản Google / Apple đặt mật khẩu lần đầu thì không đăng xuất. Hủy thì về đúng màn hình đã mở luồng. Phiên đặt lại hiệu lực 10 phút.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-025, GT-031) · cập nhật 01/12/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, V-01, V-02, V-03, V-04, V-05, V-06.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-03, V-04, V-05.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-50 |
| Tên màn hình | Đặt mật khẩu mới |
| Phân hệ | Bắt đầu và tài khoản |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng vừa xác thực đúng mã OTP đặt lại mật khẩu ở APP-04 |
| Màn hình trước | APP-04 Nhập mã OTP (luồng 2) |
| Màn hình tiếp theo | APP-03 Đăng nhập (lưu thành công, hoặc hủy khi chưa đăng nhập); APP-51 Đổi mật khẩu (hủy, khi luồng được mở lúc đang đăng nhập); APP-48 Quên mật khẩu (phiên đặt lại hết hạn) |
| Màn hình liên quan | ADM-22 Tham số hệ thống (thời hạn phiên đặt lại) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-50 cho người dùng đặt mật khẩu mới sau khi đã xác thực email ở APP-04. Người dùng nhập Mật khẩu mới, Xác nhận mật khẩu mới rồi bấm “Lưu mật khẩu”; thành công thì app báo và quay về APP-03 để đăng nhập lại.

**Điều kiện trước**

- Máy chủ đã cấp phiên đặt lại mật khẩu còn hiệu lực (BR-07 của APP-04).

**Sự kiện kích hoạt**

- APP-04 chuyển sang APP-50 khi mã OTP đặt lại mật khẩu đúng.

**Kết quả sau khi hoàn thành**

- Lưu thành công: mật khẩu mới thay mật khẩu cũ, phiên đặt lại hết hiệu lực, bộ đếm sai mật khẩu về 0 và gỡ khóa tạm, mọi thiết bị bị đăng xuất (trừ tài khoản chưa từng có mật khẩu, BR-06), email thông báo đã gửi; người dùng ở APP-03 với toast MSG-50-03.
- Hủy: mật khẩu cũ giữ nguyên, người dùng về màn hình đã mở luồng (APP-03, hoặc APP-51 nếu đang đăng nhập).

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị email của tài khoản và 2 ô trống: Mật khẩu mới, Xác nhận mật khẩu mới.
2. Người dùng nhập mật khẩu mới; danh sách điều kiện dưới ô tự đánh dấu khi đạt (BR-01).
3. Người dùng nhập lại ở ô Xác nhận mật khẩu mới.
4. Người dùng bấm “Lưu mật khẩu”. App kiểm tra V-01 tới V-03 (MSG-50-01, MSG-50-02, MSG-50-07).
5. App gửi lên máy chủ. Máy chủ kiểm tra phiên đặt lại còn hiệu lực (V-04 → MSG-50-05) và mật khẩu mới khác mật khẩu hiện tại (V-05 → MSG-50-04; tài khoản chưa có mật khẩu thì bỏ qua), rồi lưu mật khẩu mới dạng băm.
6. Máy chủ hủy phiên đặt lại, đưa bộ đếm sai mật khẩu về 0 và gỡ khóa tạm (BR-05), đăng xuất tài khoản trên mọi thiết bị (BR-06) và gửi email thông báo (BR-07).
7. App về APP-03, hiện toast MSG-50-03, ô thứ nhất điền sẵn email (A6 của APP-03).

### Luồng thay thế – A1. Hủy đặt lại mật khẩu

1. Người dùng bấm nút quay lại hoặc Back (Android): hiện xác nhận MSG-50-06.
2. Bấm “Hủy”: phiên đặt lại bị hủy, mật khẩu cũ giữ nguyên. Luồng mở từ APP-51 thì về APP-51; còn lại về APP-03. Bấm “Ở lại”: đóng popup, giữ nội dung đã nhập.

### Luồng thay thế – A2. Đặt mật khẩu lần đầu (tài khoản Google / Apple)

1. (đã bỏ) Mở từ mục “Tạo mật khẩu” ở APP-42: mục này không còn.
2. (đã bỏ) Toast MSG-50-09 không còn dùng.
3. Tài khoản Google / Apple chưa có mật khẩu đặt mật khẩu qua “Quên mật khẩu?” ở APP-03 (BR-04 của APP-48): cũng không đăng xuất thiết bị nào (BR-06); app về APP-03 kèm toast MSG-50-03 như luồng chính.

### Luồng ngoại lệ – E1. Ô trống

1. Hiện MSG-50-01 dưới ô trống.

### Luồng ngoại lệ – E2. Mật khẩu chưa đạt yêu cầu

1. Hiện MSG-50-02 dưới ô Mật khẩu mới.

### Luồng ngoại lệ – E3. Xác nhận không khớp

1. Hiện MSG-50-07 dưới ô Xác nhận mật khẩu mới.

### Luồng ngoại lệ – E4. Trùng mật khẩu hiện tại

1. Máy chủ báo mật khẩu mới giống mật khẩu hiện tại: hiện MSG-50-04 dưới ô Mật khẩu mới, xóa 2 ô.

### Luồng ngoại lệ – E5. Phiên đặt lại hết hạn

1. Quá 10 phút từ khi nhập đúng mã, hoặc phiên đã dùng: hiện popup MSG-50-05. Bấm “Gửi lại mã” thì mở APP-48 với email điền sẵn.

### Luồng ngoại lệ – E6. Mất mạng, máy chủ lỗi

1. Lỗi mạng: banner MSG-50-08 (dùng MSG-47-01); máy chủ lỗi: banner MSG-47-08. Giữ nguyên nội dung đã nhập, mật khẩu chưa thay đổi.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Quy tắc mật khẩu mới giống BR-04 của APP-52: 8–20 ký tự, có ít nhất 1 chữ hoa, 1 chữ thường, 1 chữ số và 1 ký tự đặc biệt (ký tự không phải chữ cái, chữ số, ví dụ ! @ # $ % & *; chữ có dấu tính là chữ cái), không chứa dấu cách, phân biệt hoa thường (QĐ-70). |
| BR-02 | Xác nhận mật khẩu mới phải giống hệt Mật khẩu mới. |
| BR-03 | Mật khẩu mới phải khác mật khẩu hiện tại của tài khoản (máy chủ so bằng giá trị băm). Tài khoản chưa có mật khẩu (tạo qua Google hoặc Apple) không áp dụng quy tắc này. |
| BR-04 | Phiên đặt lại chỉ dùng 1 lần, hiệu lực 10 phút (BR-07 của APP-04). Không có đường quay lại APP-04 từ APP-50. |
| BR-05 | Lưu thành công thì đưa bộ đếm sai mật khẩu về 0 và gỡ khóa tạm (BR-05 của APP-03). |
| BR-06 | Lưu thành công thì tài khoản bị đăng xuất trên mọi thiết bị, kể cả thiết bị đang dùng (nếu mở từ APP-51). App không tự đăng nhập; người dùng đăng nhập lại ở APP-03 bằng mật khẩu mới. Ngoại lệ: tài khoản chưa từng có mật khẩu (tạo qua Google / Apple) đặt mật khẩu lần đầu thì không đăng xuất thiết bị nào, dù mở từ APP-42 (A2) hay APP-03 (quyết định 11/12/2026). Máy chủ xác định theo việc tài khoản đã có mật khẩu trước đó hay chưa và trả kết quả để app chọn màn hình đích. |
| BR-07 | Lưu thành công (cả đặt lại lẫn tạo mật khẩu lần đầu) thì hệ thống gửi email thông báo bảo mật. Tiêu đề: “Mật khẩu GoTogether của bạn vừa được thay đổi”. Nội dung: “Xin chào, Mật khẩu GoTogether của bạn vừa được thay đổi. Thời gian: {giờ:phút ngày dd/MM/yyyy, giờ Việt Nam}. Thiết bị: {tên máy} ({hệ điều hành}). Nếu không phải bạn thực hiện, hãy liên hệ ngay hotro@gotogether.vn để được hỗ trợ. GoTogether” (quyết định 11/12/2026). Email gửi sau khi lưu xong; gửi lỗi không làm hủy việc đổi mật khẩu. |
| BR-08 | Mỗi ô mật khẩu có nút ẩn / hiện riêng, mặc định ẩn. Nút “Lưu mật khẩu” khóa tạm trong lúc đang xử lý. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-50.jpg" width="250" alt="APP-50 – Đặt mật khẩu mới">

_Đặt mật khẩu mới_

### 5.1 Trạng thái: Đã nhập hợp lệ (`newpw`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:58px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;right:24px;top:128px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Đặt mật khẩu mới</div><div style="position:absolute;left:24px;right:24px;top:172px;font-size:16px;font-weight:600;line-height:1.45;color:#6A7390">Tạo mật khẩu mới cho tài khoản <b style="color:#1E2A4A;font-weight:900">minhanh@gmail.com</b>.</div><div style="position:absolute;left:24px;top:240px;font-size:14px;font-weight:800;color:#1E2A4A">Mật khẩu mới <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:264px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span>Didaudo@26</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:328px;display:flex;flex-wrap:wrap;row-gap:6px"><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>8–20 ký tự</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>Chữ hoa, chữ thường, số, ký tự đặc biệt</span></div><div style="position:absolute;left:24px;top:388px;font-size:14px;font-weight:800;color:#1E2A4A">Xác nhận mật khẩu mới <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:412px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">••••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div class="btn-p" style="position:absolute;left:24px;top:516px;width:327px">Lưu mật khẩu</div><div class="hi"></div><span class="pin" style="left:64px;top:62px">1</span><span class="pin" style="left:270px;top:130px">2</span><span class="pin" style="left:8px;top:176px">3</span><span class="pin" style="left:340px;top:276px">4</span><span class="pin" style="left:8px;top:328px">5</span><span class="pin" style="left:340px;top:424px">6</span><span class="pin" style="left:8px;top:530px">8</span></div>
```

### 5.2 Trạng thái: MSG-50-04, MSG-50-07 (`newpw-err`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:58px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;right:24px;top:128px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Đặt mật khẩu mới</div><div style="position:absolute;left:24px;right:24px;top:172px;font-size:16px;font-weight:600;line-height:1.45;color:#6A7390">Tạo mật khẩu mới cho tài khoản <b style="color:#1E2A4A;font-weight:900">minhanh@gmail.com</b>.</div><div style="position:absolute;left:24px;top:240px;font-size:14px;font-weight:800;color:#1E2A4A">Mật khẩu mới <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:264px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">••••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:326px;font-size:13.5px;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Mật khẩu mới phải khác mật khẩu hiện tại.</div><div style="position:absolute;left:24px;top:388px;font-size:14px;font-weight:800;color:#1E2A4A">Xác nhận mật khẩu mới <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:412px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">••••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:474px;font-size:13.5px;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Mật khẩu xác nhận chưa khớp.</div><div class="btn-p" style="position:absolute;left:24px;top:516px;width:327px">Lưu mật khẩu</div><div class="hi"></div><span class="pin" style="left:340px;top:474px">7</span></div>
```

### 5.3 Trạng thái: MSG-50-05 Phiên đặt lại hết hạn (`newpw-expired`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:58px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;right:24px;top:128px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Đặt mật khẩu mới</div><div style="position:absolute;left:24px;right:24px;top:172px;font-size:16px;font-weight:600;line-height:1.45;color:#6A7390">Tạo mật khẩu mới cho tài khoản <b style="color:#1E2A4A;font-weight:900">minhanh@gmail.com</b>.</div><div style="position:absolute;left:24px;top:240px;font-size:14px;font-weight:800;color:#1E2A4A">Mật khẩu mới <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:264px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">••••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:328px;display:flex;flex-wrap:wrap;row-gap:6px"><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>8–20 ký tự</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>Chữ hoa, chữ thường, số, ký tự đặc biệt</span></div><div style="position:absolute;left:24px;top:388px;font-size:14px;font-weight:800;color:#1E2A4A">Xác nhận mật khẩu mới <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:412px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">••••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div class="btn-p" style="position:absolute;left:24px;top:516px;width:327px">Lưu mật khẩu</div><div style="position:absolute;inset:0;background:rgba(31,42,68,.55)"></div><div class="dlg"><div class="dlg-ic"><svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="#FF5A47" stroke-width="2.2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg></div><div class="dlg-t">Phiên đặt lại đã hết hạn</div><div class="dlg-b">Bạn yêu cầu mã xác nhận mới để đặt lại mật khẩu nhé.</div><div class="dlg-acts"><div class="btn-p" style="width:100%">Gửi lại mã</div></div></div><div class="hi"></div></div>
```

### 5.4 Trạng thái: MSG-50-03 Sau khi đặt mật khẩu mới (`login-reset-ok`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:74px;transform:rotate(-6deg);line-height:0"><svg width="58" height="58" viewBox="0 0 100 100" role="img" aria-label="Logo GoTogether"><defs><mask id="gt2m"><rect width="100" height="100" fill="#fff"/><g fill="#000"><circle cx="6" cy="6" r="3.4"/><circle cx="6" cy="94" r="3.4"/><circle cx="6" cy="6" r="3.4"/><circle cx="94" cy="6" r="3.4"/><circle cx="14" cy="6" r="3.4"/><circle cx="14" cy="94" r="3.4"/><circle cx="6" cy="14" r="3.4"/><circle cx="94" cy="14" r="3.4"/><circle cx="22" cy="6" r="3.4"/><circle cx="22" cy="94" r="3.4"/><circle cx="6" cy="22" r="3.4"/><circle cx="94" cy="22" r="3.4"/><circle cx="30" cy="6" r="3.4"/><circle cx="30" cy="94" r="3.4"/><circle cx="6" cy="30" r="3.4"/><circle cx="94" cy="30" r="3.4"/><circle cx="38" cy="6" r="3.4"/><circle cx="38" cy="94" r="3.4"/><circle cx="6" cy="38" r="3.4"/><circle cx="94" cy="38" r="3.4"/><circle cx="46" cy="6" r="3.4"/><circle cx="46" cy="94" r="3.4"/><circle cx="6" cy="46" r="3.4"/><circle cx="94" cy="46" r="3.4"/><circle cx="54" cy="6" r="3.4"/><circle cx="54" cy="94" r="3.4"/><circle cx="6" cy="54" r="3.4"/><circle cx="94" cy="54" r="3.4"/><circle cx="62" cy="6" r="3.4"/><circle cx="62" cy="94" r="3.4"/><circle cx="6" cy="62" r="3.4"/><circle cx="94" cy="62" r="3.4"/><circle cx="70" cy="6" r="3.4"/><circle cx="70" cy="94" r="3.4"/><circle cx="6" cy="70" r="3.4"/><circle cx="94" cy="70" r="3.4"/><circle cx="78" cy="6" r="3.4"/><circle cx="78" cy="94" r="3.4"/><circle cx="6" cy="78" r="3.4"/><circle cx="94" cy="78" r="3.4"/><circle cx="86" cy="6" r="3.4"/><circle cx="86" cy="94" r="3.4"/><circle cx="6" cy="86" r="3.4"/><circle cx="94" cy="86" r="3.4"/><circle cx="94" cy="6" r="3.4"/><circle cx="94" cy="94" r="3.4"/><circle cx="6" cy="94" r="3.4"/><circle cx="94" cy="94" r="3.4"/></g></mask></defs><rect x="6" y="6" width="88" height="88" rx="2" fill="#FF5A47" mask="url(#gt2m)"/><rect x="14.5" y="14.5" width="71" height="71" rx="2" fill="none" stroke="#FFFFFF" stroke-opacity=".6" stroke-width="1.3" stroke-dasharray="2.2 2.4"/><path d="M26 79Q28 61 50 59" fill="none" stroke="#FFFFFF" stroke-width="6" stroke-linecap="round" stroke-dasharray="0.1 9.5"/><path d="M74 79Q72 61 50 59" fill="none" stroke="#FFC83A" stroke-width="6" stroke-linecap="round" stroke-dasharray="0.1 9.5"/><circle cx="26" cy="79" r="6.5" fill="#FFFFFF"/><circle cx="74" cy="79" r="6.5" fill="#FFC83A"/><g transform="translate(50 32) scale(.8)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FFFFFF"/><circle r="6.5" fill="#FF5A47"/></g></svg></div><div style="position:absolute;left:24px;right:24px;top:146px;font-size:30px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Chào bạn!</div><div style="position:absolute;left:24px;right:24px;top:190px;font-size:16px;font-weight:600;line-height:1.45;color:#6A7390">Đăng nhập để cùng nhóm đi chơi.</div><div style="position:absolute;left:24px;top:238px;font-size:14px;font-weight:800;color:#1E2A4A">Tên đăng nhập hoặc Email</div><div style="position:absolute;left:24px;top:262px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #1E2A4A;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="white-space:nowrap;overflow:hidden">minhanh@gmail.com</span><span style="margin-left:auto;width:22px;height:22px;border-radius:50%;background:#E3D8C6;display:grid;place-items:center;flex:none"><svg width="10" height="10" viewBox="0 0 10 10"><path d="M2 2l6 6M8 2l-6 6" stroke="#FFFFFF" stroke-width="1.8" stroke-linecap="round"/></svg></span></div></div><div style="position:absolute;left:24px;top:350px;font-size:14px;font-weight:800;color:#1E2A4A">Mật khẩu</div><div style="position:absolute;left:24px;top:374px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="color:#B7AE9F;font-weight:600;white-space:nowrap;overflow:hidden">Nhập mật khẩu</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;right:24px;top:464px;font-size:15px;font-weight:900;color:#E0402F">Quên mật khẩu?</div><div class="btn-p" style="position:absolute;left:24px;top:506px;width:327px">Đăng nhập</div><div style="position:absolute;left:24px;right:24px;top:584px;display:flex;align-items:center;gap:12px;font-size:14px;font-weight:700;color:#6A7390"><span style="flex:1;height:1.5px;background:#F0E4D2"></span>hoặc<span style="flex:1;height:1.5px;background:#F0E4D2"></span></div><div style="position:absolute;left:24px;top:618px;width:327px;display:flex;gap:11px"><div style="flex:1;height:56px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;justify-content:center;gap:10px;font-size:17px;font-weight:800;color:#1E2A4A"><span style="width:22px;height:22px;border-radius:50%;border:2px dashed #C9BDA9;display:inline-block"></span>Google</div><div style="flex:1;height:56px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;justify-content:center;gap:10px;font-size:17px;font-weight:800;color:#1E2A4A"><svg width="18" height="21" viewBox="0 0 17 20"><path d="M14 10.6c0-2.4 2-3.5 2-3.6-1.1-1.6-2.8-1.8-3.4-1.8-1.4-.1-2.8.9-3.5.9s-1.8-.8-3-.8C4.5 5.3 3 6.2 2.2 7.6c-1.7 2.9-.4 7.2 1.2 9.6.8 1.2 1.7 2.4 3 2.4 1.2 0 1.6-.8 3-.8s1.8.8 3 .8c1.3 0 2.1-1.2 2.9-2.3.9-1.3 1.3-2.6 1.3-2.7 0 0-2.6-1-2.6-4zM11.7 3.5c.6-.8 1.1-1.9 1-3-.9 0-2.1.6-2.7 1.4-.6.7-1.1 1.8-1 2.9 1 .1 2.1-.5 2.7-1.3z" fill="#1E2A4A"/></svg>Apple</div></div><div style="position:absolute;left:24px;right:24px;top:694px;text-align:center;font-size:15px;font-weight:700;color:#6A7390">Chưa có tài khoản? <b style="color:#E0402F;font-weight:900">Đăng ký ngay</b></div><div style="position:absolute;left:16px;right:16px;top:56px;z-index:20;background:#1E2A4A;color:#FFFFFF;border-radius:16px;padding:14px 16px;font-size:15px;font-weight:700;display:flex;gap:10px;align-items:center;box-shadow:0 8px 24px rgba(30,42,74,.25)"><svg width="20" height="20" viewBox="0 0 20 20" style="flex:none"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg><span>Đã đặt mật khẩu mới. Bạn đăng nhập lại nhé.</span></div><div class="hi"></div><span class="pin" style="left:8px;top:50px">14</span></div>
```

## 6. Mô tả thành phần

> APP-50 có 2 ô nhập: Mật khẩu mới (mục 4), Xác nhận mật khẩu mới (mục 6).

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nút quay lại | Nút biểu tượng | Có | Không | Mũi tên quay lại | Mở xác nhận MSG-50-06 (A1). |
| 2 | Tiêu đề | Text | Có | Không | “Đặt mật khẩu mới” |  |
| 3 | Mô tả | Text | Có | Không | “Tạo mật khẩu mới cho tài khoản” + email | Email in đậm. |
| 4 | Ô “Mật khẩu mới” | Ô nhập mật khẩu | Có | Có | Trống; gợi ý mờ “8–20 ký tự” | Tối đa 20 ký tự, có nút ẩn / hiện. |
| 5 | Danh sách điều kiện | Text | Có | Không | “8–20 ký tự”, “Chữ hoa, chữ thường, số, ký tự đặc biệt” | Mỗi điều kiện đổi sang dấu tích xanh khi đạt. |
| 6 | Ô “Xác nhận mật khẩu mới” | Ô nhập mật khẩu | Có | Có | Trống; gợi ý mờ “Nhập lại mật khẩu mới” | Tối đa 20 ký tự, có nút ẩn / hiện riêng. |
| 7 | Dòng báo lỗi | Text | Không | Không | Ẩn | MSG-50-01, 02, 04, 07 dưới ô tương ứng. |
| 8 | Nút “Lưu mật khẩu” | Nút chính | Có | Không | “Lưu mật khẩu” | Luôn bấm được (trừ lúc đang xử lý). |
| 9 | Thông báo | Popup | Không | Không | Ẩn | MSG-50-05, MSG-50-06. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Gõ vào ô Mật khẩu mới | Bất kỳ | Cập nhật danh sách điều kiện, ẩn dòng báo lỗi. |
| AC-02 | Bấm biểu tượng con mắt | Bất kỳ | Hiện / ẩn mật khẩu của đúng ô đó. |
| AC-03 | Bấm “Lưu mật khẩu” | Không đang xử lý | Kiểm tra V-01 tới V-03; hợp lệ thì gửi máy chủ; thành công về APP-03 với MSG-50-03; lỗi theo E4 tới E6. |
| AC-04 | Bấm nút quay lại hoặc Back (Android) | Bất kỳ | A1, MSG-50-06. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | 2 ô không trống | Mỗi ô có ít nhất 1 ký tự. | MSG-50-01 |
| V-02 | Mật khẩu mới hợp lệ | Theo BR-01. | MSG-50-02 |
| V-03 | Xác nhận khớp | Theo BR-02. | MSG-50-07 |
| V-04 | Phiên đặt lại còn hiệu lực (máy chủ) | Theo BR-04. | MSG-50-05 |
| V-05 | Khác mật khẩu hiện tại (máy chủ) | Theo BR-03. | MSG-50-04 |
| V-06 | Kết nối mạng | Có mạng khi gửi yêu cầu. | MSG-50-08 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-50-01 | Lỗi | Dòng báo lỗi dưới ô |  | Bạn nhập {mật khẩu mới / xác nhận mật khẩu mới} nhé. |  |
| MSG-50-02 | Lỗi | Dòng báo lỗi dưới ô |  | Mật khẩu cần 8–20 ký tự, có chữ hoa, chữ thường, số và ký tự đặc biệt, không chứa dấu cách. |  |
| MSG-50-03 | Thông báo | Toast ở đầu APP-03, tự ẩn sau 3 giây |  | Đã đặt mật khẩu mới. Bạn đăng nhập lại nhé. |  |
| MSG-50-04 | Lỗi | Dòng báo lỗi dưới ô |  | Mật khẩu mới phải khác mật khẩu hiện tại. |  |
| MSG-50-05 | Lỗi | Popup | Phiên đặt lại đã hết hạn | Bạn yêu cầu mã xác nhận mới để đặt lại mật khẩu nhé. | Gửi lại mã |
| MSG-50-06 | Xác nhận | Popup | Hủy đặt lại mật khẩu? | Mật khẩu hiện tại của bạn sẽ được giữ nguyên. | Ở lại, Hủy |
| MSG-50-07 | Lỗi | Dòng báo lỗi dưới ô |  | Mật khẩu xác nhận chưa khớp. |  |
| MSG-50-08 | Lỗi | Banner đầu màn hình — dùng MSG-47-01 của APP-47 (không khóa app) | Mất kết nối mạng | Bạn kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại nhé. | Thử lại |
| MSG-50-09 | (đã bỏ) | Toast ở APP-42 sau khi tạo mật khẩu; không còn dùng |  |  |  |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Vừa nhập đúng mã OTP đặt lại mật khẩu | Mở APP-50 | Tiêu đề “Đặt mật khẩu mới”, email của tài khoản in đậm, 2 ô trống, danh sách điều kiện, nút “Lưu mật khẩu” (luồng chính 1, STT 1 đến 8) |
| AT-02 | Đang ở APP-50 | Gõ mật khẩu mới | Điều kiện “8–20 ký tự”, “Chữ hoa, chữ thường, số, ký tự đặc biệt” đổi sang dấu tích xanh khi đạt; không gõ quá 20 ký tự (AC-01, BR-01) |
| AT-03 | Đang ở APP-50 | Bấm biểu tượng con mắt ở một ô | Chỉ ô đó hiện, ẩn mật khẩu; mặc định cả hai ô đều ẩn (AC-02, BR-08) |
| AT-04 | Hai ô trống | Bấm “Lưu mật khẩu” | MSG-50-01 dưới từng ô trống, không gửi máy chủ (E1, V-01) |
| AT-05 | Mật khẩu mới thiếu chữ hoa, hoặc thiếu ký tự đặc biệt, hoặc có dấu cách, hoặc dưới 8 ký tự | Bấm “Lưu mật khẩu” | MSG-50-02 dưới ô Mật khẩu mới (E2, V-02, BR-01) |
| AT-06 | Mật khẩu mới hợp lệ, xác nhận khác | Bấm “Lưu mật khẩu” | MSG-50-07 dưới ô Xác nhận (E3, V-03) |
| AT-07 | Mật khẩu mới giống mật khẩu hiện tại | Bấm “Lưu mật khẩu” | Máy chủ trả lỗi, hiện MSG-50-04 dưới ô Mật khẩu mới và xóa 2 ô (E4, V-05, BR-03) |
| AT-08 | Tài khoản chưa có mật khẩu (tạo qua Google) | Lưu mật khẩu bất kỳ hợp lệ | Không áp dụng quy tắc khác mật khẩu cũ (BR-03) |
| AT-09 | Mật khẩu hợp lệ, tài khoản có mật khẩu, nhiều thiết bị đang đăng nhập | Bấm “Lưu mật khẩu” | Lưu dạng băm, hủy phiên đặt lại, bộ đếm sai mật khẩu về 0, gỡ khóa tạm, đăng xuất mọi thiết bị, gửi email “Mật khẩu GoTogether của bạn vừa được thay đổi”, về APP-03 với toast MSG-50-03 và ô email điền sẵn (luồng chính 5 đến 7, BR-05, BR-06, BR-07) |
| AT-10 | Tài khoản Google chưa từng có mật khẩu, đặt qua “Quên mật khẩu?” ở APP-03 | Bấm “Lưu mật khẩu” | Không thiết bị nào bị đăng xuất, về APP-03 với toast MSG-50-03, có gửi email thông báo (A2 bước 3, BR-06, BR-07) |
| AT-11 | Email thông báo gửi lỗi | Lưu thành công | Việc đổi mật khẩu vẫn giữ (BR-07) |
| AT-12 | Mở từ APP-51 | Lưu thành công | Mọi thiết bị, kể cả thiết bị đang dùng, bị đăng xuất; người dùng đăng nhập lại ở APP-03 (BR-06) |
| AT-13 | Phiên đặt lại quá 10 phút hoặc đã dùng | Bấm “Lưu mật khẩu” | Popup MSG-50-05; “Gửi lại mã” mở APP-48 với email điền sẵn; mật khẩu không đổi (E5, V-04, BR-04) |
| AT-14 | Đã nhập nội dung | Bấm nút quay lại hoặc Back (Android) | Popup MSG-50-06; “Ở lại” đóng popup giữ nội dung (A1, AC-04) |
| AT-15 | Popup MSG-50-06 đang mở, luồng mở từ APP-03 | Bấm “Hủy” | Phiên đặt lại bị hủy, mật khẩu cũ giữ nguyên, về APP-03 (A1) |
| AT-16 | Popup MSG-50-06 đang mở, luồng mở từ APP-51 | Bấm “Hủy” | Về APP-51 (A1) |
| AT-17 | Đang xử lý | Bấm “Lưu mật khẩu” lần nữa | Nút khóa tạm, không gửi trùng (BR-08) |
| AT-18 | Mất mạng | Bấm “Lưu mật khẩu” | Banner MSG-50-08 (dùng MSG-47-01), giữ nguyên nội dung, mật khẩu chưa đổi (E6) |
| AT-19 | Máy chủ lỗi | Bấm “Lưu mật khẩu” | Banner MSG-47-08, giữ nguyên nội dung, mật khẩu chưa đổi (E6) |
| AT-20 | Đã lưu xong ở APP-50 | Dùng lại phiên đặt lại để lưu lần nữa | Máy chủ từ chối vì phiên chỉ dùng một lần (BR-04) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Nhận từ APP-04 | Mã phiên đặt lại mật khẩu, email. |
| Máy chủ | Mật khẩu mới đã băm; hủy phiên đặt lại; bộ đếm sai mật khẩu và khóa tạm; danh sách phiên đăng nhập (hủy toàn bộ); nhật ký bảo mật (thời gian, thiết bị). |

## 11. Yêu cầu phi chức năng riêng

- Mật khẩu chỉ gửi qua HTTPS, lưu dạng băm có muối, không ghi vào nhật ký.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| reset_password_submit | Kết quả bấm “Lưu mật khẩu” | Kết quả (thành công / trùng cũ / hết hạn / lỗi), tài khoản có mật khẩu trước đó hay không |
| reset_password_cancel | Xác nhận hủy ở MSG-50-06 |  |

## 13. Màn hình liên quan

- APP-04 – Nhập mã OTP (file `APP-04.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-51 – Đổi mật khẩu (file `APP-51.md`)
- APP-42 – Cài đặt (file `APP-42.md`)
- APP-48 – Quên mật khẩu (file `APP-48.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)

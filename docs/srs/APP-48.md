# APP-48 – Quên mật khẩu

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bắt đầu và tài khoản
- **Màn hình làm gì:** Bắt đầu đặt lại mật khẩu (hoặc tạo mật khẩu lần đầu) qua email.
- **Thành phần chính:** Ô Email đã đăng ký, nút Gửi mã xác nhận, liên kết Quay lại đăng nhập.
- **Ghi chú từ danh sách màn hình:** Gửi OTP đặt lại mật khẩu qua email rồi sang APP-04 (luồng 2). Email chưa đăng ký thì báo rõ. Tài khoản Google / Apple dùng được để đặt mật khẩu lần đầu (mở từ “Quên mật khẩu?” ở APP-03).
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (QĐ-42, QĐ-43) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, V-01, V-02, V-03, V-04, V-05, V-06.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-01, V-03, V-04, V-05.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-48 |
| Tên màn hình | Quên mật khẩu |
| Phân hệ | Bắt đầu và tài khoản |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng quên mật khẩu (chưa đăng nhập); người dùng đang đăng nhập bấm “Quên mật khẩu hiện tại?” ở APP-51 |
| Màn hình trước | APP-03 Đăng nhập (“Quên mật khẩu?”, popup MSG-03-04), APP-49 (popup MSG-49-06), APP-51 Đổi mật khẩu, APP-04 (quay lại ở luồng 2), APP-50 (popup MSG-50-05) |
| Màn hình tiếp theo | APP-04 Nhập mã OTP (luồng 2: đặt lại mật khẩu); APP-03 Đăng nhập (“Quay lại đăng nhập”); APP-51 (quay lại khi mở từ đó) |
| Màn hình liên quan | ADM-22 Tham số hệ thống (giới hạn gửi mã) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-48 bắt đầu luồng đặt lại mật khẩu: người dùng nhập Email đã đăng ký, bấm “Gửi mã xác nhận”, hệ thống gửi mã OTP qua email rồi chuyển sang APP-04 (luồng 2). Sau khi nhập đúng mã, người dùng đặt mật khẩu mới ở APP-50.

**Điều kiện trước**

- Có email đã đăng ký tài khoản GoTogether.

**Sự kiện kích hoạt**

- Bấm “Quên mật khẩu?” ở APP-03 hoặc trong popup MSG-03-04.
- Bấm “Quên mật khẩu?” trong popup MSG-49-06 ở APP-49.
- Bấm “Quên mật khẩu hiện tại?” ở APP-51.
- Bấm “Gửi lại mã” trong popup MSG-50-05 ở APP-50.

**Kết quả sau khi hoàn thành**

- Gửi mã thành công: mã OTP đặt lại mật khẩu đã gửi tới email, người dùng ở APP-04 luồng 2. Mật khẩu hiện tại chưa thay đổi (BR-05).

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị ô Email (điền sẵn nếu mang theo email từ APP-03, APP-49, APP-50 hoặc APP-51) và nút “Gửi mã xác nhận”.
2. Người dùng nhập email đã đăng ký.
3. Người dùng bấm “Gửi mã xác nhận”. App kiểm tra ô không trống và đúng định dạng email (V-01 → MSG-48-01, V-02 → MSG-48-02).
4. App gửi yêu cầu lên máy chủ. Máy chủ chuẩn hóa email (BR-03 của APP-49), kiểm tra email thuộc một tài khoản (V-03 → MSG-48-03), tài khoản không bị khóa do vi phạm (V-04 → MSG-01-05), chưa vượt giới hạn gửi mã (V-05 → MSG-48-04); tạo mã OTP mục đích “đặt lại mật khẩu” và gửi tới email.
5. App chuyển sang APP-04 ở luồng 2, mang theo email.

### Luồng thay thế – A1. Quay lại đăng nhập

1. Người dùng bấm “Quay lại đăng nhập” hoặc nút quay lại: về APP-03 (khi mở từ APP-51 thì về APP-51).

### Luồng thay thế – A2. Tài khoản chỉ đăng nhập bằng Google

1. Email thuộc tài khoản tạo qua Google, chưa có mật khẩu: vẫn gửi mã bình thường. Sau khi lưu ở APP-50, tài khoản có thêm mật khẩu, đăng nhập được bằng cả 2 cách (BR-04); lúc đó APP-42 hiện mục “Đổi mật khẩu”.

### Luồng thay thế – A3. (đã bỏ) Email chưa hoàn tất đăng ký

1. Bỏ theo QĐ-42: không còn bản đăng ký chưa kích hoạt.

### Luồng thay thế – A4. Mở từ APP-51 khi đang đăng nhập

1. Ô Email điền sẵn email của tài khoản và khóa không sửa được; ẩn liên kết “Quay lại đăng nhập” và “Đổi email” ở APP-04.
2. Mở từ APP-51 (quên mật khẩu hiện tại): sau khi đặt mật khẩu mới thành công ở APP-50, mọi thiết bị bị đăng xuất, kể cả thiết bị đang dùng (BR-06 của APP-50); người dùng đăng nhập lại ở APP-03.
4. Người dùng hủy ở APP-04 hoặc APP-50 (bấm quay lại): về đúng màn hình đã mở luồng (APP-51), không về APP-03.

### Luồng ngoại lệ – E1. Ô Email trống

1. Hiện MSG-48-01 dưới ô, không gửi máy chủ.

### Luồng ngoại lệ – E2. Sai định dạng email

1. Hiện MSG-48-02 dưới ô.

### Luồng ngoại lệ – E3. Email chưa đăng ký

1. Máy chủ không tìm thấy tài khoản: hiện MSG-48-03 dưới ô (BR-02).

### Luồng ngoại lệ – E4. Vượt giới hạn gửi mã

1. Hiện MSG-48-04 dưới ô kèm số phút phải chờ.

### Luồng ngoại lệ – E5. Tài khoản bị khóa do vi phạm

1. Hiện popup MSG-01-05 (thông báo khóa dùng chung), ở lại APP-48.

### Luồng ngoại lệ – E6. Không gửi được email

1. Hiện popup MSG-48-07, bấm “Thử lại” để gửi lại, hoặc “Đóng” để ở lại màn hình với nội dung đã nhập; lần lỗi này không tính vào giới hạn.

### Luồng ngoại lệ – E7. Mất mạng, máy chủ lỗi

1. Lỗi mạng: banner MSG-48-08 (dùng MSG-47-01); máy chủ lỗi: banner MSG-47-08. Giữ nguyên email đã nhập.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Ô Email theo cùng quy tắc với BR-03 của APP-49: nhận mọi email hợp lệ, bỏ khoảng trắng đầu, cuối, không phân biệt hoa thường; khi tìm tài khoản máy chủ dùng email chuẩn hóa (với Gmail: bỏ dấu chấm, bỏ phần từ dấu + trở đi, googlemail.com = gmail.com). |
| BR-02 | APP-48 báo rõ khi email chưa đăng ký (MSG-48-03) để người dùng biết nhập nhầm email. Rủi ro dò email đã đăng ký được chấp nhận vì APP-49 cũng báo email đã có tài khoản; giới hạn gửi mã theo email, thiết bị, IP (BR-03 của APP-04) hạn chế việc dò hàng loạt (QĐ-40). |
| BR-03 | Mỗi lần bấm “Gửi mã xác nhận” thành công tính vào giới hạn gửi mã chung của email (BR-03 của APP-04). |
| BR-04 | Tài khoản tạo qua Google hoặc Apple chưa có mật khẩu vẫn dùng được APP-48 để đặt mật khẩu lần đầu, từ “Quên mật khẩu?” ở APP-03 (QĐ-43; mục “Tạo mật khẩu” ở APP-42 đã bỏ). Lưu mật khẩu lần đầu không đăng xuất thiết bị nào (BR-06 của APP-50). |
| BR-05 | Yêu cầu đặt lại không làm thay đổi mật khẩu hiện tại và không đăng xuất thiết bị nào cho tới khi người dùng lưu mật khẩu mới ở APP-50. |
| BR-06 | Tài khoản đang bị khóa tạm do sai mật khẩu (BR-05 của APP-03) vẫn dùng được APP-48; đặt lại thành công thì gỡ khóa ngay. |
| BR-07 | Nút “Gửi mã xác nhận” khóa tạm trong lúc đang xử lý, tránh gửi trùng. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-48.jpg" width="250" alt="APP-48 – Quên mật khẩu">

_Quên mật khẩu_

### 5.1 Trạng thái: Mặc định (`forgot`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:58px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;right:24px;top:128px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Quên mật khẩu?</div><div style="position:absolute;left:24px;right:24px;top:172px;font-size:16px;font-weight:600;line-height:1.45;color:#6A7390">Nhập email đã đăng ký. GoTogether sẽ gửi mã xác nhận 6 số để bạn đặt mật khẩu mới.</div><div style="position:absolute;left:24px;top:252px;font-size:14px;font-weight:800;color:#1E2A4A">Email đã đăng ký</div><div style="position:absolute;left:24px;top:276px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #1E2A4A;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="white-space:nowrap;overflow:hidden">minhanh@gmail.com</span><span style="margin-left:auto;width:22px;height:22px;border-radius:50%;background:#E3D8C6;display:grid;place-items:center;flex:none"><svg width="10" height="10" viewBox="0 0 10 10"><path d="M2 2l6 6M8 2l-6 6" stroke="#FFFFFF" stroke-width="1.8" stroke-linecap="round"/></svg></span></div></div><div class="btn-p" style="position:absolute;left:24px;top:378px;width:327px">Gửi mã xác nhận</div><div style="position:absolute;left:24px;right:24px;top:458px;text-align:center;font-size:15px;font-weight:700;color:#6A7390"><b style="color:#1E2A4A;font-weight:900">Quay lại đăng nhập</b></div><div class="hi"></div><span class="pin" style="left:64px;top:62px">1</span><span class="pin" style="left:230px;top:130px">2</span><span class="pin" style="left:8px;top:176px">3</span><span class="pin" style="left:340px;top:288px">4</span><span class="pin" style="left:8px;top:392px">6</span><span class="pin" style="left:90px;top:456px">7</span></div>
```

### 5.2 Trạng thái: MSG-48-03 Email chưa đăng ký (`forgot-err`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:58px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;right:24px;top:128px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Quên mật khẩu?</div><div style="position:absolute;left:24px;right:24px;top:172px;font-size:16px;font-weight:600;line-height:1.45;color:#6A7390">Nhập email đã đăng ký. GoTogether sẽ gửi mã xác nhận 6 số để bạn đặt mật khẩu mới.</div><div style="position:absolute;left:24px;top:252px;font-size:14px;font-weight:800;color:#1E2A4A">Email đã đăng ký</div><div style="position:absolute;left:24px;top:276px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="white-space:nowrap;overflow:hidden">minh.anh@gmail.com</span><span style="margin-left:auto;width:22px;height:22px;border-radius:50%;background:#E3D8C6;display:grid;place-items:center;flex:none"><svg width="10" height="10" viewBox="0 0 10 10"><path d="M2 2l6 6M8 2l-6 6" stroke="#FFFFFF" stroke-width="1.8" stroke-linecap="round"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:338px;font-size:13.5px;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Email này chưa đăng ký tài khoản GoTogether.</div><div class="btn-p" style="position:absolute;left:24px;top:378px;width:327px">Gửi mã xác nhận</div><div style="position:absolute;left:24px;right:24px;top:458px;text-align:center;font-size:15px;font-weight:700;color:#6A7390"><b style="color:#1E2A4A;font-weight:900">Quay lại đăng nhập</b></div><div class="hi"></div><span class="pin" style="left:340px;top:340px">5</span></div>
```

## 6. Mô tả thành phần

> APP-48 có 1 ô nhập: Email đã đăng ký (mục 4).

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nút quay lại | Nút biểu tượng | Có | Không | Mũi tên quay lại | Về APP-03 (hoặc APP-51 nếu mở từ APP-51). |
| 2 | Tiêu đề | Text | Có | Không | “Quên mật khẩu?” | Có biểu tượng khóa phía trên; biểu tượng, tiêu đề, mô tả căn giữa. |
| 3 | Mô tả | Text | Có | Không | “Nhập email đã đăng ký. GoTogether sẽ gửi mã xác nhận 6 số để bạn đặt mật khẩu mới.” |  |
| 4 | Ô “Email đã đăng ký” | Ô nhập (input) | Có | Có | Trống hoặc email mang theo; gợi ý mờ “ten@email.com” | Bàn phím email, tối đa 100 ký tự (QĐ-73), có nút xóa nhanh. Khóa không sửa khi mở từ APP-51 (A4). |
| 5 | Dòng báo lỗi | Text | Không | Không | Ẩn | MSG-48-01 tới MSG-48-04, hiện dưới ô. |
| 6 | Nút “Gửi mã xác nhận” | Nút chính | Có | Không | “Gửi mã xác nhận” | Luôn bấm được (trừ lúc đang xử lý). Cố định dưới đáy màn hình. |
| 7 | Liên kết “Quay lại đăng nhập” | Nút chữ | Có (ẩn khi mở từ APP-51) | Không | “Quay lại đăng nhập” | Về APP-03 (A1). Nằm dưới nút “Gửi mã xác nhận”. |
| 8 | Thông báo | Popup | Không | Không | Ẩn | MSG-01-05, MSG-48-07. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Gõ vào ô Email | Bất kỳ | Ẩn dòng báo lỗi. |
| AC-02 | Bấm “Gửi mã xác nhận” | Không đang xử lý | Kiểm tra V-01, V-02; hợp lệ thì gửi máy chủ; thành công chuyển APP-04 luồng 2; lỗi theo E3 tới E7. |
| AC-03 | Bấm “Quay lại đăng nhập” hoặc nút quay lại | Bất kỳ | A1. |
| AC-04 | (đã bỏ) Bấm “Đăng ký” trong MSG-48-06 |  | Bỏ theo QĐ-42. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Ô Email không trống | Có ít nhất 1 ký tự sau khi bỏ khoảng trắng. | MSG-48-01 |
| V-02 | Định dạng email | Theo BR-01. | MSG-48-02 |
| V-03 | Email đã đăng ký (máy chủ) | Email chuẩn hóa thuộc một tài khoản. | MSG-48-03 |
| V-04 | Tài khoản không bị khóa do vi phạm (máy chủ) | Trạng thái khác “Bị khóa”. | MSG-01-05 |
| V-05 | Giới hạn gửi mã (máy chủ) | Chưa vượt BR-03 của APP-04. | MSG-48-04 |
| V-06 | Kết nối mạng | Có mạng khi gửi yêu cầu. | MSG-48-08 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-48-01 | Lỗi | Dòng báo lỗi dưới ô |  | Bạn nhập email đã đăng ký nhé. |  |
| MSG-48-02 | Lỗi | Dòng báo lỗi dưới ô |  | Email chưa đúng định dạng. Ví dụ: ten@email.com. |  |
| MSG-48-03 | Lỗi | Dòng báo lỗi dưới ô |  | Email này chưa đăng ký tài khoản GoTogether. |  |
| MSG-48-04 | Lỗi | Dòng báo lỗi dưới ô |  | Bạn đã yêu cầu mã quá nhiều lần. Thử lại sau {số phút} phút nhé. |  |
| MSG-48-05 | (đã gộp) | Dùng MSG-01-05 (thông báo khóa tài khoản dùng chung) |  |  |  |
| MSG-48-06 | (đã bỏ) | Bỏ theo QĐ-42: không còn email chưa hoàn tất đăng ký |  |  |  |
| MSG-48-07 | Lỗi | Popup | Chưa gửi được mã | Hệ thống chưa gửi được email xác nhận. Bạn thử lại sau ít phút nhé. | Đóng, Thử lại |
| MSG-48-08 | Lỗi | Banner đầu màn hình — dùng MSG-47-01 của APP-47 (không khóa app) | Mất kết nối mạng | Bạn kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại nhé. | Thử lại |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Mở từ “Quên mật khẩu?” ở APP-03 | Xem APP-48 | Tiêu đề “Quên mật khẩu?”, mô tả, ô “Email đã đăng ký”, nút “Gửi mã xác nhận”, liên kết “Quay lại đăng nhập” (STT 1 đến 7) |
| AT-02 | Mang theo email từ APP-03, APP-49 hoặc APP-50 | Mở APP-48 | Ô Email điền sẵn và sửa được (luồng chính 1) |
| AT-03 | Ô Email trống | Bấm “Gửi mã xác nhận” | MSG-48-01 dưới ô, không gửi máy chủ (E1, V-01) |
| AT-04 | Nhập email sai định dạng | Bấm “Gửi mã xác nhận” | MSG-48-02 dưới ô (E2, V-02) |
| AT-05 | Đang có lỗi dưới ô | Gõ vào ô Email | Dòng lỗi ẩn (AC-01) |
| AT-06 | Email đã đăng ký | Bấm “Gửi mã xác nhận” | Máy chủ gửi mã OTP đặt lại mật khẩu tới email, app chuyển sang APP-04 luồng 2 mang theo email; mật khẩu hiện tại không đổi, không thiết bị nào bị đăng xuất (luồng chính, BR-05) |
| AT-07 | Email nhập hoa thường, có khoảng trắng đầu cuối hoặc dạng Gmail có dấu chấm, phần + | Gửi mã | Máy chủ tìm tài khoản theo email chuẩn hóa và gửi mã (BR-01) |
| AT-08 | Email chưa đăng ký | Bấm “Gửi mã xác nhận” | MSG-48-03 dưới ô (E3, V-03, BR-02) |
| AT-09 | Đã yêu cầu mã vượt giới hạn | Bấm “Gửi mã xác nhận” | MSG-48-04 dưới ô kèm số phút phải chờ (E4, V-05, BR-03) |
| AT-10 | Mỗi lần gửi mã thành công | Gửi mã nhiều lần | Mỗi lần thành công tính vào giới hạn gửi mã chung của email (BR-03) |
| AT-11 | Tài khoản bị khóa do vi phạm | Bấm “Gửi mã xác nhận” | Popup MSG-01-05, ở lại APP-48, không gửi mã (E5, V-04) |
| AT-12 | Tài khoản đang bị khóa tạm do sai mật khẩu | Gửi mã, hoàn tất đặt lại ở APP-50 | Vẫn dùng được APP-48; đặt lại thành công thì gỡ khóa ngay (BR-06) |
| AT-13 | Email thuộc tài khoản chỉ đăng nhập bằng Google | Gửi mã | Vẫn gửi mã bình thường; lưu mật khẩu xong tài khoản đăng nhập được bằng cả 2 cách và APP-42 hiện “Đổi mật khẩu” (A2, BR-04) |
| AT-14 | Dịch vụ email lỗi | Bấm “Gửi mã xác nhận” | Popup MSG-48-07 có “Đóng”, “Thử lại”; “Đóng” giữ nội dung đã nhập; lần lỗi này không tính vào giới hạn gửi mã (E6) |
| AT-15 | Đang xử lý yêu cầu | Bấm “Gửi mã xác nhận” lần nữa | Nút khóa tạm, không gửi trùng (BR-07) |
| AT-16 | Mất mạng | Bấm “Gửi mã xác nhận” | Banner MSG-48-08 (dùng MSG-47-01), giữ nguyên email đã nhập (E7) |
| AT-17 | Máy chủ lỗi | Bấm “Gửi mã xác nhận” | Banner MSG-47-08, giữ nguyên email (E7) |
| AT-18 | Mở từ APP-03 | Bấm “Quay lại đăng nhập” hoặc nút quay lại | Về APP-03 (A1, AC-03) |
| AT-19 | Đang đăng nhập, mở từ “Quên mật khẩu?” ở APP-51 | Xem APP-48 | Ô Email điền sẵn email tài khoản và khóa không sửa được; ẩn “Quay lại đăng nhập”; nút quay lại về APP-51 (A4, STT 4, STT 7) |
| AT-20 | Mở từ APP-51, đã tới APP-04 hoặc APP-50 | Bấm quay lại để hủy | Về APP-51, không về APP-03; vẫn đăng nhập, mật khẩu giữ nguyên (A4 bước 4) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Nhận từ màn hình trước | Email (nếu có), màn hình nguồn. |
| Máy chủ | Tra tài khoản theo email chuẩn hóa; tạo mã OTP mục đích “đặt lại mật khẩu”; nhật ký gửi mã (giới hạn chung với APP-04). |
| Chuyển sang APP-04 | Email, mục đích “đặt lại mật khẩu”, màn hình nguồn. |

## 11. Yêu cầu phi chức năng riêng

- Email chứa mã tới hộp thư trong vòng 30 giây trong điều kiện bình thường.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| forgot_view | Mở APP-48 | Nguồn (login, lock_popup, register, change_password, reset_expired) |
| forgot_submit | Kết quả bấm “Gửi mã xác nhận” | Kết quả (thành công / chưa đăng ký / giới hạn / bị khóa / lỗi) |

## 13. Màn hình liên quan

- APP-51 – Đổi mật khẩu (file `APP-51.md`)
- APP-42 – Cài đặt (file `APP-42.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-49 – Đăng ký – Bước 1: Xác thực email (file `APP-49.md`)
- APP-04 – Nhập mã OTP (file `APP-04.md`)
- APP-50 – Đặt mật khẩu mới (file `APP-50.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)

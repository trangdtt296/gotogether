# APP-51 – Đổi mật khẩu

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 01/12/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Cá nhân và thông báo
- **Màn hình làm gì:** Đổi mật khẩu khi đang đăng nhập.
- **Thành phần chính:** Ô Mật khẩu hiện tại, liên kết “Quên mật khẩu?”, ô Mật khẩu mới, Xác nhận mật khẩu mới (có nút ẩn / hiện), danh sách điều kiện, nút Cập nhật mật khẩu.
- **Ghi chú từ danh sách màn hình:** Mở từ APP-42, chỉ với tài khoản có mật khẩu. Mật khẩu mới không trùng mật khẩu cũ. Sai mật khẩu hiện tại tính chung bộ đếm khóa tạm (ADM-22). Đổi xong đăng xuất các thiết bị khác. Hủy luồng quên mật khẩu thì quay lại APP-51.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-025, GT-068) · cập nhật 01/12/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, V-01, V-02, V-03, V-04, V-05, V-06, V-07, V-08.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-03, V-05, V-06, V-07.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-51 |
| Tên màn hình | Đổi mật khẩu |
| Phân hệ | Cá nhân và thông báo |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập, tài khoản có đặt mật khẩu |
| Màn hình trước | APP-42 Cài đặt (mục “Đổi mật khẩu”) |
| Màn hình tiếp theo | APP-42 Cài đặt (sau khi cập nhật thành công hoặc khi quay lại); APP-48 Quên mật khẩu (“Quên mật khẩu?”) |
| Màn hình liên quan | APP-03 (bộ đếm sai mật khẩu, BR-05), ADM-22 Tham số hệ thống |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-51 cho người dùng đang đăng nhập đổi mật khẩu: nhập Mật khẩu hiện tại, Mật khẩu mới, Xác nhận mật khẩu mới rồi bấm “Cập nhật mật khẩu”. Mật khẩu mới phải khác mật khẩu hiện tại. Đổi xong, các thiết bị khác đang đăng nhập bị đăng xuất, thiết bị hiện tại vẫn đăng nhập.

**Điều kiện trước**

- Người dùng đã đăng nhập.
- Tài khoản có đặt mật khẩu (BR-09 của APP-42).

**Sự kiện kích hoạt**

- Bấm “Đổi mật khẩu” ở APP-42.

**Kết quả sau khi hoàn thành**

- Cập nhật thành công: mật khẩu mới thay mật khẩu cũ, các thiết bị khác bị đăng xuất, email thông báo đã gửi; người dùng về APP-42 với toast MSG-51-06.

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị 3 ô trống: Mật khẩu hiện tại, Mật khẩu mới, Xác nhận mật khẩu mới; khung ghi chú về việc đăng xuất thiết bị khác; nút “Cập nhật mật khẩu” cố định dưới đáy.
2. Người dùng nhập mật khẩu hiện tại.
3. Người dùng nhập mật khẩu mới; danh sách điều kiện (“8–20 ký tự”, “Chữ hoa, chữ thường, số, ký tự đặc biệt”, “Khác mật khẩu hiện tại”) tự đánh dấu khi đạt.
4. Người dùng nhập lại ở ô Xác nhận mật khẩu mới.
5. Người dùng bấm “Cập nhật mật khẩu”. App kiểm tra trên máy V-01 tới V-04: không trống (MSG-51-01), mật khẩu mới hợp lệ (MSG-51-02), mật khẩu mới khác chuỗi đã nhập ở ô hiện tại (MSG-51-05), xác nhận khớp (MSG-51-07).
6. App gửi lên máy chủ. Máy chủ kiểm tra tài khoản không đang bị khóa tạm (V-05 → MSG-51-04), mật khẩu hiện tại đúng (V-06 → MSG-51-03) và mật khẩu mới khác mật khẩu hiện tại (V-07 → MSG-51-05), rồi lưu mật khẩu mới dạng băm.
7. Máy chủ đăng xuất tài khoản trên mọi thiết bị khác, cấp lại phiên cho thiết bị hiện tại (BR-05) và gửi email thông báo (BR-07 của APP-50).
8. App về APP-42, hiện toast MSG-51-06.

### Luồng thay thế – A1. Quên mật khẩu hiện tại

1. Người dùng bấm “Quên mật khẩu?”: app mở APP-48 với email của tài khoản điền sẵn và khóa (A4 của APP-48).
2. Đặt lại thành công ở APP-50 thì mọi thiết bị, kể cả thiết bị đang dùng, bị đăng xuất; người dùng đăng nhập lại ở APP-03 (đây là màn hình tiếp theo của APP-50, không phải của APP-51).
3. Người dùng hủy ở APP-48, APP-04 hoặc APP-50 (bấm quay lại, hoặc “Hủy” ở MSG-50-06): về APP-51, vẫn đăng nhập, mật khẩu giữ nguyên (A4 của APP-48, A1 của APP-50).

### Luồng thay thế – A2. Thoát khi đã nhập

1. Bấm nút quay lại hoặc Back (Android) khi có ô đã nhập: hiện xác nhận MSG-51-08. “Bỏ” thì về APP-42, mật khẩu không đổi; “Ở lại” thì đóng popup. Không có ô nào đã nhập thì về APP-42 ngay.

### Luồng ngoại lệ – E1. Lỗi kiểm tra trên máy

1. Ô trống, mật khẩu mới chưa đạt, trùng mật khẩu hiện tại hoặc xác nhận không khớp: hiện MSG-51-01, 02, 05, 07 dưới ô tương ứng, không gửi máy chủ.

### Luồng ngoại lệ – E2. Sai mật khẩu hiện tại

1. Máy chủ báo sai: hiện MSG-51-03 dưới ô Mật khẩu hiện tại kèm số lần thử còn lại, giữ nguyên nội dung các ô để người dùng sửa. Lần sai này tính vào bộ đếm sai mật khẩu của tài khoản (BR-04).

### Luồng ngoại lệ – E3. Tài khoản bị khóa tạm

1. Sai tới số lần tối đa liên tiếp (tính chung với APP-03), hoặc tài khoản đang trong thời gian khóa tạm: hiện popup MSG-51-04. Phiên trên thiết bị hiện tại không bị đăng xuất, nhưng không đổi được mật khẩu tới khi hết khóa; người dùng vẫn có thể bấm “Quên mật khẩu?” trong popup để đi luồng A1.

### Luồng ngoại lệ – E4. Mất mạng, máy chủ lỗi

1. Lỗi mạng: banner MSG-51-09 (dùng MSG-47-01); máy chủ lỗi: banner MSG-47-08. Giữ nguyên nội dung đã nhập, mật khẩu chưa thay đổi.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | APP-51 chỉ mở được khi tài khoản có đặt mật khẩu (BR-09 của APP-42). |
| BR-02 | Quy tắc mật khẩu mới giống BR-04 của APP-52: 8–20 ký tự, có ít nhất 1 chữ hoa, 1 chữ thường, 1 chữ số và 1 ký tự đặc biệt (ký tự không phải chữ cái, chữ số, ví dụ ! @ # $ % & *; chữ có dấu tính là chữ cái), không chứa dấu cách, phân biệt hoa thường (QĐ-70). Xác nhận phải giống hệt. |
| BR-03 | Mật khẩu mới phải khác mật khẩu hiện tại. App so ngay trên máy với chuỗi người dùng nhập ở ô Mật khẩu hiện tại; máy chủ kiểm tra lại bằng giá trị băm. |
| BR-04 | Nhập sai mật khẩu hiện tại tính vào bộ đếm sai mật khẩu chung của tài khoản (BR-05 của APP-03): sai đủ số lần tối đa liên tiếp (mặc định 5, ADM-22) thì tài khoản bị khóa đăng nhập bằng mật khẩu trong thời gian khóa tạm (mặc định 15 phút). Thiết bị đang dùng không bị đăng xuất. |
| BR-05 | Cập nhật thành công: các phiên đăng nhập trên thiết bị khác bị hủy; thiết bị hiện tại được cấp phiên mới và vẫn đăng nhập. Bộ đếm sai mật khẩu về 0. |
| BR-06 | Hệ thống gửi email thông báo bảo mật như BR-07 của APP-50. |
| BR-07 | Mỗi ô có nút ẩn / hiện riêng, mặc định ẩn. Nút “Cập nhật mật khẩu” khóa tạm trong lúc đang xử lý. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-51.jpg" width="250" alt="APP-51 – Đổi mật khẩu">

_Đổi mật khẩu_

### 5.1 Trạng thái: Đã nhập hợp lệ (`changepw`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Đổi mật khẩu</div></div><div style="position:absolute;left:24px;top:122px;font-size:14px;font-weight:800;color:#1E2A4A">Mật khẩu hiện tại <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:146px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">•••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;right:24px;top:212px;font-size:14.5px;font-weight:900;color:#E0402F">Quên mật khẩu?</div><div style="position:absolute;left:24px;top:262px;font-size:14px;font-weight:800;color:#1E2A4A">Mật khẩu mới <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:286px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span>Didaudo@26</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:350px;display:flex;flex-wrap:wrap;row-gap:6px"><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>8–20 ký tự</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>Chữ hoa, chữ thường, số, ký tự đặc biệt</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>Khác mật khẩu hiện tại</span></div><div style="position:absolute;left:24px;top:434px;font-size:14px;font-weight:800;color:#1E2A4A">Xác nhận mật khẩu mới <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:458px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">••••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;left:24px;top:534px;width:327px;box-sizing:border-box;border-radius:16px;background:#FFF1CC;padding:12px 14px;font-size:13.5px;font-weight:750;color:#1E2A4A;line-height:1.45">Sau khi đổi, các thiết bị khác đang đăng nhập tài khoản này sẽ bị đăng xuất.</div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div class="btn-p" style="height:50px">Cập nhật mật khẩu</div></div><div class="hi"></div><span class="pin" style="left:300px;top:60px">1</span><span class="pin" style="left:340px;top:158px">2</span><span class="pin" style="left:160px;top:210px">3</span><span class="pin" style="left:340px;top:298px">4</span><span class="pin" style="left:8px;top:350px">5</span><span class="pin" style="left:340px;top:470px">6</span><span class="pin" style="left:8px;top:538px">8</span><span class="pin" style="left:8px;top:742px">9</span></div>
```

### 5.2 Trạng thái: Sai mật khẩu hiện tại (MSG-51-03) (`changepw-err`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Đổi mật khẩu</div></div><div style="position:absolute;left:24px;top:122px;font-size:14px;font-weight:800;color:#1E2A4A">Mật khẩu hiện tại <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:146px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">•••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:210px;font-size:12px;line-height:1.25;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Mật khẩu hiện tại chưa đúng. Bạn còn 3 lần thử.</div><div style="position:absolute;right:24px;top:232px;font-size:14.5px;font-weight:900;color:#E0402F">Quên mật khẩu?</div><div style="position:absolute;left:24px;top:262px;font-size:14px;font-weight:800;color:#1E2A4A">Mật khẩu mới <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:286px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">••••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:350px;display:flex;flex-wrap:wrap;row-gap:6px"><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>8–20 ký tự</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>Chữ hoa, chữ thường, số, ký tự đặc biệt</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>Khác mật khẩu hiện tại</span></div><div style="position:absolute;left:24px;top:434px;font-size:14px;font-weight:800;color:#1E2A4A">Xác nhận mật khẩu mới <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:458px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">••••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;left:24px;top:534px;width:327px;box-sizing:border-box;border-radius:16px;background:#FFF1CC;padding:12px 14px;font-size:13.5px;font-weight:750;color:#1E2A4A;line-height:1.45">Sau khi đổi, các thiết bị khác đang đăng nhập tài khoản này sẽ bị đăng xuất.</div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div class="btn-p" style="height:50px">Cập nhật mật khẩu</div></div><div class="hi"></div><span class="pin" style="left:340px;top:210px">7</span></div>
```

## 6. Mô tả thành phần

> APP-51 có 3 ô nhập: Mật khẩu hiện tại (mục 2), Mật khẩu mới (mục 4), Xác nhận mật khẩu mới (mục 6).

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Thanh tiêu đề | Nút quay lại + text | Có | Không | “Đổi mật khẩu” | Nút quay lại theo A2. |
| 2 | Ô “Mật khẩu hiện tại” | Ô nhập mật khẩu | Có | Có | Trống; gợi ý mờ “Nhập mật khẩu hiện tại” | Tối đa 20 ký tự (QĐ-70), có nút ẩn / hiện. |
| 3 | Liên kết “Quên mật khẩu?” | Nút chữ | Có | Không | “Quên mật khẩu?” | Căn phải dưới ô Mật khẩu hiện tại. Mở APP-48 (A1). |
| 4 | Ô “Mật khẩu mới” | Ô nhập mật khẩu | Có | Có | Trống; gợi ý mờ “Nhập mật khẩu mới” | Tối đa 20 ký tự, có nút ẩn / hiện. |
| 5 | Danh sách điều kiện | Text | Có | Không | “8–20 ký tự”, “Chữ hoa, chữ thường, số, ký tự đặc biệt”, “Khác mật khẩu hiện tại” | Mỗi điều kiện đổi sang dấu tích xanh khi đạt. |
| 6 | Ô “Xác nhận mật khẩu mới” | Ô nhập mật khẩu | Có | Có | Trống; gợi ý mờ “Nhập lại mật khẩu mới” | Tối đa 20 ký tự, có nút ẩn / hiện riêng. |
| 7 | Dòng báo lỗi | Text | Không | Không | Ẩn | MSG-51-01, 02, 03, 05, 07 dưới ô tương ứng. |
| 8 | Khung ghi chú | Khung thông tin | Có | Không | “Sau khi đổi, các thiết bị khác đang đăng nhập tài khoản này sẽ bị đăng xuất.” |  |
| 9 | Nút “Cập nhật mật khẩu” | Nút chính, cố định dưới đáy | Có | Không | “Cập nhật mật khẩu” | Luôn bấm được (trừ lúc đang xử lý). |
| 10 | Thông báo | Toast / Popup | Không | Không | Ẩn | Popup MSG-51-04, MSG-51-08. Toast MSG-51-06 hiện ở APP-42. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Gõ vào một ô | Bất kỳ | Ẩn dòng báo lỗi của ô đó; ô Mật khẩu mới cập nhật danh sách điều kiện. |
| AC-02 | Bấm biểu tượng con mắt | Bất kỳ | Hiện / ẩn mật khẩu của đúng ô đó. |
| AC-03 | Bấm “Quên mật khẩu?” | Bất kỳ | Mở APP-48 (A1). |
| AC-04 | Bấm “Cập nhật mật khẩu” | Không đang xử lý | Kiểm tra V-01 tới V-04, gửi máy chủ; thành công về APP-42 với MSG-51-06; lỗi theo E2 tới E4. |
| AC-05 | Bấm nút quay lại hoặc Back (Android) | Bất kỳ | A2. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | 3 ô không trống | Mỗi ô có ít nhất 1 ký tự. | MSG-51-01 |
| V-02 | Mật khẩu mới hợp lệ | Theo BR-02. | MSG-51-02 |
| V-03 | Mật khẩu mới khác mật khẩu hiện tại (trên máy) | Khác chuỗi ở ô Mật khẩu hiện tại (BR-03). | MSG-51-05 |
| V-04 | Xác nhận khớp | Giống hệt Mật khẩu mới. | MSG-51-07 |
| V-05 | Tài khoản không bị khóa tạm (máy chủ) | Theo BR-04. | MSG-51-04 |
| V-06 | Mật khẩu hiện tại đúng (máy chủ) | Khớp mật khẩu đang lưu. | MSG-51-03 |
| V-07 | Mật khẩu mới khác mật khẩu hiện tại (máy chủ) | So bằng giá trị băm (BR-03). | MSG-51-05 |
| V-08 | Kết nối mạng | Có mạng khi gửi yêu cầu. | MSG-51-09 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-51-01 | Lỗi | Dòng báo lỗi dưới ô |  | Bạn nhập {mật khẩu hiện tại / mật khẩu mới / xác nhận mật khẩu mới} nhé. |  |
| MSG-51-02 | Lỗi | Dòng báo lỗi dưới ô |  | Mật khẩu cần 8–20 ký tự, có chữ hoa, chữ thường, số và ký tự đặc biệt, không chứa dấu cách. |  |
| MSG-51-03 | Lỗi | Dòng báo lỗi dưới ô |  | Mật khẩu hiện tại chưa đúng. Bạn còn {n} lần thử. |  |
| MSG-51-04 | Lỗi | Popup | Tạm khóa đổi mật khẩu | Bạn đã nhập sai mật khẩu {số lần tối đa} lần. Bạn thử lại sau {số phút} phút, hoặc đặt lại mật khẩu qua email nhé. | Quên mật khẩu?, Đã hiểu |
| MSG-51-05 | Lỗi | Dòng báo lỗi dưới ô |  | Mật khẩu mới phải khác mật khẩu hiện tại. |  |
| MSG-51-06 | Thông báo | Toast ở APP-42, tự ẩn sau 3 giây |  | Đã cập nhật mật khẩu. Các thiết bị khác đã được đăng xuất. |  |
| MSG-51-07 | Lỗi | Dòng báo lỗi dưới ô |  | Mật khẩu xác nhận chưa khớp. |  |
| MSG-51-08 | Xác nhận | Popup | Bỏ đổi mật khẩu? | Mật khẩu của bạn sẽ giữ nguyên. | Ở lại, Bỏ |
| MSG-51-09 | Lỗi | Banner đầu màn hình — dùng MSG-47-01 của APP-47 (không khóa app) | Mất kết nối mạng | Bạn kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại nhé. | Thử lại |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Tài khoản có mật khẩu, mở từ APP-42 | Xem APP-51 | 3 ô trống: mật khẩu hiện tại, mật khẩu mới, xác nhận; liên kết “Quên mật khẩu?” căn phải dưới ô hiện tại; khung ghi chú đăng xuất thiết bị khác; nút “Cập nhật mật khẩu” cố định dưới đáy (luồng chính 1, STT 1 đến 9) |
| AT-02 | Tài khoản chưa có mật khẩu | Gọi mở APP-51 hoặc đổi mật khẩu trực tiếp | Không mở được, máy chủ từ chối (BR-01) |
| AT-03 | Đang gõ mật khẩu mới | Xem danh sách điều kiện | “8–20 ký tự”, “Chữ hoa, chữ thường, số, ký tự đặc biệt”, “Khác mật khẩu hiện tại” đổi sang dấu tích xanh khi đạt (luồng chính 3, AC-01) |
| AT-04 | Đang ở APP-51 | Bấm biểu tượng con mắt ở một ô | Chỉ ô đó hiện, ẩn mật khẩu; mặc định cả ba ô ẩn (AC-02, BR-07) |
| AT-05 | 3 ô trống | Bấm “Cập nhật mật khẩu” | MSG-51-01 dưới từng ô trống, không gửi máy chủ (E1, V-01) |
| AT-06 | Mật khẩu mới không đạt quy tắc | Bấm “Cập nhật mật khẩu” | MSG-51-02 dưới ô mật khẩu mới (E1, V-02, BR-02) |
| AT-07 | Mật khẩu mới giống chuỗi ở ô hiện tại | Bấm “Cập nhật mật khẩu” | MSG-51-05 dưới ô mật khẩu mới, không gửi máy chủ (E1, V-03, BR-03) |
| AT-08 | Xác nhận khác mật khẩu mới | Bấm “Cập nhật mật khẩu” | MSG-51-07 dưới ô xác nhận (E1, V-04) |
| AT-09 | Mật khẩu hiện tại sai, còn lần thử | Bấm “Cập nhật mật khẩu” | MSG-51-03 dưới ô hiện tại kèm số lần thử còn lại, giữ nguyên nội dung các ô, tính vào bộ đếm sai mật khẩu của tài khoản (E2, V-06, BR-04) |
| AT-10 | Sai mật khẩu hiện tại tới số lần tối đa (mặc định 5, ADM-22) tính chung với APP-03 | Bấm “Cập nhật mật khẩu” | Popup MSG-51-04 có “Quên mật khẩu?”, “Đã hiểu”; tài khoản khóa tạm (mặc định 15 phút); thiết bị đang dùng không bị đăng xuất (E3, V-05, BR-04) |
| AT-11 | Tài khoản đang trong thời gian khóa tạm | Nhập đúng mật khẩu hiện tại và gửi | Máy chủ vẫn từ chối, popup MSG-51-04 (E3, V-05) |
| AT-12 | Mật khẩu hiện tại đúng, mật khẩu mới hợp lệ và khác | Bấm “Cập nhật mật khẩu” | Lưu dạng băm, hủy phiên trên thiết bị khác, thiết bị hiện tại được cấp phiên mới và vẫn đăng nhập, bộ đếm sai về 0, gửi email thông báo, về APP-42 với toast MSG-51-06 (luồng chính 6 đến 8, BR-05, BR-06) |
| AT-13 | Gọi đổi mật khẩu trực tiếp lên máy chủ với mật khẩu mới giống mật khẩu hiện tại | Gửi yêu cầu | Máy chủ từ chối với MSG-51-05 (V-07) |
| AT-14 | Đang ở APP-51 | Bấm “Quên mật khẩu?” | Mở APP-48 với email tài khoản điền sẵn và khóa (A1, AC-03) |
| AT-15 | Đặt lại thành công qua “Quên mật khẩu?” | Hoàn tất ở APP-50 | Mọi thiết bị, kể cả thiết bị đang dùng, bị đăng xuất; người dùng đăng nhập lại ở APP-03 (A1 bước 2) |
| AT-16 | Đang ở luồng quên mật khẩu | Bấm quay lại ở APP-48, APP-04 hoặc “Hủy” ở MSG-50-06 | Về APP-51, vẫn đăng nhập, mật khẩu giữ nguyên (A1 bước 3) |
| AT-17 | Có ô đã nhập | Bấm nút quay lại hoặc Back (Android) | Popup MSG-51-08; “Bỏ” về APP-42, mật khẩu không đổi; “Ở lại” đóng popup (A2, AC-05) |
| AT-18 | Chưa nhập ô nào | Bấm nút quay lại | Về APP-42 ngay, không hỏi (A2) |
| AT-19 | Đang xử lý | Bấm “Cập nhật mật khẩu” lần nữa | Nút khóa tạm, không gửi trùng (BR-07) |
| AT-20 | Mất mạng | Bấm “Cập nhật mật khẩu” | Banner MSG-51-09 (dùng MSG-47-01), giữ nguyên nội dung, mật khẩu chưa đổi (E4, V-08) |
| AT-21 | Máy chủ lỗi | Bấm “Cập nhật mật khẩu” | Banner MSG-47-08, giữ nguyên nội dung (E4) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Mật khẩu đã băm, bộ đếm sai mật khẩu, thời điểm hết khóa tạm, danh sách phiên đăng nhập theo thiết bị, nhật ký bảo mật. |

## 11. Yêu cầu phi chức năng riêng

- Mật khẩu chỉ gửi qua HTTPS, lưu dạng băm có muối, không ghi vào nhật ký.
- Kết quả cập nhật trả về trong vòng 2 giây trong điều kiện mạng bình thường.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| change_password_view | Mở APP-51 |  |
| change_password_submit | Kết quả bấm “Cập nhật mật khẩu” | Kết quả (thành công / sai mật khẩu hiện tại / trùng / khóa tạm / lỗi) |

## 13. Màn hình liên quan

- APP-42 – Cài đặt (file `APP-42.md`)
- APP-48 – Quên mật khẩu (file `APP-48.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)
- APP-50 – Đặt mật khẩu mới (file `APP-50.md`)

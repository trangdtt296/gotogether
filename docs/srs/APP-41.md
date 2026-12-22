# APP-41 – Chỉnh sửa hồ sơ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Cá nhân và thông báo
- **Màn hình làm gì:** Sửa thông tin cá nhân.
- **Thành phần chính:** Tên hiển thị, ảnh, ngày sinh (chỉ đọc), giới tính, thành phố chính, nút Lưu thay đổi.
- **Ghi chú từ danh sách màn hình:** Cùng quy tắc với APP-05. Ngày sinh không tự sửa được; cần sửa thì gửi yêu cầu qua APP-43 (QĐ-48).
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (QĐ-48, GT-056) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-04.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-41 |
| Tên màn hình | Chỉnh sửa hồ sơ |
| Phân hệ | Cá nhân và thông báo |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-40 |
| Màn hình tiếp theo | APP-40 |
| Màn hình liên quan | APP-05 (cùng quy tắc) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-41 sửa ảnh đại diện, tên hiển thị, giới tính, thành phố chính. Ngày sinh chỉ hiển thị, không sửa được sau khi đã lưu ở APP-05 (QĐ-48). Mọi quy tắc nhập và kiểm tra khác giống APP-05.

**Sự kiện kích hoạt**

- Bấm “Sửa” ở APP-40.

**Kết quả sau khi hoàn thành**

- Hồ sơ được cập nhật.

## 3. Luồng xử lý

### Luồng chính

1. Form điền sẵn thông tin hiện tại.
2. Người dùng sửa, bấm “Lưu thay đổi”: kiểm tra như APP-05, lưu, về APP-40 với toast MSG-41-01.

### Luồng thay thế – A1. Thoát khi có thay đổi chưa lưu

1. Hỏi bỏ thay đổi (MSG-41-02).

### Luồng ngoại lệ – E1. Lỗi kiểm tra

1. Như E1 tới E6 của APP-05. Ngày sinh không sửa được nên không phát sinh lỗi độ tuổi ở APP-41.

### Luồng ngoại lệ – E2. Mất mạng khi lưu

1. Hiện banner MSG-41-03 (dùng MSG-47-01) ở đầu màn hình, giữ nguyên nội dung đang sửa, cho bấm “Thử lại”.

### Luồng ngoại lệ – E3. Máy chủ lỗi khi lưu

1. Hiện banner MSG-47-08 của APP-47 (QĐ-16), giữ nguyên nội dung đang sửa.

### Luồng ngoại lệ – E4. Tải ảnh đại diện thất bại

1. Hiện MSG-41-05; các thông tin chữ vẫn lưu được, ảnh giữ nguyên ảnh cũ.

### Luồng ngoại lệ – E5. Danh sách trống (trạng thái rỗng)

1. Không có danh sách; biểu mẫu luôn điền sẵn hồ sơ hiện tại. Chưa tải được hồ sơ thì các ô để trống và nút Lưu khóa.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Quy tắc các trường như BR-01 tới BR-10 của APP-05. |
| BR-02 | Nút “Lưu thay đổi” chỉ bấm được khi có thay đổi. |
| BR-03 | Tên đăng nhập, email, mật khẩu và liên kết Google / Apple không sửa ở đây: xem và quản lý ở APP-42 (đổi mật khẩu ở APP-51). |
| BR-04 | Ngày sinh bị khóa sau khi lưu ở APP-05 (QĐ-48): ô ngày sinh hiện dạng chỉ đọc kèm dòng “Cần sửa ngày sinh? Gửi yêu cầu qua Báo cáo sự cố và Hỗ trợ” (mở APP-43, danh mục “Khác”). Đội vận hành sửa trên ADM-16 sau khi xác minh; máy chủ vẫn kiểm tra tuổi theo BR-11 của APP-05. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-41.jpg" width="250" alt="APP-41 – Chỉnh sửa hồ sơ">

_Chỉnh sửa hồ sơ_

### 5.1 Trạng thái: Sửa hồ sơ (`editp`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;right:24px;top:104px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em"></div><div style="position:absolute;left:24px;right:24px;top:144px;font-size:15.5px;font-weight:600;color:#6A7390"></div><div style="position:absolute;left:143px;top:178px"><div style="width:88px;height:88px;border-radius:50%;background:#FF5A47;display:grid;place-items:center;color:#fff;font-size:30px;font-weight:900">MA</div><div style="position:absolute;right:-4px;bottom:0;width:30px;height:30px;border-radius:50%;background:#1E2A4A;box-shadow:0 0 0 3px #FFF8EE;display:grid;place-items:center"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"><path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/></svg></div></div><div style="position:absolute;left:0;right:0;top:274px;text-align:center;font-size:14px;font-weight:900;color:#E0402F">Đổi ảnh</div><div style="position:absolute;left:24px;top:306px;font-size:14px;font-weight:800;color:#1E2A4A">Tên hiển thị <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:330px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span>Minh Anh</span></div></div><div style="position:absolute;right:24px;top:392px;font-size:13px;font-weight:700;color:#6A7390">8/30</div><div style="position:absolute;left:24px;top:414px;font-size:14px;font-weight:800;color:#1E2A4A">Ngày sinh <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:438px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span>12/08/2005</span><span style="margin-left:auto;line-height:0"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2" stroke-linecap="round"><rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/></svg></span></div></div><div style="position:absolute;left:24px;top:500px;font-size:13px;font-weight:700;color:#6A7390">Ngày sinh và giới tính không hiển thị công khai.</div><div style="position:absolute;left:24px;top:526px;font-size:14px;font-weight:800;color:#1E2A4A">Giới tính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:550px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Nam</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#1E2A4A;color:#FFFFFF">Nữ</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Khác</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Không nói</div></div><div style="position:absolute;left:24px;top:624px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố chính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:648px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#1E2A4A;color:#FFFFFF">Hà Nội</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">TP.HCM</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Đà Nẵng</div></div><div class="btn-p" style="position:absolute;left:24px;top:730px;width:327px;height:52px">Lưu thay đổi</div><div class="hi"></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Chỉnh sửa hồ sơ</div></div><span class="pin" style="left:8px;top:186px">1</span><span class="pin" style="left:8px;top:738px">2</span></div>
```

## 6. Mô tả thành phần

> APP-41 có các trường nhập giống APP-05.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Các trường hồ sơ | Như APP-05 | Có | Có | Thông tin hiện tại | Ảnh, tên, giới tính, thành phố chính; ngày sinh chỉ đọc (BR-04). |
| 2 | Nút “Lưu thay đổi” | Nút chính | Có | Không |  | Theo BR-02. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Lưu thay đổi” | Có thay đổi | Lưu, về APP-40. |
| AC-02 | Quay lại | Bất kỳ | A1 nếu có thay đổi. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Như APP-05 (trừ ngày sinh, BR-04) |  | MSG-05-01 tới MSG-05-12 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-41-01 | Thông báo | Toast |  | Đã lưu hồ sơ. |  |
| MSG-41-02 | Xác nhận | Popup | Bỏ thay đổi? | Các thay đổi chưa lưu sẽ mất. | Ở lại, Bỏ |
| MSG-41-03 | Lỗi | Banner đầu màn hình — dùng MSG-47-01 của APP-47 (không khóa app) | Mất kết nối mạng | Chưa lưu được thay đổi. Bạn kiểm tra mạng rồi thử lại nhé. | Hủy, Thử lại |
| MSG-41-04 | (đã bỏ) | Máy chủ lỗi dùng banner MSG-47-08 của APP-47 (QĐ-16, GT-056) |  |  |  |
| MSG-41-05 | Lỗi | Dòng báo lỗi dưới ảnh |  | Chưa tải được ảnh đại diện. Các thông tin khác đã lưu. |  |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Mở APP-41 từ APP-40 | Xem form | Ảnh, tên, giới tính, thành phố chính điền sẵn thông tin hiện tại; ngày sinh chỉ đọc kèm dòng “Cần sửa ngày sinh? Gửi yêu cầu qua Báo cáo sự cố và Hỗ trợ” (luồng chính, BR-04) |
| AT-02 | Chưa sửa gì | Xem nút “Lưu thay đổi” | Nút bị khóa, chỉ bấm được khi có thay đổi (BR-02) |
| AT-03 | Đã sửa một trường | Xem nút “Lưu thay đổi” | Nút bấm được; sửa lại đúng giá trị cũ thì nút khóa lại (BR-02) |
| AT-04 | Sửa tên hợp lệ | Bấm “Lưu thay đổi” | Lưu, về APP-40 với toast MSG-41-01 “Đã lưu hồ sơ.”, APP-40 hiện tên mới (AC-01, luồng chính) |
| AT-05 | Xóa trống tên, hoặc nhập tên chứa ký tự lạ | Bấm “Lưu thay đổi” | Lỗi MSG-05-01, MSG-05-03 dưới ô tên, không gửi máy chủ (E1, V-01) |
| AT-06 | Đang xem APP-41 | Thử sửa ngày sinh | Không sửa được; gửi ngày sinh trực tiếp lên máy chủ cũng không đổi, máy chủ chỉ nhận tên, giới tính, thành phố, ảnh (BR-04) |
| AT-07 | Hồ sơ chưa tạo ở APP-05 | Gọi lưu hồ sơ | Máy chủ trả lỗi 409, không lưu (ba-notes 12/12/2026) |
| AT-08 | Có thay đổi chưa lưu | Bấm quay lại hoặc Back của máy | Popup MSG-41-02 “Bỏ thay đổi?”; “Ở lại” đóng popup giữ nội dung, “Bỏ” về APP-40 và hồ sơ không đổi (A1, AC-02) |
| AT-09 | Không có thay đổi | Bấm quay lại | Về APP-40 ngay, không hỏi (AC-02) |
| AT-10 | Đổi ảnh và ảnh tải lên thất bại | Bấm “Lưu thay đổi” | Hiện MSG-41-05 dưới ảnh; thông tin chữ vẫn lưu, ảnh giữ ảnh cũ (E4) |
| AT-11 | Mất mạng khi lưu | Bấm “Lưu thay đổi” | Banner MSG-41-03 (dùng MSG-47-01) có “Hủy”, “Thử lại”; giữ nguyên nội dung đang sửa (E2) |
| AT-12 | Máy chủ lỗi khi lưu | Bấm “Lưu thay đổi” | Banner MSG-47-08, giữ nguyên nội dung đang sửa (E3) |
| AT-13 | Chưa tải được hồ sơ | Mở APP-41 | Các ô để trống và nút Lưu khóa (E5) |
| AT-14 | Đang xem APP-41 | Tìm tên đăng nhập, email, mật khẩu | Không có ở đây; xem và quản lý ở APP-42 (BR-03) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Hồ sơ người dùng. |

## 11. Yêu cầu phi chức năng riêng

- Ảnh đại diện nén xuống tối đa 1.000 px cạnh dài trước khi tải lên.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| profile_edit | Lưu hồ sơ | Các trường đã đổi |

## 13. Màn hình liên quan

- APP-40 – Hồ sơ cá nhân (file `APP-40.md`)
- APP-05 – Tạo hồ sơ (file `APP-05.md`)

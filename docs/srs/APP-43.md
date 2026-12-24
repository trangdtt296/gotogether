# APP-43 – Báo cáo sự cố và Hỗ trợ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Cá nhân và thông báo
- **Màn hình làm gì:** Kênh duy nhất để người dùng gửi phản hồi cho đội vận hành.
- **Thành phần chính:** Chọn 1 trong 5 danh mục (có mục “Khác”), mô tả 10–500 ký tự, đính kèm tối đa 3 ảnh, ghi chú tự gửi kèm ID tài khoản và thiết bị, nút Gửi báo cáo cố định dưới đáy.
- **Ghi chú từ danh sách màn hình:** Màn hình độc lập toàn màn hình, mở từ Cài đặt (không dùng bảng trượt).
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-020, GT-056) · cập nhật 23/12/2026 (KAN-83)

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, V-01, V-02, V-03, V-04, V-05.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-43 |
| Tên màn hình | Báo cáo sự cố và Hỗ trợ |
| Phân hệ | Cá nhân và thông báo |
| Nền tảng | App iOS, Android (chỉ hướng dọc); màn hình độc lập toàn màn hình (Full Screen), không dùng bảng trượt |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-42 Cài đặt, APP-39 (thông báo “Đội vận hành trả lời báo cáo”) |
| Màn hình tiếp theo | APP-42 Cài đặt |
| Màn hình liên quan | ADM-15 Báo cáo và hỗ trợ |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-43 là kênh duy nhất để người dùng gửi phản hồi và báo cáo cho đội vận hành. Mở từ mục “Báo cáo sự cố và Hỗ trợ” trong Cài đặt (APP-42).

Màn hình này thay cho chức năng báo cáo vi phạm đặt trên thẻ nhiệm vụ ở bản trước (QĐ-11). Gom về một chỗ thì người dùng dễ tìm khi cần, và đội vận hành nhận báo cáo theo cùng một biểu mẫu.

**Điều kiện trước**

- Người dùng đã đăng nhập và đang ở APP-42.

**Sự kiện kích hoạt**

- Bấm mục “Báo cáo sự cố và Hỗ trợ” ở APP-42.

**Kết quả sau khi hoàn thành**

- Báo cáo đã nằm trong hàng chờ xử lý của Admin Portal, kèm định danh tài khoản và thông tin thiết bị.

## 3. Luồng xử lý

### Luồng chính

1. App mở màn hình độc lập toàn màn hình với thanh tiêu đề “Báo cáo sự cố và Hỗ trợ” và nút quay lại.
2. Người dùng chọn một danh mục vấn đề trong 5 danh mục (BR-01). Bắt buộc.
3. Người dùng nhập mô tả chi tiết, từ 10 tới 500 ký tự. Bắt buộc.
4. Người dùng đính kèm tối đa 3 hình ảnh minh họa. Không bắt buộc.
5. Bấm “Gửi báo cáo” (nút cố định dưới đáy màn hình): app gửi kèm định danh tài khoản và thông tin thiết bị (BR-05), quay về APP-42 và hiện MSG-43-01.

### Luồng thay thế – A1. Đính kèm ảnh

1. Bấm ô “Thêm ảnh” trong hàng ngang ảnh đính kèm: mở thư viện ảnh của máy, chọn tối đa 3 ảnh.
2. Ảnh hiện thành hàng ngang các ô vuông, mỗi ảnh có nút xóa. Đủ 3 ảnh thì ô thêm ảnh bị ẩn.

### Luồng thay thế – A2. Hủy giữa chừng

1. Bấm nút quay lại (hoặc Back của Android, vuốt lùi của iOS): nếu đã nhập nội dung thì hỏi MSG-43-04 trước khi bỏ.

### Luồng thay thế – A3. Xem phản hồi của đội vận hành (GT-020)

1. Đầu màn hình có nút chữ “Báo cáo của tôi (n)”: mở danh sách báo cáo đã gửi, mỗi dòng có danh mục, thời điểm gửi và trạng thái (Đã gửi / Đang xử lý / Đã phản hồi / Đã đóng).
2. Đội vận hành trả lời ở ADM-15: người dùng nhận thông báo luôn gửi “Đội vận hành trả lời báo cáo sự cố” (APP-39); bấm vào mở APP-43 ở danh sách này, báo cáo đó mở sẵn với nội dung trả lời.
3. Người dùng chỉ đọc phản hồi; muốn bổ sung thì gửi báo cáo mới.

### Luồng ngoại lệ – E1. Mất mạng khi gửi

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (QĐ-16, GT-056), không khóa app, giữ nguyên nội dung đã nhập, cho bấm “Thử lại”.

### Luồng ngoại lệ – E2. Máy chủ lỗi hoặc quá thời gian chờ

1. Máy chủ trả lỗi hoặc không phản hồi trong 15 giây: hiện banner MSG-47-08 của APP-47 (QĐ-16), giữ nguyên nội dung đã nhập và ảnh đã chọn, cho bấm “Thử lại”. Báo cáo chưa được tạo nên không tính vào giới hạn BR-06. Nếu máy chủ thực ra đã lưu, bấm “Thử lại” với cùng nội dung không tạo báo cáo thứ hai (app gửi kèm mã lần gửi).

### Luồng ngoại lệ – E3. Ảnh quá nặng hoặc sai định dạng

1. Hiện MSG-43-05 và không thêm ảnh đó.

### Luồng ngoại lệ – E4. Danh sách trống (trạng thái rỗng)

1. Biểu mẫu trống ở lần mở đầu; chưa đính kèm ảnh thì hàng ảnh chỉ có ô “Thêm ảnh”.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Năm danh mục vấn đề: Sự cố an toàn tại địa điểm; Lỗi thông tin hoặc GPS của nhiệm vụ; Vấn đề thanh toán hoặc vé; Lỗi kỹ thuật ứng dụng; Khác (mọi vấn đề còn lại, kể cả báo cáo nội dung không phù hợp như tên nhóm, ảnh nhóm, ảnh đại diện, ảnh kép). Chọn một danh mục là bắt buộc (MSG-43-06). |
| BR-02 | Mô tả chi tiết bắt buộc, từ 10 tới 500 ký tự (MSG-43-07, MSG-43-08). |
| BR-03 | Đính kèm tối đa 3 ảnh, mỗi ảnh không quá 10 MB, định dạng JPG hoặc PNG (MSG-43-05). |
| BR-04 | Danh mục “Sự cố an toàn tại địa điểm” được đội vận hành ưu tiên xử lý trước trên Admin Portal. |
| BR-05 | Hệ thống tự đính kèm định danh tài khoản, phiên bản app, hệ điều hành và model máy để phục vụ kiểm tra. Người dùng được thông báo việc này bằng một dòng chữ nhỏ ở cuối biểu mẫu, ngay trên nút gửi. Mã tài khoản hiện dạng GT-xxxxxx, ghép từ id tài khoản đủ 6 chữ số (id 123 là GT-000123). |
| BR-06 | Mỗi tài khoản gửi tối đa 5 báo cáo trong 24 giờ để tránh spam hàng chờ (MSG-43-09). Tham số cấu hình ở ADM-22. |
| BR-07 | Báo cáo không hiện công khai và không thông báo cho bất kỳ người dùng nào khác. |
| BR-08 | Phản hồi của đội vận hành (GT-020): mỗi báo cáo có trạng thái Đã gửi → Đang xử lý → Đã phản hồi → Đã đóng (đổi ở ADM-15). Khi đội vận hành gửi phản hồi, người gửi nhận thông báo luôn gửi (BR-05 của APP-39) và đọc phản hồi ở “Báo cáo của tôi” (A3). |
| BR-09 | Phạm vi MVP (QĐ-65): danh mục “Vấn đề thanh toán hoặc vé” tạm ẩn vì chưa có thanh toán; phát triển sau. |
| BR-10 | Tài khoản xóa vĩnh viễn (BR-03 của APP-42): xóa ảnh đính kèm, thông tin máy và liên kết tới tài khoản; giữ danh mục và nội dung để đội vận hành xử lý tiếp. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: Màn hình độc lập toàn màn hình (mở từ Cài đặt) (`report`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Báo cáo sự cố và Hỗ trợ</div></div><div style="position:absolute;left:24px;right:24px;top:104px"><div style="font-size:13.5px;font-weight:650;color:#6A7390;margin:2px 0 10px">Đội vận hành sẽ xem và phản hồi qua thông báo trong app.</div><div style="font-size:13px;font-weight:900;color:#1E2A4A;margin-bottom:2px">Danh mục vấn đề <span style="color:#E0402F">*</span></div><div style="height:46px;display:flex;align-items:center;gap:11px;border-bottom:1.5px solid #F0E4D2"><svg width="22" height="22" viewBox="0 0 24 24" style="flex:none"><circle cx="12" cy="12" r="11" fill="#FF5A47"/><circle cx="12" cy="12" r="4.5" fill="#fff"/></svg><span style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.2">Sự cố an toàn tại địa điểm</span></div><div style="height:46px;display:flex;align-items:center;gap:11px;border-bottom:1.5px solid #F0E4D2"><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8;margin:0 1px;flex:none"></span><span style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.2">Lỗi thông tin hoặc GPS của nhiệm vụ</span></div><div style="height:46px;display:flex;align-items:center;gap:11px;border-bottom:1.5px solid #F0E4D2"><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8;margin:0 1px;flex:none"></span><span style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.2">Vấn đề thanh toán hoặc vé</span></div><div style="height:46px;display:flex;align-items:center;gap:11px;border-bottom:1.5px solid #F0E4D2"><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8;margin:0 1px;flex:none"></span><span style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.2">Lỗi kỹ thuật ứng dụng</span></div><div style="height:46px;display:flex;align-items:center;gap:11px;border-bottom:1.5px solid #F0E4D2"><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8;margin:0 1px;flex:none"></span><span style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.2">Khác</span></div><div style="display:flex;justify-content:space-between;align-items:baseline;margin:12px 0 4px"><span style="font-size:13px;font-weight:900;color:#1E2A4A">Mô tả chi tiết <span style="color:#E0402F">*</span></span><span style="font-size:12px;font-weight:800;color:#6A7390">86/500</span></div><div style="height:74px;border-radius:14px;box-shadow:inset 0 0 0 2px #F0E4D2;padding:10px 14px;box-sizing:border-box;font-size:14px;font-weight:700;color:#1E2A4A;line-height:1.4">Đèn ở ngõ vào điểm check-in bị tắt, buổi tối đi một mình thấy không an toàn.</div><div style="font-size:13px;font-weight:900;color:#1E2A4A;margin:12px 0 6px">Đính kèm ảnh <span style="font-weight:700;color:#6A7390">(tối đa 3)</span></div><div style="display:flex;gap:10px"><div style="width:62px;height:62px;border-radius:14px;background:#D8E9F5;box-shadow:inset 0 0 0 1.5px #F0E4D2"></div><div style="width:62px;height:62px;border-radius:14px;background:#D8E9F5;box-shadow:inset 0 0 0 1.5px #F0E4D2"></div><div style="width:62px;height:62px;border-radius:14px;box-shadow:inset 0 0 0 2px #D9CDB8;display:grid;place-items:center"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg></div></div><div style="margin-top:12px;border-radius:12px;background:#F4EADB;padding:8px 12px;font-size:11.5px;font-weight:750;color:#6A7390;line-height:1.4">Tự động gửi kèm ID tài khoản (GT-284913), phiên bản app 1.0.0, iOS 17.5, iPhone 13.</div></div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div class="btn-p" style="height:50px;">Gửi báo cáo</div></div><div class="hi"></div><span class="pin" style="left:344px;top:52px">1</span><span class="pin" style="left:344px;top:122px">2</span><span class="pin" style="left:344px;top:256px">3</span><span class="pin" style="left:344px;top:430px">4</span><span class="pin" style="left:344px;top:540px">5</span><span class="pin" style="left:344px;top:742px">6</span></div>
```

### 5.2 Trạng thái: MSG-43-07 Mô tả chưa đủ 10 ký tự (`report-err`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Báo cáo sự cố và Hỗ trợ</div></div><div style="position:absolute;left:24px;right:24px;top:104px"><div style="font-size:13.5px;font-weight:650;color:#6A7390;margin:2px 0 10px">Đội vận hành sẽ xem và phản hồi qua thông báo trong app.</div><div style="font-size:13px;font-weight:900;color:#1E2A4A;margin-bottom:2px">Danh mục vấn đề <span style="color:#E0402F">*</span></div><div style="height:46px;display:flex;align-items:center;gap:11px;border-bottom:1.5px solid #F0E4D2"><svg width="22" height="22" viewBox="0 0 24 24" style="flex:none"><circle cx="12" cy="12" r="11" fill="#FF5A47"/><circle cx="12" cy="12" r="4.5" fill="#fff"/></svg><span style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.2">Sự cố an toàn tại địa điểm</span></div><div style="height:46px;display:flex;align-items:center;gap:11px;border-bottom:1.5px solid #F0E4D2"><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8;margin:0 1px;flex:none"></span><span style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.2">Lỗi thông tin hoặc GPS của nhiệm vụ</span></div><div style="height:46px;display:flex;align-items:center;gap:11px;border-bottom:1.5px solid #F0E4D2"><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8;margin:0 1px;flex:none"></span><span style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.2">Vấn đề thanh toán hoặc vé</span></div><div style="height:46px;display:flex;align-items:center;gap:11px;border-bottom:1.5px solid #F0E4D2"><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8;margin:0 1px;flex:none"></span><span style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.2">Lỗi kỹ thuật ứng dụng</span></div><div style="height:46px;display:flex;align-items:center;gap:11px;border-bottom:1.5px solid #F0E4D2"><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8;margin:0 1px;flex:none"></span><span style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.2">Khác</span></div><div style="display:flex;justify-content:space-between;align-items:baseline;margin:12px 0 4px"><span style="font-size:13px;font-weight:900;color:#1E2A4A">Mô tả chi tiết <span style="color:#E0402F">*</span></span><span style="font-size:12px;font-weight:800;color:#6A7390">6/500</span></div><div style="height:74px;border-radius:14px;box-shadow:inset 0 0 0 2px #FF5A47;padding:10px 14px;box-sizing:border-box;font-size:14px;font-weight:700;color:#1E2A4A;line-height:1.4">Đèn tối</div><div style="margin-top:6px;font-size:13px;font-weight:800;color:#E0402F">Bạn mô tả thêm giúp mình nhé, cần ít nhất 10 ký tự.</div><div style="font-size:13px;font-weight:900;color:#1E2A4A;margin:12px 0 6px">Đính kèm ảnh <span style="font-weight:700;color:#6A7390">(tối đa 3)</span></div><div style="display:flex;gap:10px"><div style="width:62px;height:62px;border-radius:14px;background:#D8E9F5;box-shadow:inset 0 0 0 1.5px #F0E4D2"></div><div style="width:62px;height:62px;border-radius:14px;background:#D8E9F5;box-shadow:inset 0 0 0 1.5px #F0E4D2"></div><div style="width:62px;height:62px;border-radius:14px;box-shadow:inset 0 0 0 2px #D9CDB8;display:grid;place-items:center"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg></div></div><div style="margin-top:12px;border-radius:12px;background:#F4EADB;padding:8px 12px;font-size:11.5px;font-weight:750;color:#6A7390;line-height:1.4">Tự động gửi kèm ID tài khoản (GT-284913), phiên bản app 1.0.0, iOS 17.5, iPhone 13.</div></div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div class="btn-p" style="height:50px;opacity:.45">Gửi báo cáo</div></div><div class="hi"></div><span class="pin" style="left:344px;top:258px">3</span></div>
```

## 6. Mô tả thành phần

> APP-43 có 2 ô nhập: mô tả chi tiết và ô chọn ảnh đính kèm.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Thanh tiêu đề | Nút quay lại + text | Có | Không | “Báo cáo sự cố và Hỗ trợ” | Màn hình độc lập toàn màn hình. |
| 2 | Danh mục vấn đề | Danh sách chọn 1 | Có | Có | Chưa chọn | Bắt buộc. 5 danh mục theo BR-01, mục cuối là “Khác”. |
| 3 | Mô tả chi tiết | Ô nhập nhiều dòng | Có | Có | Trống | Bắt buộc, 10 tới 500 ký tự, có bộ đếm ký tự. |
| 4 | Đính kèm ảnh | Hàng ngang ô ảnh | Có | Có | 1 ô “Thêm ảnh” | Tối đa 3 ảnh (BR-03), hiện thành hàng ngang, mỗi ảnh có nút xóa. |
| 5 | Dòng ghi chú | Text nhỏ | Có | Không | “Tự động gửi kèm ID tài khoản (GT-xxxxxx), phiên bản app, hệ điều hành và model máy.” | Theo BR-05. |
| 7 | Nút chữ “Báo cáo của tôi (n)” | Nút chữ | Khi đã từng gửi báo cáo | Không | “Báo cáo của tôi (n)” | Mở danh sách báo cáo và phản hồi (A3). |
| 6 | Nút “Gửi báo cáo” | Nút chính | Có | Không | “Gửi báo cáo” | Cố định dưới đáy màn hình, không cuộn theo nội dung. Khóa khi chưa chọn danh mục hoặc mô tả chưa đủ 10 ký tự. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Chọn danh mục | Luôn | Đánh dấu danh mục, mở khóa nút gửi khi mô tả đã đủ dài. |
| AC-02 | Nhập mô tả | Luôn | Cập nhật bộ đếm ký tự; dưới 10 hoặc trên 500 thì nút gửi vẫn khóa. MSG-43-07 hiện khi rời ô, MSG-43-08 hiện ngay; mô tả đã hợp lệ mà chưa chọn danh mục thì rời ô hiện MSG-43-06. |
| AC-03 | Thêm ảnh | Chưa đủ 3 ảnh | Mở thư viện ảnh (A1). |
| AC-04 | Bấm “Gửi báo cáo” | Đã chọn danh mục và mô tả hợp lệ | Gửi báo cáo, về APP-42, hiện MSG-43-01. |
| AC-05 | Bấm quay lại | Luôn | Về APP-42; đã nhập nội dung thì hỏi MSG-43-04 trước (A2). |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Danh mục đã chọn | Đã chọn 1 trong 5 danh mục. | MSG-43-06 |
| V-02 | Mô tả không quá ngắn | Từ 10 ký tự trở lên sau khi bỏ khoảng trắng đầu, cuối. | MSG-43-07 |
| V-03 | Mô tả không quá dài | Tối đa 500 ký tự. | MSG-43-08 |
| V-04 | Ảnh hợp lệ | JPG hoặc PNG, mỗi ảnh không quá 10 MB, tối đa 3 ảnh. | MSG-43-05 |
| V-05 | Số báo cáo trong ngày | Tối đa 5 báo cáo trong 24 giờ. | MSG-43-09 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-43-01 | Thông báo | Toast, tự ẩn sau 3 giây |  | Đã gửi báo cáo. Cảm ơn bạn đã giúp GoTogether tốt hơn. |  |
| MSG-43-02 | (đã bỏ) | Dùng banner MSG-47-01 của APP-47 (QĐ-16, GT-056) |  |  |  |
| MSG-43-03 | (đã bỏ) | Dùng banner MSG-47-08 của APP-47 (QĐ-16, GT-056) |  |  |  |
| MSG-43-04 | Xác nhận | Popup | Bỏ báo cáo này? | Nội dung bạn vừa nhập sẽ không được lưu. | Tiếp tục nhập, Bỏ |
| MSG-43-05 | Lỗi | Dòng báo lỗi dưới ô ảnh |  | Ảnh phải là JPG hoặc PNG và không quá 10 MB. |  |
| MSG-43-06 | Lỗi | Dòng báo lỗi dưới danh sách |  | Bạn chọn một danh mục vấn đề nhé. |  |
| MSG-43-07 | Lỗi | Dòng báo lỗi dưới ô mô tả |  | Bạn mô tả thêm giúp mình, ít nhất 10 ký tự. |  |
| MSG-43-08 | Lỗi | Dòng báo lỗi dưới ô mô tả |  | Mô tả tối đa 500 ký tự. |  |
| MSG-43-09 | Lỗi | Popup | Bạn đã gửi khá nhiều báo cáo | Mỗi ngày gửi tối đa {số} báo cáo. Bạn quay lại sau nhé. | Đã hiểu |
| MSG-43-10 | Thông báo | Thông báo đẩy (luôn gửi) |  | Đội GoTogether đã trả lời báo cáo “{danh mục}” của bạn. Bấm để xem. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Đã chọn danh mục, mô tả hợp lệ | Bấm “Gửi báo cáo”, máy chủ không phản hồi trong 15 giây | Hiện banner MSG-47-08, giữ nội dung và ảnh; báo cáo không tính vào giới hạn 5 / 24 giờ |
| AT-02 | Tài khoản đã gửi 5 báo cáo trong 24 giờ gần nhất | Gửi báo cáo thứ 6 | Hiện MSG-43-09, không tạo báo cáo |
| AT-03 | Đội vận hành trả lời một báo cáo ở ADM-15 | Người dùng bấm thông báo MSG-43-10 | Mở APP-43 ở “Báo cáo của tôi” với nội dung trả lời; thông báo vẫn gửi dù người dùng tắt cả 4 công tắc |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Báo cáo: danh mục, mô tả, ảnh đính kèm, định danh tài khoản, phiên bản app, hệ điều hành, model máy, thời điểm gửi, trạng thái, nội dung phản hồi của đội vận hành. |
| Trên máy | Ảnh người dùng chọn từ thư viện trước khi tải lên. |

## 12. Yêu cầu phi chức năng riêng

- Ảnh đính kèm được nén xuống tối đa 1.600 px cạnh dài trước khi tải lên, để gửi nhanh trên mạng di động.

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| support_report_submit | Gửi báo cáo thành công | Danh mục, số ảnh đính kèm |

## 14. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Đội vận hành cam kết thời gian phản hồi bao lâu cho mỗi danh mục? Cần số liệu này để ghi vào màn hình xác nhận.

## 15. Màn hình liên quan

- APP-42 – Cài đặt (file `APP-42.md`)
- APP-39 – Thông báo (file `APP-39.md`)
- ADM-15 – Báo cáo vi phạm (file `ADM-15.md`)

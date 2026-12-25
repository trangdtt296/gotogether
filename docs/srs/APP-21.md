# APP-21 – Không hoàn thành được

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Làm nhiệm vụ
- **Màn hình làm gì:** Nói rõ vì sao chưa xong và cách làm lại.
- **Thành phần chính:** Biểu tượng, tiêu đề, nội dung lỗi và nút hành động phù hợp.
- **Ghi chú từ danh sách màn hình:** Các trường hợp: ngoài vùng, vị trí giả, hết 2 phút, nhiệm vụ hết hạn, nhóm đã hoàn thành, không còn trong nhóm, nhóm chưa đủ 2 người, lỗi hệ thống, không kịp trước hạn chót, nhiệm vụ bí mật cần Premium (MSG-21-01 tới MSG-21-13).
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-008, GT-010, GT-012) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-21 |
| Tên màn hình | Không hoàn thành được |
| Phân hệ | Làm nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người đang làm nhiệm vụ |
| Màn hình trước | APP-17, APP-18, APP-19 |
| Màn hình tiếp theo | APP-17 (thử lại), APP-09, APP-07, APP-23, APP-13 (Mời thêm bạn), ứng dụng bản đồ |
| Màn hình liên quan | — |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-21 là một màn hình dùng chung cho mọi trường hợp lượt làm nhiệm vụ không hoàn thành được. Mỗi trường hợp có biểu tượng, tiêu đề, lời giải thích dễ hiểu và đúng nút để người dùng làm tiếp.

Luồng làm nhiệm vụ: APP-09 (Làm nhiệm vụ) → APP-17 Check-in → APP-18 Chụp ảnh kép → APP-19 Xem lại ảnh và gửi → APP-20 Hoàn thành, hoặc APP-21 khi không hoàn thành được.

**Điều kiện trước**

- Có lỗi từ APP-17, APP-18 hoặc APP-19.

**Sự kiện kích hoạt**

- Máy chủ hoặc app phát hiện một trong các trường hợp ở bảng BR-01.

**Kết quả sau khi hoàn thành**

- Người dùng biết lý do và có hướng làm tiếp.

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị biểu tượng, tiêu đề, nội dung và nút theo lý do (BR-01), lấy từ MSG-21-01, 03, 04, 05, 06, 07, 09 hoặc 10.
2. Người dùng bấm nút chính hoặc nút phụ; app điều hướng theo BR-01, BR-02.

### Luồng thay thế – A1. Ngoài vùng check-in (MSG-21-01)

1. Máy chủ báo vị trí check-in ngoài bán kính hoặc ngoài thành phố của nhiệm vụ.
2. “Thử lại” mở lại APP-17; “Mở bản đồ” mở ứng dụng bản đồ tới địa điểm.

### Luồng thay thế – A2. Vị trí không hợp lệ (MSG-21-03)

1. Phát hiện giả lập vị trí (BR-05 của APP-17). “Thử lại” mở APP-17; “Để sau” về APP-09.

### Luồng thay thế – A3. Hết 2 phút (MSG-21-04)

1. Quá 2 phút kể từ check-in mà chưa gửi ảnh. “Làm lại từ đầu” mở APP-17; “Để sau” về APP-09.

### Luồng thay thế – A4. Nhiệm vụ đã hết hạn (MSG-21-05)

1. Qua hạn của tuần nhiệm vụ (QĐ-75). “Về trang chủ” mở APP-07.

### Luồng thay thế – A5. Nhóm đã hoàn thành (MSG-21-06)

1. Thành viên khác đã gửi ảnh trước (BR-08 của APP-17). “Xem tem của nhóm” mở APP-23; “Về trang chủ” mở APP-07.

### Luồng thay thế – A6. Không còn trong nhóm (MSG-21-07)

1. Nhóm giải tán hoặc người dùng bị xóa trong lúc làm. “Về trang chủ” mở APP-07.

### Luồng thay thế – A7. Nhóm chưa đủ 2 người (MSG-21-10)

1. Có thành viên rời nhóm ngay trong lúc làm nhiệm vụ nên nhóm còn 1 người. “Mời thêm bạn” mở APP-13; “Về trang chủ” mở APP-07.

### Luồng thay thế – A8. Lỗi hệ thống (MSG-21-09)

1. Máy chủ lỗi khi kiểm tra lượt. “Thử lại” mở APP-17; “Để sau” về APP-09.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Các trường hợp, mã thông báo và nút (đã bỏ lý do “Sai thành phố” MSG-21-02, “Đã lưu chờ gửi” MSG-21-08, “Chưa đủ người xác nhận” MSG-21-11): Ngoài vùng check-in (MSG-21-01 — Thử lại, Mở bản đồ); Vị trí không hợp lệ hoặc giả lập (MSG-21-03 — Thử lại, Để sau); Hết 2 phút (MSG-21-04 — Làm lại từ đầu, Để sau); Nhiệm vụ đã hết hạn (MSG-21-05 — Về trang chủ); Nhóm đã hoàn thành (MSG-21-06 — Xem tem của nhóm, Về trang chủ); Không còn trong nhóm (MSG-21-07 — Về trang chủ); Nhóm chưa đủ 2 thành viên (MSG-21-10 — Mời thêm bạn, Về trang chủ); Lỗi hệ thống (MSG-21-09 — Thử lại, Để sau); Không đủ thời gian trước hạn chót (MSG-21-12 — Về trang chủ); Nhiệm vụ bí mật cần Premium (MSG-21-13 — Xem Premium, Về trang chủ). Mọi lỗi MSG-21-xx từ APP-17, APP-18, APP-19 đều mở APP-21. MSG-21-06: {Tên} là tên hiển thị của người gửi trước (chưa có thì tên đăng nhập), {giờ} dạng HH:mm; hai người gửi gần như cùng lúc nên chưa biết ai trước thì hiện “Một thành viên”, “trước đó”. |
| BR-02 | “Thử lại” / “Làm lại từ đầu” (MSG-21-01, 03, 04, 09) mở lại APP-17 với cùng nhiệm vụ và nhóm. |
| BR-03 | Lượt làm nhiệm vụ lỗi không bị phạt, không giới hạn số lần thử (áp dụng cho mọi MSG-21-xx). |
| BR-04 | Trường hợp “nhóm chưa đủ 2 thành viên” (MSG-21-10) về nguyên tắc đã bị chặn sớm ở APP-09 (BR-11 của APP-09, MSG-09-05). APP-21 chỉ gặp trường hợp này khi có thành viên rời nhóm ngay trong lúc làm nhiệm vụ. |
| BR-05 | Phạm vi MVP (QĐ-65): các kiểm tra Premium với nhiệm vụ bí mật (MSG-21-13) chưa dùng vì nhiệm vụ bí mật phát triển sau cùng Premium. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-21.jpg" width="250" alt="APP-21 – Bạn chưa tới nơi (MSG-21-01)"> <img src="images/APP-21-timeout.jpg" width="250" alt="APP-21 – Hết 2 phút (MSG-21-04)">

_1. Bạn chưa tới nơi (MSG-21-01) · 2. Hết 2 phút (MSG-21-04)_

### 5.1 Trạng thái: Ngoài vùng check-in (`fail-out`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:180px;display:flex;justify-content:center"><div style="width:132px;height:132px;border-radius:50%;background:#FFE5E1;display:grid;place-items:center"><svg width="56" height="56" viewBox="-16 -16 32 48"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="6" fill="#fff"/></svg></div></div><div style="position:absolute;left:32px;right:32px;top:340px;text-align:center"><div style="font-size:26px;font-weight:900;color:#1E2A4A">Bạn chưa tới nơi</div><div style="font-size:16px;font-weight:650;line-height:1.5;color:#6A7390;margin-top:8px">Bạn đang cách Quán chè Nhà Mây khoảng 230 m. Lại gần trong 100 m rồi check-in lại nhé.</div></div><div class="btn-p" style="position:absolute;left:24px;top:650px;width:327px">Thử lại</div><div style="position:absolute;left:0;right:0;top:724px;text-align:center;font-size:15.5px;font-weight:900;color:#6A7390">Mở bản đồ</div><div class="hi"></div><span class="pin" style="left:108px;top:186px">1</span><span class="pin" style="left:8px;top:344px">2</span><span class="pin" style="left:8px;top:662px">3</span><span class="pin" style="left:110px;top:722px">4</span></div>
```

### 5.2 Trạng thái: Hết 2 phút (`fail-time`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:180px;display:flex;justify-content:center"><div style="width:132px;height:132px;border-radius:50%;background:#FFE5E1;display:grid;place-items:center"><svg width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="#E0402F" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="13" r="8"/><path d="M12 9v4l2.5 2M9.5 2.5h5"/></svg></div></div><div style="position:absolute;left:32px;right:32px;top:340px;text-align:center"><div style="font-size:26px;font-weight:900;color:#1E2A4A">Hết 2 phút rồi</div><div style="font-size:16px;font-weight:650;line-height:1.5;color:#6A7390;margin-top:8px">Ảnh kép cần chụp xong trong 2 phút sau khi check-in. Bạn check-in và chụp lại nhé.</div></div><div class="btn-p" style="position:absolute;left:24px;top:650px;width:327px">Làm lại từ đầu</div><div style="position:absolute;left:0;right:0;top:724px;text-align:center;font-size:15.5px;font-weight:900;color:#6A7390">Để sau</div><div class="hi"></div></div>
```

### 5.3 Trạng thái: Thành viên khác đã hoàn thành trước (`fail-taken`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:180px;display:flex;justify-content:center"><div style="width:132px;height:132px;border-radius:50%;background:#DDF7EC;display:grid;place-items:center"><svg width="56" height="56" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#109A60" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#109A60" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#109A60" stroke-width="2" stroke-linecap="round"/></svg></div></div><div style="position:absolute;left:32px;right:32px;top:340px;text-align:center"><div style="font-size:26px;font-weight:900;color:#1E2A4A">Nhiệm vụ này đã hoàn thành trước đó rồi</div><div style="font-size:16px;font-weight:650;line-height:1.5;color:#6A7390;margin-top:8px">Hoàng Nam vừa gửi ảnh cho nhiệm vụ này lúc 19:41. Ảnh của bạn không cần gửi nữa.</div></div><div class="btn-p" style="position:absolute;left:24px;top:650px;width:327px">Xem tem của nhóm</div><div style="position:absolute;left:0;right:0;top:724px;text-align:center;font-size:15.5px;font-weight:900;color:#6A7390">Về trang chủ</div><div class="hi"></div></div>
```

### 5.4 Trạng thái: MSG-21-10 Nhóm chưa đủ 2 người (`fail-solo`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:180px;display:flex;justify-content:center"><div style="width:132px;height:132px;border-radius:50%;background:#DDF7EC;display:grid;place-items:center"><svg width="56" height="56" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#109A60" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#109A60" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#109A60" stroke-width="2" stroke-linecap="round"/></svg></div></div><div style="position:absolute;left:32px;right:32px;top:340px;text-align:center"><div style="font-size:26px;font-weight:900;color:#1E2A4A">Nhóm cần ít nhất 2 người</div><div style="font-size:16px;font-weight:650;line-height:1.5;color:#6A7390;margin-top:8px">Nhiệm vụ GoTogether phải đi cùng nhau. Bạn mời thêm ít nhất 1 người vào nhóm rồi quay lại nhé.</div></div><div class="btn-p" style="position:absolute;left:24px;top:650px;width:327px">Mời thêm bạn</div><div style="position:absolute;left:0;right:0;top:724px;text-align:center;font-size:15.5px;font-weight:900;color:#6A7390">Về trang chủ</div><div class="hi"></div></div>
```

## 6. Mô tả thành phần

> APP-21 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Biểu tượng | Ảnh | Có | Không | Theo lý do |  |
| 2 | Tiêu đề và nội dung | Text | Có | Không | Theo MSG-21-xx |  |
| 3 | Nút chính | Nút | Có | Không | Theo BR-01 |  |
| 4 | Nút phụ | Nút chữ | Theo lý do | Không | Theo BR-01 |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm nút chính | Bất kỳ | Theo BR-01, BR-02 với các mã đang dùng: MSG-21-01, 03, 04, 05, 06, 07, 09, 10, 12, 13 (bỏ 02, 08, 11). “Xem Premium” mở APP-34. |
| AC-02 | Bấm nút phụ | Bất kỳ | Theo BR-01 (“Mở bản đồ”, “Để sau”, “Về trang chủ”). |
| AC-03 | Back | Bất kỳ | Về APP-09. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-21-01 | Lỗi | Toàn màn hình | Bạn chưa tới nơi | Bạn đang cách {địa điểm} khoảng {x} m. Lại gần trong {bán kính} m rồi check-in lại nhé. | Thử lại, Mở bản đồ |
| MSG-21-02 | (đã bỏ) |  |  | Lý do “sai thành phố” đã bỏ: mỗi nhóm chỉ gắn với 1 thành phố nên không còn xảy ra. |  |
| MSG-21-03 | Lỗi | Toàn màn hình | Không xác định được vị trí thật | Bạn tắt ứng dụng giả lập vị trí (nếu có) rồi thử lại nhé. | Thử lại, Để sau |
| MSG-21-04 | Lỗi | Toàn màn hình | Hết 2 phút rồi | Ảnh kép cần chụp xong trong 2 phút sau khi check-in. Bạn check-in và chụp lại nhé. | Làm lại từ đầu, Để sau |
| MSG-21-05 | Lỗi | Toàn màn hình | Nhiệm vụ đã hết hạn | Nhiệm vụ tuần này đã đóng. Hẹn bạn với nhiệm vụ tuần mới nhé. | Về trang chủ |
| MSG-21-06 | Thông báo | Toàn màn hình | Nhiệm vụ này đã hoàn thành trước đó rồi | {Tên} vừa gửi ảnh cho nhiệm vụ này lúc {giờ}. Ảnh của bạn không cần gửi nữa. | Xem tem của nhóm, Về trang chủ |
| MSG-21-07 | Lỗi | Toàn màn hình | Bạn không còn trong nhóm này | Nhóm đã giải tán hoặc bạn đã được xóa khỏi nhóm. | Về trang chủ |
| MSG-21-08 | (đã bỏ) |  |  | Trạng thái “đã lưu, chờ gửi” đã bỏ cùng với chế độ nộp ngoại tuyến. |  |
| MSG-21-09 | Lỗi | Toàn màn hình | Có lỗi xảy ra | Hệ thống đang bận. Bạn thử lại sau ít phút nhé. | Thử lại, Để sau |
| MSG-21-10 | Lỗi | Toàn màn hình | Nhóm cần ít nhất 2 người | GoTogether là để cùng nhóm bạn đi cùng nhau. Nhóm cần ít nhất 2 người để làm nhiệm vụ, bạn mời thêm bạn bè rồi quay lại nhé. | Mời thêm bạn, Về trang chủ |
| MSG-21-11 | (đã bỏ) |  |  | Lý do “chưa đủ người xác nhận có mặt” đã bỏ cùng màn hình Xác nhận có mặt (đã gỡ, QĐ-19). |  |
| MSG-21-12 | Lỗi | Toàn màn hình | Không kịp trước hạn chót | Nhiệm vụ tuần này sắp đóng, không đủ 2 phút để chụp và gửi ảnh. Hẹn bạn với nhiệm vụ tuần mới nhé. | Về trang chủ |
| MSG-21-13 | Lỗi | Toàn màn hình | Nhiệm vụ bí mật dành cho Premium | Gói Premium của bạn chưa có hoặc đã hết hạn nên chưa làm được nhiệm vụ bí mật này. | Xem Premium, Về trang chủ |

## 8b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Check-in ngoài bán kính của nhiệm vụ | Máy chủ từ chối | Hiện MSG-21-01 có khoảng cách, địa điểm, bán kính; “Thử lại” mở APP-17, “Mở bản đồ” mở ứng dụng bản đồ (A1, BR-02) |
| AT-02 | Máy đang giả lập vị trí | Check-in | Hiện MSG-21-03; “Thử lại” mở APP-17, “Để sau” về APP-09 (A2) |
| AT-03 | Quá hạn chụp mà chưa gửi ảnh | APP-21 mở | Hiện MSG-21-04; “Làm lại từ đầu” mở APP-17 cùng nhiệm vụ; không giới hạn số lần làm lại (A3, BR-02, BR-03) |
| AT-04 | Tuần của nhiệm vụ đã đóng, hoặc còn ít thời gian hơn mức đủ để chụp và gửi | Check-in hoặc gửi ảnh | Hiện MSG-21-05 hoặc MSG-21-12, chỉ có nút “Về trang chủ” (A4, QĐ-75) |
| AT-05 | Thành viên khác đã gửi ảnh trước | Gửi ảnh | Hiện MSG-21-06 có tên người gửi và giờ; “Xem tem của nhóm” mở APP-23 (A5) |
| AT-06 | Người dùng bị xóa khỏi nhóm hoặc nhóm giải tán trong lúc làm | Gửi ảnh | Hiện MSG-21-07; “Về trang chủ” mở APP-07 (A6) |
| AT-07 | Có người rời nhóm trong lúc làm, nhóm còn 1 người | Gửi ảnh | Hiện MSG-21-10; “Mời thêm bạn” mở APP-13 (A7, BR-04) |
| AT-08 | Máy chủ lỗi khi kiểm tra lượt | Check-in hoặc gửi ảnh | Hiện MSG-21-09; “Thử lại” mở APP-17, “Để sau” về APP-09 (A8) |
| AT-09 | Đang ở APP-21 với bất kỳ lý do nào | Bấm Back | Về APP-09 (AC-03) |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Nhận từ màn hình trước | Mã lý do, thông tin để điền vào nội dung (khoảng cách, địa điểm, bán kính, tên người gửi trước, giờ). |

## 10. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| mission_fail | Mở APP-21 | Mã lý do |

## 11. Màn hình liên quan

- APP-17 – Check-in vị trí (file `APP-17.md`)
- APP-18 – Chụp ảnh kép (file `APP-18.md`)
- APP-19 – Xem lại ảnh và gửi (file `APP-19.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-23 – Chi tiết tem (file `APP-23.md`)
- APP-13 – Mời thành viên (file `APP-13.md`)

# APP-06 – Xin quyền truy cập

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bắt đầu và tài khoản
- **Màn hình làm gì:** Giải thích lý do trước khi xin quyền vị trí, camera và thông báo.
- **Thành phần chính:** 3 thẻ quyền kèm lý do, nút Cho phép cho từng quyền, nút Bắt đầu chơi.
- **Ghi chú từ danh sách màn hình:** Chỉ hiện một lần ngay sau khi tạo hồ sơ lần đầu. Đăng nhập trên máy mới thì vào thẳng Trang chủ, quyền xin theo ngữ cảnh khi check-in hoặc mở camera.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-069) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-06 |
| Tên màn hình | Xin quyền truy cập (bước 2 trên 2 của luồng làm quen) |
| Phân hệ | Bắt đầu và tài khoản |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng vừa lưu hồ sơ ở APP-05 |
| Màn hình trước | APP-05 Tạo hồ sơ |
| Màn hình tiếp theo | Màn hình đích của link đang chờ (nếu có), hoặc APP-07 Trang chủ |
| Màn hình liên quan | APP-17 Check-in vị trí, APP-18 Chụp ảnh kép (hỏi lại quyền khi cần), APP-42 Cài đặt |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-06 giải thích vì sao app cần 3 quyền (vị trí, camera, thông báo) trước khi hệ điều hành hiện hộp thoại xin quyền. Giải thích trước giúp người dùng hiểu và đồng ý nhiều hơn.

Không quyền nào bắt buộc để vào app. Quyền chưa có sẽ được hỏi lại đúng lúc cần: check-in thì hỏi vị trí, chụp ảnh kép thì hỏi camera.

App không xin quyền thư viện ảnh ở màn này: chọn ảnh dùng trình chọn ảnh của hệ điều hành, không cần cấp quyền (chốt ngày 09/12/2026).

**Điều kiện trước**

- Người dùng đã hoàn tất hồ sơ ở APP-05.
- Ít nhất 1 trong 3 quyền chưa được cấp (nếu đủ cả 3 thì bỏ qua APP-06).

**Sự kiện kích hoạt**

- APP-05 lưu hồ sơ thành công và chuyển sang APP-06.

**Kết quả sau khi hoàn thành**

- Luồng làm quen được đánh dấu hoàn tất trên tài khoản (APP-06 không hiện lại ở máy khác, BR-01); người dùng ở màn hình đích của link đang chờ hoặc APP-07.
- Trạng thái từng quyền được ghi nhận theo kết quả người dùng chọn.

## 3. Luồng xử lý

### Luồng chính

1. App đọc trạng thái hiện tại của 3 quyền và hiển thị 3 thẻ tương ứng.
2. Người dùng bấm “Cho phép” trên thẻ Vị trí. Hệ điều hành hiện hộp thoại xin quyền vị trí khi dùng app. Câu giải thích MSG-06-04 đã hiện sẵn trên thẻ quyền trong app (cả iOS và Android); trên iOS hộp thoại hệ thống cũng hiện câu này (BR-03, BR-10).
3. Người dùng chọn trong hộp thoại. App cập nhật thẻ theo kết quả (BR-06): cho phép → nhãn MSG-06-01; từ chối → nhãn MSG-06-02 kèm nút “Mở Cài đặt”; vị trí gần đúng → nhãn MSG-06-03.
4. Người dùng lặp lại với thẻ Camera (giải thích MSG-06-05 trên thẻ; iOS có thêm trong hộp thoại) và thẻ Thông báo; kết quả hiện nhãn MSG-06-01 hoặc MSG-06-02 như bước 3.
5. Người dùng bấm “Bắt đầu chơi”. App đánh dấu hoàn tất luồng làm quen.
6. App mở màn hình đích của link đang chờ (nếu có), nếu không thì tới APP-07.

### Luồng thay thế – A1. Bấm “Bắt đầu chơi” khi chưa cấp đủ quyền

1. App đi tiếp như bước 5, 6. Quyền còn thiếu được hỏi lại khi người dùng dùng tới tính năng cần quyền đó.

### Luồng thay thế – A2. Quyền đã bị từ chối trước đó

1. Thẻ hiện nhãn MSG-06-02 “Đã từ chối” và nút “Mở Cài đặt” (BR-05).
2. Bấm “Mở Cài đặt”: app mở trang cài đặt của GoTogether trong Cài đặt điện thoại. Khi người dùng quay lại app, thẻ tự cập nhật theo BR-08 (MSG-06-01, MSG-06-02 hoặc MSG-06-03).

### Luồng thay thế – A3. Chỉ cho phép vị trí gần đúng (iOS)

1. Thẻ Vị trí hiện nhãn MSG-06-03 “Cần vị trí chính xác” kèm nút “Mở Cài đặt”, vì check-in cần vị trí chính xác (BR-03).

### Luồng thay thế – A4. Đã đủ 3 quyền

1. Nếu cả 3 quyền đã có (ví dụ cài lại app), APP-05 chuyển thẳng tới màn hình đích hoặc APP-07, không hiện APP-06.

### Luồng ngoại lệ – E1. Hệ điều hành không hiện hộp thoại

1. Do người dùng đã từ chối trước đó: app không gọi lại hộp thoại mà chuyển thẻ sang trạng thái “Đã từ chối” — nhãn MSG-06-02 và nút “Mở Cài đặt” (A2).

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | APP-06 chỉ hiện đúng một lần, ngay sau khi người dùng hoàn tất tạo hồ sơ lần đầu (APP-05). Người dùng đã có hồ sơ mà đăng nhập trên thiết bị mới thì đi thẳng tới APP-07; các quyền sẽ được xin theo ngữ cảnh ngay tại thao tác cần quyền (check-in ở APP-17, mở camera ở APP-18). Đủ cả 3 quyền thì bỏ qua màn này. |
| BR-02 | Không quyền nào bắt buộc để vào app. Nút “Bắt đầu chơi” luôn bấm được. |
| BR-03 | Vị trí: chỉ xin quyền “khi dùng app”, không xin “luôn luôn”. App chỉ lấy vị trí lúc check-in, không theo dõi liên tục. Check-in cần vị trí chính xác. Câu giải thích MSG-06-04 hiện trên thẻ quyền trong app; iOS dùng lại câu này làm nội dung giải thích trong hộp thoại hệ thống (Android không hiện câu giải thích của app trong hộp thoại) (GT-069). |
| BR-04 | Mỗi nút “Cho phép” chỉ gọi hộp thoại của hệ điều hành cho đúng quyền đó, không gọi liền cả 3. |
| BR-05 | iOS chỉ cho hiện hộp thoại xin quyền 1 lần; Android hiện tối đa 2 lần. Sau khi bị từ chối, thẻ hiện MSG-06-02 và nút đổi thành “Mở Cài đặt”. |
| BR-06 | Trạng thái thẻ: chưa hỏi → nút “Cho phép” (bấm thì gọi hộp thoại hệ điều hành; câu giải thích MSG-06-04 / MSG-06-05 đã hiện trên thẻ); đã cho phép → nhãn MSG-06-01 “Đã cho phép”; bị từ chối → nhãn MSG-06-02 “Đã từ chối” + nút “Mở Cài đặt”; vị trí gần đúng → nhãn MSG-06-03 “Cần vị trí chính xác” + nút “Mở Cài đặt”. |
| BR-07 | Android 12 trở xuống không cần xin quyền thông báo: thẻ Thông báo hiện nhãn MSG-06-01 “Đã cho phép”. Người dùng vẫn tắt từng loại thông báo được ở APP-42. |
| BR-08 | Mỗi khi người dùng quay lại app từ Cài đặt, app đọc lại trạng thái quyền và cập nhật thẻ. |
| BR-09 | Quyền thông báo không có thời điểm nào để hỏi lại theo ngữ cảnh. Vì vậy khi quyền thông báo đang ở trạng thái bị từ chối, APP-07 hiện một dải nhắc đóng được: “Bạn đang tắt thông báo nên sẽ không biết khi có nhiệm vụ tuần mới” kèm nút “Bật thông báo” mở Cài đặt của máy. Đóng rồi thì 14 ngày sau mới hiện lại. |
| BR-10 | Nội dung giải thích trên từng thẻ quyền lấy theo MSG-06-04 (vị trí) và MSG-06-05 (camera); thẻ Thông báo dùng câu giải thích riêng trong mục 6. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-06.jpg" width="250" alt="APP-06 – Xin quyền truy cập">

_Xin quyền truy cập_

### 5.1 Trạng thái: Mặc định (chưa cấp quyền nào) (`perm`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:60px;width:327px;display:flex;gap:6px"><i style="flex:1;height:6px;border-radius:3px;background:#FF5A47"></i><i style="flex:1;height:6px;border-radius:3px;background:#FF5A47"></i></div><div style="position:absolute;left:24px;top:76px;font-size:13px;font-weight:800;color:#6A7390">Bước 2 trên 2</div><div style="position:absolute;left:24px;right:24px;top:106px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Sẵn sàng đi chơi</div><div style="position:absolute;left:24px;right:24px;top:148px;font-size:15.5px;font-weight:600;line-height:1.5;color:#6A7390">GoTogether cần 3 quyền để chơi trọn vẹn. Bạn có thể đổi lại bất cứ lúc nào trong Cài đặt của điện thoại.</div><div style="position:absolute;left:24px;top:232px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:12px;align-items:flex-start;margin-bottom:12px"><div style="width:48px;height:48px;border-radius:14px;background:#DDF7EC;color:#13A57A;display:grid;place-items:center;flex:none"><svg width="26" height="26" viewBox="0 0 24 24"><g transform="translate(12 10.5) scale(.42)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="none" stroke="currentColor" stroke-width="4.6"/><circle r="5" fill="currentColor"/></g></svg></div><div style="flex:1;min-width:0"><div style="font-size:16.5px;font-weight:900;color:#1E2A4A">Vị trí</div><div style="font-size:13px;font-weight:650;line-height:1.4;color:#6A7390;margin-top:2px">Chỉ lấy lúc check-in để xác nhận nhóm đã tới nơi. Không theo dõi liên tục.</div><div style="margin-top:10px"><span style="height:34px;padding:0 16px;border-radius:11px;background:#FF5A47;color:#fff;font-size:14px;font-weight:900;display:inline-grid;place-items:center;white-space:nowrap">Cho phép</span></div></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:12px;align-items:flex-start;margin-bottom:12px"><div style="width:48px;height:48px;border-radius:14px;background:#FFE5E1;color:#E0402F;display:grid;place-items:center;flex:none"><svg width="26" height="26" viewBox="0 0 24 24"><path d="M4 8h3l2-3h6l2 3h3v11H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="13" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:16.5px;font-weight:900;color:#1E2A4A">Camera</div><div style="font-size:13px;font-weight:650;line-height:1.4;color:#6A7390;margin-top:2px">Để chụp ảnh kép khi hoàn thành nhiệm vụ.</div><div style="margin-top:10px"><span style="height:34px;padding:0 16px;border-radius:11px;background:#FF5A47;color:#fff;font-size:14px;font-weight:900;display:inline-grid;place-items:center;white-space:nowrap">Cho phép</span></div></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:12px;align-items:flex-start;margin-bottom:12px"><div style="width:48px;height:48px;border-radius:14px;background:#E1F2FF;color:#1E8FE0;display:grid;place-items:center;flex:none"><svg width="26" height="26" viewBox="0 0 24 24"><path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><path d="M10 20.5a2.2 2.2 0 0 0 4 0" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:16.5px;font-weight:900;color:#1E2A4A">Thông báo</div><div style="font-size:13px;font-weight:650;line-height:1.4;color:#6A7390;margin-top:2px">Báo nhiệm vụ mới mỗi tuần và nhắc trước khi hết hạn.</div><div style="margin-top:10px"><span style="height:34px;padding:0 16px;border-radius:11px;background:#FF5A47;color:#fff;font-size:14px;font-weight:900;display:inline-grid;place-items:center;white-space:nowrap">Cho phép</span></div></div></div></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Bắt đầu chơi</div><div class="hi"></div><span class="pin" style="left:300px;top:70px">1</span><span class="pin" style="left:300px;top:108px">2</span><span class="pin" style="left:340px;top:150px">3</span><span class="pin" style="left:8px;top:246px">4</span><span class="pin" style="left:8px;top:380px">5</span><span class="pin" style="left:8px;top:502px">6</span><span class="pin" style="left:8px;top:738px">7</span></div>
```

### 5.2 Trạng thái: Hộp thoại hệ điều hành (minh họa iOS) (`perm-sys`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:60px;width:327px;display:flex;gap:6px"><i style="flex:1;height:6px;border-radius:3px;background:#FF5A47"></i><i style="flex:1;height:6px;border-radius:3px;background:#FF5A47"></i></div><div style="position:absolute;left:24px;top:76px;font-size:13px;font-weight:800;color:#6A7390">Bước 2 trên 2</div><div style="position:absolute;left:24px;right:24px;top:106px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Sẵn sàng đi chơi</div><div style="position:absolute;left:24px;right:24px;top:148px;font-size:15.5px;font-weight:600;line-height:1.5;color:#6A7390">GoTogether cần 3 quyền để chơi trọn vẹn. Bạn có thể đổi lại bất cứ lúc nào trong Cài đặt của điện thoại.</div><div style="position:absolute;left:24px;top:232px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:12px;align-items:flex-start;margin-bottom:12px"><div style="width:48px;height:48px;border-radius:14px;background:#DDF7EC;color:#13A57A;display:grid;place-items:center;flex:none"><svg width="26" height="26" viewBox="0 0 24 24"><g transform="translate(12 10.5) scale(.42)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="none" stroke="currentColor" stroke-width="4.6"/><circle r="5" fill="currentColor"/></g></svg></div><div style="flex:1;min-width:0"><div style="font-size:16.5px;font-weight:900;color:#1E2A4A">Vị trí</div><div style="font-size:13px;font-weight:650;line-height:1.4;color:#6A7390;margin-top:2px">Chỉ lấy lúc check-in để xác nhận nhóm đã tới nơi. Không theo dõi liên tục.</div><div style="margin-top:10px"><span style="height:34px;padding:0 16px;border-radius:11px;background:#FF5A47;color:#fff;font-size:14px;font-weight:900;display:inline-grid;place-items:center;white-space:nowrap">Cho phép</span></div></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:12px;align-items:flex-start;margin-bottom:12px"><div style="width:48px;height:48px;border-radius:14px;background:#FFE5E1;color:#E0402F;display:grid;place-items:center;flex:none"><svg width="26" height="26" viewBox="0 0 24 24"><path d="M4 8h3l2-3h6l2 3h3v11H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="13" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:16.5px;font-weight:900;color:#1E2A4A">Camera</div><div style="font-size:13px;font-weight:650;line-height:1.4;color:#6A7390;margin-top:2px">Để chụp ảnh kép khi hoàn thành nhiệm vụ.</div><div style="margin-top:10px"><span style="height:34px;padding:0 16px;border-radius:11px;background:#FF5A47;color:#fff;font-size:14px;font-weight:900;display:inline-grid;place-items:center;white-space:nowrap">Cho phép</span></div></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:12px;align-items:flex-start;margin-bottom:12px"><div style="width:48px;height:48px;border-radius:14px;background:#E1F2FF;color:#1E8FE0;display:grid;place-items:center;flex:none"><svg width="26" height="26" viewBox="0 0 24 24"><path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><path d="M10 20.5a2.2 2.2 0 0 0 4 0" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:16.5px;font-weight:900;color:#1E2A4A">Thông báo</div><div style="font-size:13px;font-weight:650;line-height:1.4;color:#6A7390;margin-top:2px">Báo nhiệm vụ mới mỗi tuần và nhắc trước khi hết hạn.</div><div style="margin-top:10px"><span style="height:34px;padding:0 16px;border-radius:11px;background:#FF5A47;color:#fff;font-size:14px;font-weight:900;display:inline-grid;place-items:center;white-space:nowrap">Cho phép</span></div></div></div></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Bắt đầu chơi</div><div style="position:absolute;inset:0;background:rgba(0,0,0,.35)"></div><div style="position:absolute;left:52px;right:52px;top:250px;background:rgba(242,242,247,.97);border-radius:16px;overflow:hidden;font-family:-apple-system,'SF Pro Text','Be Vietnam Pro',sans-serif;text-align:center;color:#000"><div style="padding:18px 16px 14px"><div style="font-size:16px;font-weight:700;line-height:1.3;margin-bottom:6px">Cho phép “GoTogether” sử dụng vị trí của bạn?</div><div style="font-size:12.5px;line-height:1.4">Vị trí chỉ được lấy lúc check-in để xác nhận nhóm đã tới địa điểm nhiệm vụ.</div></div><div style="border-top:1px solid #C6C6C8;height:44px;line-height:44px;font-size:16px;color:#0A7AFF">Cho phép một lần</div><div style="border-top:1px solid #C6C6C8;height:44px;line-height:44px;font-size:16px;color:#0A7AFF">Cho phép khi dùng ứng dụng</div><div style="border-top:1px solid #C6C6C8;height:44px;line-height:44px;font-size:16px;color:#0A7AFF">Không cho phép</div></div><div class="hi"></div><span class="pin" style="left:30px;top:250px">8</span></div>
```

### 5.3 Trạng thái: Vị trí đã cho phép, camera bị từ chối (`perm-mixed`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:60px;width:327px;display:flex;gap:6px"><i style="flex:1;height:6px;border-radius:3px;background:#FF5A47"></i><i style="flex:1;height:6px;border-radius:3px;background:#FF5A47"></i></div><div style="position:absolute;left:24px;top:76px;font-size:13px;font-weight:800;color:#6A7390">Bước 2 trên 2</div><div style="position:absolute;left:24px;right:24px;top:106px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Sẵn sàng đi chơi</div><div style="position:absolute;left:24px;right:24px;top:148px;font-size:15.5px;font-weight:600;line-height:1.5;color:#6A7390">GoTogether cần 3 quyền để chơi trọn vẹn. Bạn có thể đổi lại bất cứ lúc nào trong Cài đặt của điện thoại.</div><div style="position:absolute;left:24px;top:232px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:12px;align-items:flex-start;margin-bottom:12px"><div style="width:48px;height:48px;border-radius:14px;background:#DDF7EC;color:#13A57A;display:grid;place-items:center;flex:none"><svg width="26" height="26" viewBox="0 0 24 24"><g transform="translate(12 10.5) scale(.42)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="none" stroke="currentColor" stroke-width="4.6"/><circle r="5" fill="currentColor"/></g></svg></div><div style="flex:1;min-width:0"><div style="font-size:16.5px;font-weight:900;color:#1E2A4A">Vị trí</div><div style="font-size:13px;font-weight:650;line-height:1.4;color:#6A7390;margin-top:2px">Chỉ lấy lúc check-in để xác nhận nhóm đã tới nơi. Không theo dõi liên tục.</div><div style="margin-top:10px"><div style="display:inline-flex;gap:5px;align-items:center;font-size:13.5px;font-weight:900;color:#13A57A;white-space:nowrap"><svg width="18" height="18" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>Đã cho phép</div></div></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:12px;align-items:flex-start;margin-bottom:12px"><div style="width:48px;height:48px;border-radius:14px;background:#FFE5E1;color:#E0402F;display:grid;place-items:center;flex:none"><svg width="26" height="26" viewBox="0 0 24 24"><path d="M4 8h3l2-3h6l2 3h3v11H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="13" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:16.5px;font-weight:900;color:#1E2A4A">Camera</div><div style="font-size:13px;font-weight:650;line-height:1.4;color:#6A7390;margin-top:2px">Để chụp ảnh kép khi hoàn thành nhiệm vụ.</div><div style="margin-top:10px"><div style="display:flex;gap:10px;align-items:center"><span style="font-size:13px;font-weight:800;color:#E0402F">Đã từ chối</span><span style="height:34px;padding:0 12px;border-radius:11px;box-shadow:inset 0 0 0 2px #1E2A4A;font-size:13.5px;font-weight:900;color:#1E2A4A;display:inline-grid;place-items:center;white-space:nowrap">Mở Cài đặt</span></div></div></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:12px;align-items:flex-start;margin-bottom:12px"><div style="width:48px;height:48px;border-radius:14px;background:#E1F2FF;color:#1E8FE0;display:grid;place-items:center;flex:none"><svg width="26" height="26" viewBox="0 0 24 24"><path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><path d="M10 20.5a2.2 2.2 0 0 0 4 0" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:16.5px;font-weight:900;color:#1E2A4A">Thông báo</div><div style="font-size:13px;font-weight:650;line-height:1.4;color:#6A7390;margin-top:2px">Báo nhiệm vụ mới mỗi tuần và nhắc trước khi hết hạn.</div><div style="margin-top:10px"><span style="height:34px;padding:0 16px;border-radius:11px;background:#FF5A47;color:#fff;font-size:14px;font-weight:900;display:inline-grid;place-items:center;white-space:nowrap">Cho phép</span></div></div></div></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Bắt đầu chơi</div><div class="hi"></div></div>
```

## 6. Mô tả thành phần

> APP-06 không có ô nhập liệu. Người dùng chỉ bấm nút và chọn trong hộp thoại của hệ điều hành.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Thanh tiến độ | Thanh 2 đoạn + text | Có | Không | “Bước 2 trên 2” |  |
| 2 | Tiêu đề | Text | Có | Không | “Sẵn sàng đi chơi” |  |
| 3 | Mô tả | Text | Có | Không | “GoTogether cần 3 quyền để chơi trọn vẹn. Bạn có thể đổi lại bất cứ lúc nào trong Cài đặt của điện thoại.” |  |
| 4 | Thẻ quyền Vị trí | Thẻ thông tin + nút | Có | Không | Biểu tượng ghim; “Vị trí”; “Chỉ lấy lúc check-in để xác nhận nhóm đã tới nơi. Không theo dõi liên tục.” | Bên phải là nút hoặc nhãn trạng thái theo BR-06. |
| 5 | Thẻ quyền Camera | Thẻ thông tin + nút | Có | Không | Biểu tượng máy ảnh; “Camera”; “Để chụp ảnh kép khi hoàn thành nhiệm vụ.” | Như mục 4. |
| 6 | Thẻ quyền Thông báo | Thẻ thông tin + nút | Có | Không | Biểu tượng chuông; “Thông báo”; “Báo nhiệm vụ mới mỗi tuần và nhắc trước khi hết hạn.” | Câu của thẻ Thông báo là chữ giao diện; thẻ Vị trí, Camera dùng MSG-06-04, MSG-06-05 (BR-10). |
| 7 | Nút “Bắt đầu chơi” | Nút chính | Có | Không | “Bắt đầu chơi” | Luôn bấm được. |
| 8 | Hộp thoại xin quyền | Hộp thoại của hệ điều hành | Không | Không | Ẩn | Do iOS, Android hiển thị, app không tùy chỉnh được giao diện. App chỉ cung cấp câu giải thích lý do (mục BR-03) để hệ điều hành hiển thị trong hộp thoại. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Cho phép” trên một thẻ | Quyền chưa hỏi | Gọi hộp thoại xin quyền tương ứng của hệ điều hành; nhận kết quả, cập nhật thẻ: cho phép thì hiện nhãn MSG-06-01, từ chối thì hiện nhãn MSG-06-02, vị trí gần đúng thì hiện MSG-06-03. |
| AC-02 | Bấm “Mở Cài đặt” | Quyền bị từ chối (MSG-06-02) / vị trí gần đúng (MSG-06-03) | Mở trang cài đặt của GoTogether trong Cài đặt điện thoại. |
| AC-03 | Quay lại app từ Cài đặt | Bất kỳ | Đọc lại trạng thái 3 quyền, cập nhật nhãn thẻ MSG-06-01 / 02 / 03 (BR-08). |
| AC-04 | Bấm “Bắt đầu chơi” | Bất kỳ | Đánh dấu hoàn tất luồng làm quen; mở link đang chờ hoặc APP-07. |
| AC-05 | Bấm nút Back (Android) | Không có hộp thoại | Giống AC-04 (không quay lại APP-05). |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Trạng thái quyền | Đọc từ hệ điều hành mỗi lần mở APP-06 và mỗi lần quay lại app. | Không có lỗi; thẻ hiển thị theo BR-06. |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-06-01 | Trạng thái | Nhãn trên thẻ |  | Đã cho phép |  |
| MSG-06-02 | Trạng thái | Nhãn trên thẻ + nút |  | Đã từ chối | Mở Cài đặt |
| MSG-06-03 | Trạng thái | Nhãn trên thẻ Vị trí + nút |  | Cần vị trí chính xác | Mở Cài đặt |
| MSG-06-04 | Giải thích | Trên thẻ Vị trí trong app (iOS, Android); iOS hiện thêm trong hộp thoại hệ thống |  | Vị trí chỉ được lấy lúc check-in để xác nhận nhóm đã tới địa điểm nhiệm vụ. |  |
| MSG-06-05 | Giải thích | Trên thẻ Camera trong app (iOS, Android); iOS hiện thêm trong hộp thoại hệ thống |  | Camera dùng để chụp ảnh kép làm bằng chứng hoàn thành nhiệm vụ. |  |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Hồ sơ vừa lưu ở APP-05, chưa cấp quyền nào | Mở APP-06 | Thanh “Bước 2 trên 2”, tiêu đề “Sẵn sàng đi chơi”, 3 thẻ Vị trí, Camera, Thông báo, mỗi thẻ có nút “Cho phép”; MSG-06-04 trên thẻ Vị trí, MSG-06-05 trên thẻ Camera (BR-06, BR-10) |
| AT-02 | Chưa cấp quyền | Bấm “Cho phép” ở thẻ Vị trí | Chỉ hộp thoại quyền vị trí hiện ra, 2 quyền còn lại không bị gọi (BR-04, AC-01) |
| AT-03 | Hộp thoại quyền đang mở | Chọn cho phép | Thẻ đổi sang nhãn “Đã cho phép” (MSG-06-01) (AC-01) |
| AT-04 | Hộp thoại quyền đang mở | Chọn từ chối | Thẻ hiện nhãn “Đã từ chối” (MSG-06-02) kèm nút “Mở Cài đặt” (AC-01, BR-05) |
| AT-05 | iOS, hộp thoại vị trí đang mở | Chỉ cho phép vị trí gần đúng | Thẻ Vị trí hiện nhãn “Cần vị trí chính xác” (MSG-06-03) kèm nút “Mở Cài đặt” (A3) |
| AT-06 | Quyền đã bị từ chối từ trước | Mở APP-06 | Thẻ hiện MSG-06-02 và “Mở Cài đặt”, app không gọi lại hộp thoại hệ điều hành (E1, A2) |
| AT-07 | Thẻ đang ở trạng thái từ chối | Bấm “Mở Cài đặt”, bật quyền rồi quay lại app | Mở trang cài đặt của GoTogether; quay lại thì thẻ tự đọc lại và hiện “Đã cho phép” (AC-02, AC-03, BR-08) |
| AT-08 | Android 12 trở xuống | Mở APP-06 | Thẻ Thông báo hiện sẵn “Đã cho phép” (BR-07) |
| AT-09 | Chưa cấp đủ quyền | Bấm “Bắt đầu chơi” | Luôn bấm được, đánh dấu hoàn tất luồng làm quen rồi mở link đang chờ hoặc APP-07; quyền còn thiếu hỏi lại khi dùng tính năng cần quyền (A1, BR-02, AC-04) |
| AT-10 | Có link đang chờ mở | Bấm “Bắt đầu chơi” | Mở màn hình đích của link, không phải APP-07 (luồng chính bước 6) |
| AT-11 | Đang ở APP-06, không có hộp thoại | Bấm Back (Android) | Giống “Bắt đầu chơi”, không quay lại APP-05 (AC-05) |
| AT-12 | Đã cấp đủ 3 quyền | APP-05 lưu hồ sơ xong | Bỏ qua APP-06, chuyển thẳng tới màn hình đích hoặc APP-07 (A4, BR-01) |
| AT-13 | Đã bấm “Bắt đầu chơi” ở máy này, đăng nhập trên máy khác | Đăng nhập máy mới | Vào thẳng APP-07, không hiện APP-06 (BR-01) |
| AT-14 | Quyền thông báo đang bị từ chối | Mở APP-07 | Hiện dải nhắc đóng được “Bạn đang tắt thông báo nên sẽ không biết khi có nhiệm vụ tuần mới” kèm “Bật thông báo”; đóng rồi thì 14 ngày sau mới hiện lại (BR-09) |
| AT-15 | Đã đăng nhập, chưa cho phép thông báo | Cho phép thông báo ở hộp thoại quyền hoặc trong Cài đặt điện thoại rồi quay lại app | App gửi mã thiết bị lên máy chủ ngay, không cần mở lại app; gửi lỗi thì lần quay lại app sau gửi lại |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Đọc từ hệ điều hành | Trạng thái quyền vị trí (kể cả chính xác / gần đúng), camera, thông báo. |
| Lưu trên điện thoại | Cờ “đã hoàn tất luồng làm quen”, link đang chờ (nếu có). |
| Máy chủ | Mã thiết bị để gửi thông báo đẩy (khi người dùng cho phép thông báo). |

## 11. Yêu cầu phi chức năng riêng

- Trình đọc màn hình đọc tên quyền, lý do và trạng thái của từng thẻ.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| permission_view | Mở APP-06 | Trạng thái ban đầu của 3 quyền |
| permission_result | Người dùng chọn trong hộp thoại | Loại quyền, kết quả (cho phép / từ chối / gần đúng) |
| onboarding_done | Bấm “Bắt đầu chơi” | Số quyền đã cấp, tổng thời gian luồng làm quen (giây) |

## 13. Câu hỏi mở (chưa chốt, không tự đoán khi code)

Không còn. Câu hỏi về quyền thư viện ảnh đã chốt ngày 09/12/2026: không xin (xem mục 2).

## 14. Màn hình liên quan

- APP-05 – Tạo hồ sơ (file `APP-05.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-17 – Check-in vị trí (file `APP-17.md`)
- APP-18 – Chụp ảnh kép (file `APP-18.md`)
- APP-42 – Cài đặt (file `APP-42.md`)

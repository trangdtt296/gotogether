# APP-12 – Tạo nhóm

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Nhóm
- **Màn hình làm gì:** Lập nhóm mới.
- **Thành phần chính:** Thành phố của nhóm (chỉ các thành phố chưa có nhóm), tên nhóm, ảnh nhóm, nút Tạo nhóm.
- **Ghi chú từ danh sách màn hình:** Người tạo là trưởng nhóm. Nhóm có từ 2 tới 10 thành viên. Thành phố không đổi được sau khi tạo.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-011, GT-036) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, V-01, V-02, V-03, V-04, V-05.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): V-03.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-12 |
| Tên màn hình | Tạo nhóm |
| Phân hệ | Nhóm |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-11, APP-07 (thẻ “Bạn chưa có nhóm”, bảng đổi nhóm), APP-09 (nút “Tạo nhóm”) |
| Màn hình tiếp theo | APP-13 Mời thành viên (ngay sau khi tạo); bấm “Xong” ở APP-13 thì sang APP-15 của nhóm vừa tạo (APP-13 BR-07) |
| Màn hình liên quan | ADM-17 Nhóm, ADM-22 (danh sách từ cấm) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-12 tạo một nhóm mới với thành phố của nhóm (bắt buộc, chỉ các thành phố người dùng chưa có nhóm), tên nhóm (bắt buộc) và ảnh nhóm (không bắt buộc). Người tạo trở thành trưởng nhóm. Tạo xong app chuyển ngay sang màn hình mời bạn để nhóm sớm đủ 2 người.

**Điều kiện trước**

- Người dùng đã đăng nhập.

**Sự kiện kích hoạt**

- Bấm “Tạo nhóm” ở APP-11, APP-07 hoặc APP-09.

**Kết quả sau khi hoàn thành**

- Nhóm mới được tạo với 1 thành viên là trưởng nhóm, có mã mời; người dùng ở APP-13.

## 3. Luồng xử lý

### Luồng chính

1. Người dùng chọn thành phố của nhóm. Danh sách chỉ gồm các thành phố đang hoạt động mà người dùng chưa có nhóm (BR-07); mặc định là thành phố đang xem nếu thành phố đó còn trống, không thì là thành phố trống đầu tiên.
2. Người dùng (không bắt buộc) bấm vào ảnh để thêm ảnh nhóm: chụp hoặc chọn từ thư viện; ảnh tự cắt vuông ở giữa, không có bước chỉnh ảnh.
3. Người dùng nhập tên nhóm; bộ đếm ký tự cập nhật.
4. Người dùng bấm “Tạo nhóm”. App kiểm tra thành phố và tên (V-05 → MSG-12-10; V-01 tới V-03 → MSG-12-01 tới MSG-12-03).
5. Máy chủ kiểm tra từ cấm, tạo nhóm, sinh mã mời 6 ký tự.
6. App chuyển sang APP-13 của nhóm vừa tạo; nhóm cũng trở thành nhóm đang chọn ở APP-07. Bấm “Xong” ở APP-13 thì sang APP-15 của nhóm vừa tạo (APP-13 BR-07).

### Luồng thay thế – A1. Thoát giữa chừng

1. Bấm quay lại khi đã nhập tên: hiện MSG-12-05 hỏi bỏ thay đổi. Chưa nhập gì thì quay lại ngay.

### Luồng thay thế – A2. Muốn lập nhóm mới ở thành phố đã có nhóm

1. (đã bỏ ngày 14/12/2026) Không còn dòng “Thành phố đã có nhóm?” ở APP-12. Muốn lập nhóm mới ở thành phố đã có nhóm thì rời nhóm hiện tại trước (APP-16), rồi tạo nhóm.
2. Người dùng đã có nhóm ở mọi thành phố: danh sách trống, hiện MSG-12-11. Bấm “Tạo nhóm” ở APP-11 thì không mở màn này, chỉ hiện MSG-12-11 dạng toast. Nếu vẫn vào được màn (dữ liệu vừa đổi) thì chỉ còn thông báo và nút “Về Nhóm của tôi”.

### Luồng ngoại lệ – E1. Tên không hợp lệ

1. Hiện lỗi dưới ô tên (MSG-12-01 tới MSG-12-03), không tạo nhóm.

### Luồng ngoại lệ – E2. Ảnh không hợp lệ / thiếu quyền

1. Xử lý như APP-05: MSG-12-06 (định dạng, dung lượng), MSG-12-07 (quyền camera; chọn ảnh từ thư viện không cần quyền).

### Luồng ngoại lệ – E3. Tải ảnh lên lỗi

1. Nhóm vẫn được tạo không kèm ảnh, hiện MSG-12-08; trưởng nhóm thêm ảnh sau ở APP-16.

### Luồng ngoại lệ – E4. Mất mạng

1. Hiện banner MSG-12-04 (dùng MSG-47-01) ở đầu màn hình, không khóa app, giữ nội dung đã nhập.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Tên nhóm: 2 đến 30 ký tự sau khi bỏ khoảng trắng đầu, cuối; được dùng chữ (có dấu), số, khoảng trắng, dấu câu thông dụng và biểu tượng cảm xúc; không chứa từ trong danh sách cấm (ADM-22). Không cần duy nhất. |
| BR-02 | Ảnh nhóm không bắt buộc: JPG, PNG, HEIC, tối đa 10 MB, app tự cắt vuông ở giữa. Không có ảnh thì dùng ảnh mặc định (biểu tượng nhóm trên nền màu ngẫu nhiên trong bảng màu). |
| BR-03 | Người tạo là trưởng nhóm. Mỗi người chỉ ở 1 nhóm cho mỗi thành phố (để không làm trùng nhiệm vụ). Muốn vào hoặc tạo nhóm khác cùng thành phố thì phải rời nhóm hiện tại. |
| BR-04 | Mã mời: 6 ký tự gồm chữ in hoa và số, bỏ các ký tự dễ nhầm (O, 0, I, 1), duy nhất trong hệ thống. |
| BR-05 | Mỗi nhóm có 1–10 thành viên; nhóm khởi tạo với 1 người (người tạo) và cần tối thiểu 2 thành viên để bắt đầu làm nhiệm vụ (QĐ-20 sửa đổi, BR-09 của APP-16). Tạo nhóm mới ở thành phố vừa rời nhóm khác tính là 1 lần đổi nhóm trong tuần (BR-10 của APP-14). |
| BR-06 | Tên nhóm đặt tự do: CLB, lớp hay hội nhóm chỉ cần tạo nhóm và đặt tên theo tên mình (ví dụ “CLB Chạy bộ NEU”). App không có loại nhóm riêng cho CLB. |
| BR-07 | Danh sách thành phố khi tạo nhóm chỉ gồm các thành phố đang hoạt động mà người dùng chưa có nhóm. Thành phố đã có nhóm không hiện trong danh sách; muốn đổi nhóm ở thành phố đó thì phải rời nhóm hiện tại trước (APP-16). |
| BR-08 | Thành phố là thông tin bắt buộc và không đổi được sau khi tạo nhóm. Thành phố quyết định nhiệm vụ, bảng xếp hạng của nhóm và cuốn hộ chiếu (theo thành phố) nhận tem của các thành viên. |
| BR-09 | Cảnh báo khi rời nhóm (áp dụng mọi trường hợp rời nhóm ở APP-12, APP-14, APP-16): trước khi rời, popup nêu rõ 4 hệ quả — (1) vẫn giữ 100% tem trong Hộ chiếu cá nhân (APP-22) và vẫn mở xem được chi tiết tem kèm ảnh kép đã chụp tới thời điểm rời nhóm (APP-23); (2) mất quyền dùng các voucher chưa dùng của nhóm cũ (APP-32); (3) không còn xem, tải Album nhóm (APP-24) và các ảnh nhóm phát sinh sau khi rời; (4) nếu là thành viên cuối cùng thì nhóm giải tán và điểm mùa bị xóa. Popup không nhắc gói Premium vì gói đi theo tài khoản cá nhân, rời nhóm không ảnh hưởng (QĐ-05). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-12.jpg" width="250" alt="APP-12 – Tạo nhóm">

_Tạo nhóm_

### 5.1 Trạng thái: Mặc định (`gcreate`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Tạo nhóm</div></div><div style="position:absolute;left:139px;top:124px"><div style="width:96px;height:96px;border-radius:28px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="40" height="40" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#C9BDA9" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#C9BDA9" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#C9BDA9" stroke-width="2" stroke-linecap="round"/></svg></div><div style="position:absolute;right:-6px;bottom:-4px;width:32px;height:32px;border-radius:50%;background:#1E2A4A;box-shadow:0 0 0 3px #FFF8EE;display:grid;place-items:center"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"><path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/></svg></div></div><div style="position:absolute;left:0;right:0;top:228px;text-align:center;font-size:14px;font-weight:900;color:#E0402F">Thêm ảnh nhóm (không bắt buộc)</div><div style="position:absolute;left:24px;top:266px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố của nhóm <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:290px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14px;font-weight:800;background:#1E2A4A;color:#fff">TP.HCM</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14px;font-weight:800;background:#fff;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Đà Nẵng</div></div><div style="position:absolute;left:24px;right:24px;top:340px;font-size:12.5px;font-weight:700;color:#6A7390">Chỉ hiện thành phố bạn chưa có nhóm. <span style="color:#E0402F;font-weight:900">Thành phố đã có nhóm?</span></div><div style="position:absolute;left:24px;top:372px;font-size:14px;font-weight:800;color:#1E2A4A">Tên nhóm <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:396px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="color:#B7AE9F;font-weight:600">Ví dụ: Hội đi bộ tối thứ Sáu</span></div></div><div style="position:absolute;right:24px;top:458px;font-size:13px;font-weight:700;color:#6A7390">0/30</div><div style="position:absolute;left:24px;right:24px;top:494px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:14px 16px;display:flex;gap:10px"><svg width="20" height="20" viewBox="0 0 24 24" style="flex:none;margin-top:1px"><circle cx="12" cy="12" r="10" fill="#4CB8FF"/><path d="M12 11v6M12 7.5h.01" stroke="#fff" stroke-width="2.4" stroke-linecap="round"/></svg><div style="font-size:14px;font-weight:650;line-height:1.5;color:#1E2A4A">Bạn sẽ là trưởng nhóm. Tạo xong, mời bạn bè bằng mã nhóm. Mỗi nhóm có từ 2 tới 10 thành viên.</div></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Tạo nhóm</div><div class="hi"></div><span class="pin" style="left:16px;top:58px">1</span><span class="pin" style="left:248px;top:124px">2</span><span class="pin" style="left:8px;top:296px">7</span><span class="pin" style="left:8px;top:404px">3</span><span class="pin" style="left:8px;top:508px">4</span><span class="pin" style="left:8px;top:738px">5</span></div>
```

### 5.2 Trạng thái: Lỗi tên nhóm (`gcreate-err`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Tạo nhóm</div></div><div style="position:absolute;left:139px;top:124px"><div style="width:96px;height:96px;border-radius:28px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="40" height="40" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#C9BDA9" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#C9BDA9" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#C9BDA9" stroke-width="2" stroke-linecap="round"/></svg></div><div style="position:absolute;right:-6px;bottom:-4px;width:32px;height:32px;border-radius:50%;background:#1E2A4A;box-shadow:0 0 0 3px #FFF8EE;display:grid;place-items:center"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"><path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/></svg></div></div><div style="position:absolute;left:0;right:0;top:228px;text-align:center;font-size:14px;font-weight:900;color:#E0402F">Thêm ảnh nhóm (không bắt buộc)</div><div style="position:absolute;left:24px;top:266px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố của nhóm <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:290px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14px;font-weight:800;background:#1E2A4A;color:#fff">TP.HCM</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14px;font-weight:800;background:#fff;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Đà Nẵng</div></div><div style="position:absolute;left:24px;right:24px;top:340px;font-size:12.5px;font-weight:700;color:#6A7390">Chỉ hiện thành phố bạn chưa có nhóm. <span style="color:#E0402F;font-weight:900">Thành phố đã có nhóm?</span></div><div style="position:absolute;left:24px;top:372px;font-size:14px;font-weight:800;color:#1E2A4A">Tên nhóm <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:396px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span>A</span></div></div><div style="position:absolute;left:24px;right:24px;top:458px;font-size:13.5px;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Tên nhóm cần từ 2 đến 30 ký tự.</div><div style="position:absolute;left:24px;right:24px;top:494px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:14px 16px;display:flex;gap:10px"><svg width="20" height="20" viewBox="0 0 24 24" style="flex:none;margin-top:1px"><circle cx="12" cy="12" r="10" fill="#4CB8FF"/><path d="M12 11v6M12 7.5h.01" stroke="#fff" stroke-width="2.4" stroke-linecap="round"/></svg><div style="font-size:14px;font-weight:650;line-height:1.5;color:#1E2A4A">Bạn sẽ là trưởng nhóm. Tạo xong, mời bạn bè bằng mã nhóm. Mỗi nhóm có từ 2 tới 10 thành viên.</div></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Tạo nhóm</div><div class="hi"></div><span class="pin" style="left:340px;top:456px">6</span></div>
```

### 5.3 (đã bỏ) Trạng thái: MSG-12-09 Rời nhóm cũ để tạo nhóm mới (cảnh báo hệ quả) (`gcreate-conflict`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Tạo nhóm</div></div><div style="position:absolute;left:139px;top:124px"><div style="width:96px;height:96px;border-radius:28px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="40" height="40" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#C9BDA9" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#C9BDA9" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#C9BDA9" stroke-width="2" stroke-linecap="round"/></svg></div><div style="position:absolute;right:-6px;bottom:-4px;width:32px;height:32px;border-radius:50%;background:#1E2A4A;box-shadow:0 0 0 3px #FFF8EE;display:grid;place-items:center"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"><path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/></svg></div></div><div style="position:absolute;left:0;right:0;top:228px;text-align:center;font-size:14px;font-weight:900;color:#E0402F">Thêm ảnh nhóm (không bắt buộc)</div><div style="position:absolute;left:24px;top:266px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố của nhóm <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:290px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14px;font-weight:800;background:#1E2A4A;color:#fff">TP.HCM</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14px;font-weight:800;background:#fff;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Đà Nẵng</div></div><div style="position:absolute;left:24px;right:24px;top:340px;font-size:12.5px;font-weight:700;color:#6A7390">Chỉ hiện thành phố bạn chưa có nhóm. <span style="color:#E0402F;font-weight:900">Thành phố đã có nhóm?</span></div><div style="position:absolute;left:24px;top:372px;font-size:14px;font-weight:800;color:#1E2A4A">Tên nhóm <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:396px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #1E2A4A;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span>Nhóm Mới Hà Nội</span></div></div><div style="position:absolute;right:24px;top:458px;font-size:13px;font-weight:700;color:#6A7390">15/30</div><div style="position:absolute;left:24px;right:24px;top:494px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:14px 16px;display:flex;gap:10px"><svg width="20" height="20" viewBox="0 0 24 24" style="flex:none;margin-top:1px"><circle cx="12" cy="12" r="10" fill="#4CB8FF"/><path d="M12 11v6M12 7.5h.01" stroke="#fff" stroke-width="2.4" stroke-linecap="round"/></svg><div style="font-size:14px;font-weight:650;line-height:1.5;color:#1E2A4A">Bạn sẽ là trưởng nhóm. Tạo xong, mời bạn bè bằng mã nhóm. Mỗi nhóm có từ 2 tới 10 thành viên.</div></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Tạo nhóm</div><div class="hi"></div><div style="position:absolute;inset:0;background:rgba(30,42,74,.55)"></div><div class="dlg"><div class="dlg-t">Rời Nhóm Đi Đâu Đó để tạo nhóm mới?</div><div class="dlg-b" style="text-align:left;font-size:13.5px">Mỗi thành phố bạn chỉ ở 1 nhóm.<br>• Bạn vẫn giữ 100% tem trong Hộ chiếu, xem lại được ảnh của tem đã đạt.<br>• Bạn mất quyền dùng voucher chưa dùng của nhóm.<br>• Bạn không xem được album nhóm từ lúc rời.<br>• Nếu bạn là người cuối cùng, nhóm giải tán và mất điểm mùa.</div><div class="dlg-acts"><div class="btn-s" style="flex:1">Hủy</div><div class="btn-p" style="flex:1;background:#D63A2A">Rời và tạo mới</div></div></div><span class="pin" style="left:14px;top:300px">8</span></div>
```

## 6. Mô tả thành phần

> APP-12 có 3 thông tin nhập: thành phố của nhóm (bắt buộc), ảnh nhóm (không bắt buộc) và tên nhóm (bắt buộc).

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Thanh tiêu đề | Nút quay lại + text | Có | Không | “Tạo nhóm” |  |
| 2 | Ảnh nhóm | Ảnh | Có | Có | Ảnh mặc định | Bấm mở bảng chọn ảnh (Chụp ảnh, Chọn từ thư viện, Xóa ảnh, Hủy) như APP-05. |
| 3 | Tên nhóm | Ô nhập (input) | Có | Có | Trống; gợi ý mờ “Ví dụ: Hội đi bộ tối thứ Sáu” | Bắt buộc. Tối đa 30 ký tự (không cho gõ quá), bộ đếm “x/30”. |
| 4 | Ô thông tin | Text | Có | Không | “Bạn sẽ là trưởng nhóm. Tạo xong, mời bạn bè bằng mã nhóm. Nhóm có từ 2 tới 10 thành viên.” |  |
| 5 | Nút “Tạo nhóm” | Nút chính | Có | Không | “Tạo nhóm” | Luôn bấm được trừ lúc đang xử lý. |
| 6 | Dòng báo lỗi | Text | Không | Không | Ẩn | Dưới ô tên. |
| 7 | Thành phố của nhóm | Nhóm lựa chọn (chọn 1) | Có | Có | Thành phố đang xem ở APP-07 (nếu còn trống) | Bắt buộc, không đổi được sau khi tạo. Chỉ hiện các thành phố người dùng chưa có nhóm (BR-07). Nhóm chỉ làm nhiệm vụ của thành phố này. |
| 8 | (đã bỏ) Hộp “Rời nhóm để tạo nhóm mới?” |  |  |  |  | Bỏ cùng A2 (14/12/2026). |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm ảnh nhóm | Bất kỳ | Mở bảng chọn ảnh. |
| AC-02 | Gõ tên | Bất kỳ | Cập nhật bộ đếm, ẩn lỗi. |
| AC-03 | Bấm “Tạo nhóm” | Không đang xử lý | Kiểm tra (MSG-12-01 tới MSG-12-03, MSG-12-10), tạo nhóm, chuyển APP-13. |
| AC-05 | Bấm chọn thành phố | Bất kỳ | Chọn thành phố của nhóm trong danh sách thành phố còn trống (BR-07). |
| AC-06 | (đã bỏ) |  | Bỏ cùng A2 (14/12/2026). |
| AC-04 | Bấm quay lại / Back | Bất kỳ | Theo A1. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Tên không trống | Còn ký tự sau khi bỏ khoảng trắng. | MSG-12-01 |
| V-02 | Độ dài tên | 2 đến 30 ký tự. | MSG-12-02 |
| V-03 | Từ cấm (máy chủ) | Không chứa từ cấm. | MSG-12-03 |
| V-04 | Ảnh hợp lệ | Đúng định dạng, không quá 10 MB. | MSG-12-06 |
| V-05 | Thành phố đã chọn | Đã chọn 1 thành phố đang hoạt động mà người dùng chưa có nhóm. | MSG-12-10 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-12-01 | Lỗi | Dòng báo lỗi dưới ô |  | Bạn đặt tên cho nhóm nhé. |  |
| MSG-12-02 | Lỗi | Dòng báo lỗi dưới ô |  | Tên nhóm cần từ 2 đến 30 ký tự. |  |
| MSG-12-03 | Lỗi | Dòng báo lỗi dưới ô |  | Tên này chưa phù hợp. Bạn chọn tên khác nhé. |  |
| MSG-12-04 | Lỗi | Banner đầu màn hình — dùng MSG-47-01 của APP-47 (không khóa app) | Mất kết nối mạng | Bạn kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại nhé. | Thử lại, × |
| MSG-12-05 | Xác nhận | Popup | Bỏ tạo nhóm? | Tên và ảnh bạn vừa nhập sẽ không được lưu. | Ở lại, Bỏ |
| MSG-12-06 | Lỗi | Toast, tự ẩn sau 3 giây |  | Ảnh cần là JPG, PNG hoặc HEIC và không quá 10 MB. |  |
| MSG-12-07 | Lỗi | Popup | Chưa có quyền truy cập ảnh | Bạn mở Cài đặt để cho GoTogether dùng camera nhé. | Để sau, Mở Cài đặt |
| MSG-12-08 | Thông báo | Toast |  | Đã tạo nhóm nhưng chưa tải được ảnh. Bạn thêm ảnh sau trong Quản lý nhóm nhé. |  |
| MSG-12-09 | (đã bỏ) |  |  | Bỏ cùng A2 (14/12/2026). |  |
| MSG-12-10 | Lỗi | Dòng báo lỗi dưới ô |  | Bạn chọn thành phố cho nhóm nhé. |  |
| MSG-12-11 | Thông báo | Thay danh sách thành phố | Bạn đã có nhóm ở mọi thành phố | Mỗi thành phố bạn chỉ ở 1 nhóm. Muốn lập nhóm mới, bạn rời một nhóm hiện tại trước nhé. | Về Nhóm của tôi |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Người dùng đã có nhóm ở Hà Nội; TP.HCM đang hoạt động và chưa có nhóm | Mở danh sách chọn thành phố | Không có Hà Nội, có TP.HCM (BR-07) |
| AT-02 | Đã chọn thành phố | Nhập tên 1 ký tự sau khi bỏ khoảng trắng rồi bấm “Tạo nhóm” | Lỗi MSG-12-02 dưới ô tên, không tạo nhóm (V-02) |
| AT-03 | Tên chứa từ trong danh sách cấm | Bấm “Tạo nhóm” | Máy chủ từ chối, hiện MSG-12-03 (V-03) |
| AT-04 | Tên và thành phố hợp lệ | Bấm “Tạo nhóm” | Người tạo là trưởng nhóm, nhóm có mã mời 6 ký tự không chứa O, 0, I, 1; app mở APP-13 (BR-03, BR-04, AC-03) |
| AT-05 | Đã chọn ảnh, tải ảnh lên bị lỗi | Bấm “Tạo nhóm” | Nhóm vẫn được tạo không kèm ảnh, hiện MSG-12-08 (E3) |
| AT-06 | Đã nhập tên | Bấm quay lại | Hiện MSG-12-05 hỏi bỏ thay đổi (A1) |
| AT-07 | Người dùng đã có nhóm ở mọi thành phố | Bấm “Tạo nhóm” ở APP-11 | Không mở APP-12, hiện toast MSG-12-11 (A2) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Danh sách thành phố người dùng chưa có nhóm; tạo nhóm: thành phố, tên, ảnh, trưởng nhóm, thời điểm tạo, mã mời cố định. |

## 11. Yêu cầu phi chức năng riêng

- Tạo nhóm trả kết quả trong 2 giây (không tính tải ảnh).

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| group_create | Tạo nhóm thành công | Thành phố, có ảnh hay không, số nhóm người dùng đang có |

## 13. Màn hình liên quan

- APP-11 – Nhóm của tôi (file `APP-11.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)
- APP-13 – Mời thành viên (file `APP-13.md`)
- ADM-17 – Nhóm (file `ADM-17.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)

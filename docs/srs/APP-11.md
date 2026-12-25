# APP-11 – Nhóm của tôi

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Nhóm
- **Màn hình làm gì:** Tab “Nhóm”: xem và chuyển qua lại giữa các nhóm.
- **Thành phần chính:** Danh sách nhóm (mỗi thẻ ghi thành phố), nút Tạo nhóm, nút Nhập mã nhóm.
- **Ghi chú từ danh sách màn hình:** Mỗi người tối đa 1 nhóm cho mỗi thành phố, nên số nhóm tối đa bằng số thành phố đang hoạt động. Nhóm CLB, trường, lớp chỉ là tên nhóm.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-037) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-05, BR-04, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): V-01.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-11 |
| Tên màn hình | Nhóm của tôi (tab “Nhóm”) |
| Phân hệ | Nhóm |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | Tab “Nhóm” trên thanh điều hướng |
| Màn hình tiếp theo | APP-12 Tạo nhóm, APP-14 Tham gia nhóm (nhập mã), APP-15 Chi tiết nhóm |
| Màn hình liên quan | APP-07 (thẻ nhóm, bảng đổi nhóm), APP-15 Chi tiết nhóm |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

Tab thứ hai của thanh điều hướng là “Nhóm”. App chỉ có một loại nhóm: câu lạc bộ, lớp hay hội nhóm cũng chỉ cần tạo nhóm và đặt tên theo tên mình (ví dụ “CLB Chạy bộ NEU”).

APP-11 liệt kê các nhóm người dùng đang tham gia và là lối vào để tạo nhóm mới hoặc vào nhóm bằng mã. Mỗi thành phố người dùng chỉ ở một nhóm, nên số nhóm tối đa bằng số thành phố đang hoạt động (BR-01).

Mỗi thẻ nhóm cho thấy nhanh tình hình của nhóm: số thành viên, vai trò của người dùng, tiến độ tuần, điểm và hạng mùa.

**Điều kiện trước**

- Người dùng đã đăng nhập, hồ sơ hoàn tất.

**Sự kiện kích hoạt**

- Bấm tab “Nhóm”.
- Mở lại sau khi tạo nhóm, rời nhóm hoặc nhóm giải tán (APP-12, APP-16).

**Kết quả sau khi hoàn thành**

- Người dùng mở được nhóm, tạo nhóm hoặc vào nhóm bằng mã.

## 3. Luồng xử lý

### Luồng chính

1. App tải danh sách nhóm của người dùng.
2. App hiển thị tiêu đề “Nhóm của tôi”, 2 nút “Tạo nhóm”, “Nhập mã nhóm” và danh sách thẻ nhóm theo BR-02.
3. Người dùng bấm một thẻ: mở APP-15 của nhóm đó.

### Luồng thay thế – A1. Chưa có nhóm nào

1. Hiện trạng thái trống: logo, “Bạn chưa có nhóm nào”, lời hướng dẫn và 2 nút “Tạo nhóm”, “Nhập mã nhóm”.

### Luồng thay thế – A2. Tạo nhóm / Nhập mã

1. Bấm “Tạo nhóm”: mở APP-12. Bấm “Nhập mã nhóm”: mở APP-14 ở chế độ nhập mã.

### Luồng thay thế – A3. Làm mới

1. Kéo xuống để tải lại danh sách.

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); danh sách nhóm phía dưới để rỗng (QĐ-15, QĐ-16).

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; danh sách nhóm để rỗng.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mô hình 1 nhóm = 1 thành phố: mỗi người chỉ tham gia tối đa 1 nhóm cho mỗi thành phố (để không làm trùng nhiệm vụ). Muốn vào hoặc tạo nhóm khác cùng thành phố thì phải rời nhóm hiện tại. Vì vậy số nhóm tối đa của một người bằng số thành phố đang hoạt động (ADM-18). Nhóm CLB, trường, lớp chỉ là tên nhóm thông thường, không phải loại nhóm riêng. |
| BR-02 | Sắp xếp: nhóm có hoạt động gần nhất (hoàn thành nhiệm vụ, có người vào nhóm) lên đầu. Tính cả lượt hoàn thành hợp lệ và lần có người vào nhóm, lấy lần mới nhất. |
| BR-03 | Thẻ nhóm gồm: ảnh nhóm, tên nhóm, thành phố của nhóm, số thành viên (tối đa 10), dòng “bạn là trưởng nhóm” nếu đúng, 3 ô số: tiến độ tuần (x/3), điểm mùa, hạng trong bảng xếp hạng thành phố. 3 ô số chỉ để xem, không bấm được; bấm vào thẻ là mở APP-15. Nhóm đã gửi yêu cầu, đang chờ duyệt cũng hiện thành thẻ (ảnh, tên, số thành viên, thành phố) nhưng không bấm được; 3 ô số thay bằng dải “Đang chờ trưởng nhóm duyệt” (chốt 15/12/2026). |
| BR-05 | Quy mô nhóm: tối thiểu 2, tối đa 10 thành viên, áp dụng như nhau cho mọi nhóm (BR-09 của APP-16). |
| BR-04 | Mỗi nhóm chỉ thuộc một thành phố nên hạng hiển thị là hạng của nhóm trong bảng xếp hạng thành phố đó trong mùa hiện tại; nhóm chưa có điểm hiện “–” (chốt 14/12/2026). Ngoài mùa: tiến độ 0/3, điểm 0, hạng “–”. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-11.jpg" width="250" alt="APP-11 – Có nhóm ở 2 thành phố">

_Có nhóm ở 2 thành phố_

### 5.1 Trạng thái: Mặc định (`groups`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:60px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Nhóm của tôi</div><div style="position:absolute;left:24px;top:116px;width:327px;display:flex;gap:10px"><span style="flex:1;height:46px;border-radius:14px;background:#FF5A47;color:#fff;font-size:15.5px;font-weight:900;display:flex;align-items:center;justify-content:center;gap:6px"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.8" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>Tạo nhóm</span><span style="flex:1;height:46px;border-radius:14px;box-shadow:inset 0 0 0 2px #1E2A4A;font-size:15.5px;font-weight:900;color:#1E2A4A;display:grid;place-items:center">Nhập mã nhóm</span></div><div style="position:absolute;left:24px;top:180px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px;box-shadow:inset 0 0 0 1.5px #F0E4D2;margin-bottom:10px"><div style="display:flex;gap:12px;align-items:center"><div style="width:56px;height:56px;border-radius:16px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:18px"><svg width="28" height="28" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;align-items:center"><span style="font-size:16.5px;font-weight:900;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Nhóm Đi Đâu Đó</span></div><div style="font-size:13px;font-weight:700;color:#6A7390;margin-top:2px">5 thành viên, bạn là trưởng nhóm</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="display:flex;gap:8px;margin-top:12px"><div style="flex:1;border-radius:12px;background:#F7F1E7;padding:8px 10px"><div style="font-size:11.5px;font-weight:800;color:#6A7390">Tuần này</div><div style="font-size:15px;font-weight:900;color:#1E2A4A">1/3</div></div><div style="flex:1;border-radius:12px;background:#F7F1E7;padding:8px 10px"><div style="font-size:11.5px;font-weight:800;color:#6A7390">Điểm mùa</div><div style="font-size:15px;font-weight:900;color:#1E2A4A">14</div></div><div style="flex:1;border-radius:12px;background:#F7F1E7;padding:8px 10px"><div style="font-size:11.5px;font-weight:800;color:#6A7390">Hạng</div><div style="font-size:15px;font-weight:900;color:#1E2A4A">#8 Hà Nội</div></div></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px;box-shadow:inset 0 0 0 1.5px #F0E4D2;margin-bottom:10px"><div style="display:flex;gap:12px;align-items:center"><div style="width:56px;height:56px;border-radius:16px;background:#4CB8FF;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:18px"><svg width="28" height="28" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;align-items:center"><span style="font-size:16.5px;font-weight:900;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Hội Chè Cuối Tuần</span></div><div style="font-size:13px;font-weight:700;color:#6A7390;margin-top:2px">3 thành viên</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="display:flex;gap:8px;margin-top:12px"><div style="flex:1;border-radius:12px;background:#F7F1E7;padding:8px 10px"><div style="font-size:11.5px;font-weight:800;color:#6A7390">Tuần này</div><div style="font-size:15px;font-weight:900;color:#1E2A4A">0/3</div></div><div style="flex:1;border-radius:12px;background:#F7F1E7;padding:8px 10px"><div style="font-size:11.5px;font-weight:800;color:#6A7390">Điểm mùa</div><div style="font-size:15px;font-weight:900;color:#1E2A4A">6</div></div><div style="flex:1;border-radius:12px;background:#F7F1E7;padding:8px 10px"><div style="font-size:11.5px;font-weight:800;color:#6A7390">Hạng</div><div style="font-size:15px;font-weight:900;color:#1E2A4A">#41 Hà Nội</div></div></div></div></div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><span class="pin" style="left:230px;top:64px">1</span><span class="pin" style="left:8px;top:126px">2</span><span class="pin" style="left:180px;top:126px">3</span><span class="pin" style="left:8px;top:190px">4</span><span class="pin" style="left:8px;top:250px">5</span><span class="pin" style="left:8px;top:742px">6</span></div>
```

### 5.2 Trạng thái: Chưa có nhóm (`groups-empty`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:60px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Nhóm của tôi</div><div style="position:absolute;left:24px;right:24px;top:180px;text-align:center"><div style="display:inline-block;transform:rotate(-6deg);line-height:0;opacity:.9"><svg width="110" height="110" viewBox="0 0 100 100" role="img" aria-label="Logo GoTogether"><defs><mask id="gt14m"><rect width="100" height="100" fill="#fff"/><g fill="#000"><circle cx="6" cy="6" r="3.4"/><circle cx="6" cy="94" r="3.4"/><circle cx="6" cy="6" r="3.4"/><circle cx="94" cy="6" r="3.4"/><circle cx="14" cy="6" r="3.4"/><circle cx="14" cy="94" r="3.4"/><circle cx="6" cy="14" r="3.4"/><circle cx="94" cy="14" r="3.4"/><circle cx="22" cy="6" r="3.4"/><circle cx="22" cy="94" r="3.4"/><circle cx="6" cy="22" r="3.4"/><circle cx="94" cy="22" r="3.4"/><circle cx="30" cy="6" r="3.4"/><circle cx="30" cy="94" r="3.4"/><circle cx="6" cy="30" r="3.4"/><circle cx="94" cy="30" r="3.4"/><circle cx="38" cy="6" r="3.4"/><circle cx="38" cy="94" r="3.4"/><circle cx="6" cy="38" r="3.4"/><circle cx="94" cy="38" r="3.4"/><circle cx="46" cy="6" r="3.4"/><circle cx="46" cy="94" r="3.4"/><circle cx="6" cy="46" r="3.4"/><circle cx="94" cy="46" r="3.4"/><circle cx="54" cy="6" r="3.4"/><circle cx="54" cy="94" r="3.4"/><circle cx="6" cy="54" r="3.4"/><circle cx="94" cy="54" r="3.4"/><circle cx="62" cy="6" r="3.4"/><circle cx="62" cy="94" r="3.4"/><circle cx="6" cy="62" r="3.4"/><circle cx="94" cy="62" r="3.4"/><circle cx="70" cy="6" r="3.4"/><circle cx="70" cy="94" r="3.4"/><circle cx="6" cy="70" r="3.4"/><circle cx="94" cy="70" r="3.4"/><circle cx="78" cy="6" r="3.4"/><circle cx="78" cy="94" r="3.4"/><circle cx="6" cy="78" r="3.4"/><circle cx="94" cy="78" r="3.4"/><circle cx="86" cy="6" r="3.4"/><circle cx="86" cy="94" r="3.4"/><circle cx="6" cy="86" r="3.4"/><circle cx="94" cy="86" r="3.4"/><circle cx="94" cy="6" r="3.4"/><circle cx="94" cy="94" r="3.4"/><circle cx="6" cy="94" r="3.4"/><circle cx="94" cy="94" r="3.4"/></g></mask></defs><rect x="6" y="6" width="88" height="88" rx="2" fill="#FF5A47" mask="url(#gt14m)"/><rect x="14.5" y="14.5" width="71" height="71" rx="2" fill="none" stroke="#FFFFFF" stroke-opacity=".6" stroke-width="1.3" stroke-dasharray="2.2 2.4"/><path d="M26 79Q28 61 50 59" fill="none" stroke="#FFFFFF" stroke-width="6" stroke-linecap="round" stroke-dasharray="0.1 9.5"/><path d="M74 79Q72 61 50 59" fill="none" stroke="#FFC83A" stroke-width="6" stroke-linecap="round" stroke-dasharray="0.1 9.5"/><circle cx="26" cy="79" r="6.5" fill="#FFFFFF"/><circle cx="74" cy="79" r="6.5" fill="#FFC83A"/><g transform="translate(50 32) scale(.8)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FFFFFF"/><circle r="6.5" fill="#FF5A47"/></g></svg></div><div style="font-size:20px;font-weight:900;color:#1E2A4A;margin-top:18px">Bạn chưa có nhóm nào</div><div style="font-size:15px;font-weight:650;color:#6A7390;line-height:1.5;margin-top:6px">Tạo nhóm rồi gửi mã cho bạn bè, hoặc nhập mã nhóm bạn được mời. Mỗi nhóm có từ 2 tới 10 thành viên.</div></div><div style="position:absolute;left:24px;top:470px;width:327px;display:flex;gap:10px"><span style="flex:1;height:46px;border-radius:14px;background:#FF5A47;color:#fff;font-size:15.5px;font-weight:900;display:flex;align-items:center;justify-content:center;gap:6px"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.8" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>Tạo nhóm</span><span style="flex:1;height:46px;border-radius:14px;box-shadow:inset 0 0 0 2px #1E2A4A;font-size:15.5px;font-weight:900;color:#1E2A4A;display:grid;place-items:center">Nhập mã nhóm</span></div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><span class="pin" style="left:8px;top:300px">7</span></div>
```

## 6. Mô tả thành phần

> APP-11 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Tiêu đề | Text | Có | Không | “Nhóm của tôi” |  |
| 2 | Nút “Tạo nhóm” | Mục trong bảng “Thêm nhóm” | Có | Không | “Tạo nhóm” | Đã có nhóm: nút biểu tượng “Thêm nhóm” ở góc trên phải mở bảng chọn (chốt 14/12/2026). Chưa có nhóm: nút chính giữa màn hình. Mở APP-12. |
| 3 | Nút “Nhập mã nhóm” | Mục trong bảng “Thêm nhóm” | Có | Không | “Nhập mã nhóm” | Mở APP-14 (chế độ nhập mã). |
| 4 | Thẻ nhóm | Thẻ có thể bấm | Khi có nhóm | Không |  | Nội dung theo BR-03. Bấm mở APP-15. |
| 5 | 3 ô số trên thẻ | Ô thông tin | Khi có nhóm | Không | “Tuần này x/3”, “Điểm mùa”, “Hạng” | Theo BR-03, BR-04. |
| 6 | Thanh điều hướng dưới | Thanh tab | Có | Không | Tab “Nhóm” đang chọn | Dùng chung (BR-10 của APP-07). |
| 7 | Trạng thái trống | Ảnh + text + 2 nút | Khi chưa có nhóm | Không | “Bạn chưa có nhóm nào”; “Tạo nhóm rồi gửi mã cho bạn bè, hoặc nhập mã nhóm bạn được mời. Mỗi nhóm có từ 2 tới 10 thành viên, mỗi thành phố bạn ở 1 nhóm.” |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Tạo nhóm” | Bất kỳ | Mở APP-12. |
| AC-02 | Bấm “Nhập mã nhóm” | Bất kỳ | Mở APP-14 chế độ nhập mã. |
| AC-03 | Bấm thẻ nhóm | Có nhóm | Mở APP-15. |
| AC-04 | Kéo xuống | Đầu danh sách | Tải lại. |
| AC-05 | Bấm lại tab “Nhóm” | Đang ở APP-11 | Cuộn lên đầu. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Kết nối mạng | Gọi được máy chủ khi tải. | Banner MSG-47-01 (lỗi mạng) / MSG-47-08 (máy chủ lỗi) |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-11-01 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |
| MSG-11-02 | (đã bỏ) |  |  | Màn hình không còn khối báo lỗi riêng. Máy chủ lỗi thì hiện banner MSG-47-08, lỗi mạng thì MSG-47-01; danh sách phía dưới để rỗng (QĐ-16). |  |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Người dùng có 2 nhóm; nhóm B có người vào sau lần hoạt động gần nhất của nhóm A | Mở APP-11 | Nhóm B đứng trên nhóm A (BR-02); mỗi thẻ có đủ thông tin theo BR-03 |
| AT-02 | Người dùng chưa có nhóm nào | Mở APP-11 | Hiện “Bạn chưa có nhóm nào” cùng 2 nút “Tạo nhóm”, “Nhập mã nhóm” (A1) |
| AT-03 | Nhóm chưa có điểm trong mùa hiện tại | Mở APP-11 | Ô hạng hiện “–” (BR-04) |
| AT-04 | Máy mất mạng | Mở APP-11, có mạng lại rồi kéo xuống | Lúc đầu hiện banner MSG-47-01 và danh sách rỗng; sau khi kéo thì tải được (E1, AC-04) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Danh sách nhóm của người dùng: ảnh, tên, số thành viên, vai trò, số nhiệm vụ xong trong tuần, điểm mùa, hạng. Nhóm không có trạng thái hay nhãn Premium (QĐ-37). |
| Lưu trên điện thoại | Không lưu danh sách nhóm (QĐ-15); chỉ lưu nhóm đang chọn. |

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| groups_view | Mở APP-11 | Số nhóm |
| group_open | Bấm thẻ nhóm | Mã nhóm, vai trò |

## 12. Màn hình liên quan

- APP-12 – Tạo nhóm (file `APP-12.md`)
- APP-14 – Tham gia nhóm (file `APP-14.md`)
- APP-15 – Chi tiết nhóm (file `APP-15.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)

# APP-27 – Bảng xếp hạng

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bảng xếp hạng
- **Màn hình làm gì:** Cho thấy nhóm nào đang dẫn đầu thành phố mùa này.
- **Thành phần chính:** Thanh chọn thành phố (Hà Nội, TP.HCM, Đà Nẵng) và mùa, bục top 3, danh sách, dòng nhóm của tôi ghim ở cuối (khi có nhóm).
- **Ghi chú từ danh sách màn hình:** Xếp theo điểm → đạt điểm sớm hơn → nhiều nhiệm vụ Khó hơn → nhóm tạo sớm hơn (QĐ-59). Nhóm giải tán bị ẩn khỏi bảng đang chạy. Admin chốt (ADM-19, QĐ-82) sớm nhất sau khi mùa kết thúc 1 ngày (QĐ-79).
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-013, GT-086) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-10, BR-07, BR-08, BR-09.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-04.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-27 |
| Tên màn hình | Bảng xếp hạng (tab “Xếp hạng”) |
| Phân hệ | Bảng xếp hạng |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | Tab “Xếp hạng” |
| Màn hình tiếp theo | APP-28 Chi tiết hạng nhóm |
| Màn hình liên quan | ADM-19 Mùa chơi |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-27 xếp hạng các nhóm theo thành phố, chỉ tính điểm nhiệm vụ thành phố. App chỉ có một bảng xếp hạng duy nhất là bảng theo thành phố.

**Sự kiện kích hoạt**

- Bấm tab “Xếp hạng”.

## 3. Luồng xử lý

### Luồng chính

1. Mở bảng của thành phố đang xem ở APP-07, mùa hiện tại.
2. Hiển thị bục top 3, danh sách từ hạng 4, và thanh ghim hạng của nhóm đang chọn ở cuối màn hình.
3. Bấm một nhóm: mở APP-28.

### Luồng thay thế – A1. Đổi thành phố / mùa

1. Bấm nút chọn thành phố hoặc mùa. Mùa đã kết thúc hiện bảng chốt cuối mùa.

### Luồng thay thế – A2. Chưa có nhóm

1. Người dùng chưa có nhóm ở thành phố đang xem vẫn xem bảng xếp hạng đầy đủ; chỉ không có thanh ghim “nhóm của bạn” ở cuối màn hình. Không hiện lời mời tạo nhóm (BR-08).

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); màn hình phía dưới hiện danh sách rỗng, không có nội dung cũ vì app không lưu dữ liệu trên máy (QĐ-15).
2. Bấm “Thử lại”: gọi lại đúng lệnh vừa thất bại.

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; nội dung phía dưới để rỗng, bấm “Thử lại” để gọi lại.

### Luồng ngoại lệ – E3. Danh sách trống (trạng thái rỗng)

1. Thành phố hoặc mùa đang chọn chưa có nhóm nào ghi điểm: ẩn bục top 3, hiện khối trống “Chưa có nhóm nào ghi điểm ở {thành phố} mùa này.”

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi nhóm chỉ có mặt ở bảng của thành phố của nhóm. |
| BR-02 | Chỉ tính điểm nhiệm vụ thành phố. |
| BR-03 | Điểm reset mỗi mùa. Gồm cả điểm nhiệm vụ bí mật. |
| BR-04 | Thứ tự xếp hạng (QĐ-59): (1) tổng điểm mùa cao hơn; (2) bằng điểm thì nhóm đạt tới số điểm đó sớm hơn (theo giờ máy chủ ghi nhận lượt hoàn thành) xếp trên; (3) vẫn bằng thì nhóm có nhiều nhiệm vụ Khó hơn trong mùa xếp trên; (4) vẫn bằng thì nhóm được tạo sớm hơn xếp trên. |
| BR-05 | Hiện top 100; người dùng luôn thấy hạng của mình ở thanh ghim dù ngoài top 100. |
| BR-06 | Chỉ hiện tên nhóm, không hiện tên thành viên. |
| BR-10 | Nhóm giải tán giữa mùa (QĐ-59): bị ẩn khỏi bảng đang chạy ngay khi giải tán, các nhóm phía dưới lên hạng. Bảng đã chốt của mùa trước giữ nguyên tên và hạng của nhóm đó để đối chiếu giải thưởng. Khi chốt mùa: nhóm giải tán trước lúc mùa kết thúc không có hạng ở mùa đó; nhóm giải tán từ lúc mùa kết thúc trở đi (kể cả trước khi admin chốt) vẫn có hạng (chốt 24/12/2026). |
| BR-07 | Cập nhật gần thời gian thực (chậm tối đa 1 phút). |
| BR-08 | Người dùng chưa có nhóm vẫn xem được bảng xếp hạng đầy đủ, chỉ không có dòng “nhóm của bạn” ghim ở cuối màn hình. Màn này không mời tạo nhóm (MSG-27-01 đã bỏ). |
| BR-09 | Mùa kết thúc lúc 23:59:59 ngày cuối của mùa (QĐ-75); từ đó tới khi admin bấm “Chốt mùa” ở ADM-19 (sớm nhất sau 1 ngày, QĐ-82) là thời gian chờ chốt: admin xử lý xong báo cáo, lượt check-in sai; đầu bảng hiện nhãn MSG-27-02 “Đang chốt kết quả”, kể cả khi đã quá 1 ngày mà admin chưa chốt. Sau khi chốt, thứ hạng và điểm của mùa đó cố định, không đổi nữa; lượt hoàn thành của mùa đã chốt không hủy được nữa (BR-06 của ADM-15). Vì đã bỏ chế độ nộp ngoại tuyến (QĐ-04) nên không còn lượt nộp đến muộn sau hạn chót. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-27.jpg" width="250" alt="APP-27 – Bục 3 nhóm dẫn đầu">

_Bục 3 nhóm dẫn đầu_

### 5.1 Trạng thái: Xếp hạng nhóm theo thành phố (`lb-city`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:60px;font-size:28px;font-weight:900;color:#1E2A4A">Bảng xếp hạng</div><div style="position:absolute;left:24px;right:24px;top:108px;font-size:13px;font-weight:700;color:#6A7390;line-height:1.45">Xếp hạng nhóm theo thành phố, tính điểm nhiệm vụ thành phố.</div><div style="position:absolute;left:24px;top:166px;display:flex;gap:8px"><span style="height:34px;padding:0 12px;border-radius:17px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;font-size:13.5px;font-weight:900;color:#1E2A4A;display:inline-flex;gap:4px;align-items:center">Hà Nội<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="3" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span><span style="height:34px;padding:0 12px;border-radius:17px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;font-size:13.5px;font-weight:900;color:#1E2A4A;display:inline-flex;gap:4px;align-items:center">Mùa 1, tuần 6/12<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="3" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="position:absolute;left:24px;top:216px;width:327px;display:flex;gap:10px;align-items:flex-end"><div style="flex:1;display:flex;flex-direction:column;align-items:center"><div style="width:48px;height:48px;border-radius:15px;background:#2ED3A0;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:15px"><svg width="24" height="24" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="font-size:12.5px;font-weight:900;color:#1E2A4A;margin-top:6px;text-align:center;line-height:1.2;height:30px;overflow:hidden">Team Bánh Mì</div><div style="font-size:12px;font-weight:800;color:#6A7390">35 điểm</div><div style="width:100%;height:54px;margin-top:6px;border-radius:12px 12px 0 0;background:#FFC83A;display:grid;place-items:center;color:#fff;font-size:22px;font-weight:900">2</div></div><div style="flex:1;display:flex;flex-direction:column;align-items:center"><div style="width:58px;height:58px;border-radius:18px;background:#4CB8FF;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:19px"><svg width="29" height="29" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="font-size:12.5px;font-weight:900;color:#1E2A4A;margin-top:6px;text-align:center;line-height:1.2;height:30px;overflow:hidden">Hội Phượt Cuối Tuần</div><div style="font-size:12px;font-weight:800;color:#6A7390">38 điểm</div><div style="width:100%;height:76px;margin-top:6px;border-radius:12px 12px 0 0;background:#FF5A47;display:grid;place-items:center;color:#fff;font-size:22px;font-weight:900">1</div></div><div style="flex:1;display:flex;flex-direction:column;align-items:center"><div style="width:48px;height:48px;border-radius:15px;background:#FFC83A;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:15px"><svg width="24" height="24" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="font-size:12.5px;font-weight:900;color:#1E2A4A;margin-top:6px;text-align:center;line-height:1.2;height:30px;overflow:hidden">Bộ Tứ Siêu Đẳng</div><div style="font-size:12px;font-weight:800;color:#6A7390">33 điểm</div><div style="width:100%;height:40px;margin-top:6px;border-radius:12px 12px 0 0;background:#4CB8FF;display:grid;place-items:center;color:#fff;font-size:22px;font-weight:900">3</div></div></div><div style="position:absolute;left:24px;top:420px;width:327px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="height:52px;display:flex;align-items:center;gap:12px;"><span style="width:28px;font-size:15px;font-weight:900;color:#6A7390;text-align:center">4</span><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Nhóm Lẩu Thứ Bảy</span><span style="font-size:15px;font-weight:900;color:#1E2A4A">31</span></div><div style="height:52px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:28px;font-size:15px;font-weight:900;color:#6A7390;text-align:center">5</span><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Hội Chè Sầu Riêng</span><span style="font-size:15px;font-weight:900;color:#1E2A4A">30</span></div><div style="height:52px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:28px;font-size:15px;font-weight:900;color:#6A7390;text-align:center">6</span><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Đi Đâu Cũng Được</span><span style="font-size:15px;font-weight:900;color:#1E2A4A">29</span></div><div style="height:52px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:28px;font-size:15px;font-weight:900;color:#6A7390;text-align:center">7</span><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Ba Con Mèo</span><span style="font-size:15px;font-weight:900;color:#1E2A4A">27</span></div></div><div style="position:absolute;left:16px;right:16px;top:640px;border-radius:16px;background:#1E2A4A;color:#fff;height:58px;display:flex;align-items:center;gap:12px;padding:0 16px;box-shadow:0 8px 20px rgba(30,42,74,.25)"><span style="font-size:16px;font-weight:900;width:30px">8</span><div style="width:32px;height:32px;border-radius:10px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:10px"><svg width="16" height="16" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><span style="flex:1;font-size:15px;font-weight:900">Nhóm Đi Đâu Đó (nhóm bạn)</span><span style="font-size:15px;font-weight:900">24</span></div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><span class="pin" style="left:8px;top:118px">1</span><span class="pin" style="left:8px;top:170px">2</span><span class="pin" style="left:8px;top:240px">3</span><span class="pin" style="left:8px;top:430px">4</span><span class="pin" style="left:8px;top:652px">5</span></div>
```

## 6. Mô tả thành phần

> APP-27 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Chọn thành phố, mùa | Nút chọn | Có | Có | Thành phố đang xem; mùa hiện tại | Gồm các mùa đã bắt đầu của thành phố. |
| 2 | Bục top 3 | Ảnh + text | Có | Không | Ảnh, tên, điểm của hạng 1–3 | Bấm mở chi tiết. Hạng 1 ở giữa và cao nhất, hạng 2 bên trái, hạng 3 bên phải. Mới có 1–2 nhóm ghi điểm vẫn hiện đủ 3 bục; bục trống chỉ có số hạng, không bấm được. |
| 3 | Danh sách hạng | Danh sách | Có | Không | Hạng, tên, điểm | Từ hạng 4 tới 100. Dòng nhóm của mình có nền nổi bật. |
| 4 | Thanh ghim của tôi | Thanh nổi | Khi có nhóm ở thành phố đang xem | Không | Hạng, ảnh, tên nhóm của người dùng, điểm | Bấm cuộn tới vị trí đó hoặc mở chi tiết. Nhóm chưa có điểm: hạng “–”, 0 điểm. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm dòng nhóm | Bất kỳ | Mở APP-28. |
| AC-02 | Kéo xuống | Đầu trang | Tải lại. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-27-01 | (đã bỏ) |  |  | Người chưa có nhóm vẫn xem bảng xếp hạng bình thường, không hiện nút “Tạo nhóm” ở thanh ghim (BR-08). |  |
| MSG-27-02 | Thông tin | Nhãn trên đầu bảng |  | Mùa {x} đã kết thúc, đang chốt kết quả. Điểm và hạng có thể còn thay đổi tới khi chốt. |  |

## 8b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Mùa đang chạy có hơn 3 nhóm ghi điểm, người dùng có nhóm ở thành phố | Mở tab “Xếp hạng” | Thấy bục top 3, danh sách từ hạng 4, thanh ghim hạng của nhóm mình; chỉ có tên nhóm, không có tên thành viên (BR-05, BR-06) |
| AT-02 | Các nhóm bằng điểm | Máy chủ xếp hạng | Nhóm đạt số điểm sớm hơn xếp trên, rồi tới nhiều nhiệm vụ Khó hơn, rồi nhóm tạo sớm hơn (BR-04) |
| AT-03 | Nhóm của người dùng đứng ngoài top 100 | Mở bảng | Danh sách dừng ở 100, thanh ghim vẫn hiện đúng hạng (BR-05) |
| AT-04 | Người dùng chưa có nhóm ở thành phố đang xem | Mở bảng | Xem đủ bảng, không có thanh ghim, không có lời mời tạo nhóm (A2, BR-08) |
| AT-05 | Đang xem bảng | Đổi thành phố hoặc mùa | Bảng đổi theo; mùa đã chốt giữ nguyên thứ hạng và điểm (A1, BR-09) |
| AT-06 | Mùa đã kết thúc, admin chưa chốt (kể cả đã quá 1 ngày) | Mở bảng của mùa đó | Đầu bảng có nhãn MSG-27-02 (BR-09) |
| AT-07 | Một nhóm giải tán giữa mùa | Mở bảng đang chạy | Nhóm đó không còn, các nhóm dưới lên hạng (BR-10) |
| AT-08 | Đang xem bảng | Bấm một nhóm | Mở APP-28 của nhóm đó, theo mùa đang chọn (AC-01) |
| AT-09 | Thành phố hoặc mùa chưa có nhóm ghi điểm | Mở bảng | Không có bục top 3, hiện “Chưa có nhóm nào ghi điểm ở {thành phố} mùa này.” (E3) |
| AT-10 | Máy mất mạng | Mở bảng | Hiện banner MSG-47-01, danh sách rỗng; bấm “Thử lại” khi có mạng thì tải được (E1) |
| AT-11 | Mới có 1 hoặc 2 nhóm ghi điểm | Mở bảng | Vẫn đủ 3 bục; bục chưa có nhóm chỉ hiện số hạng, không có ảnh, tên, điểm và không bấm được |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Bảng điểm nhóm theo thành phố và mùa; hạng của nhóm của người dùng. |

## 10. Yêu cầu phi chức năng riêng

- Bảng 100 nhóm (đủ top 100 ở BR-05) cuộn mượt, tối thiểu 55 khung hình / giây (NFR-01); dòng “nhóm của bạn” ghim ở cuối không gây giật khi cuộn.

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| leaderboard_view | Mở APP-27 | Thành phố, mùa |

## 12. Màn hình liên quan

- APP-28 – Chi tiết hạng nhóm (file `APP-28.md`)
- ADM-19 – Mùa chơi (file `ADM-19.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)

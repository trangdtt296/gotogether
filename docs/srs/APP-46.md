# APP-46 – Bảng chọn nhóm

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Hộ chiếu, tem và poster
- **Màn hình làm gì:** Chọn nhóm đang thao tác khi người dùng có nhóm ở nhiều thành phố.
- **Thành phần chính:** Danh sách nhóm kèm thành phố và tiến độ tuần, đánh dấu nhóm đang chọn.
- **Ghi chú từ danh sách màn hình:** Bảng trượt dùng ở APP-07.
- **Phiên bản SRS:** 1.0 · Đã cập nhật theo review · cập nhật 27/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-46 |
| Tên màn hình | Bảng chọn nhóm |
| Phân hệ | Hộ chiếu, tem và poster |
| Nền tảng | App iOS, Android (chỉ hướng dọc); dạng bảng trượt từ dưới lên |
| Người dùng | Người dùng có nhóm ở từ 2 thành phố trở lên |
| Màn hình trước | APP-07 Trang chủ |
| Màn hình tiếp theo | Màn hình trước, với nhóm đã chọn |
| Màn hình liên quan | APP-11 Nhóm của tôi |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-46 là bảng trượt dùng chung cho mọi chỗ cần chọn nhóm đang thao tác. Ở bản trước bảng này xuất hiện ở cả APP-07 và APP-17; nay chỉ còn ở APP-07 vì mỗi thành phố người dùng chỉ có 1 nhóm nên APP-17 không cần đổi nhóm.

**Điều kiện trước**

- Người dùng có nhóm ở từ 2 thành phố trở lên. Chỉ có 1 nhóm thì không mở bảng này.

**Sự kiện kích hoạt**

- Bấm “Đổi nhóm” ở APP-07.

**Kết quả sau khi hoàn thành**

- Nhóm đang chọn đã đổi và màn hình gọi bảng này cập nhật theo.

## 3. Luồng xử lý

### Luồng chính

1. Bảng trượt lên, hiện danh sách nhóm của người dùng.
2. Mỗi dòng: ảnh nhóm, tên nhóm, thành phố, tiến độ tuần (x/3); nhóm đang chọn có dấu tích.
3. Bấm một nhóm: đóng bảng và màn hình gọi cập nhật ngay theo nhóm đó.

### Luồng thay thế – A1. (đã bỏ) Tạo nhóm mới

1. (đã bỏ) Bảng chỉ chọn nhóm, không có dòng tạo nhóm.

### Luồng thay thế – A2. Đóng bảng

1. Vuốt xuống hoặc chạm ra ngoài: đóng bảng, giữ nguyên nhóm đang chọn.

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47; bảng trượt hiện danh sách rỗng nên chưa đổi nhóm được (QĐ-15).

### Luồng ngoại lệ – E2. Nhóm vừa bị giải tán

1. Dòng nhóm đó biến mất khi mở lại bảng; nếu đang chọn nhóm đó thì app tự chuyển sang nhóm còn lại và hiện MSG-46-01.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi thành phố người dùng chỉ có 1 nhóm (BR-01 của APP-11) nên danh sách không bao giờ có 2 nhóm cùng thành phố. |
| BR-02 | Nhóm đang chọn được lưu trên máy và giữ nguyên giữa các lần mở app, tới khi người dùng đổi. |
| BR-03 | (đã bỏ) Gọi từ APP-17. APP-17 luôn dùng nhóm ở thành phố của nhiệm vụ (A3 của APP-17 đã bỏ). |
| BR-04 | Chọn nhóm ở thành phố khác thì thành phố đang xem ở APP-07 đổi theo (BR-04 của APP-07). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-46.jpg" width="250" alt="APP-46 – Chọn nhóm">

_Chọn nhóm_

### 5.1 Trạng thái: Mở từ APP-07 (Đổi nhóm) (`group-sheet`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:56px;height:40px;padding:0 12px 0 10px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:6px;align-items:center;font-size:15.5px;font-weight:900;color:#1E2A4A"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hà Nội<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></div><div style="position:absolute;right:24px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"/><path d="M10 20.5a2.2 2.2 0 0 0 4 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/></svg><i style="position:absolute;top:10px;right:11px;width:9px;height:9px;border-radius:50%;background:#FF5A47;box-shadow:0 0 0 2px #fff"></i></div><div style="position:absolute;left:24px;top:108px;font-size:25px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Chào Minh Anh!</div><div style="position:absolute;left:24px;top:150px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2"><div style="display:flex;gap:12px;align-items:center"><div style="width:44px;height:44px;border-radius:13px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:14px"><svg width="22" height="22" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:16px;font-weight:900;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Nhóm Đi Đâu Đó</div><div style="font-size:13px;font-weight:700;color:#6A7390">Hà Nội, 5/10 thành viên</div></div><span style="height:30px;padding:0 8px;border-radius:10px;background:#F4EADB;font-size:12.5px;font-weight:900;color:#1E2A4A;display:inline-flex;align-items:center;gap:2px;white-space:nowrap;flex:none">Đổi nhóm<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="display:flex;gap:6px;align-items:center;margin-top:12px"><div style="flex:1;display:flex;gap:4px"><i style="flex:1;height:6px;border-radius:3px;background:#2ED3A0"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i></div><span style="font-size:12.5px;font-weight:900;color:#1E2A4A;white-space:nowrap">1/3 nhiệm vụ, +1 điểm</span></div></div></div><div style="position:absolute;left:24px;right:24px;top:272px;display:flex;justify-content:space-between;align-items:center"><span style="font-size:18px;font-weight:900;color:#1E2A4A">Nhiệm vụ tuần này</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap"><svg width="13" height="13" viewBox="0 0 20 20" style="margin-right:4px"><circle cx="10" cy="10" r="8" fill="none" stroke="#D63A2A" stroke-width="2.2"/><path d="M10 5.5V10l3 2" stroke="#D63A2A" stroke-width="2.2" fill="none" stroke-linecap="round"/></svg>Còn 3 ngày 14 giờ</span></div><div style="position:absolute;left:24px;top:306px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#DDF7EC;color:#109A70;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Dễ +1</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Đi bộ 5 km quanh hồ</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hồ Tây, Tây Hồ</div></div><div style="display:flex;flex-direction:column;align-items:center;gap:2px;transform:rotate(-8deg)"><div style="width:40px;height:40px;border-radius:50%;border:2.5px solid #2ED3A0;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 20 20"><path d="M5 10.4l3.2 3.2L15 6.8" stroke="#2ED3A0" stroke-width="2.6" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div><span style="font-size:10.5px;font-weight:900;color:#109A70">Đã xong</span></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa +2</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#FFFFFF;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tài trợ</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Thử món mới ở quán chè Nhà Mây</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Quán chè Nhà Mây, Hoàn Kiếm</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Khó +3</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Ngắm bình minh trên cầu Long Biên</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Cầu Long Biên, Ba Đình</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="border-radius:20px;padding:14px 16px;background:#FFFBEB;box-shadow:inset 0 0 0 2px #FFC83A;display:flex;gap:12px;align-items:center"><div style="width:40px;height:40px;border-radius:12px;background:#FFC83A;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"><rect x="5" y="10.5" width="14" height="10" rx="2.5"/><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"/></svg></div><div style="flex:1"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Nhiệm vụ bí mật</div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Tài khoản Premium: thêm điểm và tem hiếm</div></div><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#fff;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Mở khóa</span></div></div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><div style="position:absolute;inset:0;background:rgba(30,42,74,.5)"></div><div style="position:absolute;left:0;right:0;bottom:0;height:372px;background:#FFFFFF;border-radius:28px 28px 0 0;padding:12px 24px 0;box-sizing:border-box"><div style="width:40px;height:5px;border-radius:3px;background:#E3D8C6;margin:0 auto 16px"></div><div style="font-size:20px;font-weight:900;color:#1E2A4A;text-align:center;margin-bottom:10px">Chọn nhóm</div><div style="height:70px;display:flex;align-items:center;gap:12px;border-bottom:1.5px solid #F0E4D2"><div style="width:46px;height:46px;border-radius:14px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:15px">MA</div><div style="flex:1;min-width:0"><div style="font-size:16px;font-weight:900;color:#1E2A4A">Nhóm Mây Lang Thang</div><div style="font-size:13px;font-weight:750;color:#6A7390">Hà Nội · Tuần này 2/3</div></div><svg width="24" height="24" viewBox="0 0 24 24" style="flex:none"><circle cx="12" cy="12" r="11" fill="#FF5A47"/><path d="M7 12.4l3.2 3.2L17 8.8" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div><div style="height:70px;display:flex;align-items:center;gap:12px;border-bottom:1.5px solid #F0E4D2"><div style="width:46px;height:46px;border-radius:14px;background:#4CB8FF;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:15px">ĐN</div><div style="flex:1;min-width:0"><div style="font-size:16px;font-weight:900;color:#1E2A4A">Hội Đi Là Chụp</div><div style="font-size:13px;font-weight:750;color:#6A7390">Đà Nẵng · Tuần này 0/3</div></div></div><div style="height:62px;display:flex;align-items:center;gap:12px"><span style="width:46px;height:46px;border-radius:14px;box-shadow:inset 0 0 0 2px #D9CDB8;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg></span><span style="flex:1;font-size:15.5px;font-weight:900;color:#1E2A4A">Tạo nhóm ở thành phố khác</span></div></div><span class="pin" style="left:344px;top:474px">1</span><span class="pin" style="left:344px;top:535px">2</span><span class="pin" style="left:344px;top:675px">3</span></div>
```

## 6. Mô tả thành phần

> APP-46 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Tiêu đề | Text | Có | Không | “Chọn nhóm” |  |
| 2 | Dòng nhóm | Danh sách | Có | Có | Ảnh, tên, thành phố, tiến độ tuần | Nhóm đang chọn có dấu tích. |
| 3 | (đã bỏ) Dòng tạo nhóm |  |  |  |  |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm một nhóm | Luôn | Đổi nhóm đang chọn, đóng bảng. |
| AC-02 | (đã bỏ) Bấm dòng tạo nhóm |  |  |
| AC-03 | Đóng bảng | Luôn | Giữ nguyên nhóm đang chọn (A2). |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-46-01 | Thông báo | Toast, tự ẩn sau 3 giây |  | Nhóm bạn đang xem đã giải tán. Mình chuyển sang {tên nhóm}. |  |

## 8b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Người dùng có nhóm ở Hà Nội và TP. Hồ Chí Minh, đang chọn nhóm Hà Nội | Bấm “Đổi nhóm” ở APP-07 | Bảng trượt lên, tiêu đề “Chọn nhóm”, mỗi dòng có ảnh, tên nhóm, thành phố, tiến độ tuần (x/3), nhóm Hà Nội có dấu tích, không có dòng tạo nhóm, không có 2 nhóm cùng thành phố (luồng chính 1, 2, BR-01, STT 1, 2) |
| AT-02 | Như AT-01 | Bấm nhóm ở TP. Hồ Chí Minh | Bảng đóng, APP-07 cập nhật ngay theo nhóm đó và thành phố đang xem đổi sang TP. Hồ Chí Minh; ghi sự kiện group_switch (thành phố nguồn, đích) (luồng chính 3, BR-04, AC-01) |
| AT-03 | Đã đổi sang nhóm TP. Hồ Chí Minh | Tắt app rồi mở lại | Nhóm đang chọn vẫn là nhóm TP. Hồ Chí Minh (BR-02) |
| AT-04 | Bảng đang mở | Vuốt xuống hoặc chạm ra ngoài | Bảng đóng, nhóm đang chọn giữ nguyên, không ghi group_switch (A2, AC-03) |
| AT-05 | Người dùng chỉ có nhóm ở 1 thành phố | Xem APP-07 | Không có nút “Đổi nhóm” nên không mở được bảng (điều kiện trước) |
| AT-06 | Mất mạng | Mở bảng | Banner MSG-47-01, danh sách rỗng nên chưa đổi nhóm được (E1, QĐ-15) |
| AT-07 | Đang chọn nhóm Hà Nội, trưởng nhóm vừa giải tán nhóm này; người dùng còn nhóm ở TP. Hồ Chí Minh | Mở lại app hoặc mở bảng | Dòng nhóm Hà Nội biến mất; app tự chuyển sang nhóm TP. Hồ Chí Minh và hiện toast MSG-46-01 có tên nhóm mới, tự ẩn sau 3 giây (E2) |
| AT-08 | Đã mở bảng một lần, sau đó người dùng rời một nhóm | Mở lại bảng | Danh sách lấy lại từ máy chủ, không dùng bản lưu, nhóm vừa rời không còn (NFR, QĐ-15) |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Danh sách nhóm của người dùng, thành phố, tiến độ tuần. |
| Trên máy | Mã nhóm đang chọn. |

## 10. Yêu cầu phi chức năng riêng

- Bảng mở ngay với khung xương; danh sách nhóm lấy từ máy chủ mỗi lần mở (QĐ-15).

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| group_switch | Đổi nhóm đang chọn | Thành phố nguồn, thành phố đích |

## 12. Màn hình liên quan

- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-11 – Nhóm của tôi (file `APP-11.md`)

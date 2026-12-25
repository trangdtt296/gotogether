# APP-08 – Chọn thành phố

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Trang chủ và nhiệm vụ
- **Màn hình làm gì:** Đổi thành phố để xem nhiệm vụ, ví dụ khi đi du lịch.
- **Thành phần chính:** Danh sách Hà Nội, TP.HCM, Đà Nẵng; gợi ý thành phố theo vị trí.
- **Ghi chú từ danh sách màn hình:** Đổi thành phố thì nhóm đang chọn đổi theo (mỗi thành phố tối đa 1 nhóm).
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-035) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, V-01, V-02.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-08 |
| Tên màn hình | Chọn thành phố |
| Phân hệ | Trang chủ và nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc); dạng bảng trượt từ dưới lên trên APP-07 |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-07 Trang chủ |
| Màn hình tiếp theo | APP-07 Trang chủ (với thành phố vừa chọn) |
| Màn hình liên quan | ADM-18 Danh mục (danh sách thành phố, vùng địa lý) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-08 cho người dùng đổi thành phố đang xem ở Trang chủ, ví dụ để xem trước nhiệm vụ khi sắp đi du lịch. Việc chọn thành phố chỉ đổi nội dung đang xem, không đổi thành phố chính trong hồ sơ.

Người dùng làm được nhiệm vụ của thành phố mình đang có mặt; việc này được kiểm tra lúc check-in (APP-17), không phải ở màn hình này.

**Điều kiện trước**

- Người dùng đang ở APP-07.

**Sự kiện kích hoạt**

- Bấm nút chọn thành phố trên APP-07.

**Kết quả sau khi hoàn thành**

- Thành phố đang xem được lưu trên máy; APP-07 hiển thị nhiệm vụ của thành phố đó.

## 3. Luồng xử lý

### Luồng chính

1. Bảng chọn thành phố trượt lên từ dưới, hiện thành phố đang xem có dấu chọn.
2. Nếu có quyền vị trí, app lấy vị trí hiện tại và hiện ô “Bạn đang ở {thành phố}”.
3. Người dùng bấm một thành phố trong danh sách.
4. Bảng đóng lại; APP-07 tải nhiệm vụ của thành phố vừa chọn.

### Luồng thay thế – A1. Bấm ô vị trí hiện tại

1. Bấm ô “Bạn đang ở {thành phố}”: chọn thành phố đó, giống bước 3.

### Luồng thay thế – A2. Chưa có quyền vị trí

1. Ô vị trí đổi thành MSG-08-01 kèm nút “Bật”.
2. Bấm “Bật”: xin quyền vị trí (lần đầu) hoặc mở Cài đặt (đã bị từ chối). Có quyền thì ô cập nhật.

### Luồng thay thế – A3. Đang ở ngoài các thành phố được hỗ trợ

1. Ô vị trí hiện MSG-08-02; người dùng vẫn chọn thành phố trong danh sách để xem.

### Luồng thay thế – A4. Đóng bảng

1. Vuốt bảng xuống, bấm ra ngoài hoặc nút Back (Android): đóng, giữ thành phố cũ.

### Luồng ngoại lệ – E1. Không lấy được vị trí

1. Quá 5 giây không có vị trí: ẩn ô vị trí, danh sách vẫn dùng bình thường.

### Luồng ngoại lệ – E2. Mất mạng

1. Hiện banner MSG-47-01 ở đầu bảng, danh sách thành phố để rỗng (không dùng bản lưu, QĐ-15). Ô “Bạn đang ở” chỉ hiện khi Trang chủ đã biết thành phố đang đứng và thành phố đó khác thành phố đang xem, vì ranh giới thành phố nằm ở máy chủ; người dùng bấm “Thử lại” trên banner để tải lại danh sách.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Danh sách gồm các thành phố đang hoạt động trong ADM-18, sắp theo thứ tự admin đặt (hiện tại: Hà Nội, TP. Hồ Chí Minh, Đà Nẵng). Thêm thành phố mới không cần cập nhật app. |
| BR-02 | Chọn thành phố đổi thành phố đang xem (lưu trên máy) và tự chuyển nhóm đang chọn sang nhóm của thành phố đó (nếu có); không đổi thành phố chính trong hồ sơ. |
| BR-03 | Xác định “Bạn đang ở”: vị trí hiện tại nằm trong vùng địa lý của thành phố nào (ADM-18) thì là thành phố đó. |
| BR-04 | Mỗi dòng hiện số nhiệm vụ tuần này của thành phố (thường là “3 nhiệm vụ tuần này”). Thành phố chưa mở mùa thì ghi “Chưa mở mùa” (QĐ-77). |
| BR-05 | Chọn lại đúng thành phố đang xem: chỉ đóng bảng, không tải lại. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-08.jpg" width="250" alt="APP-08 – Chọn thành phố">

_Chọn thành phố_

### 5.1 Trạng thái: Bảng chọn thành phố (`city`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:56px;height:40px;padding:0 12px 0 10px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:6px;align-items:center;font-size:15.5px;font-weight:900;color:#1E2A4A"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hà Nội<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></div><div style="position:absolute;right:24px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"/><path d="M10 20.5a2.2 2.2 0 0 0 4 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/></svg><i style="position:absolute;top:10px;right:11px;width:9px;height:9px;border-radius:50%;background:#FF5A47;box-shadow:0 0 0 2px #fff"></i></div><div style="position:absolute;left:24px;top:108px;font-size:25px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Chào Minh Anh!</div><div style="position:absolute;left:24px;top:150px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2"><div style="display:flex;gap:12px;align-items:center"><div style="width:44px;height:44px;border-radius:13px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:14px"><svg width="22" height="22" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:16px;font-weight:900;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Nhóm Đi Đâu Đó</div><div style="font-size:13px;font-weight:700;color:#6A7390">Hà Nội, 5/10 thành viên</div></div><span style="height:30px;padding:0 8px;border-radius:10px;background:#F4EADB;font-size:12.5px;font-weight:900;color:#1E2A4A;display:inline-flex;align-items:center;gap:2px;white-space:nowrap;flex:none">Đổi nhóm<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="display:flex;gap:6px;align-items:center;margin-top:12px"><div style="flex:1;display:flex;gap:4px"><i style="flex:1;height:6px;border-radius:3px;background:#2ED3A0"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i></div><span style="font-size:12.5px;font-weight:900;color:#1E2A4A;white-space:nowrap">1/3 nhiệm vụ, +1 điểm</span></div></div></div><div style="position:absolute;left:24px;right:24px;top:272px;display:flex;justify-content:space-between;align-items:center"><span style="font-size:18px;font-weight:900;color:#1E2A4A">Nhiệm vụ tuần này</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap"><svg width="13" height="13" viewBox="0 0 20 20" style="margin-right:4px"><circle cx="10" cy="10" r="8" fill="none" stroke="#D63A2A" stroke-width="2.2"/><path d="M10 5.5V10l3 2" stroke="#D63A2A" stroke-width="2.2" fill="none" stroke-linecap="round"/></svg>Còn 3 ngày 14 giờ</span></div><div style="position:absolute;left:24px;top:306px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#DDF7EC;color:#109A70;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Dễ +1</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Đi bộ 5 km quanh hồ</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hồ Tây, Tây Hồ</div></div><div style="display:flex;flex-direction:column;align-items:center;gap:2px;transform:rotate(-8deg)"><div style="width:40px;height:40px;border-radius:50%;border:2.5px solid #2ED3A0;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 20 20"><path d="M5 10.4l3.2 3.2L15 6.8" stroke="#2ED3A0" stroke-width="2.6" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div><span style="font-size:10.5px;font-weight:900;color:#109A70">Đã xong</span></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa +2</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#FFFFFF;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tài trợ</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Thử món mới ở quán chè Nhà Mây</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Quán chè Nhà Mây, Hoàn Kiếm</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Khó +3</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Ngắm bình minh trên cầu Long Biên</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Cầu Long Biên, Ba Đình</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="border-radius:20px;padding:14px 16px;background:#FFFBEB;box-shadow:inset 0 0 0 2px #FFC83A;display:flex;gap:12px;align-items:center"><div style="width:40px;height:40px;border-radius:12px;background:#FFC83A;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"><rect x="5" y="10.5" width="14" height="10" rx="2.5"/><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"/></svg></div><div style="flex:1"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Nhiệm vụ bí mật</div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Tài khoản Premium: thêm điểm và tem hiếm</div></div><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#fff;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Mở khóa</span></div></div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><div style="position:absolute;inset:0;background:rgba(30,42,74,.5)"></div><div style="position:absolute;left:0;right:0;bottom:0;height:486px;background:#FFFFFF;border-radius:28px 28px 0 0;padding:12px 24px 0;box-sizing:border-box"><div style="width:40px;height:5px;border-radius:3px;background:#E3D8C6;margin:0 auto 16px"></div><div style="font-size:20px;font-weight:900;color:#1E2A4A;margin-bottom:4px">Chọn thành phố</div><div style="font-size:14px;font-weight:650;color:#6A7390;margin-bottom:14px">Xem nhiệm vụ tuần này của thành phố khác, ví dụ khi đi du lịch.</div><div style="border-radius:16px;background:#DDF7EC;padding:12px 14px;display:flex;gap:10px;align-items:center;margin-bottom:8px"><svg width="22" height="22" viewBox="0 0 24 24"><g transform="translate(12 10.5) scale(.42)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="none" stroke="#109A70" stroke-width="4.6"/><circle r="5" fill="#109A70"/></g></svg><div style="flex:1;font-size:13.5px;font-weight:750;color:#1E2A4A">Bạn đang ở <b>Hà Nội</b></div></div><div style="height:62px;border-bottom:1.5px solid #F0E4D2;display:flex;align-items:center;gap:12px"><div style="flex:1"><div style="font-size:17px;font-weight:900;color:#1E2A4A">Hà Nội</div><div style="font-size:13px;font-weight:700;color:#6A7390">3 nhiệm vụ tuần này</div></div><svg width="24" height="24" viewBox="0 0 24 24"><circle cx="12" cy="12" r="11" fill="#FF5A47"/><path d="M7 12.4l3.2 3.2L17 8.8" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div><div style="height:62px;border-bottom:1.5px solid #F0E4D2;display:flex;align-items:center;gap:12px"><div style="flex:1"><div style="font-size:17px;font-weight:900;color:#1E2A4A">TP. Hồ Chí Minh</div><div style="font-size:13px;font-weight:700;color:#6A7390">3 nhiệm vụ tuần này</div></div><span style="width:22px;height:22px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8"></span></div><div style="height:62px;border-bottom:1.5px solid #F0E4D2;display:flex;align-items:center;gap:12px"><div style="flex:1"><div style="font-size:17px;font-weight:900;color:#1E2A4A">Đà Nẵng</div><div style="font-size:13px;font-weight:700;color:#6A7390">3 nhiệm vụ tuần này</div></div><span style="width:22px;height:22px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8"></span></div><div style="font-size:12.5px;font-weight:700;color:#6A7390;margin-top:14px;line-height:1.45">Khi check-in, app kiểm tra bạn có đang ở đúng thành phố của nhiệm vụ không.</div></div><span class="pin" style="left:8px;top:344px">1</span><span class="pin" style="left:8px;top:418px">2</span><span class="pin" style="left:8px;top:480px">3</span><span class="pin" style="left:8px;top:680px">4</span></div>
```

### 5.2 Trạng thái: Chưa cấp quyền vị trí (`city-noloc`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:56px;height:40px;padding:0 12px 0 10px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:6px;align-items:center;font-size:15.5px;font-weight:900;color:#1E2A4A"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hà Nội<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></div><div style="position:absolute;right:24px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"/><path d="M10 20.5a2.2 2.2 0 0 0 4 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/></svg><i style="position:absolute;top:10px;right:11px;width:9px;height:9px;border-radius:50%;background:#FF5A47;box-shadow:0 0 0 2px #fff"></i></div><div style="position:absolute;left:24px;top:108px;font-size:25px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Chào Minh Anh!</div><div style="position:absolute;left:24px;top:150px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2"><div style="display:flex;gap:12px;align-items:center"><div style="width:44px;height:44px;border-radius:13px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:14px"><svg width="22" height="22" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:16px;font-weight:900;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Nhóm Đi Đâu Đó</div><div style="font-size:13px;font-weight:700;color:#6A7390">Hà Nội, 5/10 thành viên</div></div><span style="height:30px;padding:0 8px;border-radius:10px;background:#F4EADB;font-size:12.5px;font-weight:900;color:#1E2A4A;display:inline-flex;align-items:center;gap:2px;white-space:nowrap;flex:none">Đổi nhóm<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="display:flex;gap:6px;align-items:center;margin-top:12px"><div style="flex:1;display:flex;gap:4px"><i style="flex:1;height:6px;border-radius:3px;background:#2ED3A0"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i></div><span style="font-size:12.5px;font-weight:900;color:#1E2A4A;white-space:nowrap">1/3 nhiệm vụ, +1 điểm</span></div></div></div><div style="position:absolute;left:24px;right:24px;top:272px;display:flex;justify-content:space-between;align-items:center"><span style="font-size:18px;font-weight:900;color:#1E2A4A">Nhiệm vụ tuần này</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap"><svg width="13" height="13" viewBox="0 0 20 20" style="margin-right:4px"><circle cx="10" cy="10" r="8" fill="none" stroke="#D63A2A" stroke-width="2.2"/><path d="M10 5.5V10l3 2" stroke="#D63A2A" stroke-width="2.2" fill="none" stroke-linecap="round"/></svg>Còn 3 ngày 14 giờ</span></div><div style="position:absolute;left:24px;top:306px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#DDF7EC;color:#109A70;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Dễ +1</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Đi bộ 5 km quanh hồ</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hồ Tây, Tây Hồ</div></div><div style="display:flex;flex-direction:column;align-items:center;gap:2px;transform:rotate(-8deg)"><div style="width:40px;height:40px;border-radius:50%;border:2.5px solid #2ED3A0;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 20 20"><path d="M5 10.4l3.2 3.2L15 6.8" stroke="#2ED3A0" stroke-width="2.6" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div><span style="font-size:10.5px;font-weight:900;color:#109A70">Đã xong</span></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa +2</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#FFFFFF;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tài trợ</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Thử món mới ở quán chè Nhà Mây</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Quán chè Nhà Mây, Hoàn Kiếm</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Khó +3</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Ngắm bình minh trên cầu Long Biên</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Cầu Long Biên, Ba Đình</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="border-radius:20px;padding:14px 16px;background:#FFFBEB;box-shadow:inset 0 0 0 2px #FFC83A;display:flex;gap:12px;align-items:center"><div style="width:40px;height:40px;border-radius:12px;background:#FFC83A;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"><rect x="5" y="10.5" width="14" height="10" rx="2.5"/><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"/></svg></div><div style="flex:1"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Nhiệm vụ bí mật</div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Tài khoản Premium: thêm điểm và tem hiếm</div></div><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#fff;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Mở khóa</span></div></div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><div style="position:absolute;inset:0;background:rgba(30,42,74,.5)"></div><div style="position:absolute;left:0;right:0;bottom:0;height:486px;background:#FFFFFF;border-radius:28px 28px 0 0;padding:12px 24px 0;box-sizing:border-box"><div style="width:40px;height:5px;border-radius:3px;background:#E3D8C6;margin:0 auto 16px"></div><div style="font-size:20px;font-weight:900;color:#1E2A4A;margin-bottom:4px">Chọn thành phố</div><div style="font-size:14px;font-weight:650;color:#6A7390;margin-bottom:14px">Xem nhiệm vụ tuần này của thành phố khác, ví dụ khi đi du lịch.</div><div style="border-radius:16px;background:#F4EADB;padding:12px 14px;display:flex;gap:10px;align-items:center;margin-bottom:8px"><svg width="22" height="22" viewBox="0 0 24 24"><g transform="translate(12 10.5) scale(.42)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="none" stroke="#6A7390" stroke-width="4.6"/><circle r="5" fill="#6A7390"/></g></svg><div style="flex:1;font-size:13.5px;font-weight:750;color:#1E2A4A">Bật vị trí để gợi ý thành phố bạn đang ở.</div><span style="height:26px;padding:0 10px;border-radius:13px;background:#FF5A47;color:#fff;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Bật</span></div><div style="height:62px;border-bottom:1.5px solid #F0E4D2;display:flex;align-items:center;gap:12px"><div style="flex:1"><div style="font-size:17px;font-weight:900;color:#1E2A4A">Hà Nội</div><div style="font-size:13px;font-weight:700;color:#6A7390">3 nhiệm vụ tuần này</div></div><svg width="24" height="24" viewBox="0 0 24 24"><circle cx="12" cy="12" r="11" fill="#FF5A47"/><path d="M7 12.4l3.2 3.2L17 8.8" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div><div style="height:62px;border-bottom:1.5px solid #F0E4D2;display:flex;align-items:center;gap:12px"><div style="flex:1"><div style="font-size:17px;font-weight:900;color:#1E2A4A">TP. Hồ Chí Minh</div><div style="font-size:13px;font-weight:700;color:#6A7390">3 nhiệm vụ tuần này</div></div><span style="width:22px;height:22px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8"></span></div><div style="height:62px;border-bottom:1.5px solid #F0E4D2;display:flex;align-items:center;gap:12px"><div style="flex:1"><div style="font-size:17px;font-weight:900;color:#1E2A4A">Đà Nẵng</div><div style="font-size:13px;font-weight:700;color:#6A7390">3 nhiệm vụ tuần này</div></div><span style="width:22px;height:22px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8"></span></div><div style="font-size:12.5px;font-weight:700;color:#6A7390;margin-top:14px;line-height:1.45">Khi check-in, app kiểm tra bạn có đang ở đúng thành phố của nhiệm vụ không.</div></div><span class="pin" style="left:8px;top:418px">5</span></div>
```

## 6. Mô tả thành phần

> APP-08 không có ô nhập liệu. Người dùng chỉ chọn trong danh sách.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Tiêu đề và mô tả | Text | Có | Không | “Chọn thành phố”; “Xem nhiệm vụ tuần này của thành phố khác, ví dụ khi đi du lịch.” |  |
| 2 | Ô vị trí hiện tại | Ô thông tin có thể bấm | Khi có quyền vị trí và lấy được vị trí | Không | “Bạn đang ở {thành phố}” | Bấm để chọn thành phố đó (A1). |
| 3 | Danh sách thành phố | Danh sách chọn 1 | Có | Có | Thành phố đang xem có dấu chọn | Mỗi dòng: tên thành phố, số nhiệm vụ tuần này, dấu chọn (BR-04). |
| 4 | Ghi chú check-in | Text | Có | Không | “Khi check-in, app kiểm tra bạn có đang ở đúng thành phố của nhiệm vụ không.” |  |
| 5 | Ô gợi ý bật vị trí | Ô thông tin + nút | Khi chưa có quyền vị trí | Không | MSG-08-01, nút “Bật” | Thay cho mục 2. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm một thành phố | Bất kỳ | Lưu lựa chọn, đóng bảng, APP-07 tải lại (BR-05 nếu chọn lại thành phố cũ). |
| AC-02 | Bấm ô vị trí hiện tại | Ô đang hiện | Giống AC-01 với thành phố hiện tại. |
| AC-03 | Bấm “Bật” | Chưa có quyền vị trí | Xin quyền hoặc mở Cài đặt. |
| AC-04 | Vuốt xuống / bấm ra ngoài / Back | Bất kỳ | Đóng bảng, giữ thành phố cũ. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Quyền vị trí | Đã cho phép. | MSG-08-01 |
| V-02 | Vị trí trong thành phố được hỗ trợ | Nằm trong vùng của 1 thành phố đang hoạt động. | MSG-08-02 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-08-01 | Gợi ý | Ô thông tin trong bảng |  | Bật vị trí để gợi ý thành phố bạn đang ở. | Bật |
| MSG-08-02 | Thông báo | Ô thông tin trong bảng |  | Bạn đang ở ngoài các thành phố GoTogether đang hỗ trợ. |  |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Đang xem Hà Nội; admin đặt thứ tự Hà Nội, TP. Hồ Chí Minh, Đà Nẵng; Hà Nội, TP. Hồ Chí Minh có mùa đang chạy | Bấm nút chọn thành phố ở APP-07 | Bảng trượt lên, tiêu đề “Chọn thành phố”, danh sách đúng thứ tự admin, Hà Nội có dấu chọn, mỗi dòng ghi “3 nhiệm vụ tuần này”, có ghi chú check-in (luồng chính 1, BR-01, BR-04, STT 1, 3, 4) |
| AT-02 | Đà Nẵng chưa mở mùa (QĐ-77) | Mở bảng | Dòng Đà Nẵng ghi “Chưa mở mùa” thay cho số nhiệm vụ (BR-04) |
| AT-03 | Đang xem Hà Nội, thành phố chính trong hồ sơ là Hà Nội | Bấm TP. Hồ Chí Minh | Bảng đóng, APP-07 tải nhiệm vụ TP. Hồ Chí Minh, thành phố đang xem được lưu trên máy (mở lại app vẫn là TP. Hồ Chí Minh), thành phố chính trong hồ sơ vẫn là Hà Nội (luồng chính 3, 4, BR-02, AC-01) |
| AT-04 | Người dùng có nhóm ở TP. Hồ Chí Minh | Chọn TP. Hồ Chí Minh | Nhóm đang chọn tự chuyển sang nhóm ở TP. Hồ Chí Minh (BR-02) |
| AT-05 | Đang xem Hà Nội | Bấm lại Hà Nội | Chỉ đóng bảng, APP-07 không tải lại (BR-05) |
| AT-06 | Có quyền vị trí, vị trí hiện tại nằm trong vùng TP. Hồ Chí Minh (ADM-18) | Mở bảng rồi bấm ô “Bạn đang ở TP. Hồ Chí Minh” | Ô hiện đúng thành phố; bấm ô thì chọn TP. Hồ Chí Minh như bấm dòng trong danh sách (A1, BR-03, AC-02) |
| AT-07 | Chưa cấp quyền vị trí | Mở bảng rồi bấm “Bật” | Thay ô vị trí bằng MSG-08-01 kèm nút “Bật”; lần đầu thì xin quyền, đã bị từ chối thì mở Cài đặt; có quyền xong ô cập nhật (A2, V-01, AC-03) |
| AT-08 | Có quyền vị trí, vị trí nằm ngoài vùng mọi thành phố đang hoạt động | Mở bảng | Ô vị trí hiện MSG-08-02; vẫn chọn được thành phố trong danh sách (A3, V-02) |
| AT-09 | Có quyền vị trí nhưng quá 5 giây không lấy được vị trí | Mở bảng | Ẩn ô vị trí, danh sách vẫn dùng bình thường (E1) |
| AT-10 | Mất mạng | Mở bảng | Banner MSG-47-01 ở đầu bảng, danh sách thành phố rỗng, không dùng bản lưu (QĐ-15); ô vị trí chỉ hiện khi Trang chủ đã biết thành phố đang đứng khác thành phố đang xem; bấm “Thử lại” thì tải lại danh sách (E2) |
| AT-11 | Bảng đang mở, đang xem Hà Nội | Vuốt bảng xuống, hoặc bấm ra ngoài, hoặc bấm Back (Android) | Bảng đóng, vẫn là Hà Nội, APP-07 không đổi (A4, AC-04) |
| AT-12 | Admin thêm một thành phố đang hoạt động ở ADM-18 | Mở bảng | Thành phố mới có trong danh sách, không cần cập nhật app (BR-01) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Danh sách thành phố đang hoạt động, vùng địa lý, số nhiệm vụ tuần này của từng thành phố. |
| Lưu trên điện thoại | Thành phố đang xem (chỉ là lựa chọn hiện tại, không phải dữ liệu nhiệm vụ). |

## 11. Yêu cầu phi chức năng riêng

- Bảng mở ngay với khung xương, danh sách thành phố và số nhiệm vụ hiện sau khi tải xong (QĐ-15).

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| city_sheet_view | Mở APP-08 | Có quyền vị trí hay không |
| city_change | Đổi thành phố | Thành phố cũ, thành phố mới, chọn từ danh sách hay ô vị trí |

## 13. Màn hình liên quan

- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- ADM-18 – Danh mục (file `ADM-18.md`)

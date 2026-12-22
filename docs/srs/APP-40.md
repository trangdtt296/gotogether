# APP-40 – Hồ sơ cá nhân

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Cá nhân và thông báo
- **Màn hình làm gì:** Trang của tôi.
- **Thành phần chính:** Ảnh, tên, số tem, số nhóm, huy hiệu; lối vào Bộ sưu tập, Đề xuất, Ví voucher, Vé, Chung kết, Premium, Cài đặt.
- **Phiên bản SRS:** 1.3 · Cập nhật theo review SRS v1.1 (QĐ-54) · cập nhật 22/12/2026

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
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-03.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-40 |
| Tên màn hình | Hồ sơ cá nhân (tab “Hồ sơ”) |
| Phân hệ | Cá nhân và thông báo |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | Tab “Hồ sơ” |
| Màn hình tiếp theo | APP-41, APP-26, APP-31, APP-32, APP-38, APP-36, APP-34, APP-42 |
| Màn hình liên quan | — |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-40 là trang của người dùng và cửa vào các phần cá nhân: bộ sưu tập, đề xuất, voucher, vé, chung kết, Premium, cài đặt.

**Sự kiện kích hoạt**

- Bấm tab “Hồ sơ”.

## 3. Luồng xử lý

### Luồng chính

1. Hiển thị ảnh (tài khoản Premium có khung viền vàng và huy hiệu vương miện, BR-03), tên, thành phố chính, ngày tham gia, nút biểu tượng bút (sửa hồ sơ); 3 ô số (tem, nhóm, huy hiệu); danh sách mục.

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app). Đóng banner thì 3 ô số hiện dấu gạch ngang (MSG-40-02), danh sách mục vẫn bấm vào được và màn hình đích tự xử lý lỗi mạng của mình (QĐ-15).

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; đóng banner thì 3 ô số hiện dấu gạch ngang (MSG-40-02), danh sách mục vẫn bấm vào được.

### Luồng ngoại lệ – E3. Danh sách trống (trạng thái rỗng)

1. Tài khoản mới chưa có số liệu: 3 ô số hiện 0, danh sách mục vẫn bấm được.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Ngày sinh và giới tính không hiển thị ở đây (chỉ ở APP-41). |
| BR-02 | Nhãn số trên “Ví voucher” là số voucher còn dùng được. |
| BR-03 | Quy chuẩn avatar Premium (QĐ-37): viền ngoài màu vàng #FFC83A dày 2–2,5px kèm vòng sáng nhẹ bao quanh hình tròn avatar; huy hiệu tròn nhỏ nền #FFC83A, viền trắng 1,5px, chứa biểu tượng vương miện màu mực #1E2A4A, đè nhẹ lên góc trên bên phải của khung avatar. Không đặt vương miện dạng ký tự cạnh tên. Hiện ngay sau khi máy chủ xác thực giao dịch Premium thành công (APP-34, QĐ-54) và mất khi quyền lợi kết thúc (Hết hạn hoặc Hoàn tiền, BR-07 của APP-34). |
| BR-04 | Phạm vi MVP (QĐ-65): ẩn các mục “Vé của tôi”, “Chung kết mùa”, “Premium” và khung avatar viền vàng Premium (BR-03); phát triển sau cùng Premium và bán vé. MVP cũng ẩn mục “Ví voucher” (APP-32 phát triển sau, quyết định ngày 04/12/2026). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-40.jpg" width="250" alt="APP-40 – Hồ sơ của trưởng nhóm có 14 tem, 2 nhóm, 2 huy hiệu">

_Hồ sơ của trưởng nhóm có 14 tem, 2 nhóm, 2 huy hiệu_

### 5.1 Trạng thái: Tab “Hồ sơ”, tài khoản có Premium: avatar viền vàng + vương miện (`me`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;right:24px;top:64px;display:flex;gap:14px;align-items:center"><div style="position:relative;width:68px;height:68px;flex:none;border-radius:50%;box-shadow:0 0 0 2.5px #FFC83A,0 0 8px 2px rgba(255,200,58,.55)"><div style="width:68px;height:68px;border-radius:50%;background:#FF5A47;color:#fff;font-size:24px;font-weight:900;display:grid;place-items:center;flex:none;">MA</div><span style="position:absolute;top:-4px;right:-4px;width:29px;height:29px;border-radius:50%;background:#FFC83A;box-shadow:0 0 0 1.5px #FFFFFF;display:grid;place-items:center"><svg width="19" height="19" viewBox="0 0 20 20"><path d="M3 7.2l3.6 2.7L10 4.2l3.4 5.7L17 7.2l-1.6 8H4.6z" fill="#1E2A4A"/></svg></span></div><div style="flex:1"><div style="font-size:22px;font-weight:900;color:#1E2A4A">Minh Anh</div><div style="font-size:13px;font-weight:700;color:#6A7390">Hà Nội, tham gia từ 11/2026</div></div><span style="height:36px;padding:0 12px;border-radius:12px;box-shadow:inset 0 0 0 2px #1E2A4A;font-size:13.5px;font-weight:900;color:#1E2A4A;display:grid;place-items:center">Sửa</span></div><div style="position:absolute;left:24px;top:154px;width:327px;display:flex;gap:8px"><div style="flex:1;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:8px 10px"><div style="font-size:19px;font-weight:900;color:#1E2A4A">14</div><div style="font-size:11.5px;font-weight:800;color:#6A7390">Tem</div></div><div style="flex:1;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:8px 10px"><div style="font-size:19px;font-weight:900;color:#1E2A4A">2</div><div style="font-size:11.5px;font-weight:800;color:#6A7390">Nhóm</div></div><div style="flex:1;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:8px 10px"><div style="font-size:19px;font-weight:900;color:#1E2A4A">4</div><div style="font-size:11.5px;font-weight:800;color:#6A7390">Huy hiệu</div></div></div><div style="position:absolute;left:24px;top:232px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="height:56px;display:flex;align-items:center;gap:12px;"><span style="width:36px;height:36px;border-radius:11px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="10" r="6"/><path d="M9 15.5L8 21l4-2 4 2-1-5.5"/></svg></span><div style="flex:1"><div style="font-size:15.5px;font-weight:850;color:#1E2A4A">Bộ sưu tập của tôi</div><div style="font-size:12px;font-weight:700;color:#6A7390">Tem, huy hiệu</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="height:56px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:36px;height:36px;border-radius:11px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 18h6M10 21h4M12 3a6 6 0 0 0-3.5 10.9c.5.4.9 1 .9 1.6V16h5.2v-.5c0-.6.4-1.2.9-1.6A6 6 0 0 0 12 3z"/></svg></span><div style="flex:1"><div style="font-size:15.5px;font-weight:850;color:#1E2A4A">Đề xuất nhiệm vụ</div><div style="font-size:12px;font-weight:700;color:#6A7390">Gửi ý tưởng nhiệm vụ mới</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="height:56px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:36px;height:36px;border-radius:11px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.1" stroke-linejoin="round"><rect x="3.5" y="9" width="17" height="11.5" rx="2"/><path d="M3 9h18v-3H3zM12 6v14.5M12 6c-1.5-3-5.5-3-5 0M12 6c1.5-3 5.5-3 5 0"/></svg></span><div style="flex:1"><div style="font-size:15.5px;font-weight:850;color:#1E2A4A">Ví voucher</div></div><span style="height:26px;padding:0 10px;border-radius:13px;background:#FF5A47;color:#fff;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">2</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="height:56px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:36px;height:36px;border-radius:11px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 7h16v3a2 2 0 0 0 0 4v3H4v-3a2 2 0 0 0 0-4z"/></svg></span><div style="flex:1"><div style="font-size:15.5px;font-weight:850;color:#1E2A4A">Vé của tôi</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="height:56px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:36px;height:36px;border-radius:11px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0z"/></svg></span><div style="flex:1"><div style="font-size:15.5px;font-weight:850;color:#1E2A4A">Chung kết mùa</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="height:56px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:36px;height:36px;border-radius:11px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="20" height="20" viewBox="0 0 20 20"><path d="M10 1.5l2.5 5.2 5.7.8-4.1 4 1 5.7L10 14.5 4.9 17.2l1-5.7-4.1-4 5.7-.8z" fill="#FFC83A"/></svg></span><div style="flex:1"><div style="font-size:15.5px;font-weight:850;color:#1E2A4A">Premium</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="height:56px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:36px;height:36px;border-radius:11px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 13.5l1.6 1.2-2 3.4-1.9-.7a7.6 7.6 0 0 1-2.1 1.2L14.7 21h-4l-.3-2.1a7.6 7.6 0 0 1-2.1-1.2l-1.9.7-2-3.4 1.6-1.2a7.7 7.7 0 0 1 0-2.4L4.4 10l2-3.4 1.9.7a7.6 7.6 0 0 1 2.1-1.2L10.7 4h4l.3 2.1a7.6 7.6 0 0 1 2.1 1.2l1.9-.7 2 3.4-1.6 1.2a7.7 7.7 0 0 1 0 2.4z"/></svg></span><div style="flex:1"><div style="font-size:15.5px;font-weight:850;color:#1E2A4A">Cài đặt</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div></div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><span class="pin" style="left:0px;top:88px">1</span><span class="pin" style="left:300px;top:66px">2</span><span class="pin" style="left:8px;top:160px">3</span><span class="pin" style="left:8px;top:240px">4</span><span class="pin" style="left:8px;top:742px">5</span></div>
```

## 6. Mô tả thành phần

> APP-40 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Thông tin người dùng | Ảnh + text | Có | Không | Ảnh, tên, thành phố chính, ngày tham gia | Tài khoản đang có Premium: avatar lớn có khung viền vàng #FFC83A và huy hiệu vương miện ở góc trên bên phải (BR-03). |
| 2 | Nút sửa hồ sơ | Nút biểu tượng bút | Có | Không |  | Mở APP-41. |
| 3 | 3 ô số | Ô thông tin | Có | Không | Tem, Nhóm, Huy hiệu | Mỗi ô có một biểu tượng màu phía trên số. Tem: tổng tem còn hiệu lực ở mọi thành phố, mọi mùa; Huy hiệu: số huy hiệu đã nhận; cả hai cùng số với APP-26 (máy chủ xét huy hiệu còn sót trước khi đếm, như APP-26). Nhóm: số nhóm đang tham gia. |
| 4 | Danh sách mục | Danh sách | Có | Không | Bộ sưu tập, Đề xuất nhiệm vụ, Ví voucher, Vé của tôi, Chung kết mùa, Premium | Mỗi mục mở màn hình tương ứng. Cài đặt là nút bánh răng ở góc trên phải. |
| 5 | Thanh điều hướng dưới | Thanh tab | Có | Không | Tab “Hồ sơ” đang chọn |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm biểu tượng bút | Bất kỳ | Mở APP-41. |
| AC-02 | Bấm một mục | Bất kỳ | Mở màn hình tương ứng. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-40-01 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |
| MSG-40-02 | Thông báo | Dấu gạch ngang thay cho số |  | Chưa có số liệu thì 3 ô hiện dấu gạch ngang, không hiện nút hay thông báo lỗi riêng (QĐ-16). |  |

## 8b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Tài khoản có ảnh, tên, thành phố chính, ngày tham gia | Bấm tab “Hồ sơ” | Thấy ảnh, tên, thành phố chính, ngày tham gia, nút biểu tượng bút, nút bánh răng ở góc trên phải và 3 ô số Tem, Nhóm, Huy hiệu, mỗi ô có biểu tượng màu (luồng chính, STT 1 đến 4) |
| AT-02 | Đang xem APP-40 | Xem toàn màn hình | Không hiện ngày sinh, giới tính (BR-01) |
| AT-03 | Ở MVP | Xem danh sách mục | Chỉ có “Bộ sưu tập”, “Đề xuất nhiệm vụ”; không có “Ví voucher”, “Vé của tôi”, “Chung kết mùa”, “Premium” và không có khung avatar viền vàng (BR-04, QĐ-65) |
| AT-04 | Tài khoản có 5 tem, 2 nhóm, 3 huy hiệu | Mở APP-40 | 3 ô số hiện đúng 5, 2, 3 |
| AT-05 | Tài khoản mới chưa có số liệu | Mở APP-40 | 3 ô số hiện 0, danh sách mục vẫn bấm được (E3) |
| AT-06 | Đang ở APP-40 | Bấm biểu tượng bút | Mở APP-41 (AC-01) |
| AT-07 | Đang ở APP-40 | Bấm “Bộ sưu tập”, “Đề xuất nhiệm vụ” | Mở APP-26, APP-31 (AC-02) |
| AT-08 | Đang ở APP-40 | Bấm bánh răng | Mở APP-42 |
| AT-09 | Mất mạng | Mở APP-40 | Banner MSG-47-01; đóng banner thì 3 ô số hiện dấu gạch ngang; danh sách mục vẫn bấm được (E1, MSG-40-02) |
| AT-10 | Máy chủ lỗi | Mở APP-40 | Banner MSG-47-08; đóng banner thì 3 ô số hiện dấu gạch ngang (E2, MSG-40-02) |
| AT-11 | Đang ở APP-40 | Xem thanh dưới | Tab “Hồ sơ” đang chọn (STT 5) |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Hồ sơ, số liệu tổng hợp (`GET /app/me/overview`: số tem, số nhóm, số huy hiệu, đếm như APP-26). |

## 10. Yêu cầu phi chức năng riêng

- Các ô số lấy từ máy chủ mỗi lần mở tab; trong lúc chờ hiện khung xương, xong mới hiện số (QĐ-15).

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| me_view | Mở APP-40 |  |

## 12. Màn hình liên quan

- APP-41 – Chỉnh sửa hồ sơ (file `APP-41.md`)
- APP-26 – Bộ sưu tập của tôi (file `APP-26.md`)
- APP-31 – Đề xuất của tôi (file `APP-31.md`)
- APP-32 – Ví voucher (file `APP-32.md`)
- APP-38 – Vé của tôi (file `APP-38.md`)
- APP-36 – Chung kết mùa (file `APP-36.md`)
- APP-34 – Giới thiệu Premium (file `APP-34.md`)
- APP-42 – Cài đặt (file `APP-42.md`)

# APP-30 – Chọn địa điểm

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Đề xuất nhiệm vụ
- **Màn hình làm gì:** Ghim nơi làm nhiệm vụ trên bản đồ.
- **Thành phần chính:** Bản đồ, ô tìm địa điểm, ghim, lựa chọn “Tự do trong thành phố”.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-081) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-30 |
| Tên màn hình | Chọn địa điểm |
| Phân hệ | Đề xuất nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người đang soạn đề xuất |
| Màn hình trước | APP-29 |
| Màn hình tiếp theo | APP-29 |
| Màn hình liên quan | — |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-30 cho ghim nơi làm nhiệm vụ trên bản đồ: tìm theo tên quán, địa danh, địa chỉ hoặc kéo bản đồ để ghim; hoặc chọn “Tự do trong thành phố”.

**Sự kiện kích hoạt**

- Bấm ô Địa điểm ở APP-29.

**Kết quả sau khi hoàn thành**

- Địa điểm (tên, địa chỉ, tọa độ) hoặc lựa chọn “Tự do” được điền vào APP-29.

## 3. Luồng xử lý

### Luồng chính

1. Bản đồ mở ở trung tâm thành phố đã chọn (theo dịch vụ bản đồ; hoặc vị trí hiện tại nếu đang ở thành phố đó) với ghim cố định giữa màn hình.
2. Người dùng kéo bản đồ; khung dưới hiện tên, địa chỉ của điểm dưới ghim.
3. Hoặc gõ vào ô tìm kiếm, chọn một kết quả: bản đồ chuyển tới đó.
4. Bấm “Chọn địa điểm này”: về APP-29.

### Luồng thay thế – A1. Tự do trong thành phố

1. Bật công tắc: ẩn ghim, nút đổi thành “Dùng tự do trong thành phố”.

### Luồng thay thế – A2. Vị trí hiện tại

1. Bấm nút định vị: bản đồ về vị trí hiện tại (cần quyền vị trí).
2. Đã từ chối quyền vị trí: hiện MSG-30-02; bấm “Mở Cài đặt” thì mở trang cài đặt của app.

### Luồng ngoại lệ – E1. Ngoài thành phố đã chọn

1. Ghim nằm ngoài vùng thành phố: MSG-30-01, nút khóa.

### Luồng ngoại lệ – E2. Mất mạng (lỗi mạng khi gọi máy chủ)

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình, không khóa app; người dùng vẫn chuyển tab được. Nội dung phía dưới để rỗng (QĐ-15, QĐ-16).
2. Bấm “Thử lại” trên banner: gọi lại đúng lệnh vừa thất bại.

### Luồng ngoại lệ – E3. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; nội dung phía dưới để rỗng, bấm “Thử lại” để gọi lại.

### Luồng ngoại lệ – E4. Danh sách trống (trạng thái rỗng)

1. Ô tìm kiếm không có kết quả: hiện “Không tìm thấy địa điểm phù hợp ở {thành phố}. Bạn kéo bản đồ để ghim nhé.”

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Điểm ghim phải nằm trong vùng của thành phố đã chọn ở APP-29. |
| BR-02 | Tìm kiếm dùng dịch vụ bản đồ của nhà cung cấp (Google Maps hoặc tương đương), giới hạn trong thành phố. Gọi qua máy chủ; ô tìm cần từ 3 ký tự. |
| BR-03 | Điểm trong thành phố nhưng dịch vụ bản đồ không có địa chỉ thì ghi “Điểm đã ghim” kèm tọa độ. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-30.jpg" width="250" alt="APP-30 – Chọn địa điểm">

_Chọn địa điểm_

### 5.1 Trạng thái: Ghim địa điểm (`place`)

```html
<div class="screen" style="background:#FFF8EE"><svg width="375" height="812" viewBox="0 0 375 300" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="300" fill="#FFF4E6"/><g fill="#FFE9D2"><rect x="-10" y="70" width="120" height="80" rx="12"/><rect x="130" y="70" width="110" height="80" rx="12"/><rect x="260" y="70" width="130" height="80" rx="12"/><rect x="-10" y="170" width="120" height="90" rx="12"/><rect x="130" y="170" width="110" height="90" rx="12"/><rect x="260" y="170" width="130" height="90" rx="12"/></g><path d="M150 190c0-14 14-22 30-22 12 0 16 6 28 6 10 0 14 8 14 15 0 14-14 22-32 22-12 0-16-6-26-6-9 0-14-6-14-15z" fill="#BDE6FF"/><circle cx="188" cy="158" r="62" fill="#FF5A47" fill-opacity=".14" stroke="#FF5A47" stroke-width="2.5" stroke-dasharray="6 6"/><g transform="translate(188 122) scale(1.15)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="6" fill="#fff"/></g></svg><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;right:16px;top:56px;display:flex;gap:10px"><div style="width:48px;height:48px;border-radius:50%;background:#fff;box-shadow:0 2px 8px rgba(30,42,74,.15);display:grid;place-items:center;flex:none"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="flex:1;height:48px;border-radius:16px;background:#fff;box-shadow:0 2px 8px rgba(30,42,74,.15);display:flex;align-items:center;gap:8px;padding:0 14px;font-size:15px;font-weight:650;color:#B7AE9F"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.4" stroke-linecap="round"><circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/></svg>Tìm quán, địa danh, địa chỉ</div></div><div style="position:absolute;right:16px;top:560px;width:48px;height:48px;border-radius:50%;background:#fff;box-shadow:0 2px 8px rgba(30,42,74,.15);display:grid;place-items:center"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#2F6FEB" stroke-width="2.2" stroke-linecap="round"><circle cx="12" cy="12" r="4"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3"/></svg></div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;border-radius:28px 28px 0 0;padding:18px 24px 30px;box-shadow:0 -6px 20px rgba(30,42,74,.12)"><div style="font-size:12.5px;font-weight:800;color:#6A7390">Ghim đang ở</div><div style="font-size:17px;font-weight:900;color:#1E2A4A;margin-top:2px">Kem Tràng Tiền, 35 Tràng Tiền, Hoàn Kiếm</div><div style="display:flex;justify-content:space-between;align-items:center;margin:14px 0"><span style="font-size:14.5px;font-weight:800;color:#1E2A4A">Tự do trong thành phố (không cần địa điểm)</span><span style="width:46px;height:28px;border-radius:14px;background:#E3D8C6;position:relative;flex:none"><i style="position:absolute;left:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div class="btn-p" style="height:52px">Chọn địa điểm này</div></div><div class="hi"></div><span class="pin" style="left:300px;top:60px">1</span><span class="pin" style="left:170px;top:300px">2</span><span class="pin" style="left:300px;top:566px">3</span><span class="pin" style="left:8px;top:650px">4</span><span class="pin" style="left:8px;top:694px">5</span><span class="pin" style="left:8px;top:746px">6</span></div>
```

## 6. Mô tả thành phần

> APP-30 có 1 ô tìm kiếm.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Ô tìm kiếm | Ô nhập | Có | Có | “Tìm quán, địa danh, địa chỉ” |  |
| 2 | Ghim giữa màn hình | Ghim | Khi không chọn tự do | Không |  |  |
| 3 | Nút định vị | Nút biểu tượng | Có | Không |  |  |
| 4 | Thông tin điểm ghim | Text | Có | Không | Tên, địa chỉ |  |
| 5 | Tự do trong thành phố | Công tắc | Có | Có | Tắt |  |
| 6 | Nút xác nhận | Nút chính | Có | Không | “Chọn địa điểm này” |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Kéo bản đồ | Bất kỳ | Cập nhật điểm ghim. |
| AC-02 | Chọn kết quả tìm | Bất kỳ | Chuyển bản đồ. |
| AC-03 | Bấm xác nhận | Hợp lệ | Về APP-29. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Trong thành phố |  | MSG-30-01 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-30-01 | Lỗi | Khung dưới |  | Điểm này nằm ngoài {thành phố}. Bạn chọn điểm khác nhé. |  |
| MSG-30-02 | Xác nhận | Popup | Cần quyền vị trí | Bật quyền vị trí trong Cài đặt để đưa bản đồ về chỗ bạn đang đứng. | Để sau / Mở Cài đặt |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Đã chọn thành phố ở APP-29 | Mở APP-30 | Bản đồ mở ở thành phố đó với ghim giữa màn hình (luồng chính 1) |
| AT-02 | Ghim ở trong thành phố | Kéo bản đồ rồi bấm “Chọn địa điểm này” | Khung dưới cập nhật tên, địa chỉ; về APP-29 với điểm đã chọn (AC-01, AC-03) |
| AT-03 | Ghim ở ngoài thành phố | Kéo bản đồ tới đó | Hiện MSG-30-01, nút chọn bị khóa (E1, BR-01, V-01) |
| AT-04 | Đang tìm kiếm | Gõ từ 3 ký tự và chọn một kết quả | Chỉ có kết quả trong thành phố; bản đồ chuyển tới điểm đã chọn (BR-02, AC-02) |
| AT-05 | Từ khóa không khớp địa điểm nào | Tìm | Hiện “Không tìm thấy địa điểm phù hợp ở {thành phố}…” (E4) |
| AT-06 | Điểm ghim không có địa chỉ | Xem khung dưới | Ghi “Điểm đã ghim” kèm tọa độ (BR-03) |
| AT-07 | Đã từ chối quyền vị trí | Bấm nút định vị | Hiện MSG-30-02; “Mở Cài đặt” mở cài đặt của app (A2) |
| AT-08 | Đang ở APP-30 | Bật “Tự do trong thành phố” rồi xác nhận | Ghim ẩn, nút đổi thành “Dùng tự do trong thành phố”; về APP-29 với lựa chọn tự do (A1) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Dịch vụ bản đồ | Tìm kiếm địa điểm, đổi tọa độ thành địa chỉ. |

## 11. Yêu cầu phi chức năng riêng

- Bản đồ hiện được vị trí hiện tại trong 3 giây ở nơi thoáng.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| place_pick | Chọn địa điểm | Tự do hay ghim, có dùng tìm kiếm không |

## 13. Màn hình liên quan

- APP-29 – Gửi đề xuất nhiệm vụ (file `APP-29.md`)

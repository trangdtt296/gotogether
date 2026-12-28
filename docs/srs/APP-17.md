# APP-17 – Check-in vị trí

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Làm nhiệm vụ
- **Màn hình làm gì:** Xác nhận nhóm đang ở đúng nơi làm nhiệm vụ.
- **Thành phần chính:** Bản đồ, khoảng cách tới địa điểm, khung trạng thái, nút Check-in.
- **Ghi chú từ danh sách màn hình:** Một điểm: trong bán kính {ban_kinh} m (mặc định 100 m, ADM-04). Tự do: trong thành phố. Bắt buộc có mạng. Chặn check-in khi còn dưới 2 phút tới hạn chót của tuần chơi; nhiệm vụ bí mật cần Premium còn hiệu lực lúc check-in. Check-in hợp lệ là chuyển thẳng sang APP-18.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-010, GT-012, GT-071) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, BR-11, BR-12, BR-13, BR-14, BR-15, V-01, V-02, V-03, V-04, V-05, V-06, V-07, V-08, V-09, V-10, V-11.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-01, BR-04, BR-13, BR-14, V-03, V-08, V-09, V-10, V-11.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-17 |
| Tên màn hình | Check-in vị trí |
| Phân hệ | Làm nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Thành viên của nhóm (từ 2 người), đang ở nơi làm nhiệm vụ |
| Màn hình trước | APP-09 (bấm “Làm nhiệm vụ”), APP-21 (thử lại) |
| Màn hình tiếp theo | APP-18 Chụp ảnh kép (check-in hợp lệ); APP-21 khi check-in không hợp lệ |
| Màn hình liên quan | APP-06 (quyền vị trí), ADM-04 (bán kính), ADM-22 (tham số) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-17 xác nhận nhóm đang ở đúng nơi làm nhiệm vụ: trong bán kính 100 m quanh địa điểm (nhiệm vụ một điểm) hoặc trong thành phố của nhiệm vụ (nhiệm vụ tự do). Check-in GPS hợp lệ là app chuyển thẳng sang APP-18 và bắt đầu đồng hồ đếm ngược 2 phút; không có bước chờ thành viên khác xác nhận có mặt.

Việc chống đi một mình được kiểm tra ở bước chụp ảnh kép: ảnh phải có tối thiểu 2 khuôn mặt (BR-07 của APP-18).

Vị trí chỉ được đọc khi màn hình này đang mở để hiện khoảng cách; khi rời màn hình app dừng lấy vị trí. Máy chủ chỉ lưu 1 điểm vị trí lúc bấm “Check-in”.

Luồng làm nhiệm vụ: APP-09 (Làm nhiệm vụ) → APP-17 Check-in → APP-18 Chụp ảnh kép → APP-19 Xem lại ảnh và gửi → APP-20 Hoàn thành, hoặc APP-21 khi không hoàn thành được.

**Điều kiện trước**

- Người dùng có nhóm ở thành phố của nhiệm vụ, nhóm có từ 2 thành viên và chưa hoàn thành nhiệm vụ này (đã chặn ở APP-09).
- Nhiệm vụ còn hạn.
- Điện thoại có kết nối mạng (BR-07).

**Sự kiện kích hoạt**

- Bấm “Làm nhiệm vụ” ở APP-09.
- Bấm “Thử lại” / “Làm lại từ đầu” ở APP-21.

**Kết quả sau khi hoàn thành**

- Một lượt làm nhiệm vụ được mở trên máy chủ với vị trí và thời điểm check-in; đồng hồ 2 phút bắt đầu; người dùng ở APP-18.

## 3. Luồng xử lý

### Luồng chính

1. App kiểm tra quyền vị trí (V-01; thiếu quyền → MSG-17-01). Có quyền thì bắt đầu lấy vị trí chính xác.
2. App hiển thị thẻ nhiệm vụ, bản đồ có vùng check-in và chấm vị trí của người dùng, tên nhóm được tính (nhóm của người dùng ở thành phố của nhiệm vụ) và khung trạng thái.
3. Vị trí đủ chính xác (V-02; kém → MSG-17-02) và nằm trong vùng (V-03): khung trạng thái báo “Bạn đã tới nơi (cách x m)”, nút “Check-in” bấm được.
4. Người dùng bấm “Check-in”. App gửi vị trí, độ chính xác, thời điểm và nhóm lên máy chủ.
5. Máy chủ kiểm tra lại (V-03 tới V-08) và mở lượt làm nhiệm vụ. Không hợp lệ → APP-21 với lý do tương ứng (MSG-21-01, 03, 05, 06, 07, 10); máy chủ lỗi → MSG-17-03; mất mạng → MSG-17-04.
6. Hợp lệ: app chuyển thẳng sang APP-18 và bắt đầu đồng hồ đếm ngược 2 phút (BR-06).

### Luồng thay thế – A1. Còn ở ngoài vùng

1. Khung trạng thái hiện “Còn cách khoảng x m” và “Lại gần trong 100 m để check-in.”, nút “Check-in” bị khóa; có nút “Chỉ đường” mở ứng dụng bản đồ. Khoảng cách cập nhật khi người dùng di chuyển.

### Luồng thay thế – A2. Nhiệm vụ tự do

1. Bản đồ hiện vùng thành phố. Trong thành phố là bấm được “Check-in”.

### Luồng thay thế – A3. (đã bỏ) Đổi nhóm

1. Mỗi người chỉ có 1 nhóm ở mỗi thành phố (BR-01 của APP-11) nên nhóm được tính luôn là nhóm ở thành phố của nhiệm vụ; không còn bảng đổi nhóm ở APP-17.

### Luồng thay thế – A4. Đang lấy vị trí

1. Chưa có vị trí đủ chính xác: hiện “Đang xác định vị trí…”, nút khóa. Quá 20 giây hiện thêm gợi ý ra chỗ thoáng (MSG-17-02).

### Luồng thay thế – A5. (đã bỏ) Đủ người xác nhận sớm

1. Đã bỏ cùng bước chờ xác nhận có mặt và màn hình Xác nhận có mặt (đã gỡ, QĐ-19).

### Luồng thay thế – A6. (đã bỏ) Nhóm chỉ có 2 người

1. Đã bỏ cùng bước chờ xác nhận có mặt. Nhóm 2 người chỉ cần đi cùng nhau để ảnh kép có đủ 2 khuôn mặt (BR-07 của APP-18).

### Luồng ngoại lệ – E1. Chưa có quyền vị trí

1. Lần đầu: hiện hộp thoại xin quyền của hệ điều hành (xin theo ngữ cảnh, BR-01 của APP-06). Bị từ chối hoặc chỉ cho vị trí gần đúng: hiện MSG-17-01 với nút “Mở Cài đặt”.

### Luồng ngoại lệ – E2. Vị trí kém chính xác

1. Độ chính xác kém hơn 50 m: hiện MSG-17-02, nút khóa cho tới khi đủ chính xác.

### Luồng ngoại lệ – E3. Máy chủ báo không hợp lệ

1. Ngoài vùng (MSG-21-01), phát hiện vị trí giả (MSG-21-03), nhiệm vụ hết hạn (MSG-21-05), nhóm đã hoàn thành (MSG-21-06), không còn trong nhóm (MSG-21-07), nhóm chưa đủ 2 người (MSG-21-10), còn dưới 2 phút tới hạn chót (MSG-21-12), nhiệm vụ bí mật mà chưa có Premium (MSG-21-13): mở APP-21 với lý do tương ứng.

### Luồng ngoại lệ – E4. Mất mạng khi bấm Check-in

1. Lệnh gọi check-in thất bại vì lỗi mạng: khung trạng thái hiện MSG-17-04, đồng thời banner MSG-47-01 ở đầu màn hình (không khóa app).
2. App không lưu check-in trên máy và không cho sang APP-18 (BR-07). Người dùng kết nối lại rồi bấm “Thử lại” để check-in từ đầu.

### Luồng ngoại lệ – E5. Máy chủ lỗi

1. Máy chủ trả lỗi hệ thống: khung trạng thái hiện MSG-17-03 kèm nút “Thử lại”.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Nhiệm vụ một điểm: hợp lệ khi khoảng cách từ vị trí người dùng tới tọa độ địa điểm không quá bán kính của nhiệm vụ (tham số {ban_kinh}, mặc định 100 m, admin đặt riêng cho từng nhiệm vụ ở ADM-04; câu hỏi mở về địa điểm lớn đã đóng). Ngoài vùng: nút khóa trên máy, máy chủ trả MSG-21-01. |
| BR-02 | Nhiệm vụ tự do: hợp lệ khi vị trí nằm trong vùng địa lý của thành phố của nhiệm vụ (ADM-18). Ngoài thành phố được xử lý như ngoài vùng (MSG-21-01). |
| BR-03 | Chỉ dùng vị trí chính xác, độ chính xác (sai số) không quá 50 m (MSG-17-02). iOS chỉ cho vị trí gần đúng thì không check-in được (MSG-17-01). |
| BR-04 | Không theo dõi liên tục: app chỉ đọc vị trí khi APP-17 đang mở trên màn hình; máy chủ chỉ lưu đúng 1 điểm vị trí lúc check-in, gắn với lượt làm nhiệm vụ. |
| BR-05 | Android: phát hiện ứng dụng giả lập vị trí thì không cho check-in (APP-21, MSG-21-03). |
| BR-06 | Check-in hợp lệ thì app chuyển thẳng sang APP-18 và bắt đầu đồng hồ 2 phút để chụp xong ảnh kép và gửi (APP-18, APP-19). Quá 2 phút thì lượt làm nhiệm vụ hết hiệu lực (MSG-21-04), phải check-in lại. Không giới hạn số lần thử. Máy chủ chỉ lưu lượt check-in hợp lệ; lượt bị từ chối chỉ trả mã MSG-21-xx, không lưu lại. |
| BR-07 | Check-in bắt buộc có mạng. Lệnh gọi check-in thất bại vì lỗi mạng thì app hiện MSG-17-04 và người dùng phải kết nối lại rồi check-in từ đầu. Hệ thống không lưu lượt check-in ngoại tuyến. |
| BR-08 | Bất kỳ thành viên nào của nhóm cũng check-in được. Hai người cùng nhóm bắt đầu cùng lúc: lượt nào gửi thành công trước được tính, lượt sau nhận APP-21 lý do “nhóm đã hoàn thành” (MSG-21-06). |
| BR-09 | (đã bỏ) Cửa sổ 3 phút chờ các thành viên bấm “Xác nhận có mặt”. Đã gỡ màn hình Xác nhận có mặt (mã cũ APP-48, QĐ-19); chống đi một mình chuyển sang kiểm tra số khuôn mặt ở APP-18. |
| BR-10 | (đã bỏ) Đọc GPS của người xác nhận có mặt. Đã bỏ cùng màn hình Xác nhận có mặt. |
| BR-11 | (đã bỏ) Hủy lượt khi hết 3 phút chưa đủ người xác nhận (MSG-21-11). Đã bỏ cùng màn hình Xác nhận có mặt. |
| BR-12 | (đã bỏ) Điều kiện người xác nhận phải là thành viên lúc check-in. Đã bỏ cùng màn hình Xác nhận có mặt. |
| BR-13 | Đủ thời gian trước hạn chót (QĐ-50): máy chủ từ chối check-in nếu thời gian từ lúc check-in tới hạn chót của nhiệm vụ (23:59:59 ngày cuối tuần chơi, giờ máy chủ, QĐ-75) còn dưới 2 phút → APP-21 MSG-21-12. Đồng hồ ở APP-18, APP-19 luôn bằng min(2 phút, thời gian còn tới hạn chót). |
| BR-14 | Nhiệm vụ bí mật (APP-10): máy chủ kiểm tra người check-in có Premium còn hiệu lực ngay lúc check-in (QĐ-51); không có thì APP-21 MSG-21-13. Premium hết hạn sau khi check-in hợp lệ vẫn được gửi ảnh và hoàn thành lượt đó (BR-08 của APP-19). |
| BR-15 | Phạm vi MVP (QĐ-65): các kiểm tra Premium với nhiệm vụ bí mật (MSG-21-13) chưa dùng vì nhiệm vụ bí mật phát triển sau cùng Premium. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 28/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-17.jpg" width="250" alt="APP-17 – Đã tới nơi"> <img src="images/APP-17-out.jpg" width="250" alt="APP-17 – Còn ở ngoài vùng">

_Trái: đã tới nơi, cách điểm nhiệm vụ 18 m. Phải: còn ở ngoài vùng check-in_

Khác wireframe: thông tin nhiệm vụ (STT 1) nằm đầu khung dưới, không đè lên bản đồ. Ghim nằm trên chấm vị trí để không bị che khi đã tới nơi.

### 5.1 Trạng thái: Một điểm, đã ở trong vùng (`checkin`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Check-in vị trí</div></div><div style="position:absolute;left:24px;right:24px;top:110px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:12px 14px;display:flex;gap:10px;align-items:center"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa +2</span><div style="flex:1;min-width:0"><div style="font-size:15px;font-weight:900;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Thử món mới ở quán chè Nhà Mây</div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Quán chè Nhà Mây, 12 Hàng Bè</div></div></div><svg width="375" height="330" viewBox="0 0 375 330" style="position:absolute;left:0;top:190px"><rect width="375" height="330" fill="#FFF4E6"/><g fill="#FFE9D2"><rect x="-10" y="20" width="120" height="90" rx="12"/><rect x="130" y="20" width="110" height="90" rx="12"/><rect x="260" y="20" width="130" height="90" rx="12"/><rect x="-10" y="130" width="120" height="90" rx="12"/><rect x="260" y="130" width="130" height="90" rx="12"/><rect x="-10" y="240" width="120" height="100" rx="12"/><rect x="130" y="240" width="110" height="100" rx="12"/><rect x="260" y="240" width="130" height="100" rx="12"/></g><circle cx="188" cy="168" r="70" fill="#FF5A47" fill-opacity=".12" stroke="#FF5A47" stroke-width="2.5" stroke-dasharray="6 6"/><g transform="translate(188 134) scale(1.1)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="6" fill="#fff"/></g><g transform="translate(214 196)"><circle r="24" fill="#2F6FEB" fill-opacity=".18"/><circle r="9" fill="#2F6FEB" stroke="#fff" stroke-width="3.5"/></g></svg><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;border-radius:28px 28px 0 0;box-shadow:0 -1px 0 #F0E4D2;padding:20px 24px 30px"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:14px"><span style="font-size:13px;font-weight:800;color:#6A7390">Làm cho nhóm</span><span style="display:flex;gap:6px;align-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Nhóm Đi Đâu Đó<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="border-radius:16px;background:#F7F1E7;padding:12px 14px;margin-bottom:14px"><div style="display:flex;gap:10px;align-items:center"><svg width="36" height="36" viewBox="0 0 20 20" style="flex:none"><circle cx="10" cy="10" r="9.5" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg><div><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Bạn đã tới nơi (cách 45 m)</div><div style="font-size:13px;font-weight:700;color:#6A7390">Trong vùng check-in 100 m.</div></div></div></div><div class="btn-p" style="">Check-in</div></div><div class="hi"></div><span class="pin" style="left:8px;top:120px">1</span><span class="pin" style="left:8px;top:210px">2</span><span class="pin" style="left:220px;top:216px">3</span><span class="pin" style="left:8px;top:560px">4</span><span class="pin" style="left:8px;top:628px">5</span><span class="pin" style="left:8px;top:726px">6</span></div>
```

### 5.2 Trạng thái: Còn ở ngoài vùng check-in (`checkin-out`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Check-in vị trí</div></div><div style="position:absolute;left:24px;right:24px;top:110px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:12px 14px;display:flex;gap:10px;align-items:center"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa +2</span><div style="flex:1;min-width:0"><div style="font-size:15px;font-weight:900;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Thử món mới ở quán chè Nhà Mây</div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Quán chè Nhà Mây, 12 Hàng Bè</div></div></div><svg width="375" height="330" viewBox="0 0 375 330" style="position:absolute;left:0;top:190px"><rect width="375" height="330" fill="#FFF4E6"/><g fill="#FFE9D2"><rect x="-10" y="20" width="120" height="90" rx="12"/><rect x="130" y="20" width="110" height="90" rx="12"/><rect x="260" y="20" width="130" height="90" rx="12"/><rect x="-10" y="130" width="120" height="90" rx="12"/><rect x="260" y="130" width="130" height="90" rx="12"/><rect x="-10" y="240" width="120" height="100" rx="12"/><rect x="130" y="240" width="110" height="100" rx="12"/><rect x="260" y="240" width="130" height="100" rx="12"/></g><circle cx="188" cy="168" r="70" fill="#FF5A47" fill-opacity=".12" stroke="#FF5A47" stroke-width="2.5" stroke-dasharray="6 6"/><g transform="translate(188 134) scale(1.1)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="6" fill="#fff"/></g><path d="M188 168L310 290" stroke="#1E2A4A" stroke-width="2.5" stroke-dasharray="4 6" stroke-linecap="round"/><g transform="translate(310 290)"><circle r="24" fill="#2F6FEB" fill-opacity=".18"/><circle r="9" fill="#2F6FEB" stroke="#fff" stroke-width="3.5"/></g></svg><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;border-radius:28px 28px 0 0;box-shadow:0 -1px 0 #F0E4D2;padding:20px 24px 30px"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:14px"><span style="font-size:13px;font-weight:800;color:#6A7390">Làm cho nhóm</span><span style="display:flex;gap:6px;align-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Nhóm Đi Đâu Đó<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="border-radius:16px;background:#F7F1E7;padding:12px 14px;margin-bottom:14px"><div style="display:flex;gap:10px;align-items:center"><span style="width:36px;height:36px;border-radius:50%;background:#FFE5E1;display:grid;place-items:center;flex:none"><svg width="18" height="18" viewBox="-16 -16 32 48"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#D63A2A"/><circle r="5.5" fill="#FFE5E1"/></svg></span><div style="flex:1"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Còn cách khoảng 230 m</div><div style="font-size:13px;font-weight:700;color:#6A7390">Lại gần trong 100 m để check-in.</div></div><span style="font-size:14px;font-weight:900;color:#E0402F">Chỉ đường</span></div></div><div class="btn-p" style="opacity:.45">Check-in</div></div><div class="hi"></div><span class="pin" style="left:300px;top:628px">7</span></div>
```

### 5.3 Trạng thái: Đang xác định vị trí (`checkin-locating`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Check-in vị trí</div></div><div style="position:absolute;left:24px;right:24px;top:110px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:12px 14px;display:flex;gap:10px;align-items:center"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa +2</span><div style="flex:1;min-width:0"><div style="font-size:15px;font-weight:900;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Thử món mới ở quán chè Nhà Mây</div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Quán chè Nhà Mây, 12 Hàng Bè</div></div></div><svg width="375" height="330" viewBox="0 0 375 330" style="position:absolute;left:0;top:190px"><rect width="375" height="330" fill="#FFF4E6"/><g fill="#FFE9D2"><rect x="-10" y="20" width="120" height="90" rx="12"/><rect x="130" y="20" width="110" height="90" rx="12"/><rect x="260" y="20" width="130" height="90" rx="12"/><rect x="-10" y="130" width="120" height="90" rx="12"/><rect x="260" y="130" width="130" height="90" rx="12"/><rect x="-10" y="240" width="120" height="100" rx="12"/><rect x="130" y="240" width="110" height="100" rx="12"/><rect x="260" y="240" width="130" height="100" rx="12"/></g><circle cx="188" cy="168" r="70" fill="#FF5A47" fill-opacity=".12" stroke="#FF5A47" stroke-width="2.5" stroke-dasharray="6 6"/><g transform="translate(188 134) scale(1.1)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="6" fill="#fff"/></g></svg><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;border-radius:28px 28px 0 0;box-shadow:0 -1px 0 #F0E4D2;padding:20px 24px 30px"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:14px"><span style="font-size:13px;font-weight:800;color:#6A7390">Làm cho nhóm</span><span style="display:flex;gap:6px;align-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Nhóm Đi Đâu Đó<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="border-radius:16px;background:#F7F1E7;padding:12px 14px;margin-bottom:14px"><div style="display:flex;gap:10px;align-items:center"><span class="spin-d" style="width:20px;height:20px"></span><div><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Đang xác định vị trí…</div><div style="font-size:13px;font-weight:700;color:#6A7390">Ra chỗ thoáng nếu chờ lâu.</div></div></div></div><div class="btn-p" style="opacity:.45">Check-in</div></div><div class="hi"></div></div>
```

### 5.4 Trạng thái: Nhiệm vụ tự do (`checkin-free`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Check-in vị trí</div></div><div style="position:absolute;left:24px;right:24px;top:110px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:12px 14px;display:flex;gap:10px;align-items:center"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa +2</span><div style="flex:1;min-width:0"><div style="font-size:15px;font-weight:900;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Thử 3 món chè chưa từng ăn</div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Tự do, bất kỳ đâu ở Hà Nội</div></div></div><svg width="375" height="330" viewBox="0 0 375 330" style="position:absolute;left:0;top:190px"><rect width="375" height="330" fill="#FFF4E6"/><g fill="#FFE9D2"><rect x="-10" y="20" width="120" height="90" rx="12"/><rect x="130" y="20" width="110" height="90" rx="12"/><rect x="260" y="20" width="130" height="90" rx="12"/><rect x="-10" y="130" width="120" height="90" rx="12"/><rect x="260" y="130" width="130" height="90" rx="12"/><rect x="-10" y="240" width="120" height="100" rx="12"/><rect x="130" y="240" width="110" height="100" rx="12"/><rect x="260" y="240" width="130" height="100" rx="12"/></g><path d="M30 40l100-26 130 12 100 40-16 220-130 40-170-24z" fill="#4CB8FF" fill-opacity=".12" stroke="#4CB8FF" stroke-width="3" stroke-dasharray="8 7"/><g transform="translate(188 190)"><circle r="26" fill="#2F6FEB" fill-opacity=".18"/><circle r="10" fill="#2F6FEB" stroke="#fff" stroke-width="3.5"/></g></svg><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;border-radius:28px 28px 0 0;box-shadow:0 -1px 0 #F0E4D2;padding:20px 24px 30px"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:14px"><span style="font-size:13px;font-weight:800;color:#6A7390">Làm cho nhóm</span><span style="display:flex;gap:6px;align-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Nhóm Đi Đâu Đó<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="border-radius:16px;background:#F7F1E7;padding:12px 14px;margin-bottom:14px"><div style="display:flex;gap:10px;align-items:center"><svg width="36" height="36" viewBox="0 0 20 20" style="flex:none"><circle cx="10" cy="10" r="9.5" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg><div><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Bạn đang ở Hà Nội</div><div style="font-size:13px;font-weight:700;color:#6A7390">Nhiệm vụ tự do: check-in ở đâu trong Hà Nội cũng được.</div></div></div></div><div class="btn-p" style="">Check-in</div></div><div class="hi"></div></div>
```

## 6. Mô tả thành phần

> APP-17 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Thẻ nhiệm vụ | Thẻ thông tin | Có | Không | Độ khó, tên nhiệm vụ, địa điểm / khu vực |  |
| 2 | Bản đồ | Bản đồ | Có | Không | Vùng check-in (vòng tròn bán kính) hoặc vùng thành phố | Không kéo, phóng to được ở MVP; tự căn để thấy cả vùng và vị trí người dùng. Góc dưới phải ghi nguồn “© OpenStreetMap”. |
| 3 | Vị trí người dùng | Chấm trên bản đồ | Khi đã có vị trí | Không | Chấm xanh kèm vòng sai số |  |
| 4 | Nhóm được tính | Dòng thông tin | Có | Không | “Làm cho nhóm {tên nhóm}”, nhóm của người dùng ở thành phố của nhiệm vụ | Chỉ hiển thị, không bấm đổi (A3 đã bỏ). |
| 5 | Khung trạng thái | Ô thông tin | Có | Không | Theo trạng thái: đang xác định, đã tới nơi, còn cách x m | Cập nhật theo vị trí. Thay bằng MSG-17-01 / 02 / 03 / 04 khi có lỗi. |
| 6 | Nút “Check-in” | Nút chính | Có | Không | “Check-in” | Chỉ bấm được khi vị trí hợp lệ và đủ chính xác. Bấm xong (hợp lệ) chuyển thẳng APP-18. |
| 7 | Nút “Chỉ đường” | Nút chữ | Khi còn ngoài vùng | Không | “Chỉ đường” | Mở ứng dụng bản đồ. |
| 8 | (đã bỏ) Khung chờ xác nhận |  |  |  |  | Đã bỏ cùng màn hình Xác nhận có mặt. |
| 9 | (đã bỏ) Danh sách xác nhận |  |  |  |  | Đã bỏ cùng màn hình Xác nhận có mặt. |
| 10 | (đã bỏ) Nút “Chụp ảnh kép (x/2)” |  |  |  |  | Đã bỏ: check-in hợp lệ là tự mở APP-18. |
| 11 | (đã bỏ) Nút “Nhắc nhóm xác nhận” |  |  |  |  | Đã bỏ cùng màn hình Xác nhận có mặt. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Check-in” | Vị trí hợp lệ | Gửi check-in; hợp lệ thì chuyển thẳng APP-18 và bắt đầu đồng hồ 2 phút (BR-06); không hợp lệ thì APP-21 (MSG-21-xx); mất mạng MSG-17-04; máy chủ lỗi MSG-17-03. |
| AC-02 | Bấm “Chỉ đường” | Ngoài vùng | Mở ứng dụng bản đồ. |
| AC-03 | (đã bỏ) Bấm tên nhóm |  | Đã bỏ (A3). |
| AC-04 | Bấm “Mở Cài đặt” | Thiếu quyền / vị trí gần đúng (MSG-17-01) | Mở Cài đặt. |
| AC-05 | Quay lại / Back | Bất kỳ | Về APP-09, dừng lấy vị trí. |
| AC-06 | (đã bỏ) Bấm “Chụp ảnh kép” |  | Đã bỏ cùng màn hình Xác nhận có mặt. |
| AC-07 | (đã bỏ) Bấm “Nhắc lại” |  | Đã bỏ cùng màn hình Xác nhận có mặt. |
| AC-08 | Bấm “Thử lại” | Đang hiện MSG-17-03 hoặc MSG-17-04 | Gửi lại check-in từ đầu. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Quyền vị trí chính xác | Đã cho phép, vị trí chính xác. | MSG-17-01 |
| V-02 | Độ chính xác | Sai số không quá 50 m. | MSG-17-02 |
| V-03 | Trong vùng / thành phố | Theo BR-01, BR-02. | Nút khóa (trên máy) / APP-21 MSG-21-01 (máy chủ) |
| V-04 | Vị trí thật | Không phát hiện giả lập. | APP-21 MSG-21-03 |
| V-05 | Nhiệm vụ còn hạn |  | APP-21 MSG-21-05 |
| V-06 | Nhóm chưa hoàn thành |  | APP-21 MSG-21-06 |
| V-07 | Là thành viên nhóm |  | APP-21 MSG-21-07 |
| V-08 | Nhóm có từ 2 thành viên | Đã chặn sớm ở APP-09 (BR-11); máy chủ kiểm tra lại phòng khi có người rời nhóm. | APP-21 MSG-21-10 |
| V-09 | Kết nối mạng | Gọi được máy chủ khi check-in. | MSG-17-04 |
| V-10 | Đủ thời gian trước hạn chót (máy chủ) | Còn ít nhất 2 phút tới 23:59:59 ngày cuối tuần chơi (BR-13). | APP-21 MSG-21-12 |
| V-11 | Premium với nhiệm vụ bí mật (máy chủ) | Người check-in có Premium còn hiệu lực (BR-14). | APP-21 MSG-21-13 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-17-01 | Lỗi | Khung trạng thái + nút |  | Cần vị trí chính xác để check-in. Bạn bật trong Cài đặt nhé. | Mở Cài đặt |
| MSG-17-02 | Thông báo | Khung trạng thái |  | Tín hiệu vị trí đang yếu. Ra chỗ thoáng hơn một chút nhé. |  |
| MSG-17-03 | Lỗi | Khung trạng thái + nút |  | Hệ thống đang bận, chưa check-in được. Bạn thử lại nhé. | Thử lại |
| MSG-17-04 | Lỗi | Khung trạng thái + nút (kèm banner MSG-47-01) |  | Check-in cần có mạng. Bạn kết nối Wi-Fi hoặc dữ liệu di động rồi check-in lại nhé. | Thử lại |
| MSG-17-05 | (đã bỏ) |  |  | Khung chờ nhóm xác nhận có mặt đã bỏ cùng màn hình Xác nhận có mặt. |  |
| MSG-17-06 | (đã bỏ) |  |  | Toast nhắc thành viên xác nhận đã bỏ cùng màn hình Xác nhận có mặt. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Ngày cuối tuần chơi, 23:58:30 (giờ máy chủ), nhóm đủ 2 người, đứng trong bán kính | Bấm “Check-in” | Máy chủ từ chối, mở APP-21 MSG-21-12; không bắt đầu đồng hồ |
| AT-02 | Nhiệm vụ bí mật, tài khoản không có Premium (mở từ link) | Bấm “Check-in” | Máy chủ từ chối, mở APP-21 MSG-21-13 |
| AT-03 | Nhiệm vụ một điểm, nhóm đủ 2 người, đứng trong bán kính, sai số không quá 50 m | Bấm “Check-in” | Máy chủ lưu 1 lượt với đúng 1 điểm vị trí, hạn gửi ảnh sau 2 phút; app chuyển thẳng sang APP-18 với đồng hồ 2 phút (AC-01, BR-04, BR-06) |
| AT-04 | Nhiệm vụ một điểm bán kính 100 m, đang đứng cách khoảng 230 m | Mở APP-17, rồi đi vào trong bán kính | Lúc đầu hiện khoảng cách và “Lại gần trong 100 m để check-in.”, nút “Check-in” khóa, có “Chỉ đường” mở ứng dụng bản đồ; vào trong thì nút bấm được, “Chỉ đường” ẩn (A1, AC-02) |
| AT-05 | Vị trí gửi lên nằm ngoài bán kính riêng của nhiệm vụ (admin đặt ở ADM-04, không đặt thì theo mặc định) | Gọi check-in | Máy chủ từ chối MSG-21-01 kèm khoảng cách và bán kính, không lưu lượt; app mở APP-21 (BR-01, V-03) |
| AT-06 | Nhiệm vụ tự do ở Hà Nội | Check-in ở trong, rồi ở ngoài thành phố | Trong thành phố: check-in được ở bất kỳ đâu. Ngoài: nút khóa, không có “Chỉ đường”; máy chủ trả MSG-21-01 (A2, BR-02) |
| AT-07 | Chưa cho quyền vị trí, hoặc chỉ cho vị trí gần đúng | Mở APP-17; bấm “Mở Cài đặt”, bật vị trí chính xác rồi quay lại app | Hiện MSG-17-01, app không đọc vị trí; quay lại thì app tự đọc lại quyền và bắt đầu lấy vị trí (E1, V-01, AC-04) |
| AT-08 | Sai số vị trí 80 m | Chờ quá 20 giây; sau đó sai số còn 12 m | Trước 20 giây hiện “Đang xác định vị trí…”, sau đó hiện MSG-17-02, nút khóa; đủ chính xác thì nút bấm được (A4, E2, V-02) |
| AT-09 | Sai số không quá 50 m nhưng vượt mức admin đã hạ ở ADM-22 | Bấm “Check-in” | Máy chủ từ chối MSG-17-02, không lưu lượt; app hiện MSG-17-02 kèm “Thử lại” (BR-03, V-02) |
| AT-10 | Android phát hiện vị trí giả lập | Bấm “Check-in” | Máy chủ từ chối MSG-21-03, không lưu lượt; app mở APP-21 (BR-05, V-04) |
| AT-11 | Mất mạng | Bấm “Check-in”; có mạng lại rồi bấm “Thử lại” | Hiện MSG-17-04 kèm banner MSG-47-01, không sang APP-18; “Thử lại” gửi check-in mới và sang APP-18 (E4, BR-07, V-09, AC-08) |
| AT-12 | Máy chủ trả lỗi hệ thống | Bấm “Check-in”; bấm “Thử lại” | Hiện MSG-17-03 kèm “Thử lại”, không có banner mất mạng; “Thử lại” gửi check-in mới (E5, AC-08) |
| AT-13 | Thành viên khác trong nhóm đã hoàn thành nhiệm vụ này | Bấm “Check-in” | Máy chủ từ chối MSG-21-06 kèm tên người gửi và giờ, không lưu lượt; app mở APP-21 (BR-08, V-06) |
| AT-14 | Người dùng không còn trong nhóm; hoặc nhóm chỉ còn 1 người | Bấm “Check-in” | Máy chủ từ chối MSG-21-07; hoặc MSG-21-10. Không lưu lượt; app mở APP-21 (V-07, V-08) |
| AT-15 | Tuần của nhiệm vụ đã đóng | Bấm “Check-in” | Máy chủ từ chối MSG-21-05, không lưu lượt; app mở APP-21 (V-05) |
| AT-16 | Còn đúng 2 phút, rồi còn 1 phút 59 giây tới hết tuần chơi | Bấm “Check-in” | Đúng 2 phút: check-in được, hạn gửi ảnh là lúc hết tuần. Còn 1 phút 59 giây: MSG-21-12 (BR-13, V-10) |
| AT-17 | APP-17 đang mở và đang lấy vị trí | Bấm Back | Về màn hình trước, app dừng lấy vị trí ngay (BR-04, AC-05) |
| AT-18 | Lượt check-in trước đã quá 2 phút, chưa gửi ảnh | Check-in lại nhiều lần | Lần nào hợp lệ cũng được lượt mới với hạn 2 phút mới, không giới hạn số lần (BR-06) |
| AT-19 | Người dùng có nhóm ở thành phố của nhiệm vụ | Mở APP-17, ở mọi trạng thái (thiếu quyền, đang xác định, đã tới nơi, lỗi) | Luôn hiện “Làm cho nhóm {tên nhóm}” (STT 4) |
| AT-20 | Nhiệm vụ một điểm; nhiệm vụ tự do | Mở APP-17 | Luôn hiện độ khó, tên nhiệm vụ và địa điểm; nhiệm vụ tự do hiện “Bất kỳ đâu ở {thành phố}” (STT 1) |
| AT-21 | Nhiệm vụ một điểm, đang đứng cách khoảng 5 km | Mở APP-17, rồi lại gần | Bản đồ tự căn thấy cả vùng check-in và chấm vị trí, có vòng sai số; lại gần thì phóng to theo, nhích vài mét thì khung nhìn đứng yên; có dòng “© OpenStreetMap” (STT 2, 3) |
| AT-22 | Cỡ chữ hệ thống lớn (gấp đôi), màn hình nhỏ | Mở APP-17 | Không tràn khung; phần thông tin cuộn được, nút luôn thấy và bấm được (STT 5, 6, 7) |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Đọc trên máy | Vị trí, độ chính xác (chỉ khi màn hình đang mở). |
| Gửi máy chủ | 1 điểm vị trí, độ chính xác, thời điểm, mã nhiệm vụ, mã nhóm, cờ giả lập vị trí (Android). |
| Máy chủ | Tọa độ, bán kính hoặc thành phố của nhiệm vụ; trạng thái nhóm; số thành viên; thời điểm bắt đầu lượt (để tính 2 phút). |

## 12. Yêu cầu phi chức năng riêng

- Có vị trí đủ chính xác trong 10 giây ở nơi thoáng.
- Dừng lấy vị trí ngay khi rời màn hình (kiểm tra bằng công cụ của hệ điều hành).
- Từ lúc bấm Check-in tới lúc mở camera ở APP-18 không quá 2 giây với mạng 4G bình thường.

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| checkin_view | Mở APP-17 | Loại nhiệm vụ |
| checkin_submit | Bấm Check-in | Khoảng cách (m), sai số (m), kết quả |
| checkin_blocked | Không check-in được | Lý do |

## 14. Màn hình liên quan

- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)
- APP-21 – Không hoàn thành được (file `APP-21.md`)
- APP-18 – Chụp ảnh kép (file `APP-18.md`)
- APP-06 – Xin quyền truy cập (file `APP-06.md`)
- ADM-04 – Tạo / sửa nhiệm vụ (file `ADM-04.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)

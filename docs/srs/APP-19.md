# APP-19 – Xem lại ảnh và gửi

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Làm nhiệm vụ
- **Màn hình làm gì:** Xem lại ảnh kép và gửi để hoàn thành.
- **Thành phần chính:** Ảnh kép lớn, đồng hồ còn lại, nút Chụp lại, nút Gửi và hoàn thành.
- **Ghi chú từ danh sách màn hình:** Giờ máy chủ lúc bắt đầu nhận ảnh, gia hạn 10 giây. Thành viên nhận tem = danh sách chụp lại lúc máy chủ ghi nhận; mỗi người 1 tem cho mỗi mã nhiệm vụ. App gửi kèm số khuôn mặt đếm được; MVP chưa đếm lại ở máy chủ (QĐ-68). Bắt buộc có mạng.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-008, GT-009, GT-010, GT-011, GT-012, GT-039, GT-040, GT-041, GT-075, GT-078; QĐ-68) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, BR-11, V-01, V-02, V-03, V-04, V-05, V-06, V-07, V-08.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-02, BR-05, BR-08, BR-09, V-06, V-07, V-08.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-19 |
| Tên màn hình | Xem lại ảnh và gửi |
| Phân hệ | Làm nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người vừa chụp ảnh kép |
| Màn hình trước | APP-18 (chụp xong tự chuyển sang) |
| Màn hình tiếp theo | APP-20 Hoàn thành; APP-18 (Chụp lại); APP-21 khi không hoàn thành được |
| Màn hình liên quan | APP-20 Hoàn thành nhiệm vụ, APP-22 Hộ chiếu của tôi |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-19 cho người chụp xem lại ảnh kép của cả nhóm và gửi để hoàn thành nhiệm vụ. Không còn bước kiểm tra người có mặt: ảnh kép đã qua kiểm tra đủ số khuôn mặt tối thiểu ở APP-18 và được gửi lên trong hạn 2 phút là nhiệm vụ hoàn thành cho toàn bộ thành viên hiện tại của nhóm (tối đa 10 người).

Luồng làm nhiệm vụ: APP-09 (Làm nhiệm vụ) → APP-17 Check-in → APP-18 Chụp ảnh kép → APP-19 Xem lại ảnh và gửi → APP-20 Hoàn thành, hoặc APP-21 khi không hoàn thành được.

**Điều kiện trước**

- Đã có ảnh kép qua kiểm tra đủ số khuôn mặt tối thiểu (BR-07 của APP-18), lượt làm nhiệm vụ còn trong 2 phút.

**Sự kiện kích hoạt**

- Chụp xong ảnh camera trước ở APP-18.

**Kết quả sau khi hoàn thành**

- Nhiệm vụ được ghi là hoàn thành cho nhóm; điểm, tem, voucher được cộng cho cả nhóm; người dùng ở APP-20.

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị ảnh kép lớn (ảnh camera trước nằm nhỏ ở góc) kèm đồng hồ thời gian còn lại.
2. Bên dưới ảnh: dòng xác nhận AI đã kiểm tra số khuôn mặt (BR-07 của APP-18). Không hiện dòng “Cả nhóm x người”, avatar hay tên thành viên.
3. Người dùng bấm “Gửi và hoàn thành”: nút hiện vòng xoay, app tải ảnh lên máy chủ và hiện toast MSG-19-02.
4. Máy chủ kiểm tra (V-01 tới V-04, V-07, V-08; không hợp lệ → APP-21 với MSG-21-04, 05, 06, 07, 10, 13) và ghi nhận hoàn thành cho danh sách thành viên chụp lại lúc ghi nhận (BR-02) theo BR-03.
5. App mở APP-20. Máy chủ gửi thông báo đẩy MSG-19-01 cho mọi thành viên của nhóm.

### Luồng thay thế – A1. Chụp lại

1. Bấm “Chụp lại”: bỏ ảnh vừa chụp, quay về camera sau ở APP-18. Đồng hồ 2 phút vẫn chạy tiếp, không reset.

### Luồng ngoại lệ – E1. Hết giờ trước khi gửi

1. Mở APP-21 lý do “hết 2 phút” (MSG-21-04). Thời điểm tính là lúc máy chủ bắt đầu nhận ảnh, có 10 giây gia hạn (BR-05).

### Luồng ngoại lệ – E2. Nhóm đã hoàn thành trước

1. APP-21 lý do “nhóm đã hoàn thành” (MSG-21-06).

### Luồng ngoại lệ – E5. Người gửi không còn trong nhóm

1. Người gửi đã rời nhóm hoặc bị xóa khỏi nhóm trong lúc làm nhiệm vụ (V-07): APP-21 MSG-21-07, lượt không được ghi nhận.

### Luồng ngoại lệ – E6. Nhiệm vụ bí mật nhưng Premium không còn hiệu lực lúc check-in

1. Trường hợp hiếm (gói bị hoàn tiền ngay trong lượt): máy chủ đối chiếu trạng thái Premium tại thời điểm check-in (BR-08); không hợp lệ thì APP-21 MSG-21-13.

### Luồng ngoại lệ – E3. Mất mạng khi gửi

1. Lệnh gửi thất bại vì lỗi mạng: hiện banner MSG-19-03 (dùng MSG-47-01) ở đầu màn hình, giữ nguyên ảnh đang xem; app không lưu lượt nộp ngoại tuyến (BR-06).
2. Người dùng kết nối lại và bấm “Thử lại” trong thời gian 2 phút còn lại: app gửi lại. Quá 2 phút: APP-21 (MSG-21-04), làm lại từ check-in. Bấm “Hủy”: lượt làm nhiệm vụ bị bỏ, quay về APP-09.

### Luồng ngoại lệ – E4. Máy chủ lỗi khi gửi

1. App hiện MSG-19-04, giữ nguyên ảnh đang xem, cho bấm “Thử lại” trong thời gian còn lại.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Nhóm cần tối thiểu 2 thành viên để làm nhiệm vụ (tối đa 10). Tinh thần “cùng nhóm bạn đi cùng nhau” (QĐ-20 sửa đổi, GT-008): app không kiểm tra ai có mặt và không yêu cầu ảnh có đủ mọi thành viên; chỉ cần ảnh kép đã qua kiểm tra đủ số khuôn mặt tối thiểu ở APP-18 và gửi trong hạn là nhiệm vụ hoàn thành cho cả nhóm. |
| BR-02 | Không có bước chọn người có mặt. Danh sách người nhận tem được chụp lại (snapshot) đúng lúc máy chủ ghi nhận lượt gửi hợp lệ: ai là thành viên nhóm tại thời điểm đó (tối đa 10 người) thì nhận tem vào Hộ chiếu cá nhân của thành phố đó (APP-22). Người rời / bị xóa trước thời điểm này không nhận; người được duyệt vào nhóm trước thời điểm này thì nhận. Người gửi phải còn là thành viên (V-07). |
| BR-03 | Khi hoàn thành hợp lệ: nhóm nhận điểm xếp hạng theo độ khó (+1, +2, +3); mọi thành viên trong danh sách chụp lại (BR-02) nhận tem vào Hộ chiếu cá nhân, mỗi người tối đa 1 tem cho mỗi mã nhiệm vụ (BR-10); nhiệm vụ tài trợ thì cả nhóm nhận chung 1 voucher, không phải mỗi người một cái (khi đợt voucher còn số lượng); nhiệm vụ bí mật nhận tem hiếm đặt ở cột “Bí mật” riêng của tuần trong Hộ chiếu (BR-04 của APP-22). Chưa hoàn thành hợp lệ thì không có tem, điểm, voucher. |
| BR-04 | Mọi thành viên nhận thông báo “Nhóm vừa hoàn thành {tên nhiệm vụ}!”. |
| BR-05 | Thời điểm hoàn thành theo giờ máy chủ, tính lúc máy chủ bắt đầu nhận ảnh (không dùng giờ điện thoại, QĐ-04). Lượt hợp lệ khi thời điểm này nằm trong thời lượng đồng hồ (BR-03 của APP-18) cộng 10 giây gia hạn cho thời gian tải ảnh, và không quá 23:59:59 ngày cuối tuần chơi + 10 giây (QĐ-50, QĐ-75). |
| BR-06 | Gửi bắt buộc có mạng. Mất mạng lúc bấm Gửi thì lượt chưa được ghi nhận, nhưng app giữ ảnh kép vừa chụp trong bộ nhớ (không lưu xuống máy) để người dùng bấm “Thử lại” trong thời gian còn lại (khớp E3, GT-075). Hết giờ, bấm “Hủy” hoặc tắt app thì ảnh bị bỏ, phải check-in và chụp lại. Hệ thống không lưu lượt nộp ngoại tuyến. |
| BR-07 | (đã bỏ) Đội vận hành kiểm tra ngẫu nhiên và hủy lượt hoàn thành. Việc hủy lượt hoàn thành (nếu có) thuộc Web admin, chưa khóa phạm vi (X-14); người dùng nhận thông báo hệ thống “Lượt hoàn thành bị hủy” (APP-39). |
| BR-08 | Nhiệm vụ bí mật (QĐ-51): máy chủ chỉ ghi nhận khi người check-in có Premium còn hiệu lực tại thời điểm check-in (BR-14 của APP-17); Premium hết hạn giữa lượt (sau check-in) vẫn hoàn thành. Không đạt thì APP-21 MSG-21-13. |
| BR-09 | Ở MVP (QĐ-68): app gửi kèm số khuôn mặt đã đếm trên máy (BR-07 của APP-18); máy chủ lưu con số này cùng ảnh để đối chiếu khi có báo cáo, không đếm lại và không tự gắn cờ. Ảnh gian lận được xử lý qua báo cáo của người chơi (APP-43) ở ADM-15; admin có thể hủy lượt hoàn thành (người dùng nhận thông báo “Lượt hoàn thành bị hủy”). Phát triển sau: máy chủ đếm lại khuôn mặt trên ảnh nhận được; dưới 2 khuôn mặt hoặc ảnh có dấu hiệu chụp lại màn hình / ảnh in thì lượt vẫn được ghi nhận nhưng ảnh được đánh dấu “nghi ngờ” và đưa vào ADM-15 (QĐ-49). App gửi 1 ảnh đã ghép sẵn, nén còn tối đa 1080 px bề ngang. |
| BR-10 | Tem cá nhân tính theo mã nhiệm vụ (QĐ-52): mỗi người nhận tối đa 1 tem cho mỗi mã nhiệm vụ trong mùa, kể cả khi đổi sang nhóm khác cùng thành phố và nhóm mới làm lại nhiệm vụ đó (nhóm mới vẫn nhận điểm, người đã có tem không nhận tem thứ 2). Đổi nhóm trong cùng thành phố bị giới hạn 1 lần mỗi tuần (BR của APP-14). |
| BR-11 | Phạm vi MVP (QĐ-65): các kiểm tra Premium với nhiệm vụ bí mật (MSG-21-13) chưa dùng vì nhiệm vụ bí mật phát triển sau cùng Premium. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-19.jpg" width="250" alt="APP-19 – Xem lại ảnh, đã kiểm tra khuôn mặt">

_Xem lại ảnh, đã kiểm tra khuôn mặt_

### 5.1 Trạng thái: Xem lại ảnh và gửi (không hiện avatar thành viên) (`who`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Gửi ảnh của nhóm</div></div><div style="position:absolute;left:24px;top:112px;width:327px;height:400px;border-radius:24px;overflow:hidden"><svg width="327" height="400" viewBox="0 0 375 400" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="400" fill="#C9ECFF"/><path d="M0 180h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v400H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="248" width="375" height="152" fill="#DDF7EC"/><g transform="translate(24 -22) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:12px;top:12px;width:92px;height:120px;border-radius:16px;overflow:hidden;box-shadow:0 0 0 3px #fff"><svg width="92" height="120" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div><span style="position:absolute;right:12px;top:12px;height:30px;padding:0 10px;border-radius:15px;background:rgba(0,0,0,.45);color:#fff;font-size:13px;font-weight:900;display:flex;align-items:center">Còn 1:05</span></div><div style="position:absolute;left:24px;right:24px;top:528px;display:flex;gap:6px;align-items:center;font-size:13.5px;font-weight:800;color:#109A70"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#109A70" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>AI đã kiểm tra: ảnh có 3 khuôn mặt (đủ tối thiểu 2)</div><div style="position:absolute;left:24px;top:724px;width:327px;display:flex;gap:10px"><div class="btn-s" style="flex:1">Chụp lại</div><div class="btn-p" style="flex:1.6">Gửi và hoàn thành</div></div><div class="hi"></div><span class="pin" style="left:8px;top:122px">1</span><span class="pin" style="left:8px;top:736px">3</span><span class="pin" style="left:340px;top:736px">4</span></div>
```

### 5.2 Trạng thái: Đang gửi (`who-one`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Gửi ảnh của nhóm</div></div><div style="position:absolute;left:24px;top:112px;width:327px;height:400px;border-radius:24px;overflow:hidden"><svg width="327" height="400" viewBox="0 0 375 400" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="400" fill="#C9ECFF"/><path d="M0 180h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v400H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="248" width="375" height="152" fill="#DDF7EC"/><g transform="translate(24 -22) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:12px;top:12px;width:92px;height:120px;border-radius:16px;overflow:hidden;box-shadow:0 0 0 3px #fff"><svg width="92" height="120" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div><span style="position:absolute;right:12px;top:12px;height:30px;padding:0 10px;border-radius:15px;background:rgba(0,0,0,.45);color:#fff;font-size:13px;font-weight:900;display:flex;align-items:center">Còn 1:05</span></div><div style="position:absolute;left:24px;right:24px;top:528px;display:flex;gap:6px;align-items:center;font-size:13.5px;font-weight:800;color:#109A70"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#109A70" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>AI đã kiểm tra: ảnh có 3 khuôn mặt (đủ tối thiểu 2)</div><div style="position:absolute;left:24px;top:724px;width:327px;display:flex;gap:10px"><div class="btn-s" style="flex:1">Chụp lại</div><div class="btn-p" style="flex:1.6"><span class="spin-w"></span></div></div><div class="hi"></div></div>
```

## 6. Mô tả thành phần

> APP-19 không có ô nhập liệu và không có ô tích chọn.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Ảnh kép | Ảnh | Có | Không | Ảnh camera sau lớn, ảnh camera trước nhỏ ở góc; nhãn “Còn m:ss” | Đồng hồ là thời gian còn lại của 2 phút. |
| 2 | (đã bỏ) Thành viên của nhóm |  |  |  |  | Đã bỏ dòng “Cả nhóm x người”, dãy avatar và tên thành viên dưới ảnh kép (QĐ-38). |
| 3 | Nút “Chụp lại” | Nút phụ | Có | Không | “Chụp lại” | Theo A1. |
| 4 | Nút “Gửi và hoàn thành” | Nút chính | Có | Không | “Gửi và hoàn thành” | Lúc đang gửi hiện vòng xoay, khóa bấm lặp. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Gửi và hoàn thành” | Còn thời gian | Gửi, mở APP-20 hoặc APP-21. |
| AC-02 | Bấm “Chụp lại” | Còn thời gian | Về camera sau ở APP-18. |
| AC-03 | Quay lại / Back | Bất kỳ | Giống “Chụp lại”. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Còn thời gian | Trong thời lượng đồng hồ từ check-in, cộng 10 giây gia hạn (BR-05). | APP-21 MSG-21-04 |
| V-02 | Còn hạn nhiệm vụ |  | APP-21 MSG-21-05 |
| V-03 | Nhóm chưa hoàn thành |  | APP-21 MSG-21-06 |
| V-04 | Nhóm có từ 2 người |  | APP-21 MSG-21-10 |
| V-05 | Ảnh đủ khuôn mặt | Ảnh kép đã qua kiểm tra đủ số khuôn mặt tối thiểu ở APP-18. | Không cho vào APP-19 (MSG-18-04) |
| V-06 | Kết nối mạng | Gọi được máy chủ khi gửi. | MSG-19-03 |
| V-07 | Người gửi vẫn là thành viên (máy chủ) | Người gửi còn trong nhóm lúc máy chủ ghi nhận (BR-02). | APP-21 MSG-21-07 |
| V-08 | Premium với nhiệm vụ bí mật (máy chủ) | Theo BR-08. | APP-21 MSG-21-13 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-19-01 | Thông báo | Thông báo đẩy cho mọi thành viên |  | {Tên nhóm} vừa hoàn thành “{tên nhiệm vụ}”! +{điểm} điểm. |  |
| MSG-19-02 | Thông báo | Toast trên APP-19 |  | Đang gửi ảnh… |  |
| MSG-19-03 | Lỗi | Banner đầu màn hình — dùng MSG-47-01 của APP-47 (không khóa app) | Mất kết nối mạng | Chưa gửi được ảnh vì không có mạng. Bạn kết nối lại rồi thử gửi trong thời gian còn lại nhé. Nếu hủy hoặc hết 2 phút thì phải check-in và chụp lại từ đầu. | Hủy, Thử lại |
| MSG-19-04 | Lỗi | Popup | Có lỗi xảy ra | Hệ thống đang bận nên chưa gửi được ảnh. Bạn thử lại sau ít giây nhé. | Hủy, Thử lại |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Hai thành viên A, B của cùng nhóm đều đang trong lượt hợp lệ của cùng nhiệm vụ | A và B bấm “Gửi và hoàn thành” gần như cùng lúc | Máy chủ ghi nhận đúng 1 lượt (lượt bắt đầu được nhận trước); nhóm nhận điểm 1 lần, mỗi thành viên 1 tem, nhóm nhận đúng 1 voucher (nhiệm vụ tài trợ); người còn lại thấy APP-21 MSG-21-06 |
| AT-02 | Đồng hồ còn 0:01, ảnh tải mất 8 giây | Bấm gửi | Máy chủ bắt đầu nhận ảnh trong thời lượng + 10 giây gia hạn nên lượt hợp lệ, mở APP-20 |
| AT-03 | Đồng hồ đã về 0 được 15 giây | Bấm “Thử lại” sau khi có mạng | Quá 10 giây gia hạn, mở APP-21 MSG-21-04 |
| AT-04 | Nhóm 5 người; C bị xóa khỏi nhóm lúc 1:30, D được duyệt vào lúc 1:40 của lượt | Máy chủ ghi nhận lượt gửi lúc 1:50 | Tem cho 4 người theo danh sách chụp lại lúc 1:50: có D, không có C (BR-02) |
| AT-05 | E đã có tem nhiệm vụ X với nhóm A, rồi đổi sang nhóm B cùng thành phố | Nhóm B hoàn thành nhiệm vụ X | Nhóm B nhận điểm; E không nhận tem X thứ 2 (BR-10) |
| AT-06 | Người gửi vừa bị xóa khỏi nhóm trong lúc chụp | Bấm gửi | APP-21 MSG-21-07, lượt không được ghi nhận |
| AT-07 | Nhiệm vụ bí mật, người check-in có Premium lúc check-in; gói hết hạn sau đó 30 giây | Gửi ảnh trong hạn | Lượt hoàn thành hợp lệ (BR-08) |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Gửi máy chủ | Ảnh kép, mã lượt làm nhiệm vụ. Thời điểm bấm gửi trên máy chỉ để thống kê, không dùng để xét hạn. |
| Máy chủ ghi nhận | Thời điểm bắt đầu nhận ảnh (giờ máy chủ, BR-05), danh sách thành viên chụp lại (BR-02), hoàn thành của nhóm, điểm nhóm, tem vào hộ chiếu cá nhân (theo mã nhiệm vụ, BR-10), voucher của nhóm, số khuôn mặt app đếm được (BR-09; MVP chưa có cờ “nghi ngờ” tự động, QĐ-68). |

## 12. Yêu cầu phi chức năng riêng

- Gửi và nhận kết quả trong 5 giây với mạng 4G bình thường.

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| photo_submit | Bấm gửi | Số thành viên, thời gian còn lại (giây) |
| photo_retake | Bấm chụp lại |  |

## 14. Màn hình liên quan

- APP-18 – Chụp ảnh kép (file `APP-18.md`)
- APP-20 – Hoàn thành nhiệm vụ (file `APP-20.md`)
- APP-21 – Không hoàn thành được (file `APP-21.md`)
- APP-22 – Hộ chiếu của tôi (file `APP-22.md`)

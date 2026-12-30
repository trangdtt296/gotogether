# APP-18 – Chụp ảnh kép

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Làm nhiệm vụ
- **Màn hình làm gì:** Tạo bằng chứng bằng ảnh camera sau và camera trước.
- **Thành phần chính:** Đồng hồ đếm ngược 2 phút, khung camera sau rồi camera trước, nút chụp, nút flash.
- **Ghi chú từ danh sách màn hình:** Chỉ chụp trực tiếp. AI trên máy đếm khuôn mặt trong ảnh kép, phải có đủ số khuôn mặt tối thiểu (tham số ADM-22, mặc định 2) mới cho gửi (MSG-18-04).
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-009, GT-010, GT-076; QĐ-68) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, V-01, V-02, V-03.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-03, BR-07, BR-08.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-18 |
| Tên màn hình | Chụp ảnh kép |
| Phân hệ | Làm nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người vừa check-in ở APP-17 |
| Màn hình trước | APP-17 |
| Màn hình tiếp theo | APP-19 Xem lại ảnh và gửi; APP-21 khi hết 2 phút |
| Màn hình liên quan | APP-06 (quyền camera) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-18 chụp ảnh kép làm bằng chứng: một ảnh camera sau (cả nhóm, khung cảnh) và một ảnh camera trước (người chụp), giống kiểu BeReal. Chỉ chụp trực tiếp, không chọn ảnh có sẵn.

Một người chụp cho cả nhóm: camera sau chụp mọi người, camera trước chụp người chụp. Ảnh phải thấy rõ đủ số khuôn mặt tối thiểu (BR-07) thì mới gửi được.

Luồng làm nhiệm vụ: APP-09 (Làm nhiệm vụ) → APP-17 Check-in → APP-18 Chụp ảnh kép → APP-19 Xem lại ảnh và gửi → APP-20 Hoàn thành, hoặc APP-21 khi không hoàn thành được.

**Điều kiện trước**

- Check-in hợp lệ ở APP-17 (chuyển thẳng sang, không có bước chờ xác nhận có mặt), lượt làm nhiệm vụ còn trong 2 phút.

**Sự kiện kích hoạt**

- Check-in thành công ở APP-17.

**Kết quả sau khi hoàn thành**

- Có 1 ảnh kép đã qua kiểm tra đủ số khuôn mặt tối thiểu; người dùng ở APP-19.

## 3. Luồng xử lý

### Luồng chính

1. App kiểm tra quyền camera (V-01), mở camera sau, đồng hồ đếm ngược hiển thị thời gian còn lại của 2 phút.
2. Người dùng canh cả nhóm và bấm nút chụp.
3. App chụp ảnh camera sau, rồi tự chuyển sang camera trước với đếm ngược 3 giây, chụp ảnh camera trước.
4. App ghép thành ảnh kép (ảnh camera trước nằm nhỏ ở góc).
5. AI trên thiết bị đếm số khuôn mặt trong cả 2 khung hình (BR-07): đủ số khuôn mặt tối thiểu thì chuyển sang APP-19 để xem lại và gửi; chưa đủ thì hiện MSG-18-04, người dùng chụp lại trong thời gian còn lại (V-03).

### Luồng thay thế – A1. Chụp lại

1. Ở APP-19, bấm “Chụp lại”: bỏ ảnh vừa chụp, quay về bước 2. Đồng hồ vẫn chạy tiếp, không reset.

### Luồng thay thế – A2. Bật đèn flash

1. Bấm biểu tượng tia sét để bật / tắt flash cho camera sau.

### Luồng thay thế – A3. Thoát

1. Bấm “×”: hiện MSG-18-02 xác nhận; đồng ý thì hủy lượt làm nhiệm vụ, về APP-09.

### Luồng ngoại lệ – E1. Chưa có quyền camera

1. Lần đầu: hộp thoại xin quyền. Bị từ chối: MSG-18-01 với nút “Mở Cài đặt”.

### Luồng ngoại lệ – E2. Hết 2 phút

1. Đồng hồ còn 30 giây thì đổi màu cảnh báo. Về 0: đóng camera, mở APP-21 lý do “hết 2 phút” (MSG-21-04).

### Luồng ngoại lệ – E3. App xuống nền

1. Đồng hồ vẫn tính theo thời gian thực. Mở lại sau khi hết 2 phút: APP-21 (MSG-21-04).

### Luồng ngoại lệ – E5. Ảnh chưa đủ khuôn mặt

1. AI trên máy đếm được ít hơn số khuôn mặt tối thiểu trong ảnh kép: hiện popup MSG-18-04, không chuyển sang APP-19.
2. Bấm “Chụp lại”: quay về camera sau, đồng hồ 2 phút vẫn chạy tiếp (BR-03, BR-04).

### Luồng ngoại lệ – E4. Camera lỗi

1. Không mở được camera: MSG-18-03, nút “Thử lại”.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Chỉ chụp trực tiếp bằng camera trong app; không có nút chọn ảnh từ thư viện; không có bộ lọc, chỉnh sửa. |
| BR-02 | Thứ tự cố định: camera sau trước, camera trước sau. Camera trước tự chụp sau 3 giây đếm ngược. |
| BR-03 | Đồng hồ tính từ lúc check-in hợp lệ (BR-06 của APP-17, app chuyển thẳng sang APP-18), dùng chung cho APP-18 và APP-19. Thời lượng = min(2 phút, thời gian còn tới hạn chót 23:59:59 ngày cuối tuần chơi theo giờ máy chủ) (QĐ-50); app lấy mốc hết giờ từ máy chủ, không tính theo giờ điện thoại. Còn 30 giây thì hiện cảnh báo. |
| BR-04 | Chụp lại không giới hạn số lần trong 2 phút. |
| BR-05 | Ảnh được nén trước khi tải lên; mọi thành viên tải về thoải mái ở APP-23 (từng ảnh) và APP-24 (cả mùa). |
| BR-06 | Ảnh kép gắn với lượt làm nhiệm vụ, thời điểm chụp; ảnh không được lưu vào thư viện ảnh của điện thoại trừ khi người dùng tải về sau. |
| BR-07 | Ảnh kép phải ghi nhận tối thiểu {số} khuôn mặt (tham số ADM-22, mặc định 2; app nhận lúc check-in và giữ cho cả lượt, admin đổi giữa chừng không ảnh hưởng) tính chung cả khung hình sau và khung hình trước. Chống gian lận đi một mình: app chạy AI nhận diện khuôn mặt ngay trên máy sau khi ghép ảnh; không đủ thì không cho sang bước gửi và hiện MSG-18-04, người dùng chụp lại trong thời gian còn lại. App chỉ đếm số khuôn mặt, không nhận dạng danh tính và không lưu dữ liệu sinh trắc học (NFR-06). App gửi kèm số khuôn mặt đếm được khi gửi ảnh ở APP-19. Ở MVP máy chủ chưa đếm lại (QĐ-68). |
| BR-08 | Rủi ro đã chấp nhận cho MVP (QĐ-49): AI chỉ đếm khuôn mặt, chưa phân biệt mặt thật với ảnh in hoặc mặt trên màn hình, và không kiểm tra khuôn mặt có phải thành viên nhóm. Biện pháp giảm thiểu ở MVP: người chơi báo cáo ảnh gian lận ở APP-43 (danh mục “Khác”), admin xem ảnh ở ADM-15 và hủy được lượt hoàn thành gian lận. Máy chủ tự đếm lại khuôn mặt và gắn cờ nghi ngờ là phát triển sau (QĐ-68). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: Chụp bằng camera sau (`cam`)

```html
<div class="screen" style="background:#0E1220"><div class="sb" style="color:#fff"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;top:0;width:375px;height:640px;overflow:hidden;border-radius:0 0 28px 28px"><svg width="375" height="640" viewBox="0 0 375 640" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="640" fill="#C9ECFF"/><path d="M0 288h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v640H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="396.8" width="375" height="243.2" fill="#DDF7EC"/><g transform="translate(24 126.80000000000001) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg></div><div style="position:absolute;left:16px;right:16px;top:56px;display:flex;justify-content:space-between;align-items:center;z-index:3"><span style="width:44px;height:44px;border-radius:50%;background:rgba(0,0,0,.35);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></span><span style="height:38px;padding:0 14px;border-radius:19px;background:rgba(0,0,0,.45);color:#fff;font-size:16px;font-weight:900;display:flex;gap:6px;align-items:center"><svg width="16" height="16" viewBox="0 0 20 20"><circle cx="10" cy="11" r="7.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M10 7v4l2.5 1.5M8 2.5h4" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round"/></svg>1:42</span><span style="width:44px;height:44px;border-radius:50%;background:rgba(0,0,0,.35);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="#fff"><path d="M13 2L5 13h6l-1 9 8-11h-6z"/></svg></span></div><div style="position:absolute;left:0;right:0;top:560px;text-align:center"><span style="padding:8px 14px;border-radius:16px;background:rgba(0,0,0,.45);color:#fff;font-size:14px;font-weight:800">Chụp cả nhóm bằng camera sau</span></div><div style="position:absolute;left:0;right:0;top:664px;display:flex;justify-content:center"><div style="width:84px;height:84px;border-radius:50%;box-shadow:inset 0 0 0 5px #fff;display:grid;place-items:center"><div style="width:66px;height:66px;border-radius:50%;background:#fff"></div></div></div><div class="hi" style="background:#fff"></div><span class="pin" style="left:66px;top:50px">1</span><span class="pin" style="left:200px;top:50px">2</span><span class="pin" style="left:330px;top:104px">3</span><span class="pin" style="left:8px;top:300px">4</span><span class="pin" style="left:150px;top:664px">5</span></div>
```

### 5.2 Trạng thái: Tự chuyển sang camera trước (`cam-front`)

```html
<div class="screen" style="background:#0E1220"><div class="sb" style="color:#fff"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;top:0;width:375px;height:640px;overflow:hidden;border-radius:0 0 28px 28px"><div style="position:absolute;inset:0"><svg width="375" height="640" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div></div><div style="position:absolute;left:16px;right:16px;top:56px;display:flex;justify-content:space-between;align-items:center;z-index:3"><span style="width:44px;height:44px;border-radius:50%;background:rgba(0,0,0,.35);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></span><span style="height:38px;padding:0 14px;border-radius:19px;background:rgba(0,0,0,.45);color:#fff;font-size:16px;font-weight:900;display:flex;gap:6px;align-items:center"><svg width="16" height="16" viewBox="0 0 20 20"><circle cx="10" cy="11" r="7.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M10 7v4l2.5 1.5M8 2.5h4" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round"/></svg>1:42</span><span style="width:44px;height:44px;border-radius:50%;background:rgba(0,0,0,.35);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="#fff"><path d="M13 2L5 13h6l-1 9 8-11h-6z"/></svg></span></div><div style="position:absolute;left:0;right:0;top:260px;text-align:center;color:#fff"><div style="font-size:20px;font-weight:900;text-shadow:0 2px 8px rgba(0,0,0,.4)">Giờ tới camera trước!</div><div style="font-size:84px;font-weight:900;line-height:1.1;text-shadow:0 4px 16px rgba(0,0,0,.4)">2</div></div><div style="position:absolute;left:16px;top:116px;width:96px;height:126px;border-radius:16px;overflow:hidden;box-shadow:0 0 0 3px #fff"><svg width="96" height="126" viewBox="0 0 375 126" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="126" fill="#C9ECFF"/><path d="M0 56.7h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v126H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="78.12" width="375" height="47.88" fill="#DDF7EC"/><g transform="translate(24 -191.88) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg></div><div style="position:absolute;left:0;right:0;top:664px;display:flex;justify-content:center"><div style="width:84px;height:84px;border-radius:50%;box-shadow:inset 0 0 0 5px #fff;display:grid;place-items:center"><div style="width:66px;height:66px;border-radius:50%;background:rgba(255,255,255,.35)"></div></div></div><div class="hi" style="background:#fff"></div><span class="pin" style="left:120px;top:130px">6</span><span class="pin" style="left:260px;top:300px">7</span></div>
```

### 5.3 Trạng thái: MSG-18-04 Ảnh chưa đủ khuôn mặt (`cam-faces`)

```html
<div class="screen" style="background:#0E1220"><div class="sb" style="color:#fff"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;right:16px;top:60px;text-align:center;color:#fff;font-size:17px;font-weight:900">Xem lại ảnh kép</div><div style="position:absolute;left:16px;top:100px;width:343px;height:470px;border-radius:26px;overflow:hidden"><svg width="375" height="470" viewBox="0 0 375 470" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="470" fill="#C9ECFF"/><path d="M0 211.5h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v470H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="291.4" width="375" height="178.6" fill="#DDF7EC"/><g transform="translate(24 21.399999999999977) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:14px;top:14px;width:104px;height:136px;border-radius:18px;overflow:hidden;box-shadow:0 0 0 3px #fff"><svg width="104" height="136" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div></div><div style="position:absolute;left:16px;right:16px;top:584px;text-align:center;color:#C9CDD8;font-size:13.5px;font-weight:700">AI trên máy đếm được 1 khuôn mặt.</div><div style="position:absolute;left:24px;top:640px;width:327px;display:flex;gap:10px"><div class="btn-s" style="flex:1;box-shadow:inset 0 0 0 2px #fff;color:#fff">Chụp lại</div><div class="btn-p" style="flex:1.4">Dùng ảnh này</div></div><div class="hi" style="background:#fff"></div><div style="position:absolute;inset:0;background:rgba(31,42,68,.55)"></div><div class="dlg"><div class="dlg-ic"><svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="#E0402F" stroke-width="2.2" stroke-linecap="round"><circle cx="9" cy="9" r="3.5"/><path d="M3 20c.8-3.2 3.2-5 6-5s5.2 1.8 6 5"/><path d="M16 8h5M18.5 5.5v5"/></svg></div><div class="dlg-t">Chưa thấy đủ 2 người trong ảnh</div><div class="dlg-b">Ảnh kép cần có ít nhất 2 khuôn mặt. Bạn chụp lại sao cho thấy rõ mặt mọi người nhé.</div><div class="dlg-acts"><div class="btn-p" style="width:100%">Chụp lại</div></div></div></div>
```

## 6. Mô tả thành phần

> APP-18 không có ô nhập liệu. Người dùng chỉ chụp ảnh và bấm nút.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nút đóng “×” | Nút biểu tượng | Có | Không |  | Theo A3. |
| 2 | Đồng hồ đếm ngược | Nhãn | Có | Không | Thời gian còn lại, ví dụ “1:42” | Đổi màu cảnh báo khi còn dưới 30 giây. |
| 3 | Nút flash | Nút biểu tượng | Khi dùng camera sau | Không | Tắt |  |
| 4 | Khung camera | Xem trước camera | Có | Không | Camera sau |  |
| 5 | Nút chụp | Nút | Có | Không |  | Bấm để chụp camera sau; khóa trong lúc chụp camera trước. |
| 6 | Ảnh camera sau vừa chụp | Ảnh nhỏ | Khi đang chụp camera trước | Không |  |  |
| 7 | Đếm ngược camera trước | Text | Khi chuyển camera | Không | “Giờ tới camera trước!” 3, 2, 1 |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm nút chụp | Camera sau đang mở | Chụp camera sau, tự chụp camera trước sau 3 giây, đếm khuôn mặt: đủ 2 thì chuyển sang APP-19, chưa đủ thì MSG-18-04. |
| AC-02 | Bấm flash | Camera sau | Bật / tắt flash. |
| AC-03 | Bấm “×” / Back | Bất kỳ | MSG-18-02. |
| AC-04 | Bấm “Chụp lại” trên MSG-18-04 | Ảnh chưa đủ khuôn mặt | Đóng popup, quay về camera sau; đồng hồ chạy tiếp. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Quyền camera | Đã cho phép. | MSG-18-01 |
| V-02 | Còn thời gian | Chưa hết 2 phút. | APP-21 |
| V-03 | Số khuôn mặt trong ảnh kép | Tối thiểu {số} khuôn mặt (BR-07). | MSG-18-04 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-18-01 | Lỗi | Popup | Chưa có quyền camera | Bạn mở Cài đặt để cho GoTogether dùng camera nhé. | Để sau, Mở Cài đặt |
| MSG-18-02 | Xác nhận | Popup | Dừng làm nhiệm vụ? | Check-in và ảnh vừa chụp sẽ bị hủy. | Ở lại, Dừng |
| MSG-18-03 | Lỗi | Popup | Chưa mở được camera | Bạn thử lại nhé. | Thử lại |
| MSG-18-04 | Lỗi | Popup | Chưa thấy đủ người trong ảnh | Ảnh kép cần có ít nhất {số} khuôn mặt. Bạn chụp lại sao cho thấy rõ mặt mọi người nhé. | Chụp lại |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Vừa check-in hợp lệ, đã cho phép camera | Mở APP-18 | Camera sau mở, đồng hồ đếm ngược thời gian còn lại của lượt; không có lối chọn ảnh từ thư viện (BR-01, BR-03) |
| AT-02 | Camera sau đang mở, ảnh có đủ khuôn mặt | Bấm nút chụp | Chụp camera sau, đếm 3 giây rồi tự chụp camera trước, ghép ảnh kép và mở APP-19 (BR-02, AC-01) |
| AT-03 | Ảnh kép chỉ đếm được ít hơn số khuôn mặt tối thiểu | Chụp xong | Hiện MSG-18-04, không mở APP-19; bấm “Chụp lại” thì quay về camera sau, đồng hồ vẫn chạy tiếp (BR-07, V-03, AC-04) |
| AT-04 | Người dùng từ chối quyền camera | Mở APP-18 | Hiện MSG-18-01 với nút “Mở Cài đặt” (E1, V-01) |
| AT-05 | Camera không mở được | Mở APP-18 | Hiện MSG-18-03; bấm “Thử lại” thì mở lại camera (E4) |
| AT-06 | Đang ở APP-18 | Bấm “×” hoặc Back | Hiện MSG-18-02; “Ở lại” thì tiếp tục, “Dừng” thì hủy lượt và về APP-09 (A3, AC-03) |
| AT-07 | Còn 30 giây | Đồng hồ chạy tiếp tới 0 | Lúc còn 30 giây đồng hồ đổi màu cảnh báo; về 0 thì mở APP-21 lý do MSG-21-04 (E2, V-02) |
| AT-08 | App ở nền cho tới quá hạn chụp | Mở lại app | Mở APP-21 lý do MSG-21-04 (E3) |
| AT-09 | Tham số số khuôn mặt tối thiểu ở ADM-22 là 3, đã check-in | Chụp ảnh kép đếm được 2 khuôn mặt | Hiện MSG-18-04 “ít nhất 3 khuôn mặt”; đếm được 3 thì mở APP-19 (BR-07) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Trên máy | 2 ảnh (camera sau, camera trước), thời điểm chụp, mã lượt làm nhiệm vụ. |

## 11. Yêu cầu phi chức năng riêng

- Từ lúc bấm chụp tới lúc thấy APP-19 không quá 5 giây (gồm 3 giây đếm ngược).
- Ảnh sau khi nén mỗi ảnh khoảng 300–500 KB.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| photo_capture | Chụp xong ảnh kép | Thời gian còn lại (giây), số lần chụp lại, số khuôn mặt đếm được |
| photo_face_reject | Ảnh bị chặn vì chưa đủ khuôn mặt | Số khuôn mặt đếm được |
| photo_abort | Dừng làm nhiệm vụ | Bước đang ở |

## 13. Màn hình liên quan

- APP-17 – Check-in vị trí (file `APP-17.md`)
- APP-19 – Xem lại ảnh và gửi (file `APP-19.md`)
- APP-21 – Không hoàn thành được (file `APP-21.md`)
- APP-06 – Xin quyền truy cập (file `APP-06.md`)

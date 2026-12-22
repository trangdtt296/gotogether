# APP-24 – Album ảnh nhóm

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Hộ chiếu, tem và poster
- **Màn hình làm gì:** Gom toàn bộ ảnh kép của nhóm theo mùa.
- **Thành phần chính:** Lưới ảnh, lọc theo mùa, nút Tải cả mùa.
- **Ghi chú từ danh sách màn hình:** Chỉ thành viên hiện tại xem được. Thành viên xóa tài khoản thì ảnh, tem của nhóm vẫn giữ nguyên.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-082) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-24 |
| Tên màn hình | Album ảnh nhóm |
| Phân hệ | Hộ chiếu, tem và poster |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Thành viên nhóm |
| Màn hình trước | APP-15 (lối tắt “Album”) |
| Màn hình tiếp theo | APP-23 Chi tiết tem |
| Màn hình liên quan | APP-25 (chọn ảnh cho poster) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-24 gom toàn bộ ảnh kép của nhóm theo mùa, xếp theo tuần, để xem lại và tải về. Mọi nhóm tải được từng ảnh hoặc cả mùa. Chỉ thành viên hiện tại xem được; người đã rời nhóm không xem lại được album của nhóm cũ (BR-04).

**Điều kiện trước**

- Người dùng là thành viên nhóm.

**Sự kiện kích hoạt**

- Bấm “Album” ở APP-15.

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị tên nhóm, số ảnh kép trong mùa, lưới ảnh 3 cột chia theo tuần (mới nhất trên cùng). Mỗi ảnh có con tem nhỏ ở góc.
2. Bấm một ảnh: mở APP-23 nếu người xem có tem của nhiệm vụ đó; nếu không có tem thì làm theo A4 (QĐ-80).

### Luồng thay thế – A1. Đổi mùa

1. Bấm chọn mùa ở góc trên.

### Luồng thay thế – A2. Tải cả mùa

1. Bấm “Tải cả mùa”: app tải lần lượt toàn bộ ảnh vào thư viện, hiện thanh tiến độ MSG-24-01 “Đang tải x/y ảnh…”. Việc tải chạy tiếp khi người dùng sang màn khác trong app. MVP chưa có dịch vụ tải nền riêng (QĐ-80): khi app xuống nền thì chạy tiếp tới khi hệ điều hành tạm dừng app, mở lại app thì tải tiếp phần còn lại; nếu app bị tắt hẳn thì bấm lại “Tải cả mùa” để tải từ đầu.

### Luồng thay thế – A4. Ảnh không có tem của người xem (QĐ-80)

1. Người vào nhóm sau khi ảnh được chụp, hoặc không nằm trong danh sách người nhận tem lúc đó, không có tem của nhiệm vụ này nên không mở được APP-23. Bấm ảnh: mở màn xem ảnh toàn màn hình ngay trong APP-24, có nút “Đóng” và nút “Tải ảnh”.
2. “Tải ảnh”: lưu ảnh vào thư viện như APP-23 AC-01 (ảnh có logo nhỏ GoTogether, BR-03 của APP-23); xin quyền theo V-01; thành công hiện toast MSG-23-01.
3. Màn xem ảnh không có Chia sẻ, con tem, tên nhiệm vụ hay thông tin khác.

### Luồng thay thế – A3. Chưa có ảnh

1. Hiện trạng thái trống “Chưa có ảnh nào. Hoàn thành nhiệm vụ để có ảnh kép đầu tiên.”

### Luồng ngoại lệ – E2. Không còn là thành viên

1. Mở album khi đã rời nhóm (ví dụ từ thông báo cũ): hiện MSG-15-01 và quay về APP-11.

### Luồng ngoại lệ – E1. Tải cả mùa bị gián đoạn

1. Mất mạng: dừng và hiện banner MSG-47-01; khi có mạng bấm “Thử lại” để tải tiếp phần còn lại; hiện MSG-24-02 khi xong.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Chỉ hiện ảnh của các lần nhóm hoàn thành; ảnh bị ẩn do vi phạm không hiện. |
| BR-02 | Sắp theo tuần, trong tuần theo thời gian hoàn thành. |
| BR-03 | Mọi nhóm tải ảnh thoải mái: từng ảnh ở APP-23, cả mùa ở đây; không phân biệt tài khoản thường hay Premium. |
| BR-04 | Người đã rời nhóm (tự rời, bị xóa) hoặc nhóm đã giải tán: không mở được Album nhóm (APP-24) nữa, kể cả ảnh nhóm phát sinh sau khi rời. Ảnh kép của các tem người đó đạt trước khi rời vẫn xem và tải được qua Hộ chiếu của tôi (APP-22 → APP-23). |
| BR-05 | Khi một thành viên xóa tài khoản, toàn bộ ảnh kép, tem và dữ liệu liên quan tới nhóm vẫn giữ nguyên trong album của những người còn lại. |
| BR-06 | Mọi ảnh trong album đều xem được và tải được với mọi thành viên hiện tại, kể cả ảnh không có tem của người đó: có tem thì xem ở APP-23, không có tem thì xem ở màn xem ảnh của A4 (QĐ-80). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-24.jpg" width="250" alt="APP-24 – Album ảnh kép theo tuần">

_Album ảnh kép theo tuần_

### 5.1 Trạng thái: Mặc định (`album`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Album ảnh nhóm</div><div style="position:absolute;right:20px"><span style="height:32px;padding:0 10px;border-radius:10px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;font-size:13px;font-weight:900;color:#1E2A4A;display:flex;gap:3px;align-items:center">Mùa 1<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="3" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div></div><div style="position:absolute;left:24px;top:112px;font-size:14px;font-weight:800;color:#6A7390">Nhóm Đi Đâu Đó, 11 ảnh kép</div><div style="position:absolute;left:24px;top:142px;font-size:15px;font-weight:900;color:#1E2A4A">Tuần 6</div><div style="position:absolute;left:24px;top:168px"><div style="display:grid;grid-template-columns:repeat(3,105px);gap:6px"><div style="position:relative;width:105px;height:136px;border-radius:14px;overflow:hidden"><svg width="105" height="136" viewBox="0 0 375 136" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="136" fill="#C9ECFF"/><path d="M0 61.2h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v136H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="84.32" width="375" height="51.68" fill="#DDF7EC"/><g transform="translate(24 -185.68) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:5px;top:5px;width:30px;height:40px;border-radius:7px;overflow:hidden;box-shadow:0 0 0 1.5px #fff"><svg width="30" height="40" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div><div style="position:absolute;right:4px;bottom:4px"><svg width="30" height="30" viewBox="-34 -34 68 68"><g transform="rotate(-8)"><circle r="27" fill="#fff" stroke="#E6A000" stroke-width="3"/><circle r="21" fill="none" stroke="#E6A000" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#E6A000" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-8 -3h13v5a6.5 6.5 0 0 1-13 0z"/><path d="M5 -1h2.2a2.8 2.8 0 0 1 0 5.6H5"/><path d="M-4 -8q2-2 0-4M1 -8q2-2 0-4"/></g></g></svg></div></div></div></div><div style="position:absolute;left:24px;top:318px;font-size:15px;font-weight:900;color:#1E2A4A">Tuần 5</div><div style="position:absolute;left:24px;top:344px"><div style="display:grid;grid-template-columns:repeat(3,105px);gap:6px"><div style="position:relative;width:105px;height:136px;border-radius:14px;overflow:hidden"><svg width="105" height="136" viewBox="0 0 375 136" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="136" fill="#FFE3B8"/><path d="M0 61.2h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v136H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="84.32" width="375" height="51.68" fill="#DDF7EC"/><g transform="translate(24 -185.68) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:5px;top:5px;width:30px;height:40px;border-radius:7px;overflow:hidden;box-shadow:0 0 0 1.5px #fff"><svg width="30" height="40" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div><div style="position:absolute;right:4px;bottom:4px"><svg width="30" height="30" viewBox="-34 -34 68 68"><g transform="rotate(-8)"><circle r="27" fill="#fff" stroke="#13B381" stroke-width="3"/><circle r="21" fill="none" stroke="#13B381" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#13B381" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-10 0h20a10 9 0 0 1-20 0z"/><path d="M3 -1l7-10"/></g></g></svg></div></div><div style="position:relative;width:105px;height:136px;border-radius:14px;overflow:hidden"><svg width="105" height="136" viewBox="0 0 375 136" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="136" fill="#DDF7EC"/><path d="M0 61.2h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v136H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="84.32" width="375" height="51.68" fill="#DDF7EC"/><g transform="translate(24 -185.68) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:5px;top:5px;width:30px;height:40px;border-radius:7px;overflow:hidden;box-shadow:0 0 0 1.5px #fff"><svg width="30" height="40" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div><div style="position:absolute;right:4px;bottom:4px"><svg width="30" height="30" viewBox="-34 -34 68 68"><g transform="rotate(-8)"><circle r="27" fill="#fff" stroke="#FF5A47" stroke-width="3"/><circle r="21" fill="none" stroke="#FF5A47" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#FF5A47" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-11 6h22M-11 6q11-16 22 0M-6 6v-5M0 6v-8M6 6v-5"/></g></g></svg></div></div><div style="position:relative;width:105px;height:136px;border-radius:14px;overflow:hidden"><svg width="105" height="136" viewBox="0 0 375 136" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="136" fill="#E8E0FF"/><path d="M0 61.2h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v136H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="84.32" width="375" height="51.68" fill="#DDF7EC"/><g transform="translate(24 -185.68) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:5px;top:5px;width:30px;height:40px;border-radius:7px;overflow:hidden;box-shadow:0 0 0 1.5px #fff"><svg width="30" height="40" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div><div style="position:absolute;right:4px;bottom:4px"><svg width="30" height="30" viewBox="-34 -34 68 68"><g transform="rotate(-8)"><circle r="27" fill="#fff" stroke="#E6A000" stroke-width="3"/><circle r="21" fill="none" stroke="#E6A000" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#E6A000" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><circle cx="1" cy="-9" r="2.6"/><path d="M0 -5l-3 7 4 3 1 6M-3 2l-4 2M1 -3l5 3"/></g></g></svg></div></div><div style="position:relative;width:105px;height:136px;border-radius:14px;overflow:hidden"><svg width="105" height="136" viewBox="0 0 375 136" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="136" fill="#C9ECFF"/><path d="M0 61.2h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v136H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="84.32" width="375" height="51.68" fill="#DDF7EC"/><g transform="translate(24 -185.68) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:5px;top:5px;width:30px;height:40px;border-radius:7px;overflow:hidden;box-shadow:0 0 0 1.5px #fff"><svg width="30" height="40" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div><div style="position:absolute;right:4px;bottom:4px"><svg width="30" height="30" viewBox="-34 -34 68 68"><g transform="rotate(-8)"><circle r="27" fill="#fff" stroke="#13B381" stroke-width="3"/><circle r="21" fill="none" stroke="#13B381" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#13B381" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M0 -12l7 9h-3.5l5.5 7h-18l5.5-7H-7z"/><path d="M0 4v7"/></g></g></svg></div></div></div></div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div class="btn-p" style="height:50px"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" style="margin-right:6px"><path d="M12 4v11M7.5 10.5L12 15l4.5-4.5M5 19.5h14"/></svg>Tải cả mùa</div></div><div class="hi"></div><span class="pin" style="left:300px;top:56px">1</span><span class="pin" style="left:8px;top:146px">2</span><span class="pin" style="left:8px;top:180px">3</span><span class="pin" style="left:8px;top:742px">4</span></div>
```

## 6. Mô tả thành phần

> APP-24 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Chọn mùa | Nút chọn | Có | Không | Mùa hiện tại |  |
| 2 | Tiêu đề tuần | Text | Có | Không | “Tuần x” |  |
| 3 | Lưới ảnh | Lưới ảnh 3 cột | Có | Không |  | Ảnh thu nhỏ và con tem nhỏ ở góc theo độ khó (Dễ, Vừa, Khó). Ảnh kép đã ghép sẵn camera trước nên không chồng thêm ảnh camera trước nhỏ (QĐ-80). |
| 4 | Nút “Tải cả mùa” | Nút chính | Có | Không | “Tải cả mùa” | Theo A2. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm ảnh | Người xem có tem của nhiệm vụ | Mở APP-23. |
| AC-04 | Bấm ảnh | Người xem không có tem của nhiệm vụ | Mở màn xem ảnh, theo A4. |
| AC-05 | Bấm “Tải ảnh” ở màn xem ảnh | Bất kỳ | Lưu ảnh vào thư viện, theo A4. |
| AC-02 | Bấm chọn mùa | Bất kỳ | Đổi mùa. |
| AC-03 | Bấm “Tải cả mùa” | Bất kỳ | A2. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Quyền lưu ảnh |  | MSG-23-03 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-24-01 | Thông báo | Thanh tiến độ |  | Đang tải {x}/{y} ảnh… |  |
| MSG-24-02 | Thông báo | Toast |  | Đã lưu {y} ảnh vào thư viện. |  |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Nhóm có ảnh trong mùa | Thành viên mở APP-24 | Thấy tên nhóm, số ảnh, lưới 3 cột chia theo tuần, mới nhất ở trên; ảnh bị ẩn không hiện (BR-01, BR-02) |
| AT-02 | Người xem có tem của nhiệm vụ | Bấm ảnh | Mở APP-23 (AC-01) |
| AT-03 | Người xem không có tem của nhiệm vụ | Bấm ảnh | Mở màn xem ảnh chỉ có “Đóng” và “Tải ảnh”; tải xong hiện MSG-23-01 (A4, BR-06, QĐ-80) |
| AT-04 | Nhóm có ảnh ở mùa khác | Chọn mùa đó | Lưới hiện ảnh của mùa đã chọn (A1, AC-02) |
| AT-05 | Đã cho phép lưu ảnh | Bấm “Tải cả mùa” | Hiện tiến độ MSG-24-01, xong hiện MSG-24-02 (A2) |
| AT-06 | Mất mạng giữa lúc tải cả mùa | Có mạng lại, bấm “Thử lại” | Lúc mất mạng dừng và hiện banner MSG-47-01; thử lại thì chỉ tải phần còn lại (E1) |
| AT-07 | Mùa chưa có ảnh | Mở APP-24 | Hiện “Chưa có ảnh nào. Hoàn thành nhiệm vụ để có ảnh kép đầu tiên.” (A3) |
| AT-08 | Người dùng đã rời nhóm | Mở album của nhóm đó | Máy chủ không trả ảnh; hiện MSG-15-01 và về APP-11 (E2, BR-04) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Danh sách ảnh kép của nhóm theo mùa, tuần; đường dẫn ảnh. |

## 11. Yêu cầu phi chức năng riêng

- Lưới ảnh tải ảnh thu nhỏ trước, cuộn mượt với 40 ảnh.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| album_view | Mở APP-24 | Số ảnh |
| album_download_all | Tải cả mùa | Số ảnh |

## 13. Màn hình liên quan

- APP-15 – Chi tiết nhóm (file `APP-15.md`)
- APP-23 – Chi tiết tem (file `APP-23.md`)
- APP-25 – Poster cuối mùa (file `APP-25.md`)

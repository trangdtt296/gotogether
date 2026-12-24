# APP-39 – Thông báo

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Cá nhân và thông báo
- **Màn hình làm gì:** Xem lại mọi thông báo trong app.
- **Thành phần chính:** Hoạt động nhóm, đề xuất, voucher, vé, Premium. Nhắc nhiệm vụ mới (07:00 ngày đầu tuần) và nhắc hạn (18:00 ngày cuối tuần) do app tự nhắc trên máy, không có trong danh sách (QĐ-82).
- **Ghi chú từ danh sách màn hình:** Bấm thông báo thì mở đúng màn hình liên quan. Bảng ánh xạ 4 công tắc và nhóm thông báo luôn gửi.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-020, GT-081, GT-084) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-39 |
| Tên màn hình | Thông báo |
| Phân hệ | Cá nhân và thông báo |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-07 (chuông) |
| Màn hình tiếp theo | Màn hình đích của từng thông báo |
| Màn hình liên quan | APP-42 (bật tắt loại thông báo), ADM-21 Thông báo |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-39 lưu lại mọi thông báo trong app để người dùng xem lại, kể cả thông báo đẩy đã bỏ lỡ.

**Sự kiện kích hoạt**

- Bấm chuông ở APP-07.

## 3. Luồng xử lý

### Luồng chính

1. Danh sách chia nhóm “Hôm nay”, “Trước đó”; thông báo chưa đọc in đậm, có chấm đỏ.
2. Bấm một thông báo: đánh dấu đã đọc, mở màn hình đích.

### Luồng thay thế – A1. Đọc hết

1. Bấm “Đọc hết”: mọi thông báo thành đã đọc, chấm đỏ ở chuông APP-07 tắt.

### Luồng thay thế – A2. (đã gộp) Danh sách trống

1. Gộp vào E3, chỉ giữ 1 trạng thái trống (GT-081).

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); danh sách thông báo phía dưới để rỗng (QĐ-15, QĐ-16).

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; danh sách phía dưới để rỗng (QĐ-16).

### Luồng ngoại lệ – E3. Chưa có thông báo nào

1. Hiện khối trống: hình chuông và câu “Chưa có thông báo nào. Khi nhóm bạn hoạt động, thông báo sẽ hiện ở đây.”

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Bảng ánh xạ loại thông báo, công tắc ở APP-42 và màn hình đích khi bấm vào (xem bảng ngay dưới). Mọi loại thông báo thuộc đúng 1 trong 4 công tắc, hoặc thuộc nhóm thông báo hệ thống luôn gửi (BR-05). |
| BR-02 | Giữ thông báo 90 ngày: danh sách chỉ hiện thông báo trong 90 ngày gần nhất; dữ liệu cũ hơn bị xóa khi admin chạy “Dọn dữ liệu đến hạn” (BR-06 của ADM-22, QĐ-82). |
| BR-03 | Nhắc theo tuần chơi do app tự đặt lịch trên máy (thông báo cục bộ, QĐ-82, QĐ-75), máy chủ không gửi: 07:00 ngày đầu tuần (nhiệm vụ mới, MSG-39-03) cho thành phố đang xem; 18:00 ngày cuối tuần (nhắc hạn, MSG-39-04) cho nhóm của người dùng ở thành phố đó. Giờ Việt Nam, không theo múi giờ của máy. App đặt lại lịch mỗi lần mở app hoặc đổi thành phố, theo lịch tuần của mùa đã công bố; không đặt cho tuần sau khi mùa kết thúc. Không đặt MSG-39-04 khi người dùng chưa có nhóm ở thành phố đó, hoặc lúc đặt lịch app đã biết nhóm có nhiệm vụ hoàn thành trong tuần. Chỉ đặt khi công tắc “Nhiệm vụ mới và nhắc hạn” (APP-42) đang bật và hệ điều hành cho phép thông báo; tắt công tắc, đăng xuất hoặc tài khoản chờ xóa thì hủy lịch đã đặt. Hai thông báo này không lưu trong APP-39 (ngoại lệ của BR-04). |
| BR-04 | Loại bị tắt ở APP-42 vẫn lưu trong APP-39, chỉ không đẩy lên điện thoại. Ngoại lệ: 2 nhắc ở BR-03 do app tự nhắc, không lưu trong APP-39; tắt công tắc thì không nhắc. |
| BR-05 | Nhóm thông báo hệ thống luôn gửi, không tắt được bằng công tắc nào (GT-020): Premium sắp hết hạn / đã gia hạn / đã hết hạn hoặc gia hạn lỗi / đã hoàn tiền; lượt hoàn thành bị Admin hủy; tài khoản bị khóa; sự kiện chung kết dời lịch / bị hủy / có lịch thay thế / đã hoàn tiền vé (gửi thêm email tới email tài khoản để người dùng không bỏ lỡ khi đã tắt thông báo đẩy); đội vận hành trả lời báo cáo ở APP-43; admin đặt lại tên hoặc ẩn ảnh nhóm vi phạm (ADM-17). Lý do: các thông báo này ảnh hưởng trực tiếp tới tiền, vé hoặc quyền dùng app của người dùng. Bảng ở BR-01 là bảng gốc duy nhất; APP-42 trỏ về đây, không lặp lại (GT-084). |
| BR-06 | Phạm vi MVP (QĐ-65): chưa có các thông báo về Premium, vé, sự kiện chung kết, hoàn tiền và nhiệm vụ bí mật; các dòng đó trong bảng ánh xạ giữ nguyên để phát triển sau. Công tắc “Sự kiện và vé” ở APP-42 tạm ẩn. |

### Bảng ánh xạ thông báo (BR-01)

| Loại thông báo | Công tắc ở APP-42 | Màn hình đích |
| --- | --- | --- |
| Nhiệm vụ tuần mới (app tự nhắc trên máy, BR-03) | Nhiệm vụ mới và nhắc hạn | APP-07 Trang chủ |
| Nhắc hạn cuối tuần (app tự nhắc trên máy, BR-03) | Nhiệm vụ mới và nhắc hạn | APP-07 Trang chủ |
| Nhiệm vụ bí mật tuần này đã mở | Nhiệm vụ mới và nhắc hạn | APP-10 Nhiệm vụ bí mật |
| Nhóm vừa hoàn thành nhiệm vụ | Hoạt động của nhóm | APP-23 Chi tiết tem |
| Tem hiếm mới vào hộ chiếu | Hoạt động của nhóm | APP-22 Hộ chiếu của tôi |
| Có người xin vào nhóm | Hoạt động của nhóm | APP-16 Quản lý nhóm |
| Yêu cầu tham gia được duyệt hoặc bị từ chối | Hoạt động của nhóm | APP-15 Chi tiết nhóm |
| Có người vào nhóm, rời nhóm, bị xóa khỏi nhóm | Hoạt động của nhóm | APP-15 Chi tiết nhóm |
| Nhóm giải tán | Hoạt động của nhóm | APP-11 Nhóm của tôi |
| Được chuyển quyền trưởng nhóm | Hoạt động của nhóm | APP-16 Quản lý nhóm |
| Một lượt hoàn thành bị Admin hủy | Luôn gửi, không tắt được (BR-05) | APP-22 Hộ chiếu của tôi |
| Admin đặt lại tên hoặc ẩn ảnh nhóm vi phạm (ADM-17) | Luôn gửi, không tắt được (BR-05) | APP-16 Quản lý nhóm |
| Trạng thái đề xuất nhiệm vụ | Đề xuất, huy hiệu, voucher | APP-31 Đề xuất của tôi |
| Nhận huy hiệu mới | Đề xuất, huy hiệu, voucher | APP-26 Bộ sưu tập của tôi |
| Nhận voucher mới | Đề xuất, huy hiệu, voucher | APP-32 Ví voucher |
| Voucher sắp hết hạn | Đề xuất, huy hiệu, voucher | APP-32 Ví voucher |
| Poster mùa của bạn đã sẵn sàng | Đề xuất, huy hiệu, voucher | APP-25 Poster cuối mùa |
| Gói Premium sắp hết hạn | Luôn gửi, không tắt được (BR-05) | APP-42 Cài đặt, mục Gói Premium của tôi |
| Gói Premium đã gia hạn | Luôn gửi, không tắt được (BR-05) | APP-42 Cài đặt, mục Gói Premium của tôi |
| Gói Premium đã hết hạn / gia hạn lỗi | Luôn gửi, không tắt được (BR-05) | APP-42 Cài đặt, mục Gói Premium của tôi |
| Gói Premium đã được hoàn tiền (quyền lợi kết thúc) | Luôn gửi, không tắt được (BR-05) | APP-42 Cài đặt, mục Gói Premium của tôi |
| Đội vận hành trả lời báo cáo sự cố | Luôn gửi, không tắt được (BR-05) | APP-43 Báo cáo sự cố và Hỗ trợ, mục Báo cáo của tôi |
| Sự kiện chung kết mở bán vé | Sự kiện và vé | APP-36 Chung kết mùa |
| Nhắc trước giờ sự kiện | Sự kiện và vé | APP-38 Vé của tôi |
| Sự kiện chung kết dời lịch / bị hủy | Luôn gửi, không tắt được, kèm email (BR-05) | APP-38 Vé của tôi |
| Sự kiện chung kết có lịch thay thế | Luôn gửi, không tắt được, kèm email (BR-05) | APP-36 Chung kết mùa |
| Đã hoàn tiền vé | Luôn gửi, không tắt được, kèm email (BR-05) | APP-38 Vé của tôi |
| Tài khoản bị khóa | Luôn gửi, không tắt được (BR-05) | APP-03 Đăng nhập (kèm MSG-01-05) |

Thông báo thủ công từ ADM-21 thuộc công tắc và mở màn hình do admin chọn khi gửi (3 công tắc đầu; APP-07, APP-11, APP-22, APP-26, APP-27, APP-31).

Người không còn (hoặc chưa) ở trong nhóm không mở được APP-15, nên thông báo bị từ chối, hết hạn (MSG-14-10) và bị xóa khỏi nhóm (MSG-39-09) mở APP-11. Người vừa thao tác (người duyệt, người rời, trưởng nhóm giải tán) không nhận thông báo về việc đó.

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-39.jpg" width="250" alt="APP-39 – Danh sách thông báo">

_Danh sách thông báo_

### 5.1 Trạng thái: Danh sách thông báo (`notif`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Thông báo</div><div style="position:absolute;right:20px"><span style="font-size:14px;font-weight:900;color:#E0402F">Đọc hết</span></div></div><div style="position:absolute;left:24px;top:112px;width:327px"><div style="font-size:13px;font-weight:900;color:#6A7390;margin-bottom:2px">Hôm nay</div><div style="display:flex;gap:12px;padding:12px 0;border-top:1.5px solid #F0E4D2"><span style="width:42px;height:42px;border-radius:14px;background:#DDF7EC;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></span><div style="flex:1"><div style="font-size:14.5px;font-weight:850;color:#1E2A4A;line-height:1.4">Nhóm Đi Đâu Đó vừa hoàn thành “Thử món mới ở quán chè Nhà Mây”! +2 điểm.</div><div style="font-size:12px;font-weight:700;color:#6A7390;margin-top:2px">19:43</div></div><i style="width:9px;height:9px;border-radius:50%;background:#FF5A47;margin-top:6px;flex:none"></i></div><div style="display:flex;gap:12px;padding:12px 0;border-top:1.5px solid #F0E4D2"><span style="width:42px;height:42px;border-radius:14px;background:#E1F2FF;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#1E7FCC" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#1E7FCC" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#1E7FCC" stroke-width="2" stroke-linecap="round"/></svg></span><div style="flex:1"><div style="font-size:14.5px;font-weight:850;color:#1E2A4A;line-height:1.4">Gia Hân vừa vào nhóm Nhóm Đi Đâu Đó.</div><div style="font-size:12px;font-weight:700;color:#6A7390;margin-top:2px">15:10</div></div><i style="width:9px;height:9px;border-radius:50%;background:#FF5A47;margin-top:6px;flex:none"></i></div><div style="display:flex;gap:12px;padding:12px 0;border-top:1.5px solid #F0E4D2"><span style="width:42px;height:42px;border-radius:14px;background:#FFE5E1;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" fill="none" stroke="#E0402F" stroke-width="2" stroke-linejoin="round"/><path d="M10 20.5a2.2 2.2 0 0 0 4 0" fill="none" stroke="#E0402F" stroke-width="2" stroke-linecap="round"/></svg></span><div style="flex:1"><div style="font-size:14.5px;font-weight:650;color:#1E2A4A;line-height:1.4">Còn 1 ngày để hoàn thành nhiệm vụ tuần này. Rủ nhóm đi thôi!</div><div style="font-size:12px;font-weight:700;color:#6A7390;margin-top:2px">18:00</div></div></div><div style="font-size:13px;font-weight:900;color:#6A7390;margin:14px 0 2px">Trước đó</div><div style="display:flex;gap:12px;padding:12px 0;border-top:1.5px solid #F0E4D2"><span style="width:42px;height:42px;border-radius:14px;background:#FFF1CC;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#A37400" stroke-width="2" stroke-linejoin="round"><path d="M12 3l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.4 6.8 19.1l1-5.8-4.3-4.1 5.9-.9z"/></svg></span><div style="flex:1"><div style="font-size:14.5px;font-weight:650;color:#1E2A4A;line-height:1.4">Bạn vừa nhận huy hiệu “Người dẫn đường”!</div><div style="font-size:12px;font-weight:700;color:#6A7390;margin-top:2px">Thứ Năm</div></div></div><div style="display:flex;gap:12px;padding:12px 0;border-top:1.5px solid #F0E4D2"><span style="width:42px;height:42px;border-radius:14px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"><path d="M9 4h6M12 4v4M5 12a7 7 0 1 0 14 0 7 7 0 0 0-14 0z"/></svg></span><div style="flex:1"><div style="font-size:14.5px;font-weight:650;color:#1E2A4A;line-height:1.4">Nhiệm vụ tuần mới ở Hà Nội đã sẵn sàng.</div><div style="font-size:12px;font-weight:700;color:#6A7390;margin-top:2px">Thứ Hai</div></div></div></div><div class="hi"></div><span class="pin" style="left:300px;top:56px">1</span><span class="pin" style="left:8px;top:112px">2</span><span class="pin" style="left:340px;top:140px">3</span></div>
```

## 6. Mô tả thành phần

> APP-39 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nút “Đọc hết” | Nút chữ | Khi có thông báo chưa đọc | Không |  |  |
| 2 | Nhóm thời gian | Text | Có | Không | “Hôm nay”, “Trước đó” |  |
| 3 | Dòng thông báo | Dòng có thể bấm | Có | Không | Biểu tượng theo loại, nội dung, thời gian, chấm chưa đọc | Thông báo đội vận hành gửi từ ADM-21 có thêm dòng tiêu đề phía trên nội dung. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm thông báo | Bất kỳ | Đánh dấu đã đọc, mở màn hình đích. |
| AC-02 | Bấm “Đọc hết” | Có chưa đọc | A1. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-39-01 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |
| MSG-39-02 | (đã bỏ) |  |  | Màn hình không còn khối báo lỗi riêng. Máy chủ lỗi thì hiện banner MSG-47-08, lỗi mạng thì MSG-47-01; danh sách phía dưới để rỗng (QĐ-16). |  |
| MSG-39-03 | Thông báo | Thông báo cục bộ do app đặt lịch (BR-03), không có trong hộp thông báo: Người chơi trong thành phố đang xem |  | Tuần mới ở {thành phố} đã có 3 nhiệm vụ. |  |
| MSG-39-04 | Thông báo | Thông báo cục bộ do app đặt lịch (BR-03), không có trong hộp thông báo: Thành viên nhóm ở thành phố đang xem |  | Sắp hết tuần ở {thành phố}, đừng quên nhiệm vụ của nhóm {tên nhóm}. |  |
| MSG-39-05 | Thông báo | Thông báo đẩy và hộp thông báo: Trưởng nhóm |  | {tên} muốn vào nhóm {tên nhóm}. |  |
| MSG-39-06 | Thông báo | Thông báo đẩy và hộp thông báo: Người gửi yêu cầu |  | Bạn đã vào nhóm {tên nhóm}. |  |
| MSG-39-07 | Thông báo | Thông báo đẩy và hộp thông báo: Thành viên khác trong nhóm |  | {tên} vừa vào nhóm {tên nhóm}. |  |
| MSG-39-08 | Thông báo | Thông báo đẩy và hộp thông báo: Thành viên còn lại |  | {tên} đã rời nhóm {tên nhóm}. |  |
| MSG-39-09 | Thông báo | Thông báo đẩy và hộp thông báo: Người bị xóa |  | Bạn không còn trong nhóm {tên nhóm}. |  |
| MSG-39-10 | Thông báo | Thông báo đẩy và hộp thông báo: Thành viên (trừ trưởng nhóm giải tán) |  | Nhóm {tên nhóm} đã giải tán. |  |
| MSG-39-11 | Thông báo | Thông báo đẩy và hộp thông báo: Trưởng nhóm mới |  | Bạn là trưởng nhóm mới của {tên nhóm}. |  |
| MSG-39-12 | Thông báo | Thông báo đẩy và hộp thông báo: Người nhận tem của lượt đó |  | Lượt hoàn thành “{tên nhiệm vụ}” đã bị hủy. |  |
| MSG-39-13 | Thông báo | Thông báo đẩy và hộp thông báo: Trưởng nhóm |  | Tên nhóm {tên cũ} vi phạm quy định nên đã đổi thành {tên mới}. |  |
| MSG-39-14 | Thông báo | Thông báo đẩy và hộp thông báo: Trưởng nhóm |  | Ảnh nhóm {tên nhóm} vi phạm quy định nên đã bị ẩn. |  |

## 8b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Có thông báo hôm nay và trước đó, một số chưa đọc | Mở APP-39 từ chuông ở APP-07 | Danh sách chia nhóm “Hôm nay”, “Trước đó”; thông báo chưa đọc in đậm có chấm đỏ; nút “Đọc hết” hiện (luồng chính, STT 1 đến 3) |
| AT-02 | Chưa có thông báo nào | Mở APP-39 | Hiện hình chuông và “Chưa có thông báo nào. Khi nhóm bạn hoạt động, thông báo sẽ hiện ở đây.” (E3) |
| AT-03 | Thông báo chưa đọc | Bấm thông báo | Đánh dấu đã đọc và mở màn hình đích theo bảng ánh xạ (AC-01) |
| AT-04 | Thông báo huy hiệu mới (MSG-26-01) | Bấm | Mở APP-26 (BR-01) |
| AT-05 | Thông báo đề xuất đổi trạng thái (MSG-31-01) | Bấm | Mở APP-44 của đề xuất đó (BR-01, ba-notes 19/12/2026) |
| AT-06 | Thông báo nhóm hoàn thành nhiệm vụ (MSG-19-01) | Bấm | Mở tem tương ứng ở APP-23; mọi thành viên, gồm người gửi ảnh, đều nhận (BR-01) |
| AT-07 | Thông báo có người xin vào nhóm (MSG-39-05) | Trưởng nhóm bấm | Mở APP-16 (BR-01) |
| AT-08 | Thông báo yêu cầu vào nhóm được duyệt (MSG-39-06) | Người gửi yêu cầu bấm | Mở APP-15 (BR-01) |
| AT-09 | Thông báo bị từ chối vào nhóm (MSG-14-10), bị xóa khỏi nhóm (MSG-39-09) hoặc nhóm giải tán (MSG-39-10) | Bấm | Mở APP-11 vì người nhận không còn ở trong nhóm (BR-01, ghi chú dưới bảng) |
| AT-10 | Người duyệt, người rời nhóm, trưởng nhóm giải tán | Thao tác xong | Không nhận thông báo về chính việc mình vừa làm (ghi chú dưới bảng) |
| AT-11 | Có thông báo chưa đọc | Bấm “Đọc hết” | Mọi thông báo thành đã đọc, nút “Đọc hết” ẩn, chấm đỏ ở chuông APP-07 tắt (A1, AC-02) |
| AT-12 | Tất cả thông báo đã đọc | Mở APP-39 | Không hiện nút “Đọc hết” (STT 1) |
| AT-13 | Người dùng tắt công tắc “Hoạt động của nhóm” ở APP-42 | Nhóm có hoạt động mới | Thông báo vẫn lưu và hiện trong APP-39, chỉ không đẩy lên điện thoại (BR-04) |
| AT-14 | Có thông báo cũ hơn 90 ngày, admin chưa dọn dữ liệu | Mở APP-39 | Thông báo đó không có trong danh sách (BR-02) |
| AT-15 | Có hơn 30 thông báo | Cuộn tới cuối danh sách | Tải thêm đoạn tiếp theo, mỗi đoạn 30 thông báo (ba-notes 20/12/2026) |
| AT-16 | Mất mạng | Mở APP-39 | Banner MSG-47-01 ở đầu màn hình, không khóa app, danh sách rỗng (E1) |
| AT-17 | Máy chủ lỗi | Mở APP-39 | Banner MSG-47-08 ở đầu màn hình, danh sách rỗng (E2) |
| AT-18 | Mùa Hà Nội đang chạy, tuần sau bắt đầu thứ Tư; công tắc “Nhiệm vụ mới và nhắc hạn” bật; đang xem Hà Nội | Mở app | App đặt lịch MSG-39-03 “Tuần mới ở Hà Nội đã có 3 nhiệm vụ.” lúc 07:00 thứ Tư (giờ Việt Nam); bấm vào mở APP-07; thông báo không có trong APP-39 (BR-03, QĐ-75, QĐ-82) |
| AT-19 | Có nhóm “Đi Đâu Đó” ở Hà Nội, nhóm chưa hoàn thành nhiệm vụ nào trong tuần | Mở app | App đặt lịch MSG-39-04 “Sắp hết tuần ở Hà Nội, đừng quên nhiệm vụ của nhóm Đi Đâu Đó.” lúc 18:00 ngày cuối tuần; nhóm đã có nhiệm vụ hoàn thành khi mở app thì không đặt (BR-03) |
| AT-20 | Đã đặt lịch nhắc | Tắt công tắc “Nhiệm vụ mới và nhắc hạn” hoặc đăng xuất | Lịch nhắc đã đặt bị hủy, không hiện thông báo (BR-03) |
| AT-21 | Tuần cuối của mùa, chưa có mùa tiếp theo được công bố | Mở app | Không đặt MSG-39-03 cho tuần sau (BR-03) |
| AT-20 | Admin hủy một lượt hoàn thành | Máy chủ gửi thông báo | Người nhận tem của lượt đó nhận MSG-39-12, luôn gửi dù đã tắt công tắc, bấm mở APP-22 (BR-05) |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Thông báo của người dùng: loại, nội dung, đích, thời điểm, đã đọc. |

## 10. Yêu cầu phi chức năng riêng

- Danh sách 100 thông báo cuộn mượt; thông báo mới chèn vào đầu không làm nhảy vị trí cuộn.

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| notif_open | Bấm thông báo | Loại |

## 12. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Có cần cho người dùng xóa từng thông báo khỏi danh sách không?

## 13. Màn hình liên quan

- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-42 – Cài đặt (file `APP-42.md`)
- ADM-21 – Thông báo (file `ADM-21.md`)
- APP-10 – Nhiệm vụ bí mật (file `APP-10.md`)
- APP-23 – Chi tiết tem (file `APP-23.md`)
- APP-22 – Hộ chiếu của tôi (file `APP-22.md`)
- APP-16 – Quản lý nhóm (file `APP-16.md`)
- APP-15 – Chi tiết nhóm (file `APP-15.md`)
- APP-11 – Nhóm của tôi (file `APP-11.md`)
- APP-31 – Đề xuất của tôi (file `APP-31.md`)
- APP-26 – Bộ sưu tập của tôi (file `APP-26.md`)
- APP-32 – Ví voucher (file `APP-32.md`)
- APP-25 – Poster cuối mùa (file `APP-25.md`)
- APP-43 – Báo cáo sự cố và Hỗ trợ (file `APP-43.md`)
- APP-36 – Chung kết mùa (file `APP-36.md`)
- APP-38 – Vé của tôi (file `APP-38.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)

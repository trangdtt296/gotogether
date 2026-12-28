# APP-20 – Hoàn thành nhiệm vụ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Làm nhiệm vụ
- **Màn hình làm gì:** Thưởng ngay khi nhóm làm xong.
- **Thành phần chính:** Hiệu ứng đóng tem, điểm vừa nhận, thẻ voucher (nhiệm vụ tài trợ) với nút Xem mở Ví voucher, nút Chia sẻ, nút Xem hộ chiếu.
- **Ghi chú từ danh sách màn hình:** Mỗi thành viên tự chia sẻ ảnh kép ra mạng xã hội, không cần hỏi ý nhóm.
- **Phiên bản SRS:** 1.0 · Đã cập nhật theo review · cập nhật 27/11/2026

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
| Mã màn hình | APP-20 |
| Tên màn hình | Hoàn thành nhiệm vụ |
| Phân hệ | Làm nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người vừa gửi ở APP-19 |
| Màn hình trước | APP-19 |
| Màn hình tiếp theo | APP-22 Hộ chiếu của tôi, APP-32 Ví voucher (nút “Xem” của thẻ voucher mở APP-32, từ đó bấm tiếp vào voucher để xem mã QR ở APP-33), APP-07 Trang chủ, bảng chia sẻ của điện thoại |
| Màn hình liên quan | APP-23 Chi tiết tem |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-20 là khoảnh khắc thưởng: hiệu ứng đóng tem, điểm nhóm vừa nhận, ảnh kép, voucher (nếu có), và mời chia sẻ lên mạng xã hội để lan truyền app.

Luồng làm nhiệm vụ: APP-09 (Làm nhiệm vụ) → APP-17 Check-in → APP-18 Chụp ảnh kép → APP-19 Xem lại ảnh và gửi → APP-20 Hoàn thành, hoặc APP-21 khi không hoàn thành được.

**Điều kiện trước**

- Máy chủ xác nhận nhiệm vụ hoàn thành.

**Sự kiện kích hoạt**

- Gửi thành công ở APP-19.

**Kết quả sau khi hoàn thành**

- Người dùng đã thấy kết quả; tem đã nằm trong Hộ chiếu của tôi (APP-22) của mọi thành viên.

## 3. Luồng xử lý

### Luồng chính

1. Hiệu ứng pháo giấy và con tem được “đóng” xuống (khoảng 1,5 giây), kèm rung nhẹ.
2. Hiển thị “Hoàn thành!”, số điểm và tên nhóm, thẻ ảnh kép (tên nhiệm vụ và dòng Nhóm “{tên nhóm}” đã hoàn thành nhiệm vụ, không có avatar thành viên).
3. Nhiệm vụ tài trợ: hiện thẻ voucher với nút “Xem” mở APP-32 Ví voucher.
4. Người dùng chọn “Chia sẻ”, “Xem hộ chiếu” hoặc “Về trang chủ”.

### Luồng thay thế – A1. Chia sẻ

1. App tạo ảnh chia sẻ (ảnh kép, con tem, tên nhiệm vụ, logo GoTogether) và mở bảng chia sẻ của điện thoại (Facebook, Zalo, Messenger, TikTok…). Mọi thành viên đều chia sẻ trực tiếp được, không có hộp thoại xác nhận hỏi ý nhóm (BR-05).

### Luồng thay thế – A2. Nhiệm vụ bí mật

1. Con tem là tem hiếm hình ngôi sao; dòng phụ “Tem hiếm và +x điểm”.

### Luồng thay thế – A3. Voucher đã hết

1. Thẻ voucher hiện “Voucher của đợt này đã hết” thay vì ưu đãi.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Con dấu có dáng và màu theo độ khó; ở giữa là hình tem của nhiệm vụ (ADM-04 BR-09), nhiệm vụ không chọn hình thì dùng hình theo độ khó; có tên thành phố và ngày hoàn thành. |
| BR-02 | Ảnh chia sẻ chỉ gồm ảnh kép của lần này, không chứa tên thật của thành viên khác; có logo và tên app. |
| BR-03 | Màn hình chỉ hiện 1 lần cho người gửi; thành viên khác nhận thông báo hoàn thành và xem lại ở APP-23. |
| BR-04 | Bấm Back (Android) hoặc vuốt lùi: về APP-07 (không quay lại APP-17 tới APP-19). |
| BR-05 | Trong ứng dụng, ảnh kép chỉ hiện với thành viên của nhóm. Ngoài ứng dụng, mỗi thành viên tự quyết định chia sẻ ảnh lên mạng xã hội bằng nút Chia sẻ; app không hỏi xác nhận thêm và không cần ý kiến của các thành viên khác. Chính sách quyền riêng tư nêu rõ điều này (NFR-06). |
| BR-06 | Thẻ ảnh kép ghi Nhóm “{tên nhóm}” đã hoàn thành nhiệm vụ thay cho số thành viên và hàng avatar. Cách ghi cố định: chữ “Nhóm” rồi tên nhóm đặt trong nháy kép, kể cả khi tên nhóm đã có chữ “Nhóm” (ví dụ: Nhóm “Nhóm Đi Đâu Đó” đã hoàn thành nhiệm vụ; Nhóm “Team Bánh Mì” đã hoàn thành nhiệm vụ). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 28/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-20.jpg" width="250" alt="APP-20 – Hoàn thành nhiệm vụ">

_Hoàn thành nhiệm vụ_

Khác wireframe: nút “Chia sẻ” và “Xem hộ chiếu” xếp dọc, rộng hết màn hình (wireframe đặt ngang hàng) để chữ không bị cắt khi màn hẹp hoặc cỡ chữ hệ thống lớn.

### 5.1 Trạng thái: Nhiệm vụ thường, có voucher (`done`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><svg width="375" height="320" viewBox="0 0 375 320" style="position:absolute;left:0;top:40px"><rect x="40" y="60" width="10" height="16" rx="3" fill="#FF5A47" transform="rotate(0 45 68)"/><rect x="90" y="30" width="10" height="16" rx="3" fill="#FFC83A" transform="rotate(37 95 38)"/><rect x="300" y="50" width="10" height="16" rx="3" fill="#2ED3A0" transform="rotate(74 305 58)"/><rect x="330" y="120" width="10" height="16" rx="3" fill="#4CB8FF" transform="rotate(111 335 128)"/><rect x="60" y="170" width="10" height="16" rx="3" fill="#2ED3A0" transform="rotate(148 65 178)"/><rect x="310" y="210" width="10" height="16" rx="3" fill="#FF5A47" transform="rotate(185 315 218)"/><rect x="150" y="20" width="10" height="16" rx="3" fill="#4CB8FF" transform="rotate(222 155 28)"/><rect x="240" y="26" width="10" height="16" rx="3" fill="#FF5A47" transform="rotate(259 245 34)"/><rect x="30" y="250" width="10" height="16" rx="3" fill="#FFC83A" transform="rotate(296 35 258)"/><rect x="345" y="270" width="10" height="16" rx="3" fill="#FFC83A" transform="rotate(333 350 278)"/></svg><svg width="160" height="160" viewBox="-80 -80 160 160" style="position:absolute;left:107px;top:92px"><g transform="rotate(-10)"><circle r="64" fill="#fff" stroke="#FF5A47" stroke-width="5"/><circle r="54" fill="none" stroke="#FF5A47" stroke-width="2" stroke-dasharray="3 4"/><g transform="translate(0 -14)" fill="none" stroke="#FF5A47" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"><path d="M-14 0h28a14 13 0 0 1-28 0z"/><path d="M5 -1l9-14"/></g><text y="26" text-anchor="middle" font-family="Nunito,sans-serif" font-size="13" font-weight="900" fill="#FF5A47">HÀ NỘI</text><text y="42" text-anchor="middle" font-family="Nunito,sans-serif" font-size="11" font-weight="900" fill="#FF5A47">23.11.2026</text></g></svg><div style="position:absolute;left:24px;right:24px;top:268px;text-align:center"><div style="font-size:30px;font-weight:900;color:#1E2A4A">Hoàn thành!</div><div style="font-size:16px;font-weight:750;color:#6A7390;margin-top:4px">+2 điểm cho <b style="color:#1E2A4A">Nhóm Đi Đâu Đó</b></div></div><div style="position:absolute;left:24px;top:350px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:12px;display:flex;gap:12px;align-items:center"><div style="position:relative;width:68px;height:88px;border-radius:12px;overflow:hidden;flex:none"><svg width="68" height="88" viewBox="0 0 375 88" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="88" fill="#C9ECFF"/><path d="M0 39.6h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v88H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="54.56" width="375" height="33.44" fill="#DDF7EC"/><g transform="translate(24 -215.44) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:4px;top:4px;width:22px;height:30px;border-radius:5px;overflow:hidden;box-shadow:0 0 0 1.5px #fff"><svg width="22" height="30" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div></div><div style="flex:1"><div style="font-size:15px;font-weight:900;color:#1E2A4A">Thử món mới ở quán chè Nhà Mây</div><div style="font-size:13px;font-weight:700;color:#6A7390;margin-top:4px">Nhóm “Nhóm Đi Đâu Đó” đã hoàn thành nhiệm vụ</div></div></div><div style="position:absolute;left:24px;top:470px;width:327px;border-radius:18px;background:#FFF1CC;padding:12px 14px;display:flex;gap:10px;align-items:center"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#A37400" stroke-width="2.1" stroke-linejoin="round"><rect x="3.5" y="9" width="17" height="11.5" rx="2"/><path d="M3 9h18v-3H3zM12 6v14.5M12 6c-1.5-3-5.5-3-5 0M12 6c1.5-3 5.5-3 5 0"/></svg><div style="flex:1;font-size:13.5px;font-weight:800;color:#1E2A4A">Nhóm nhận 1 voucher giảm 20% tại Quán chè Nhà Mây</div><span style="font-size:13.5px;font-weight:900;color:#E0402F">Xem</span></div><div style="position:absolute;left:24px;top:612px;width:327px;display:flex;gap:10px"><div class="btn-s" style="flex:1">Xem hộ chiếu</div><div class="btn-p" style="flex:1.2"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" style="margin-right:6px"><path d="M12 15V3.5M7.5 8L12 3.5 16.5 8M5 12.5V19a1.5 1.5 0 0 0 1.5 1.5h11A1.5 1.5 0 0 0 19 19v-6.5"/></svg>Chia sẻ</div></div><div style="position:absolute;left:0;right:0;top:690px;text-align:center;font-size:15.5px;font-weight:900;color:#6A7390">Về trang chủ</div><div class="hi"></div><span class="pin" style="left:92px;top:100px">1</span><span class="pin" style="left:8px;top:276px">2</span><span class="pin" style="left:8px;top:360px">3</span><span class="pin" style="left:8px;top:480px">4</span><span class="pin" style="left:8px;top:622px">5</span><span class="pin" style="left:200px;top:622px">6</span><span class="pin" style="left:110px;top:688px">7</span></div>
```

### 5.2 Trạng thái: Nhiệm vụ bí mật (tem hiếm) (`done-secret`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><svg width="375" height="320" viewBox="0 0 375 320" style="position:absolute;left:0;top:40px"><rect x="40" y="60" width="10" height="16" rx="3" fill="#FF5A47" transform="rotate(0 45 68)"/><rect x="90" y="30" width="10" height="16" rx="3" fill="#FFC83A" transform="rotate(37 95 38)"/><rect x="300" y="50" width="10" height="16" rx="3" fill="#2ED3A0" transform="rotate(74 305 58)"/><rect x="330" y="120" width="10" height="16" rx="3" fill="#4CB8FF" transform="rotate(111 335 128)"/><rect x="60" y="170" width="10" height="16" rx="3" fill="#2ED3A0" transform="rotate(148 65 178)"/><rect x="310" y="210" width="10" height="16" rx="3" fill="#FF5A47" transform="rotate(185 315 218)"/><rect x="150" y="20" width="10" height="16" rx="3" fill="#4CB8FF" transform="rotate(222 155 28)"/><rect x="240" y="26" width="10" height="16" rx="3" fill="#FF5A47" transform="rotate(259 245 34)"/><rect x="30" y="250" width="10" height="16" rx="3" fill="#FFC83A" transform="rotate(296 35 258)"/><rect x="345" y="270" width="10" height="16" rx="3" fill="#FFC83A" transform="rotate(333 350 278)"/></svg><svg width="160" height="160" viewBox="-80 -80 160 160" style="position:absolute;left:107px;top:92px"><g transform="rotate(-10)"><path d="M0 -66l19.4 39.3 43.4 6.3-31.4 30.6 7.4 43.2L0 33-38.8 53.4l7.4-43.2-31.4-30.6 43.4-6.3z" fill="#FFC83A" stroke="#1E2A4A" stroke-width="3" stroke-linejoin="round"/><text y="-4" text-anchor="middle" font-family="Nunito,sans-serif" font-size="15" font-weight="900" fill="#1E2A4A">TEM HIẾM</text><text y="16" text-anchor="middle" font-family="Nunito,sans-serif" font-size="12" font-weight="900" fill="#1E2A4A">23.11</text></g></svg><div style="position:absolute;left:24px;right:24px;top:268px;text-align:center"><div style="font-size:30px;font-weight:900;color:#1E2A4A">Hoàn thành!</div><div style="font-size:16px;font-weight:750;color:#6A7390;margin-top:4px">Tem hiếm và +2 điểm cho <b style="color:#1E2A4A">Nhóm Đi Đâu Đó</b></div></div><div style="position:absolute;left:24px;top:350px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:12px;display:flex;gap:12px;align-items:center"><div style="position:relative;width:68px;height:88px;border-radius:12px;overflow:hidden;flex:none"><svg width="68" height="88" viewBox="0 0 375 88" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="88" fill="#C9ECFF"/><path d="M0 39.6h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v88H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="54.56" width="375" height="33.44" fill="#DDF7EC"/><g transform="translate(24 -215.44) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:4px;top:4px;width:22px;height:30px;border-radius:5px;overflow:hidden;box-shadow:0 0 0 1.5px #fff"><svg width="22" height="30" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div></div><div style="flex:1"><div style="font-size:15px;font-weight:900;color:#1E2A4A">Ăn sáng ở một khu chợ chưa từng ghé</div><div style="font-size:13px;font-weight:700;color:#6A7390;margin-top:4px">Nhóm “Nhóm Đi Đâu Đó” đã hoàn thành nhiệm vụ</div></div></div><div style="position:absolute;left:24px;top:612px;width:327px;display:flex;gap:10px"><div class="btn-s" style="flex:1">Xem hộ chiếu</div><div class="btn-p" style="flex:1.2"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" style="margin-right:6px"><path d="M12 15V3.5M7.5 8L12 3.5 16.5 8M5 12.5V19a1.5 1.5 0 0 0 1.5 1.5h11A1.5 1.5 0 0 0 19 19v-6.5"/></svg>Chia sẻ</div></div><div style="position:absolute;left:0;right:0;top:690px;text-align:center;font-size:15.5px;font-weight:900;color:#6A7390">Về trang chủ</div><div class="hi"></div><span class="pin" style="left:92px;top:100px">8</span></div>
```

## 6. Mô tả thành phần

> APP-20 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Con tem | Ảnh động | Có | Không | Tem của nhiệm vụ | Hiệu ứng đóng tem. Hình tem theo độ khó như STT 5 của APP-22, kèm tên thành phố và ngày hoàn thành. |
| 2 | Tiêu đề và điểm | Text | Có | Không | “Hoàn thành!”; “+{điểm} điểm cho {tên nhóm}” |  |
| 3 | Thẻ ảnh kép | Thẻ thông tin | Có | Không | Ảnh kép, tên nhiệm vụ, dòng Nhóm “{tên nhóm}” đã hoàn thành nhiệm vụ | Không hiện hàng avatar thành viên (BR-06). Bấm mở APP-23. |
| 4 | Thẻ voucher | Thẻ + nút chữ | Nhiệm vụ tài trợ | Không | “Nhóm nhận 1 voucher {ưu đãi} tại {quán}, cả nhóm dùng chung”, “Xem” | “Xem” mở APP-32 Ví voucher. |
| 5 | Nút “Xem hộ chiếu” | Nút phụ | Có | Không | “Xem hộ chiếu” | Mở APP-22. |
| 6 | Nút “Chia sẻ” | Nút chính | Có | Không | “Chia sẻ” | Theo A1. |
| 7 | Nút “Về trang chủ” | Nút chữ | Có | Không | “Về trang chủ” | Mở APP-07. |
| 8 | Tem hiếm | Ảnh động | Nhiệm vụ bí mật | Không | Ngôi sao vàng “TEM HIẾM” |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Chia sẻ” | Bất kỳ | Tạo ảnh chia sẻ, mở bảng chia sẻ. |
| AC-02 | Bấm “Xem hộ chiếu” | Bất kỳ | Mở APP-22. |
| AC-03 | Bấm “Xem” voucher | Có voucher | Mở APP-32 Ví voucher. |
| AC-04 | Bấm “Về trang chủ” / Back | Bất kỳ | Mở APP-07. |

## 7b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Vừa gửi ảnh thành công ở APP-19 | APP-20 mở | Thấy hiệu ứng đóng tem, “Hoàn thành!”, số điểm, tên nhóm và ảnh kép vừa chụp; MVP không có thẻ voucher, tem hiếm (BR-01, QĐ-65) |
| AT-02 | Tên nhóm đã có chữ “Nhóm” | Xem thẻ ảnh kép | Ghi đúng dạng Nhóm “{tên nhóm}” đã hoàn thành nhiệm vụ, không có avatar thành viên (BR-06) |
| AT-03 | Đang ở APP-20 | Bấm “Chia sẻ” | Mở bảng chia sẻ của điện thoại với ảnh có ảnh kép, con tem, tên nhiệm vụ, logo; không hỏi xác nhận (A1, BR-02, BR-05) |
| AT-04 | Đang ở APP-20 | Bấm “Xem hộ chiếu” | Mở APP-22 (AC-02) |
| AT-05 | Đang ở APP-20 | Bấm “Về trang chủ”, Back hoặc vuốt lùi | Về APP-07, không quay lại APP-17 tới APP-19 (BR-04, AC-04) |
| AT-06 | Nhiệm vụ Dễ / Vừa / Khó không chọn hình tem | Xem con tem ở APP-20 và trên ảnh chia sẻ | Dễ dấu tròn có ghim, Vừa dấu chữ nhật có máy ảnh, Khó dấu 8 cạnh có ngôi sao (BR-01, STT 1) |
| AT-07 | Máy bật “Giảm chuyển động” | APP-20 mở | Con tem hiện ngay, không có hiệu ứng đóng tem và pháo giấy (mục 9) |
| AT-08 | Đang ở APP-20 | Bấm thẻ ảnh kép | Mở APP-23; thẻ có mũi tên và trình đọc màn hình đọc là nút “Xem chi tiết tem” |
| AT-09 | Nhiệm vụ có chọn hình tem | Xem con tem ở APP-20 và trên ảnh chia sẻ | Cả hai dùng hình của nhiệm vụ, tô màu theo độ khó (BR-01) |

## 8. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Kết quả hoàn thành: điểm, tem, thành viên của nhóm, voucher. |
| Tạo trên máy | Ảnh chia sẻ. |

## 9. Yêu cầu phi chức năng riêng

- Hiệu ứng mượt, không quá 2 giây, bỏ qua được bằng cách chạm màn hình. Máy bật “Giảm chuyển động” thì không chạy hiệu ứng.

## 10. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| mission_complete_view | Mở APP-20 | Điểm, có voucher hay không, bí mật hay không |
| complete_share | Bấm chia sẻ | Ứng dụng được chọn (nếu biết) |

## 11. Màn hình liên quan

- APP-19 – Xem lại ảnh và gửi (file `APP-19.md`)
- APP-22 – Hộ chiếu của tôi (file `APP-22.md`)
- APP-32 – Ví voucher (file `APP-32.md`)
- APP-33 – Chi tiết voucher (file `APP-33.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-23 – Chi tiết tem (file `APP-23.md`)

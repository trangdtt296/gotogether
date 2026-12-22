# APP-02 – Giới thiệu cách chơi

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bắt đầu và tài khoản
- **Màn hình làm gì:** Giải thích vòng chơi cho người mới trong 3 trang trượt.
- **Thành phần chính:** 3 trang: nhận nhiệm vụ tuần → đi cùng nhóm, chụp ảnh kép → nhận tem, đua top. Nút Bỏ qua, nút Bắt đầu.
- **Ghi chú từ danh sách màn hình:** Chỉ hiện lần đầu mở app; xem lại được từ Cài đặt.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-032) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, V-01, V-02.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-02 |
| Tên màn hình | Giới thiệu cách chơi (Onboarding) |
| Phân hệ | Bắt đầu và tài khoản |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng mở app lần đầu, chưa đăng nhập; hoặc người dùng mở lại từ Cài đặt |
| Màn hình trước | Mở app (màn khởi động hệ thống, QĐ-72; APP-01 đã bỏ), hoặc APP-42 Cài đặt |
| Màn hình tiếp theo | APP-03 Đăng nhập (khi mở từ APP-01); APP-42 Cài đặt (khi mở từ Cài đặt) |
| Màn hình liên quan | APP-01 (Bảng điều hướng BR-05) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-02 gồm 3 trang trượt, giải thích ngắn vòng chơi của GoTogether để người mới hiểu app trong khoảng 30 giây: nhận nhiệm vụ tuần, rủ bạn đi cùng và chụp ảnh kép, sưu tầm tem và đua top.

Màn hình có 2 cách mở. Cách 1: app tự mở cho người dùng chưa đăng nhập ở lần đầu mở app. Cách 2: người dùng tự mở lại bằng mục “Hướng dẫn cách chơi” trong Cài đặt (APP-42).

**Điều kiện trước**

- Cách 1: APP-01 xác định người dùng chưa đăng nhập và chưa xem giới thiệu (BR-05 của APP-01).
- Cách 2: người dùng đã đăng nhập và bấm “Hướng dẫn cách chơi” trong APP-42.

**Sự kiện kích hoạt**

- APP-01 chuyển sang APP-02.
- Người dùng bấm “Hướng dẫn cách chơi” trong APP-42.

**Kết quả sau khi hoàn thành**

- Cách 1: cờ “đã xem giới thiệu” được lưu trên máy; người dùng ở APP-03.
- Cách 2: người dùng quay lại APP-42; cờ không thay đổi.

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị trang 1.
2. Người dùng vuốt sang trái hoặc bấm “Tiếp”: app chuyển sang trang 2.
3. Người dùng vuốt sang trái hoặc bấm “Tiếp”: app chuyển sang trang 3. Nút “Bỏ qua” ẩn đi; nút chính đổi thành “Bắt đầu”.
4. Người dùng bấm “Bắt đầu”: app lưu cờ “đã xem giới thiệu” và chuyển tới APP-03.

### Luồng thay thế – A1. Bỏ qua giới thiệu

1. Ở trang 1 hoặc trang 2, người dùng bấm “Bỏ qua”.
2. App lưu cờ “đã xem giới thiệu” và chuyển tới APP-03.

### Luồng thay thế – A2. Quay lại trang trước

1. Ở trang 2 hoặc trang 3, người dùng vuốt sang phải hoặc bấm Back (Android): app về trang trước.
2. Khi về lại trang 1 hoặc 2, nút “Bỏ qua” hiện lại và nút chính là “Tiếp”.

### Luồng thay thế – A3. Mở từ Cài đặt

1. App hiển thị trang 1; luồng giống luồng chính.
2. Ở trang 3, nút chính là “Đã hiểu”. Bấm “Đã hiểu” hoặc “Bỏ qua”: app quay lại APP-42.
3. Ở trang 1, bấm Back (Android) hoặc vuốt lùi từ mép trái (iOS): app quay lại APP-42.

### Luồng thay thế – A4. Có link đang chờ mở

1. APP-01 đã lưu link (người dùng mở app từ link).
2. Khi người dùng bấm “Bắt đầu” hoặc “Bỏ qua”, app giữ nguyên link và chuyển tới APP-03. Link được mở sau khi đăng nhập, tạo hồ sơ xong.

### Luồng ngoại lệ – E1. App bị tắt giữa chừng

1. Người dùng tắt app khi chưa bấm “Bắt đầu” hay “Bỏ qua”: cờ chưa được lưu.
2. Lần mở app sau, APP-01 lại chuyển tới APP-02, bắt đầu từ trang 1.

### Luồng ngoại lệ – E2. Ảnh minh họa lỗi

1. Nếu ảnh minh họa không hiển thị được, app hiện khung màu nền nhạt thay cho ảnh. Tiêu đề, mô tả và các nút vẫn hoạt động bình thường.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Màn hình có đúng 3 trang, thứ tự cố định như bảng Nội dung từng trang. |
| BR-02 | Cờ “đã xem giới thiệu” chỉ được lưu khi người dùng bấm “Bắt đầu” hoặc “Bỏ qua” ở cách mở 1. Cách mở 2 không thay đổi cờ. |
| BR-03 | App không tự chuyển trang. Người dùng tự vuốt hoặc bấm nút. Trang trượt theo ngón tay; kéo quá 1/5 bề rộng màn hình thì chuyển trang, chưa đủ thì trang bật về chỗ cũ. |
| BR-04 | Không vòng lại: vuốt trái ở trang 3 và vuốt phải ở trang 1 không chuyển trang (chỉ có hiệu ứng nảy nhẹ). |
| BR-05 | Nội dung chữ và ảnh cố định trong app, admin không chỉnh được ở MVP. Muốn đổi nội dung phải phát hành bản app mới. |
| BR-06 | Màn hình hoạt động không cần mạng. |
| BR-07 | Ở cách mở 1, bấm Back (Android) tại trang 1 thì thoát app (không quay lại APP-01). |
| BR-08 | Giới hạn chữ: tiêu đề tối đa 30 ký tự, tối đa 2 dòng; mô tả tối đa 110 ký tự, tối đa 3 dòng ở cỡ chữ mặc định. |

### Nội dung từng trang

| Trang | Ảnh minh họa | Tiêu đề | Mô tả |
| --- | --- | --- | --- |
| Trang 1 | Bản đồ khu phố nhìn từ trên xuống (các ô phố, hồ xanh trời, cây xanh bạc hà), đường đi chấm đỏ nối 3 ghim xanh bạc hà, vàng, đỏ; nhãn “Tuần này”; bên dưới 3 vé nhiệm vụ xòe ra cùng màu với 3 ghim: Dễ +1 điểm (xanh bạc hà), Vừa +2 điểm (vàng), Khó +3 điểm (đỏ san hô) | Mỗi tuần, 3 nhiệm vụ mới | Đầu mỗi tuần có 3 nhiệm vụ mới, từ dễ tới khó, ngay tại thành phố bạn đang ở. |
| Trang 2 | Ảnh kép nghiêng nhẹ: ảnh camera sau là 3 người bạn mặc áo đỏ, vàng, xanh bạc hà dưới trời xanh, ảnh camera trước nhỏ ở góc trên; đồng hồ đếm ngược “01:42” và nhãn “Đã check-in” | Rủ bạn bè, đi cùng nhau | Rủ bạn bè lập nhóm cùng đi. Đến nơi, chụp một ảnh kép trong 2 phút là xong. |
| Trang 3 | Hộ chiếu bìa màu mực (xanh đen) mở ra (ghi “Hộ chiếu”, “Mùa 1”) với các con tem dùng biểu tượng thay chữ: cà phê, phố, chè, cây xanh, kem; 1 tem hiếm hình ngôi sao vàng; 2 ô tem trống có dấu +; bên dưới là bục xếp hạng 1-2-3 | Sưu tầm tem, đua top | Mỗi nhiệm vụ là một con tem trong hộ chiếu thành phố. Cuối mùa, bạn nhận poster của riêng mình để khoe bạn bè. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-02.jpg" width="250" alt="APP-02 – Trang giới thiệu đầu tiên">

_Trang giới thiệu đầu tiên_

### 5.1 Trạng thái: Trang 1 (`ob1`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;right:24px;top:58px;font-size:17px;font-weight:900;color:#E0402F">Bỏ qua</div><div style="position:absolute;left:24px;top:104px;width:327px;height:356px;border-radius:28px;overflow:hidden;box-shadow:0 0 0 1.5px #F0E4D2"><svg width="327" height="356" viewBox="0 0 327 356" aria-hidden="true"><defs><mask id="tkm114" maskUnits="userSpaceOnUse" x="-10" y="-10" width="134" height="96"><rect x="-10" y="-10" width="134" height="96" fill="#fff"/><circle cx="0" cy="38" r="8" fill="#000"/><circle cx="114" cy="38" r="8" fill="#000"/></mask><mask id="tkm108" maskUnits="userSpaceOnUse" x="-10" y="-10" width="128" height="96"><rect x="-10" y="-10" width="128" height="96" fill="#fff"/><circle cx="0" cy="38" r="8" fill="#000"/><circle cx="108" cy="38" r="8" fill="#000"/></mask></defs><rect width="327" height="356" fill="#FFFFFF"/>
<g fill="#FFEEDB"><rect x="-10" y="-10" width="104" height="78" rx="12"/><rect x="114" y="-10" width="98" height="78" rx="12"/><rect x="232" y="-10" width="110" height="78" rx="12"/><rect x="-10" y="88" width="104" height="70" rx="12"/><rect x="232" y="88" width="110" height="70" rx="12"/><rect x="-10" y="178" width="104" height="90" rx="12"/><rect x="114" y="178" width="98" height="90" rx="12"/><rect x="232" y="178" width="110" height="90" rx="12"/></g>
<rect x="114" y="88" width="98" height="70" rx="12" fill="#DDF7EC"/>
<path d="M128 124c0-14 14-24 32-24 12 0 18 6 30 6 10 0 14 8 14 16 0 14-14 24-34 24-12 0-16-6-26-6-10 0-16-6-16-16z" fill="#BDE6FF"/>
<path d="M146 118q7-5 14 0t14 0M156 132q7-5 14 0t14 0" fill="none" stroke="#7CC9F5" stroke-width="2.6" stroke-linecap="round"/>
<g fill="#8FE6C6"><circle cx="20" cy="112" r="11"/><circle cx="40" cy="128" r="9"/><circle cx="64" cy="110" r="12"/><circle cx="274" cy="24" r="10"/><circle cx="296" cy="40" r="8"/></g>
<g fill="none" stroke="#F5D2B0" stroke-width="2"><rect x="138" y="14" width="26" height="22" rx="4"/><rect x="170" y="14" width="26" height="22" rx="4"/><rect x="254" y="198" width="26" height="22" rx="4"/></g>
<path d="M34 78H104V168H222V122" fill="none" stroke="#FF5A47" stroke-width="4" stroke-dasharray="1 9" stroke-linecap="round"/>
<path d="M222 122V78H298" fill="none" stroke="#FF5A47" stroke-opacity=".35" stroke-width="4" stroke-dasharray="1 9" stroke-linecap="round"/>
<circle cx="34" cy="78" r="6" fill="#FFFFFF" stroke="#FF5A47" stroke-width="3"/>
<g transform="translate(104 140) scale(.55)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#2ED3A0"/><circle r="6" fill="#FFFFFF"/></g>
<g transform="translate(222 94) scale(.62)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FFC83A"/><circle r="6" fill="#FFFFFF"/></g>
<g transform="translate(298 50) scale(.55)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="6" fill="#FFFFFF"/></g>
<g transform="translate(18 18)"><rect width="88" height="30" rx="15" fill="#1E2A4A"/><text x="44" y="20" text-anchor="middle" font-family="Nunito,sans-serif" font-size="13" font-weight="800" fill="#FFF8EE">Tuần này</text></g>
<g transform="translate(12 250) rotate(-9)"><rect width="114" height="76" rx="14" fill="#2ED3A0" mask="url(#tkm114)"/><text x="20" y="34" font-family="Nunito,sans-serif" font-size="22" font-weight="900" fill="#1E2A4A">Dễ</text><text x="20" y="58" font-family="Nunito,sans-serif" font-size="14" font-weight="800" fill="#1E2A4A" fill-opacity=".75">+1 điểm</text></g>
<g transform="translate(208 234) rotate(9)"><rect width="108" height="76" rx="14" fill="#FF5A47" mask="url(#tkm108)"/><text x="34" y="34" font-family="Nunito,sans-serif" font-size="22" font-weight="900" fill="#FFFFFF">Khó</text><text x="34" y="58" font-family="Nunito,sans-serif" font-size="14" font-weight="800" fill="#FFFFFF" fill-opacity=".9">+3 điểm</text></g>
<g transform="translate(106 258)"><rect width="114" height="76" rx="14" fill="#FFC83A" mask="url(#tkm114)"/><text x="20" y="34" font-family="Nunito,sans-serif" font-size="22" font-weight="900" fill="#1E2A4A">Vừa</text><text x="20" y="58" font-family="Nunito,sans-serif" font-size="14" font-weight="800" fill="#1E2A4A" fill-opacity=".75">+2 điểm</text></g>
</svg></div><div style="position:absolute;left:24px;right:24px;top:484px"><div style="font-size:26px;font-weight:900;line-height:1.22;letter-spacing:-.01em;color:#1E2A4A">Mỗi tuần, 3 nhiệm vụ mới</div><div style="margin-top:8px;font-size:17px;font-weight:600;line-height:1.5;color:#6A7390">Đầu mỗi tuần có 3 nhiệm vụ mới, từ dễ tới khó, ngay tại thành phố bạn đang ở.</div></div><div style="position:absolute;left:0;right:0;top:690px;display:flex;gap:8px;justify-content:center"><i style="height:8px;border-radius:4px;width:28px;background:#FF5A47"></i><i style="height:8px;border-radius:4px;width:8px;background:#EBDCC8"></i><i style="height:8px;border-radius:4px;width:8px;background:#EBDCC8"></i></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Tiếp</div><div class="hi"></div><span class="pin" style="left:248px;top:56px">1</span><span class="pin" style="left:312px;top:116px">2</span><span class="pin" style="left:340px;top:486px">3</span><span class="pin" style="left:340px;top:526px">4</span><span class="pin" style="left:118px;top:682px">5</span><span class="pin" style="left:36px;top:740px">6</span><span class="pin" style="left:300px;top:420px">7</span></div>
```

### 5.2 Trạng thái: Trang 2 (`ob2`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;right:24px;top:58px;font-size:17px;font-weight:900;color:#E0402F">Bỏ qua</div><div style="position:absolute;left:24px;top:104px;width:327px;height:356px;border-radius:28px;overflow:hidden;box-shadow:0 0 0 1.5px #F0E4D2"><svg width="327" height="356" viewBox="0 0 327 356" aria-hidden="true"><defs><clipPath id="ph2"><rect width="226" height="272" rx="20"/></clipPath></defs><rect width="327" height="356" fill="#FFFFFF"/>
<circle cx="282" cy="62" r="26" fill="#FFC83A" fill-opacity=".9"/>
<path d="M34 82l3 8 8 3-8 3-3 8-3-8-8-3 8-3z" fill="#FFC83A"/><path d="M300 270l2.4 6 6 2.4-6 2.4-2.4 6-2.4-6-6-2.4 6-2.4z" fill="#FF5A47"/>
<g transform="translate(52 52) rotate(-4)"><g clip-path="url(#ph2)"><rect width="226" height="272" fill="#C9ECFF"/><path d="M0 150h22v-30h18v30h14v-46h22v46h18v-20h20v20h26v-38h18v38h22v-26h20v26h26v122H0z" fill="#1E2A4A" fill-opacity=".18"/><rect y="186" width="226" height="86" fill="#DDF7EC"/>
<path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g>
<rect width="226" height="272" rx="20" fill="none" stroke="#FFFFFF" stroke-width="7"/>
<g transform="translate(14 14)"><rect width="70" height="92" rx="14" fill="#FF5A47" stroke="#FFFFFF" stroke-width="4"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FFC83A"/></g></g>
<g transform="translate(196 24)"><rect width="104" height="36" rx="18" fill="#1E2A4A"/><circle cx="22" cy="18" r="8" fill="none" stroke="#FFF8EE" stroke-width="2.2"/><path d="M22 13.5V18l3 2M20 7.5h4" fill="none" stroke="#FFF8EE" stroke-width="2.2" stroke-linecap="round"/><text x="40" y="24" font-family="Nunito,sans-serif" font-size="16" font-weight="900" fill="#FFF8EE">01:42</text></g>
<g transform="translate(18 300)"><rect width="128" height="34" rx="17" fill="#FFFFFF" stroke="#F0E4D2" stroke-width="1.5"/><g transform="translate(20 10) scale(.42)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/></g><text x="38" y="22" font-family="Nunito,sans-serif" font-size="13" font-weight="800" fill="#1E2A4A">Đã check-in</text></g>
</svg></div><div style="position:absolute;left:24px;right:24px;top:484px"><div style="font-size:26px;font-weight:900;line-height:1.22;letter-spacing:-.01em;color:#1E2A4A">Rủ bạn bè, đi cùng nhau</div><div style="margin-top:8px;font-size:17px;font-weight:600;line-height:1.5;color:#6A7390">Rủ bạn bè lập nhóm cùng đi. Đến nơi, chụp một ảnh kép trong 2 phút là xong.</div></div><div style="position:absolute;left:0;right:0;top:690px;display:flex;gap:8px;justify-content:center"><i style="height:8px;border-radius:4px;width:8px;background:#EBDCC8"></i><i style="height:8px;border-radius:4px;width:28px;background:#FF5A47"></i><i style="height:8px;border-radius:4px;width:8px;background:#EBDCC8"></i></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Tiếp</div><div class="hi"></div></div>
```

### 5.3 Trạng thái: Trang 3 (mở lần đầu) (`ob3`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:104px;width:327px;height:356px;border-radius:28px;overflow:hidden;box-shadow:0 0 0 1.5px #F0E4D2"><svg width="327" height="356" viewBox="0 0 327 356" aria-hidden="true"><rect width="327" height="356" fill="#FFFFFF"/>
<g transform="translate(26 22)"><rect width="275" height="218" rx="16" fill="#1E2A4A"/><rect x="8" y="8" width="128" height="202" rx="10" fill="#FFF8EE"/><rect x="139" y="8" width="128" height="202" rx="10" fill="#FFF8EE"/><path d="M137.5 14v190" stroke="#F3D7C0" stroke-width="2"/><text x="22" y="32" font-family="Nunito,sans-serif" font-size="9.5" font-weight="900" letter-spacing="1.6" fill="#1E2A4A" fill-opacity=".5">HỘ CHIẾU</text><path d="M22 40h40" stroke="#1E2A4A" stroke-opacity=".2" stroke-width="1.5"/><text x="254" y="32" text-anchor="end" font-family="Nunito,sans-serif" font-size="9.5" font-weight="900" letter-spacing="1.6" fill="#1E2A4A" fill-opacity=".5">MÙA 1</text><g transform="translate(44 84) rotate(-10)"><circle r="23" fill="none" stroke="#FF5A47" stroke-width="3"/><circle r="17.5" fill="none" stroke="#FF5A47" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#FF5A47" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-8 -3h13v5a6.5 6.5 0 0 1-13 0z"/><path d="M5 -1h2.2a2.8 2.8 0 0 1 0 5.6H5"/><path d="M-4 -8q2-2 0-4M1 -8q2-2 0-4"/></g></g><g transform="translate(104 90) rotate(8)"><circle r="23" fill="none" stroke="#4CB8FF" stroke-width="3"/><circle r="17.5" fill="none" stroke="#4CB8FF" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#4CB8FF" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-9 9V-5l7-4v18M-2 9V-1h11v10M-6 -2v1M-6 3v1M3 3v1"/></g></g><g transform="translate(46 160) rotate(6)"><g><rect x="-18" y="-22" width="36" height="44" rx="1.5" fill="#FF5A47"/><g fill="#FFF8EE"><circle cx="-18" cy="-22" r="2.2"/><circle cx="-18" cy="22" r="2.2"/><circle cx="-12" cy="-22" r="2.2"/><circle cx="-12" cy="22" r="2.2"/><circle cx="-6" cy="-22" r="2.2"/><circle cx="-6" cy="22" r="2.2"/><circle cx="0" cy="-22" r="2.2"/><circle cx="0" cy="22" r="2.2"/><circle cx="6" cy="-22" r="2.2"/><circle cx="6" cy="22" r="2.2"/><circle cx="12" cy="-22" r="2.2"/><circle cx="12" cy="22" r="2.2"/><circle cx="18" cy="-22" r="2.2"/><circle cx="18" cy="22" r="2.2"/><circle cx="-18" cy="-16" r="2.2"/><circle cx="-18" cy="-10" r="2.2"/><circle cx="-18" cy="-4" r="2.2"/><circle cx="-18" cy="2" r="2.2"/><circle cx="-18" cy="8" r="2.2"/><circle cx="-18" cy="14" r="2.2"/><circle cx="18" cy="-16" r="2.2"/><circle cx="18" cy="-10" r="2.2"/><circle cx="18" cy="-4" r="2.2"/><circle cx="18" cy="2" r="2.2"/><circle cx="18" cy="8" r="2.2"/><circle cx="18" cy="14" r="2.2"/></g></g><rect x="-13" y="-17" width="26" height="34" rx="1.5" fill="none" stroke="#FFFFFF" stroke-opacity=".7" stroke-width="1" stroke-dasharray="1.6 1.8"/><g fill="none" stroke="#FFFFFF" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-10 0h20a10 9 0 0 1-20 0z"/><path d="M3 -1l7-10"/></g></g><g transform="translate(104 162) rotate(-6)"><circle r="23" fill="none" stroke="#FFC83A" stroke-width="3"/><circle r="17.5" fill="none" stroke="#FFC83A" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#2ED3A0" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M0 -12l7 9h-3.5l5.5 7h-18l5.5-7H-7z"/><path d="M0 4v7"/></g></g><g transform="translate(178 84) rotate(-8)"><path d="M0 -27l7.9 16.1 17.8 2.6-12.9 12.5 3 17.7L0 13.5-15.9 21.9l3-17.7-12.9-12.5 17.8-2.6z" fill="#FFC83A" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"/><path d="M0 -6l1.9 3.9 4.3.6-3.1 3 .7 4.3L0 3.8-3.8 5.8l.7-4.3-3.1-3 4.3-.6z" fill="#1E2A4A"/><path d="M26 -24l2 5M33 -12l5 1M-27 -22l-3 -4" stroke="#FF5A47" stroke-width="2.4" stroke-linecap="round"/></g><g transform="translate(236 88) rotate(10)"><g><rect x="-18" y="-22" width="36" height="44" rx="1.5" fill="#4CB8FF"/><g fill="#FFF8EE"><circle cx="-18" cy="-22" r="2.2"/><circle cx="-18" cy="22" r="2.2"/><circle cx="-12" cy="-22" r="2.2"/><circle cx="-12" cy="22" r="2.2"/><circle cx="-6" cy="-22" r="2.2"/><circle cx="-6" cy="22" r="2.2"/><circle cx="0" cy="-22" r="2.2"/><circle cx="0" cy="22" r="2.2"/><circle cx="6" cy="-22" r="2.2"/><circle cx="6" cy="22" r="2.2"/><circle cx="12" cy="-22" r="2.2"/><circle cx="12" cy="22" r="2.2"/><circle cx="18" cy="-22" r="2.2"/><circle cx="18" cy="22" r="2.2"/><circle cx="-18" cy="-16" r="2.2"/><circle cx="-18" cy="-10" r="2.2"/><circle cx="-18" cy="-4" r="2.2"/><circle cx="-18" cy="2" r="2.2"/><circle cx="-18" cy="8" r="2.2"/><circle cx="-18" cy="14" r="2.2"/><circle cx="18" cy="-16" r="2.2"/><circle cx="18" cy="-10" r="2.2"/><circle cx="18" cy="-4" r="2.2"/><circle cx="18" cy="2" r="2.2"/><circle cx="18" cy="8" r="2.2"/><circle cx="18" cy="14" r="2.2"/></g></g><rect x="-13" y="-17" width="26" height="34" rx="1.5" fill="none" stroke="#FFFFFF" stroke-opacity=".8" stroke-width="1" stroke-dasharray="1.6 1.8"/><g fill="none" stroke="#FFFFFF" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-6 0l6 11 6-11"/><circle cy="-5" r="6"/></g></g><g transform="translate(178 162)"><rect x="-21" y="-24" width="42" height="48" rx="8" fill="none" stroke="#E8D6BE" stroke-width="2" stroke-dasharray="5 4"/><path d="M0 -6v12M-6 0h12" stroke="#E8D6BE" stroke-width="2.6" stroke-linecap="round"/></g><g transform="translate(236 162)"><rect x="-21" y="-24" width="42" height="48" rx="8" fill="none" stroke="#E8D6BE" stroke-width="2" stroke-dasharray="5 4"/><path d="M0 -6v12M-6 0h12" stroke="#E8D6BE" stroke-width="2.6" stroke-linecap="round"/></g></g>
<g transform="translate(86 262)"><rect x="0" y="34" width="50" height="56" rx="6" fill="#FFC83A"/><rect x="52" y="10" width="52" height="80" rx="6" fill="#FF5A47"/><rect x="106" y="50" width="50" height="40" rx="6" fill="#4CB8FF"/>
<text x="25" y="70" text-anchor="middle" font-family="Nunito,sans-serif" font-size="22" font-weight="900" fill="#1E2A4A">2</text><text x="78" y="52" text-anchor="middle" font-family="Nunito,sans-serif" font-size="24" font-weight="900" fill="#FFFFFF">1</text><text x="131" y="78" text-anchor="middle" font-family="Nunito,sans-serif" font-size="20" font-weight="900" fill="#FFFFFF">3</text>
<path d="M78 -12l4 8 9 1.3-6.5 6.2 1.6 8.9-8.1-4.3-8.1 4.3 1.6-8.9-6.5-6.2 9-1.3z" fill="#FFC83A"/><rect x="-12" y="90" width="180" height="4" rx="2" fill="#F0E4D2"/></g>
<circle cx="44" cy="290" r="4" fill="#FF5A47"/><circle cx="290" cy="270" r="5" fill="#FFC83A"/><circle cx="276" cy="320" r="4" fill="#2ED3A0"/><circle cx="60" cy="330" r="3.5" fill="#4CB8FF"/>
</svg></div><div style="position:absolute;left:24px;right:24px;top:484px"><div style="font-size:26px;font-weight:900;line-height:1.22;letter-spacing:-.01em;color:#1E2A4A">Sưu tầm tem, đua top</div><div style="margin-top:8px;font-size:17px;font-weight:600;line-height:1.5;color:#6A7390">Mỗi nhiệm vụ là một con tem trong hộ chiếu thành phố. Cuối mùa, bạn nhận poster của riêng mình để khoe bạn bè.</div></div><div style="position:absolute;left:0;right:0;top:690px;display:flex;gap:8px;justify-content:center"><i style="height:8px;border-radius:4px;width:8px;background:#EBDCC8"></i><i style="height:8px;border-radius:4px;width:8px;background:#EBDCC8"></i><i style="height:8px;border-radius:4px;width:28px;background:#FF5A47"></i></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Bắt đầu<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#FFFFFF" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round" style="margin-left:8px"><path d="M5 12h14M13 6l6 6-6 6"/></svg></div><div class="hi"></div><span class="pin" style="left:36px;top:740px">6</span></div>
```

### 5.4 Trạng thái: Trang 3 (mở từ Cài đặt) (`ob3-settings`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:104px;width:327px;height:356px;border-radius:28px;overflow:hidden;box-shadow:0 0 0 1.5px #F0E4D2"><svg width="327" height="356" viewBox="0 0 327 356" aria-hidden="true"><rect width="327" height="356" fill="#FFFFFF"/>
<g transform="translate(26 22)"><rect width="275" height="218" rx="16" fill="#1E2A4A"/><rect x="8" y="8" width="128" height="202" rx="10" fill="#FFF8EE"/><rect x="139" y="8" width="128" height="202" rx="10" fill="#FFF8EE"/><path d="M137.5 14v190" stroke="#F3D7C0" stroke-width="2"/><text x="22" y="32" font-family="Nunito,sans-serif" font-size="9.5" font-weight="900" letter-spacing="1.6" fill="#1E2A4A" fill-opacity=".5">HỘ CHIẾU</text><path d="M22 40h40" stroke="#1E2A4A" stroke-opacity=".2" stroke-width="1.5"/><text x="254" y="32" text-anchor="end" font-family="Nunito,sans-serif" font-size="9.5" font-weight="900" letter-spacing="1.6" fill="#1E2A4A" fill-opacity=".5">MÙA 1</text><g transform="translate(44 84) rotate(-10)"><circle r="23" fill="none" stroke="#FF5A47" stroke-width="3"/><circle r="17.5" fill="none" stroke="#FF5A47" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#FF5A47" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-8 -3h13v5a6.5 6.5 0 0 1-13 0z"/><path d="M5 -1h2.2a2.8 2.8 0 0 1 0 5.6H5"/><path d="M-4 -8q2-2 0-4M1 -8q2-2 0-4"/></g></g><g transform="translate(104 90) rotate(8)"><circle r="23" fill="none" stroke="#4CB8FF" stroke-width="3"/><circle r="17.5" fill="none" stroke="#4CB8FF" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#4CB8FF" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-9 9V-5l7-4v18M-2 9V-1h11v10M-6 -2v1M-6 3v1M3 3v1"/></g></g><g transform="translate(46 160) rotate(6)"><g><rect x="-18" y="-22" width="36" height="44" rx="1.5" fill="#FF5A47"/><g fill="#FFF8EE"><circle cx="-18" cy="-22" r="2.2"/><circle cx="-18" cy="22" r="2.2"/><circle cx="-12" cy="-22" r="2.2"/><circle cx="-12" cy="22" r="2.2"/><circle cx="-6" cy="-22" r="2.2"/><circle cx="-6" cy="22" r="2.2"/><circle cx="0" cy="-22" r="2.2"/><circle cx="0" cy="22" r="2.2"/><circle cx="6" cy="-22" r="2.2"/><circle cx="6" cy="22" r="2.2"/><circle cx="12" cy="-22" r="2.2"/><circle cx="12" cy="22" r="2.2"/><circle cx="18" cy="-22" r="2.2"/><circle cx="18" cy="22" r="2.2"/><circle cx="-18" cy="-16" r="2.2"/><circle cx="-18" cy="-10" r="2.2"/><circle cx="-18" cy="-4" r="2.2"/><circle cx="-18" cy="2" r="2.2"/><circle cx="-18" cy="8" r="2.2"/><circle cx="-18" cy="14" r="2.2"/><circle cx="18" cy="-16" r="2.2"/><circle cx="18" cy="-10" r="2.2"/><circle cx="18" cy="-4" r="2.2"/><circle cx="18" cy="2" r="2.2"/><circle cx="18" cy="8" r="2.2"/><circle cx="18" cy="14" r="2.2"/></g></g><rect x="-13" y="-17" width="26" height="34" rx="1.5" fill="none" stroke="#FFFFFF" stroke-opacity=".7" stroke-width="1" stroke-dasharray="1.6 1.8"/><g fill="none" stroke="#FFFFFF" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-10 0h20a10 9 0 0 1-20 0z"/><path d="M3 -1l7-10"/></g></g><g transform="translate(104 162) rotate(-6)"><circle r="23" fill="none" stroke="#FFC83A" stroke-width="3"/><circle r="17.5" fill="none" stroke="#FFC83A" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#2ED3A0" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M0 -12l7 9h-3.5l5.5 7h-18l5.5-7H-7z"/><path d="M0 4v7"/></g></g><g transform="translate(178 84) rotate(-8)"><path d="M0 -27l7.9 16.1 17.8 2.6-12.9 12.5 3 17.7L0 13.5-15.9 21.9l3-17.7-12.9-12.5 17.8-2.6z" fill="#FFC83A" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"/><path d="M0 -6l1.9 3.9 4.3.6-3.1 3 .7 4.3L0 3.8-3.8 5.8l.7-4.3-3.1-3 4.3-.6z" fill="#1E2A4A"/><path d="M26 -24l2 5M33 -12l5 1M-27 -22l-3 -4" stroke="#FF5A47" stroke-width="2.4" stroke-linecap="round"/></g><g transform="translate(236 88) rotate(10)"><g><rect x="-18" y="-22" width="36" height="44" rx="1.5" fill="#4CB8FF"/><g fill="#FFF8EE"><circle cx="-18" cy="-22" r="2.2"/><circle cx="-18" cy="22" r="2.2"/><circle cx="-12" cy="-22" r="2.2"/><circle cx="-12" cy="22" r="2.2"/><circle cx="-6" cy="-22" r="2.2"/><circle cx="-6" cy="22" r="2.2"/><circle cx="0" cy="-22" r="2.2"/><circle cx="0" cy="22" r="2.2"/><circle cx="6" cy="-22" r="2.2"/><circle cx="6" cy="22" r="2.2"/><circle cx="12" cy="-22" r="2.2"/><circle cx="12" cy="22" r="2.2"/><circle cx="18" cy="-22" r="2.2"/><circle cx="18" cy="22" r="2.2"/><circle cx="-18" cy="-16" r="2.2"/><circle cx="-18" cy="-10" r="2.2"/><circle cx="-18" cy="-4" r="2.2"/><circle cx="-18" cy="2" r="2.2"/><circle cx="-18" cy="8" r="2.2"/><circle cx="-18" cy="14" r="2.2"/><circle cx="18" cy="-16" r="2.2"/><circle cx="18" cy="-10" r="2.2"/><circle cx="18" cy="-4" r="2.2"/><circle cx="18" cy="2" r="2.2"/><circle cx="18" cy="8" r="2.2"/><circle cx="18" cy="14" r="2.2"/></g></g><rect x="-13" y="-17" width="26" height="34" rx="1.5" fill="none" stroke="#FFFFFF" stroke-opacity=".8" stroke-width="1" stroke-dasharray="1.6 1.8"/><g fill="none" stroke="#FFFFFF" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-6 0l6 11 6-11"/><circle cy="-5" r="6"/></g></g><g transform="translate(178 162)"><rect x="-21" y="-24" width="42" height="48" rx="8" fill="none" stroke="#E8D6BE" stroke-width="2" stroke-dasharray="5 4"/><path d="M0 -6v12M-6 0h12" stroke="#E8D6BE" stroke-width="2.6" stroke-linecap="round"/></g><g transform="translate(236 162)"><rect x="-21" y="-24" width="42" height="48" rx="8" fill="none" stroke="#E8D6BE" stroke-width="2" stroke-dasharray="5 4"/><path d="M0 -6v12M-6 0h12" stroke="#E8D6BE" stroke-width="2.6" stroke-linecap="round"/></g></g>
<g transform="translate(86 262)"><rect x="0" y="34" width="50" height="56" rx="6" fill="#FFC83A"/><rect x="52" y="10" width="52" height="80" rx="6" fill="#FF5A47"/><rect x="106" y="50" width="50" height="40" rx="6" fill="#4CB8FF"/>
<text x="25" y="70" text-anchor="middle" font-family="Nunito,sans-serif" font-size="22" font-weight="900" fill="#1E2A4A">2</text><text x="78" y="52" text-anchor="middle" font-family="Nunito,sans-serif" font-size="24" font-weight="900" fill="#FFFFFF">1</text><text x="131" y="78" text-anchor="middle" font-family="Nunito,sans-serif" font-size="20" font-weight="900" fill="#FFFFFF">3</text>
<path d="M78 -12l4 8 9 1.3-6.5 6.2 1.6 8.9-8.1-4.3-8.1 4.3 1.6-8.9-6.5-6.2 9-1.3z" fill="#FFC83A"/><rect x="-12" y="90" width="180" height="4" rx="2" fill="#F0E4D2"/></g>
<circle cx="44" cy="290" r="4" fill="#FF5A47"/><circle cx="290" cy="270" r="5" fill="#FFC83A"/><circle cx="276" cy="320" r="4" fill="#2ED3A0"/><circle cx="60" cy="330" r="3.5" fill="#4CB8FF"/>
</svg></div><div style="position:absolute;left:24px;right:24px;top:484px"><div style="font-size:26px;font-weight:900;line-height:1.22;letter-spacing:-.01em;color:#1E2A4A">Sưu tầm tem, đua top</div><div style="margin-top:8px;font-size:17px;font-weight:600;line-height:1.5;color:#6A7390">Mỗi nhiệm vụ là một con tem trong hộ chiếu thành phố. Cuối mùa, bạn nhận poster của riêng mình để khoe bạn bè.</div></div><div style="position:absolute;left:0;right:0;top:690px;display:flex;gap:8px;justify-content:center"><i style="height:8px;border-radius:4px;width:8px;background:#EBDCC8"></i><i style="height:8px;border-radius:4px;width:8px;background:#EBDCC8"></i><i style="height:8px;border-radius:4px;width:28px;background:#FF5A47"></i></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Đã hiểu<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#FFFFFF" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round" style="margin-left:8px"><path d="M5 12h14M13 6l6 6-6 6"/></svg></div><div class="hi"></div></div>
```

## 6. Mô tả thành phần

> APP-02 không có ô nhập liệu. Mọi thành phần đều chỉ hiển thị, người dùng không sửa được.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nút “Bỏ qua” | Nút chữ | Có ở trang 1, 2; ẩn ở trang 3 | Không | “Bỏ qua” | Góc trên bên phải. |
| 2 | Hình minh họa | Ảnh | Có | Không | Theo bảng Nội dung từng trang | Đóng gói sẵn trong app, dung lượng nhẹ để không làm chậm app. Có mô tả thay thế cho trình đọc màn hình. |
| 3 | Tiêu đề | Text | Có | Không | Theo bảng Nội dung từng trang | Tối đa 30 ký tự, tối đa 2 dòng. |
| 4 | Mô tả | Text | Có | Không | Theo bảng Nội dung từng trang | Tối đa 110 ký tự, tối đa 3 dòng. Khi người dùng đặt cỡ chữ hệ thống lớn, được xuống thêm dòng, không bị cắt chữ. |
| 5 | Chỉ báo trang | 3 chấm | Có | Không | Trang 1 đang chọn | Đánh dấu trang đang xem. Chỉ hiển thị, bấm không có tác dụng. |
| 6 | Nút chính | Nút | Có | Không | “Tiếp” ở trang 1, 2; “Bắt đầu” (mở lần đầu) hoặc “Đã hiểu” (mở từ Cài đặt) ở trang 3 | Ở cuối màn hình, rộng gần hết chiều ngang. |
| 7 | Vùng vuốt | Cử chỉ | Có | Không |  | Phần hình minh họa, tiêu đề và mô tả nhận cử chỉ vuốt trái, vuốt phải. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Vuốt sang trái | Đang ở trang 1 hoặc 2 | Chuyển sang trang kế tiếp với hiệu ứng trượt 300 ms. |
| AC-02 | Vuốt sang phải | Đang ở trang 2 hoặc 3 | Về trang trước với hiệu ứng trượt 300 ms. |
| AC-03 | Bấm “Tiếp” | Đang ở trang 1 hoặc 2 | Giống AC-01. |
| AC-04 | Bấm “Bỏ qua” | Đang ở trang 1 hoặc 2 | Cách mở 1: lưu cờ “đã xem giới thiệu”, chuyển tới APP-03. Cách mở 2: quay lại APP-42. |
| AC-05 | Bấm “Bắt đầu” | Trang 3, cách mở 1 | Lưu cờ “đã xem giới thiệu”, chuyển tới APP-03 (giữ link đang chờ mở nếu có). |
| AC-06 | Bấm “Đã hiểu” | Trang 3, cách mở 2 | Quay lại APP-42. |
| AC-07 | Bấm Back (Android) hoặc vuốt lùi từ mép trái (iOS) | Trang 2 hoặc 3 | Về trang trước. |
| AC-08 | Bấm Back (Android) hoặc vuốt lùi từ mép trái (iOS) | Trang 1 | Cách mở 1: thoát app. Cách mở 2: quay lại APP-42. |
| AC-09 | Vuốt sang trái ở trang 3, vuốt sang phải ở trang 1 |  | Không chuyển trang, chỉ có hiệu ứng nảy nhẹ. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Lưu cờ “đã xem giới thiệu” | Chỉ lưu khi bấm “Bắt đầu” hoặc “Bỏ qua” ở cách mở 1; lưu xong mới chuyển màn hình. | Nếu lưu thất bại, app vẫn chuyển tới APP-03; lần mở app sau người dùng có thể thấy lại APP-02. Không hiện thông báo. |
| V-02 | Độ dài nội dung | Tiêu đề tối đa 30 ký tự, mô tả tối đa 110 ký tự. | Kiểm tra khi thiết kế và kiểm thử, không kiểm tra lúc app chạy. |

## 9. Thông báo

APP-02 không có thông báo lỗi, popup hay toast.

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Mở app lần đầu, chưa đăng nhập | Vào APP-02 | Thấy trang 1 “Mỗi tuần, 3 nhiệm vụ mới”, 3 chấm chỉ báo, “Bỏ qua” ở góc trên, nút “Tiếp” (BR-01) |
| AT-02 | Đang ở trang 1 | Bấm “Tiếp” hai lần, hoặc vuốt trái hai lần | Sang trang 2 rồi trang 3; trang 3 ẩn “Bỏ qua” và nút chính là “Bắt đầu” (AC-01, AC-03) |
| AT-03 | Đang ở trang 3, mở lần đầu | Bấm “Bắt đầu” | Lưu cờ “đã xem giới thiệu” và chuyển tới APP-03 (AC-05, BR-02) |
| AT-04 | Đang ở trang 1 hoặc 2, mở lần đầu | Bấm “Bỏ qua” | Lưu cờ “đã xem giới thiệu” và chuyển tới APP-03 (A1, AC-04) |
| AT-05 | Đang ở trang 2 hoặc 3 | Vuốt phải, hoặc bấm Back (Android) | Về trang trước; về trang 1, 2 thì “Bỏ qua” hiện lại và nút chính là “Tiếp” (A2, AC-02, AC-07) |
| AT-06 | Đang ở trang 3 hoặc trang 1 | Vuốt trái ở trang 3, vuốt phải ở trang 1 | Không chuyển trang (BR-04, AC-09) |
| AT-07 | Mở lần đầu, đang ở trang 1 | Bấm Back (Android) | Thoát app, không quay lại APP-01 (BR-07, AC-08) |
| AT-08 | Mở lần đầu, tắt app khi chưa bấm “Bắt đầu” hay “Bỏ qua” | Mở app lại | Cờ chưa được lưu nên APP-01 đưa tới APP-02, bắt đầu từ trang 1 (E1) |
| AT-09 | Mở lần đầu, lưu cờ thất bại | Bấm “Bắt đầu” | Vẫn chuyển tới APP-03, không hiện thông báo (V-01) |
| AT-10 | Đã đăng nhập, mở “Hướng dẫn cách chơi” ở APP-42 | Đi hết 3 trang | Trang 3 có nút “Đã hiểu”; bấm “Đã hiểu” hoặc “Bỏ qua” thì về APP-42, cờ “đã xem giới thiệu” không đổi (A3, AC-06, BR-02) |
| AT-11 | Mở từ APP-42, đang ở trang 1 | Bấm Back (Android) hoặc vuốt lùi từ mép trái (iOS) | Quay lại APP-42 (A3, AC-08) |
| AT-12 | Có link đang chờ mở | Bấm “Bắt đầu” hoặc “Bỏ qua” | Chuyển tới APP-03 và giữ nguyên link để mở sau khi đăng nhập, tạo hồ sơ xong (A4) |
| AT-13 | Mất mạng | Mở APP-02 và đi hết 3 trang | Hoạt động bình thường, không hiện banner lỗi (BR-06) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Lưu trên điện thoại | Cờ “đã xem giới thiệu”, link đang chờ mở (nếu có, do APP-01 lưu). |
| Đóng gói trong app | 3 ảnh minh họa, tiêu đề, mô tả của 3 trang. |

## 11. Yêu cầu phi chức năng riêng

- Trình đọc màn hình đọc theo thứ tự: tiêu đề, mô tả, “Trang 1 trên 3”, nút chính; nút “Bỏ qua” đọc là “Bỏ qua giới thiệu”.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| onboarding_view | Mỗi khi một trang hiện ra | Số trang (1–3), cách mở (launch / settings; launch = mở app, QĐ-72) |
| onboarding_skip | Bấm “Bỏ qua” | Trang đang đứng |
| onboarding_complete | Bấm “Bắt đầu” hoặc “Đã hiểu” | Cách mở, tổng thời gian xem (giây) |

## 13. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Hình minh họa hiện là bản vector dựng theo bộ nhận diện, đủ dùng cho demo. Khi làm thật có thể thay bằng bản vẽ của designer, giữ nguyên bố cục và bảng màu.
2. Có cần thêm trang giới thiệu Premium hay chung kết mùa không? Hiện BA giữ 3 trang để người mới vào app nhanh.

## 14. Màn hình liên quan

- APP-01 – Màn hình chờ (file `APP-01.md`) – (đã bỏ, QĐ-72)
- APP-42 – Cài đặt (file `APP-42.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)

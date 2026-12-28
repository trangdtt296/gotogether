# APP-23 – Chi tiết tem

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Hộ chiếu, tem và poster
- **Màn hình làm gì:** Xem lại một lần đi chơi.
- **Thành phần chính:** Ảnh kép, con tem, ngày giờ, địa điểm, dòng Nhóm “{tên nhóm}” đã hoàn thành nhiệm vụ, điểm, nút Chia sẻ, nút Tải ảnh.
- **Ghi chú từ danh sách màn hình:** Người đã rời nhóm vẫn xem đủ ảnh kép của các tem đạt trước khi rời; chỉ mất quyền xem Album nhóm.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-082) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, V-01, V-02.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-23 |
| Tên màn hình | Chi tiết tem |
| Phân hệ | Hộ chiếu, tem và poster |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người có tem này trong Hộ chiếu của tôi: thành viên hiện tại của nhóm và người đã rời nhóm (đều xem đủ ảnh kép của tem) |
| Màn hình trước | APP-22, APP-24, APP-45, APP-20, APP-09 (Xem tem) |
| Màn hình liên quan | APP-24 Album ảnh nhóm (tải cả mùa) |
| Màn hình tiếp theo | APP-09 (Xem nhiệm vụ), bảng chia sẻ |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-23 cho xem lại một lần đi chơi: ảnh kép, con tem, nhiệm vụ, thời gian, địa điểm và nhóm đã hoàn thành. Từ đây người dùng tải ảnh hoặc chia sẻ.

**Điều kiện trước**

- Người dùng được quyền xem tem (BR-01).

**Sự kiện kích hoạt**

- Bấm một con tem hoặc ảnh ở APP-22, APP-24, APP-45; bấm “Xem tem” ở APP-09.

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị ảnh kép lớn ở phần trên, con tem chồng ở góc dưới bên phải.
2. Phần dưới: nhãn độ khó, điểm, tuần; tên nhiệm vụ; thời gian và địa điểm; dòng Nhóm “{tên nhóm}” đã hoàn thành nhiệm vụ (BR-04); nút “Tải ảnh” và “Xem nhiệm vụ”.
3. Vuốt ảnh sang trái để xem tem đạt sau, sang phải để xem tem đạt trước, trong cùng thành phố, tính mọi mùa.

### Luồng thay thế – A1. Tải ảnh

1. Bấm “Tải ảnh”: lưu ảnh kép vào thư viện ảnh; xin quyền lưu ảnh nếu cần.

### Luồng thay thế – A2. Chia sẻ

1. Bấm chia sẻ: tạo ảnh chia sẻ như APP-20 và mở bảng chia sẻ.

### Luồng thay thế – A3. Tem hiếm

1. Con tem là ngôi sao vàng; nhãn thêm “Bí mật”, “Tem hiếm”.

### Luồng thay thế – A4. Tem của nhóm đã rời

1. Người dùng không còn là thành viên của nhóm ở lần đó (tự rời, bị xóa hoặc nhóm đã giải tán): ảnh kép, con tem, ngày giờ, địa điểm, nhiệm vụ vẫn hiện đầy đủ như bình thường; nút “Tải ảnh” và chia sẻ vẫn dùng được (BR-01).
2. Dưới ảnh có dòng chú thích MSG-23-04 cho biết ảnh chụp trước khi rời nhóm. Không có nút mở Album nhóm (APP-24) vì người đã rời không còn quyền xem album.

### Luồng ngoại lệ – E1. Không có quyền xem

1. Mở tem của nhóm không liên quan tới mình (ví dụ link cũ): MSG-23-02 và quay lại.

### Luồng ngoại lệ – E2. Ảnh đã bị ẩn do vi phạm

1. Hiện khung xám “Ảnh đã bị ẩn” thay ảnh; tem và điểm theo quyết định của admin (ADM-15).

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Quyền xem: ảnh kép đi kèm con tem. Ai có tem trong Hộ chiếu của tôi (APP-22) thì xem được chi tiết tem kèm ảnh kép, kể cả khi đã rời nhóm, bị xóa khỏi nhóm hoặc nhóm đã giải tán; ảnh không bị khóa hay che. Người đã rời chỉ xem lại được ảnh của các tem đạt trước thời điểm rời; ảnh nhóm phát sinh sau khi rời và Album nhóm (APP-24) không còn xem, tải được. Nút “Tải ảnh” và “Chia sẻ” vẫn hiện. |
| BR-02 | Ảnh trong app chỉ người có quyền ở BR-01 xem được; không có trang công khai. |
| BR-03 | Mọi thành viên tải ảnh thoải mái, không giới hạn số lần, không phân biệt tài khoản thường hay Premium. Ảnh tải về có logo nhỏ GoTogether ở góc dưới trái. |
| BR-04 | Phần thông tin không hiện avatar hay tên từng thành viên có mặt; thay bằng dòng Nhóm “{tên nhóm}” đã hoàn thành nhiệm vụ. Tem của nhóm đã rời (A4) dùng tên nhóm cũ: Nhóm “{tên nhóm cũ}” đã hoàn thành nhiệm vụ. Cách ghi cố định: chữ “Nhóm” rồi tên nhóm đặt trong nháy kép, kể cả khi tên nhóm đã có chữ “Nhóm” (ví dụ: Nhóm “Nhóm Đi Đâu Đó” đã hoàn thành nhiệm vụ; Nhóm “Team Bánh Mì” đã hoàn thành nhiệm vụ). |
| BR-05 | Màn hình không có nút “…” và không có báo cáo ảnh. |
| BR-06 | Khi một thành viên xóa tài khoản, ảnh kép, tem và dữ liệu liên quan tới nhóm vẫn được giữ nguyên; ở những nơi còn hiện tên thành viên (ví dụ danh sách thành viên APP-15), người đã xóa tài khoản hiện là “Người dùng đã rời đi”. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-23.jpg" width="250" alt="APP-23 – Tem đã nhận">

_Tem đã nhận_

### 5.1 Trạng thái: Mặc định (`stamp`)

```html
<div class="screen" style="background:#FFF8EE"><div style="position:absolute;left:0;top:0;width:375px;height:520px;overflow:hidden"><svg width="375" height="520" viewBox="0 0 375 520" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="520" fill="#C9ECFF"/><path d="M0 234h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v520H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="322.4" width="375" height="197.6" fill="#DDF7EC"/><g transform="translate(24 52.39999999999998) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:16px;top:108px;width:110px;height:146px;border-radius:18px;overflow:hidden;box-shadow:0 0 0 3px #fff"><svg width="110" height="146" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div></div><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;right:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M12 15V3.5M7.5 8L12 3.5 16.5 8M5 12.5V19a1.5 1.5 0 0 0 1.5 1.5h11A1.5 1.5 0 0 0 19 19v-6.5"/></svg></div><div style="position:absolute;right:20px;top:420px"><svg width="96" height="96" viewBox="-34 -34 68 68"><g transform="rotate(-10)"><circle r="27" fill="#fff" stroke="#E6A000" stroke-width="3"/><circle r="21" fill="none" stroke="#E6A000" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#E6A000" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-8 -3h13v5a6.5 6.5 0 0 1-13 0z"/><path d="M5 -1h2.2a2.8 2.8 0 0 1 0 5.6H5"/><path d="M-4 -8q2-2 0-4M1 -8q2-2 0-4"/></g></g></svg></div><div style="position:absolute;left:0;right:0;top:500px;bottom:0;background:#FFF8EE;border-radius:28px 28px 0 0;padding:20px 24px 0;box-sizing:border-box"><div style="display:flex;gap:6px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">+2 điểm</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#F4EADB;color:#6A7390;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tuần 5</span></div><div style="font-size:21px;font-weight:900;color:#1E2A4A;margin-top:8px">Thử món mới ở quán chè Nhà Mây</div><div style="font-size:13.5px;font-weight:700;color:#6A7390;margin-top:4px">19:42, Thứ Bảy 15/11/2026, Quán chè Nhà Mây, Hoàn Kiếm</div><div style="margin-top:12px;font-size:14px;font-weight:850;color:#1E2A4A">Nhóm “Nhóm Đi Đâu Đó” đã hoàn thành nhiệm vụ</div><div style="display:flex;gap:10px;margin-top:16px"><div class="btn-s" style="flex:1;height:48px;font-size:16px"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" style="margin-right:6px"><path d="M12 4v11M7.5 10.5L12 15l4.5-4.5M5 19.5h14"/></svg>Tải ảnh</div><div class="btn-p" style="flex:1;height:48px;font-size:16px">Xem nhiệm vụ</div></div></div><div class="hi"></div><span class="pin" style="left:8px;top:54px">1</span><span class="pin" style="left:300px;top:54px">2</span><span class="pin" style="left:130px;top:112px">3</span><span class="pin" style="left:230px;top:430px">4</span><span class="pin" style="left:8px;top:520px">5</span><span class="pin" style="left:8px;top:610px">6</span><span class="pin" style="left:8px;top:668px">7</span></div>
```

### 5.2 Trạng thái: A4 Tem của nhóm đã rời: ảnh kép vẫn hiện đủ, chú thích MSG-23-04 (`stamp-left`)

```html
<div class="screen" style="background:#FFF8EE"><div style="position:absolute;left:0;top:0;width:375px;height:520px;overflow:hidden"><svg width="375" height="520" viewBox="0 0 375 520" preserveAspectRatio="xMidYMid slice" style="position:absolute;left:0;top:0"><rect width="375" height="520" fill="#C9ECFF"/><path d="M0 234h40v-50h30v50h24v-80h36v80h30v-34h34v34h44v-64h30v64h36v-44h34v44h37v520H0z" fill="#1E2A4A" fill-opacity=".16"/><rect y="322.4" width="375" height="197.6" fill="#DDF7EC"/><g transform="translate(24 52.39999999999998) scale(1.45)"><path d="M20 272Q20 196 52 196Q84 196 84 272Z" fill="#FF5A47"/><circle cx="52" cy="162" r="21" fill="#E8B48C"/><path d="M31 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#1E2A4A"/><circle cx="45" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="59" cy="165" r="2.2" fill="#1E2A4A"/><path d="M45 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M84 272Q84 196 116 196Q148 196 148 272Z" fill="#FFC83A"/><circle cx="116" cy="162" r="21" fill="#C98E63"/><path d="M95 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#3A2A20"/><circle cx="109" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="123" cy="165" r="2.2" fill="#1E2A4A"/><path d="M109 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/><path d="M146 272Q146 196 178 196Q210 196 210 272Z" fill="#2ED3A0"/><circle cx="178" cy="162" r="21" fill="#F0C8A0"/><path d="M157 160a21 21 0 0 1 42 0q-8-12-21-12t-21 12z" fill="#5A3A28"/><circle cx="171" cy="165" r="2.2" fill="#1E2A4A"/><circle cx="185" cy="165" r="2.2" fill="#1E2A4A"/><path d="M171 173q7 6 14 0" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"/></g></svg><div style="position:absolute;left:16px;top:108px;width:110px;height:146px;border-radius:18px;overflow:hidden;box-shadow:0 0 0 3px #fff"><svg width="110" height="146" viewBox="0 0 70 92" preserveAspectRatio="xMidYMid slice"><rect width="70" height="92" fill="#FFD9A7"/><circle cx="35" cy="40" r="16" fill="#E8B48C"/><path d="M19 38a16 16 0 0 1 32 0q-6-9-16-9t-16 9z" fill="#1E2A4A"/><circle cx="29.5" cy="42" r="1.9" fill="#1E2A4A"/><circle cx="40.5" cy="42" r="1.9" fill="#1E2A4A"/><path d="M29 48q6 5 12 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/><path d="M9 92q0-24 26-24t26 24z" fill="#FF5A47"/></svg></div><div style="position:absolute;left:16px;right:130px;bottom:30px;border-radius:14px;background:rgba(30,42,74,.78);color:#fff;padding:9px 12px;font-size:13px;font-weight:800;line-height:1.4">Ảnh chụp khi bạn còn ở Nhóm Đi Đâu Đó. Bạn vẫn xem và tải lại được ảnh này.</div></div><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;right:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M12 15V3.5M7.5 8L12 3.5 16.5 8M5 12.5V19a1.5 1.5 0 0 0 1.5 1.5h11A1.5 1.5 0 0 0 19 19v-6.5"/></svg></div><div style="position:absolute;right:20px;top:420px"><svg width="96" height="96" viewBox="-34 -34 68 68"><g transform="rotate(-10)"><circle r="27" fill="#fff" stroke="#E6A000" stroke-width="3"/><circle r="21" fill="none" stroke="#E6A000" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#E6A000" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-8 -3h13v5a6.5 6.5 0 0 1-13 0z"/><path d="M5 -1h2.2a2.8 2.8 0 0 1 0 5.6H5"/><path d="M-4 -8q2-2 0-4M1 -8q2-2 0-4"/></g></g></svg></div><div style="position:absolute;left:0;right:0;top:500px;bottom:0;background:#FFF8EE;border-radius:28px 28px 0 0;padding:20px 24px 0;box-sizing:border-box"><div style="display:flex;gap:6px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">+2 điểm</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#F4EADB;color:#6A7390;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tuần 5</span></div><div style="font-size:21px;font-weight:900;color:#1E2A4A;margin-top:8px">Thử món mới ở quán chè Nhà Mây</div><div style="font-size:13.5px;font-weight:700;color:#6A7390;margin-top:4px">19:42, Thứ Bảy 15/11/2026, Quán chè Nhà Mây, Hoàn Kiếm</div><div style="margin-top:12px;font-size:14px;font-weight:850;color:#1E2A4A">Nhóm “Nhóm Đi Đâu Đó” đã hoàn thành nhiệm vụ</div><div style="display:flex;gap:10px;margin-top:16px"><div class="btn-s" style="flex:1;height:48px;font-size:16px"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" style="margin-right:6px"><path d="M12 4v11M7.5 10.5L12 15l4.5-4.5M5 19.5h14"/></svg>Tải ảnh</div><div class="btn-p" style="flex:1;height:48px;font-size:16px">Xem nhiệm vụ</div></div></div><div class="hi"></div></div>
```

## 6. Mô tả thành phần

> APP-23 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nút quay lại | Nút biểu tượng | Có | Không |  |  |
| 2 | Nút chia sẻ | Nút biểu tượng | Có | Không |  | Theo A2. |
| 3 | Ảnh kép | Ảnh | Có | Không | Ảnh camera sau lớn, ảnh camera trước nhỏ ở góc | Vuốt trái, phải để chuyển tem. |
| 4 | Con tem | Ảnh | Có | Không | Tem của lần hoàn thành, cùng hình như STT 5 của APP-22 |  |
| 5 | Nhãn và tên nhiệm vụ | Nhãn + text | Có | Không | Độ khó, điểm, tuần; tên nhiệm vụ |  |
| 6 | Thời gian, địa điểm, nhóm | Text | Có | Không | “{giờ}, {thứ} {ngày}, {địa điểm}”; Nhóm “{tên nhóm}” đã hoàn thành nhiệm vụ | Không hiện avatar, tên thành viên (BR-04). |
| 7 | Nút “Tải ảnh” / “Xem nhiệm vụ” | Nút phụ / nút chính | Có | Không |  | “Xem nhiệm vụ” mở APP-09. Hai nút cố định dưới đáy màn hình, đặt cạnh nhau; không đủ chỗ (máy hẹp, cỡ chữ hệ thống lớn) thì xếp dọc, “Xem nhiệm vụ” ở trên. Nhãn luôn hiện đủ chữ. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Tải ảnh” | Bất kỳ | Lưu ảnh, toast MSG-23-01. |
| AC-02 | Bấm “Xem nhiệm vụ” | Bất kỳ | Mở APP-09. |
| AC-03 | Vuốt ảnh | Có tem trước / sau | Chuyển tem. |
| AC-04 | Bấm chia sẻ | Bất kỳ | Bảng chia sẻ. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Quyền xem | Theo BR-01. | MSG-23-02 |
| V-02 | Quyền lưu ảnh | Cho phép lưu vào thư viện. | MSG-23-03 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-23-01 | Thông báo | Toast |  | Đã lưu ảnh vào thư viện. |  |
| MSG-23-02 | Lỗi | Popup | Bạn không xem được tem này | Tem này không thuộc hộ chiếu của bạn. | Đã hiểu |
| MSG-23-04 | Thông báo | Dòng chú thích dưới ảnh kép (chỉ hiện với người đã rời nhóm) |  | Ảnh chụp khi bạn còn ở {tên nhóm}. Bạn vẫn xem và tải lại được ảnh này. |  |
| MSG-23-03 | Lỗi | Popup | Chưa có quyền lưu ảnh | Bạn mở Cài đặt để cho GoTogether lưu ảnh nhé. | Để sau, Mở Cài đặt |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Người dùng có tem | Mở APP-23 | Thấy ảnh kép, con tem, độ khó, điểm, tuần, tên nhiệm vụ, thời gian, địa điểm và dòng Nhóm “{tên nhóm}” đã hoàn thành nhiệm vụ; không có tên, avatar thành viên (BR-04) |
| AT-02 | Có tem trước và sau trong cùng thành phố | Vuốt ảnh | Chuyển sang tem tương ứng (AC-03) |
| AT-03 | Đã cho phép lưu ảnh | Bấm “Tải ảnh” | Ảnh có logo GoTogether được lưu vào thư viện, hiện MSG-23-01 (A1, BR-03) |
| AT-04 | Chưa cho phép lưu ảnh | Bấm “Tải ảnh” | Hiện MSG-23-03 với nút “Mở Cài đặt” (V-02) |
| AT-05 | Đang xem một tem | Bấm “Xem nhiệm vụ” | Mở APP-09 của nhiệm vụ đó (AC-02) |
| AT-06 | Người dùng không còn trong nhóm của lần đó | Mở tem cũ | Vẫn xem và tải được ảnh, có chú thích MSG-23-04, không có lối mở album (A4, BR-01) |
| AT-07 | Tem không thuộc hộ chiếu của người dùng | Mở APP-23 của tem đó | Máy chủ không trả ảnh; app hiện MSG-23-02 rồi quay lại (E1, BR-02, V-01) |
| AT-08 | Ảnh đã bị admin ẩn do vi phạm | Mở tem | Hiện khung “Ảnh đã bị ẩn” thay ảnh (E2) |
| AT-09 | Màn hình hẹp hoặc cỡ chữ hệ thống lớn | Mở tem | Nhãn “Tải ảnh” và “Xem nhiệm vụ” hiện đủ chữ, không bị cắt (STT 7) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Tem: ảnh kép, nhiệm vụ, thời điểm, địa điểm, tên nhóm lúc hoàn thành, trạng thái ẩn. |

## 11. Yêu cầu phi chức năng riêng

- Ảnh mở nhanh nhờ bản xem trước nhỏ tải trước, bản đầy đủ tải sau.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| stamp_view | Mở APP-23 | Nguồn mở |
| photo_download | Tải ảnh |  |
| stamp_share | Chia sẻ |  |

## 13. Màn hình liên quan

- APP-22 – Hộ chiếu của tôi (file `APP-22.md`)
- APP-24 – Album ảnh nhóm (file `APP-24.md`)
- APP-45 – Tem theo thành phố (file `APP-45.md`)
- APP-20 – Hoàn thành nhiệm vụ (file `APP-20.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)

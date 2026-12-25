# APP-15 – Chi tiết nhóm

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Nhóm
- **Màn hình làm gì:** Trang chung của nhóm.
- **Thành phần chính:** Thành viên và trưởng nhóm (avatar viền vàng có huy hiệu vương miện cho tài khoản Premium), điểm và hạng mùa này, tiến độ tuần, lối vào hộ chiếu, album, poster.
- **Ghi chú từ danh sách màn hình:** Nhóm mới có 1 người vẫn tồn tại nhưng chưa làm được nhiệm vụ (cần ít nhất 2 người).
- **Phiên bản SRS:** 1.0 · Đã cập nhật theo review · cập nhật 27/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-05, BR-02, BR-03, BR-04, V-01, V-02.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): V-02.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-15 |
| Tên màn hình | Chi tiết nhóm |
| Phân hệ | Nhóm |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Thành viên của nhóm |
| Màn hình trước | APP-11, APP-07 (bấm thẻ nhóm), APP-13, APP-14 |
| Màn hình tiếp theo | APP-16 Quản lý nhóm, APP-13 Mời thành viên, APP-22 Hộ chiếu của tôi (mở chồng lên, có nút quay lại, không có thanh tab; cố định thành phố của nhóm và mùa đang diễn ra), APP-24 Album ảnh nhóm, APP-25 Poster cuối mùa (của cá nhân) |
| Màn hình liên quan | ADM-17 Nhóm |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-15 là trang chung của nhóm: ai trong nhóm, nhóm đang ở đâu trong tuần và trong mùa, và lối vào các phần của nhóm (mời bạn, hộ chiếu, album, poster mùa).

**Điều kiện trước**

- Người dùng là thành viên của nhóm.

**Sự kiện kích hoạt**

- Bấm thẻ nhóm ở APP-11 hoặc APP-07.
- Vào nhóm xong ở APP-14; bấm “Xong” ở APP-13.

**Kết quả sau khi hoàn thành**

- Người dùng mở được các phần của nhóm.

## 3. Luồng xử lý

### Luồng chính

1. App tải thông tin nhóm.
2. Hiển thị: ảnh, tên, thành phố, số thành viên (x/10); 3 ô số (tuần này, điểm mùa, hạng); 4 lối tắt; danh sách thành viên (thành viên có Premium cá nhân có avatar viền vàng và huy hiệu vương miện ở góc trên bên phải, BR-05).
3. Người dùng bấm một lối tắt để mở phần tương ứng.

### Luồng thay thế – A1. Nhóm mới có 1 người

1. Thay 3 ô số bằng thẻ “Mời thêm ít nhất 1 bạn” kèm nút “Mời bạn” (APP-13).

### Luồng thay thế – A2. Mở cài đặt nhóm

1. Bấm biểu tượng bánh răng: mở APP-16 (nội dung theo vai trò).

### Luồng ngoại lệ – E1. Bị xóa khỏi nhóm / nhóm đã giải tán

1. Mở lại khi không còn là thành viên: hiện MSG-15-01 và về APP-11.

### Luồng ngoại lệ – E2. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); màn hình phía dưới hiện danh sách rỗng (QĐ-15).

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Danh sách thành viên: trưởng nhóm đứng đầu có nhãn “Trưởng nhóm”, người dùng có chữ “(bạn)”, còn lại theo thứ tự vào nhóm. |
| BR-05 | (Phát triển sau, QĐ-65: MVP chưa làm avatar viền vàng và vương miện) Premium là gói cá nhân (QĐ-05) nên nhóm không có nhãn Premium. Thành viên có Premium: avatar có khung viền vàng nổi bật và huy hiệu vương miện ở góc trên bên phải (hiển thị tại tab Tôi và danh sách thành viên nhóm). Quy chuẩn avatar Premium (QĐ-37): viền ngoài màu vàng #FFC83A dày 2–2,5px kèm vòng sáng nhẹ bao quanh hình tròn avatar; huy hiệu tròn nhỏ nền #FFC83A, viền trắng 1,5px, chứa biểu tượng vương miện màu mực #1E2A4A, đè nhẹ lên góc trên bên phải của khung avatar. Không đặt vương miện dạng ký tự cạnh tên. |
| BR-02 | Bấm vào một thành viên không có hành động ở MVP (chưa có trang cá nhân công khai). |
| BR-03 | “Poster mùa” mở poster cá nhân của người dùng cho thành phố của nhóm (QĐ-10). Poster mở khóa khi người dùng có ít nhất 2 tem trong mùa ở thành phố đó; chưa đủ thì APP-25 hiện tiến độ. |
| BR-04 | 3 ô số giống thẻ nhóm ở APP-11 (BR-03, BR-04 của APP-11). Chỉ để xem, không bấm được: muốn xem điểm và hạng chi tiết thì vào tab Xếp hạng (APP-27) rồi bấm nhóm của mình, hoặc bấm thanh ghim hạng của mình ở cuối bảng. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-15.jpg" width="250" alt="APP-15 – Trưởng nhóm xem nhóm">

_Trưởng nhóm xem nhóm_

### 5.1 Trạng thái: Trưởng nhóm xem nhóm; Minh Anh và Thu Linh có Premium (avatar viền vàng + vương miện) (`gdetail`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A"></div><div style="position:absolute;right:16px"><div style="width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 13.5l1.6 1.2-2 3.4-1.9-.7a7.6 7.6 0 0 1-2.1 1.2L14.7 21h-4l-.3-2.1a7.6 7.6 0 0 1-2.1-1.2l-1.9.7-2-3.4 1.6-1.2a7.7 7.7 0 0 1 0-2.4L4.4 10l2-3.4 1.9.7a7.6 7.6 0 0 1 2.1-1.2L10.7 4h4l.3 2.1a7.6 7.6 0 0 1 2.1 1.2l1.9-.7 2 3.4-1.6 1.2a7.7 7.7 0 0 1 0 2.4z"/></svg></div></div></div><div style="position:absolute;left:24px;right:24px;top:110px;display:flex;gap:14px;align-items:center"><div style="width:72px;height:72px;border-radius:22px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:23px"><svg width="36" height="36" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:23px;font-weight:900;color:#1E2A4A">Nhóm Đi Đâu Đó</div><div style="display:flex;gap:6px;align-items:center;margin-top:4px"><span style="font-size:13.5px;font-weight:750;color:#6A7390">Hà Nội, 5/10 thành viên</span></div></div></div><div style="position:absolute;left:24px;top:204px;width:327px;display:flex;gap:8px"><div style="flex:1;min-width:0;height:66px;box-sizing:border-box;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px;white-space:nowrap;overflow:hidden"><div style="font-size:12px;font-weight:800;color:#6A7390">Tuần này</div><div style="font-size:18px;font-weight:900;color:#1E2A4A">1/3</div></div><div style="flex:1;min-width:0;height:66px;box-sizing:border-box;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px;white-space:nowrap;overflow:hidden"><div style="font-size:12px;font-weight:800;color:#6A7390">Điểm mùa</div><div style="font-size:18px;font-weight:900;color:#1E2A4A">14</div></div><div style="flex:1;min-width:0;height:66px;box-sizing:border-box;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px;white-space:nowrap;overflow:hidden"><div style="font-size:12px;font-weight:800;color:#6A7390">Hạng</div><div style="font-size:18px;font-weight:900;color:#1E2A4A">#8</div></div></div><div style="position:absolute;left:24px;top:290px;width:327px;display:flex"><div style="flex:1;text-align:center"><div style="width:54px;height:54px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center;margin:0 auto 6px"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="10" cy="8" r="3.5"/><path d="M3.5 19.5c.9-3.4 3.4-5 6.5-5 1.4 0 2.6.3 3.6.9M18 13v6M15 16h6"/></svg></div><div style="font-size:12.5px;font-weight:800;color:#1E2A4A">Mời bạn</div></div><div style="flex:1;text-align:center"><div style="width:54px;height:54px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center;margin:0 auto 6px"><svg width="24" height="24" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="#1E2A4A" stroke-width="2"/></svg></div><div style="font-size:12.5px;font-weight:800;color:#1E2A4A">Hộ chiếu</div></div><div style="flex:1;text-align:center"><div style="width:54px;height:54px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center;margin:0 auto 6px"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3.5" y="5" width="17" height="14" rx="3"/><circle cx="9" cy="10" r="1.8"/><path d="M20.5 15.5l-5-4.5-8 7.5"/></svg></div><div style="font-size:12.5px;font-weight:800;color:#1E2A4A">Album</div></div><div style="flex:1;text-align:center"><div style="width:54px;height:54px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center;margin:0 auto 6px"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="6" y="3.5" width="12" height="17" rx="2"/><path d="M9 8h6M9 11.5h6M9 15h3"/></svg></div><div style="font-size:12.5px;font-weight:800;color:#1E2A4A">Poster mùa</div></div></div><div style="position:absolute;left:24px;top:382px;font-size:16px;font-weight:900;color:#1E2A4A">Thành viên (5)</div><div style="position:absolute;left:24px;top:412px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="height:56px;display:flex;align-items:center;gap:12px;"><div style="position:relative;width:38px;height:38px;flex:none;border-radius:50%;box-shadow:0 0 0 2.5px #FFC83A,0 0 8px 2px rgba(255,200,58,.55)"><div style="width:38px;height:38px;border-radius:50%;background:#FF5A47;color:#fff;font-size:14px;font-weight:900;display:grid;place-items:center;flex:none;">MA</div><span style="position:absolute;top:-4px;right:-4px;width:16px;height:16px;border-radius:50%;background:#FFC83A;box-shadow:0 0 0 1.5px #FFFFFF;display:grid;place-items:center"><svg width="10" height="10" viewBox="0 0 20 20"><path d="M3 7.2l3.6 2.7L10 4.2l3.4 5.7L17 7.2l-1.6 8H4.6z" fill="#1E2A4A"/></svg></span></div><span style="flex:1;font-size:15.5px;font-weight:850;color:#1E2A4A">Minh Anh <span style="font-weight:700;color:#6A7390">(bạn)</span></span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Trưởng nhóm</span></div><div style="height:56px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><div style="width:38px;height:38px;border-radius:50%;background:#2ED3A0;color:#fff;font-size:14px;font-weight:900;display:grid;place-items:center;flex:none;">HN</div><span style="flex:1;font-size:15.5px;font-weight:850;color:#1E2A4A">Hoàng Nam</span></div><div style="height:56px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><div style="position:relative;width:38px;height:38px;flex:none;border-radius:50%;box-shadow:0 0 0 2.5px #FFC83A,0 0 8px 2px rgba(255,200,58,.55)"><div style="width:38px;height:38px;border-radius:50%;background:#4CB8FF;color:#fff;font-size:14px;font-weight:900;display:grid;place-items:center;flex:none;">TL</div><span style="position:absolute;top:-4px;right:-4px;width:16px;height:16px;border-radius:50%;background:#FFC83A;box-shadow:0 0 0 1.5px #FFFFFF;display:grid;place-items:center"><svg width="10" height="10" viewBox="0 0 20 20"><path d="M3 7.2l3.6 2.7L10 4.2l3.4 5.7L17 7.2l-1.6 8H4.6z" fill="#1E2A4A"/></svg></span></div><span style="flex:1;font-size:15.5px;font-weight:850;color:#1E2A4A">Thu Linh</span></div><div style="height:56px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><div style="width:38px;height:38px;border-radius:50%;background:#FFC83A;color:#fff;font-size:14px;font-weight:900;display:grid;place-items:center;flex:none;">QB</div><span style="flex:1;font-size:15.5px;font-weight:850;color:#1E2A4A">Quốc Bảo</span></div><div style="height:56px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><div style="width:38px;height:38px;border-radius:50%;background:#8A6BE0;color:#fff;font-size:14px;font-weight:900;display:grid;place-items:center;flex:none;">GH</div><span style="flex:1;font-size:15.5px;font-weight:850;color:#1E2A4A">Gia Hân</span></div></div><div class="hi"></div><span class="pin" style="left:300px;top:50px">1</span><span class="pin" style="left:8px;top:120px">2</span><span class="pin" style="left:8px;top:214px">3</span><span class="pin" style="left:8px;top:300px">4</span><span class="pin" style="left:8px;top:420px">5</span></div>
```

### 5.2 Trạng thái: Nhóm mới, mới có 1 người (`gdetail-solo`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A"></div><div style="position:absolute;right:16px"><div style="width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 13.5l1.6 1.2-2 3.4-1.9-.7a7.6 7.6 0 0 1-2.1 1.2L14.7 21h-4l-.3-2.1a7.6 7.6 0 0 1-2.1-1.2l-1.9.7-2-3.4 1.6-1.2a7.7 7.7 0 0 1 0-2.4L4.4 10l2-3.4 1.9.7a7.6 7.6 0 0 1 2.1-1.2L10.7 4h4l.3 2.1a7.6 7.6 0 0 1 2.1 1.2l1.9-.7 2 3.4-1.6 1.2a7.7 7.7 0 0 1 0 2.4z"/></svg></div></div></div><div style="position:absolute;left:24px;right:24px;top:110px;display:flex;gap:14px;align-items:center"><div style="width:72px;height:72px;border-radius:22px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:23px"><svg width="36" height="36" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:23px;font-weight:900;color:#1E2A4A">Hội Đi Bộ Tối Thứ Sáu</div><div style="display:flex;gap:6px;align-items:center;margin-top:4px"><span style="font-size:13.5px;font-weight:750;color:#6A7390">Hà Nội, 1/10 thành viên</span></div></div></div><div style="position:absolute;left:24px;right:24px;top:204px;border-radius:20px;background:#FFF1CC;padding:16px"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Mời thêm ít nhất 1 bạn</div><div style="font-size:13.5px;font-weight:650;color:#6A7390;margin:2px 0 12px">Nhóm cần từ 2 người để làm nhiệm vụ.</div><span style="height:40px;padding:0 18px;border-radius:12px;background:#FF5A47;color:#fff;font-size:14.5px;font-weight:900;display:inline-grid;place-items:center">Mời bạn</span></div><div style="position:absolute;left:24px;top:344px;width:327px;display:flex"><div style="flex:1;text-align:center"><div style="width:54px;height:54px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center;margin:0 auto 6px"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="10" cy="8" r="3.5"/><path d="M3.5 19.5c.9-3.4 3.4-5 6.5-5 1.4 0 2.6.3 3.6.9M18 13v6M15 16h6"/></svg></div><div style="font-size:12.5px;font-weight:800;color:#1E2A4A">Mời bạn</div></div><div style="flex:1;text-align:center"><div style="width:54px;height:54px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center;margin:0 auto 6px"><svg width="24" height="24" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="#1E2A4A" stroke-width="2"/></svg></div><div style="font-size:12.5px;font-weight:800;color:#1E2A4A">Hộ chiếu</div></div><div style="flex:1;text-align:center"><div style="width:54px;height:54px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center;margin:0 auto 6px"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3.5" y="5" width="17" height="14" rx="3"/><circle cx="9" cy="10" r="1.8"/><path d="M20.5 15.5l-5-4.5-8 7.5"/></svg></div><div style="font-size:12.5px;font-weight:800;color:#1E2A4A">Album</div></div><div style="flex:1;text-align:center"><div style="width:54px;height:54px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center;margin:0 auto 6px"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="6" y="3.5" width="12" height="17" rx="2"/><path d="M9 8h6M9 11.5h6M9 15h3"/></svg></div><div style="font-size:12.5px;font-weight:800;color:#1E2A4A">Poster mùa</div></div></div><div style="position:absolute;left:24px;top:436px;font-size:16px;font-weight:900;color:#1E2A4A">Thành viên (1)</div><div style="position:absolute;left:24px;top:466px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="height:56px;display:flex;align-items:center;gap:12px;"><div style="position:relative;width:38px;height:38px;flex:none;border-radius:50%;box-shadow:0 0 0 2.5px #FFC83A,0 0 8px 2px rgba(255,200,58,.55)"><div style="width:38px;height:38px;border-radius:50%;background:#FF5A47;color:#fff;font-size:14px;font-weight:900;display:grid;place-items:center;flex:none;">MA</div><span style="position:absolute;top:-4px;right:-4px;width:16px;height:16px;border-radius:50%;background:#FFC83A;box-shadow:0 0 0 1.5px #FFFFFF;display:grid;place-items:center"><svg width="10" height="10" viewBox="0 0 20 20"><path d="M3 7.2l3.6 2.7L10 4.2l3.4 5.7L17 7.2l-1.6 8H4.6z" fill="#1E2A4A"/></svg></span></div><span style="flex:1;font-size:15.5px;font-weight:850;color:#1E2A4A">Minh Anh <span style="font-weight:700;color:#6A7390">(bạn)</span></span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Trưởng nhóm</span></div></div><div class="hi"></div><span class="pin" style="left:8px;top:214px">6</span></div>
```

## 6. Mô tả thành phần

> APP-15 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nút cài đặt nhóm | Nút biểu tượng | Có | Không | Bánh răng | Mở APP-16. |
| 2 | Đầu trang nhóm | Ảnh + text + nhãn | Có | Không | Ảnh nhóm, tên nhóm, thành phố, số thành viên dạng “x/10 thành viên” |  |
| 3 | 3 ô số | Ô thông tin | Khi nhóm có từ 2 người | Không | Tuần này “x/3”, Điểm mùa, Hạng “#x” | Chỉ hiển thị, không bấm được. Theo BR-04. 3 ô cao bằng nhau, giá trị nằm trên 1 dòng (không xuống dòng); hạng ghi gọn “#8”, tên thành phố đã có ở đầu trang. |
| 4 | Lối tắt | 4 nút biểu tượng | Có | Không | Mời bạn, Hộ chiếu, Album, Poster mùa | Mở APP-13, APP-22, APP-24, APP-25. Nhóm 1 người thì ẩn lối tắt “Mời bạn” vì thẻ mời (mục 6) đã có nút. |
| 5 | Danh sách thành viên | Danh sách | Có | Không | “Thành viên (x)” | Theo BR-01. Mỗi dòng: avatar, tên, nhãn “Trưởng nhóm” nếu có. Thành viên có Premium: avatar viền vàng #FFC83A và huy hiệu vương miện ở góc trên bên phải (BR-05). Nhãn “Trưởng nhóm” màu vàng, có ngôi sao. |
| 6 | Thẻ “Mời thêm ít nhất 1 bạn” | Thẻ + nút | Khi nhóm có 1 người | Không | “Mời thêm ít nhất 1 bạn”; “Nhóm cần từ 2 người để làm nhiệm vụ.”; nút “Mời bạn” | Thay mục 3. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm bánh răng | Bất kỳ | Mở APP-16. |
| AC-02 | Bấm lối tắt | Bất kỳ | Mở màn hình tương ứng. |
| AC-03 | Bấm “Mời bạn” trên thẻ | Nhóm 1 người | Mở APP-13. |
| AC-04 | Kéo xuống | Đầu trang | Tải lại. |
| AC-05 | Quay lại / Back | Bất kỳ | Về màn hình trước. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Còn là thành viên | Người dùng vẫn trong nhóm, nhóm còn hoạt động. | MSG-15-01 |
| V-02 | Kết nối mạng | Gọi được máy chủ. | MSG-47-01 của APP-47, nội dung nhóm để rỗng (QĐ-16) |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-15-01 | Thông báo | Popup | Bạn không còn trong nhóm này | Nhóm đã giải tán hoặc bạn đã được xóa khỏi nhóm. | Đã hiểu |
| MSG-15-02 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Nhóm có trưởng nhóm và 2 thành viên | Thành viên mở APP-15 | Trưởng nhóm đứng đầu có nhãn “Trưởng nhóm”, người xem có chữ “(bạn)”, còn lại theo thứ tự vào nhóm (BR-01) |
| AT-02 | Nhóm mới có 1 người | Mở APP-15, bấm “Mời bạn” | Thấy thẻ “Mời thêm ít nhất 1 bạn” thay cho 3 ô số; bấm thì mở APP-13 (A1, AC-03) |
| AT-03 | Người dùng vừa bị xóa khỏi nhóm hoặc nhóm đã giải tán | Mở APP-15 của nhóm đó | Hiện MSG-15-01 và về APP-11 (E1, V-01) |
| AT-04 | Máy mất mạng | Mở APP-15 | Hiện banner MSG-47-01, nội dung nhóm để rỗng (E2) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Thông tin nhóm, thành viên và vai trò, Premium, tiến độ tuần, điểm và hạng mùa, số nhiệm vụ trong mùa. |

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| group_detail_view | Mở APP-15 | Số thành viên, vai trò |
| group_shortcut | Bấm lối tắt | Lối tắt |

## 12. Màn hình liên quan

- APP-11 – Nhóm của tôi (file `APP-11.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-13 – Mời thành viên (file `APP-13.md`)
- APP-14 – Tham gia nhóm (file `APP-14.md`)
- APP-16 – Quản lý nhóm (file `APP-16.md`)
- APP-22 – Hộ chiếu của tôi (file `APP-22.md`)
- APP-24 – Album ảnh nhóm (file `APP-24.md`)
- APP-25 – Poster cuối mùa (file `APP-25.md`)
- ADM-17 – Nhóm (file `ADM-17.md`)

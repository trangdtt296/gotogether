# APP-14 – Tham gia nhóm

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Nhóm
- **Màn hình làm gì:** Xem trước nhóm và gửi yêu cầu tham gia bằng mã (QĐ-76).
- **Thành phần chính:** Thông tin nhóm, thành viên hiện có, nút Gửi yêu cầu tham gia, màn hình chờ duyệt.
- **Ghi chú từ danh sách màn hình:** Nhập đúng mã chỉ tạo yêu cầu “Chờ duyệt” (MSG-14-09), rồi quay về màn hình xuất phát với trạng thái “Đang chờ trưởng nhóm duyệt”. Đã có nhóm ở cùng thành phố thì phải rời nhóm đó (có cảnh báo hệ quả). Đổi nhóm trong cùng thành phố tối đa 1 lần mỗi tuần (QĐ-52).
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-011, GT-036, GT-038) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-09, BR-08, BR-10, V-01, V-02, V-03, V-04, V-05, V-06.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-14 |
| Tên màn hình | Tham gia nhóm |
| Phân hệ | Nhóm |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập, được mời vào nhóm |
| Màn hình trước | APP-11, APP-07 hoặc APP-09 (nút “Nhập mã nhóm” / “Tham gia nhóm”) |
| Màn hình tiếp theo | Màn hình xuất phát (APP-07, APP-09 hoặc APP-11) sau khi gửi yêu cầu; APP-15 Chi tiết nhóm sau khi trưởng nhóm duyệt |
| Màn hình liên quan | APP-13 (phía người mời), APP-16 (trưởng nhóm duyệt yêu cầu) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-14 cho người được mời xem trước nhóm rồi bấm vào nhóm. Người dùng tự nhập mã nhóm 6 ký tự; không mở từ link hay QR (QĐ-76).

**Điều kiện trước**

- Người dùng đã đăng nhập và hồ sơ hoàn tất.

**Sự kiện kích hoạt**

- Bấm “Nhập mã nhóm”.

**Kết quả sau khi hoàn thành**

- Yêu cầu tham gia đã được ghi nhận ở trạng thái “Chờ duyệt”. Sau khi trưởng nhóm duyệt, người dùng là thành viên nhóm và nhóm trở thành nhóm đang chọn ở APP-07.

## 3. Luồng xử lý

### Luồng chính

1. Người dùng gõ mã (tự chuyển chữ in hoa, bỏ khoảng trắng) và bấm “Tìm nhóm”.
2. App hiển thị thẻ nhóm: ảnh nhóm (hoặc avatar mặc định của nhóm), tên, số thành viên, thành phố của nhóm, tên trưởng nhóm. Không hiện avatar thành viên (QĐ-38).
3. Người dùng bấm “Gửi yêu cầu tham gia”.
4. Máy chủ tạo yêu cầu ở trạng thái “Chờ duyệt” và gửi thông báo cho trưởng nhóm (BR-05).
5. App hiện màn hình chờ duyệt MSG-14-09; bấm “Về trang chủ” (hoặc quay lại) thì về đúng màn hình xuất phát: APP-07, APP-09 hoặc APP-11 (khi mở từ tab Nhóm). Màn hình xuất phát hiện trạng thái “Đang chờ trưởng nhóm duyệt” (GT-038).
6. Trưởng nhóm duyệt ở APP-16: người dùng nhận thông báo đẩy, vào nhóm và thấy MSG-14-01 khi mở APP-15. Trưởng nhóm từ chối: người dùng nhận MSG-14-10.

### Luồng thay thế – A2. Đã là thành viên

1. Nhập mã của nhóm mình đã ở: không hiện nút “Gửi yêu cầu tham gia” mà mở thẳng APP-15.

### Luồng thay thế – A4. Đã có nhóm ở cùng thành phố

1. Bấm “Gửi yêu cầu tham gia” khi đang ở 1 nhóm cùng thành phố với nhóm mới: hiện MSG-14-07.
2. MSG-14-07 nêu 4 hệ quả khi rời nhóm cũ (BR-09). Popup ghi rõ: rời nhóm cũ ngay khi gửi yêu cầu, không chờ trưởng nhóm mới duyệt (chốt 13/12/2026).
3. Chọn “Rời và vào nhóm”: nếu là trưởng nhóm cũ và nhóm còn người khác thì hiện hộp chọn người kế nhiệm MSG-16-07 ngay tại đây (BR-07 của APP-16), chưa chọn thì không gửi được. Chuyển quyền, rời nhóm cũ và gửi yêu cầu sang nhóm mới làm cùng lúc: một bước lỗi thì giữ nguyên nhóm cũ. Xong thì hiện MSG-16-13. Chọn “Hủy” ở một trong hai hộp: vẫn ở nhóm cũ, không gửi yêu cầu.
4. Người được chọn vừa rời nhóm cũ: hiện MSG-16-08, bấm gửi lại để chọn người khác.

### Luồng ngoại lệ – E1. Mã sai / không tồn tại

1. Hiện MSG-14-02 dưới ô.

### Luồng ngoại lệ – E2. Nhóm đã giải tán

1. MSG-14-05.

### Luồng ngoại lệ – E3. Thử sai quá nhiều

1. Sai mã 10 lần trong 10 phút: tạm khóa nhập mã 10 phút, MSG-14-06.

### Luồng ngoại lệ – E6. Nhóm đã đủ 10 thành viên

1. Bấm “Gửi yêu cầu tham gia” hoặc “Tìm nhóm” khi nhóm đã có 10 người: hiện MSG-14-11, không tạo yêu cầu.

### Luồng ngoại lệ – E4. Bị xóa khỏi nhóm trước đó

1. Người từng bị trưởng nhóm xóa vẫn gửi được yêu cầu mới; yêu cầu có nhãn “Đã từng bị xóa khỏi nhóm” để trưởng nhóm từ chối nếu muốn chặn (A7, BR-10 của APP-16).

### Luồng ngoại lệ – E5. Mất mạng

1. Hiện banner MSG-14-08 (dùng MSG-47-01 của APP-47) ở đầu màn hình, không khóa app.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mã nhóm 6 ký tự (BR-04 của APP-12), không phân biệt hoa thường khi nhập. |
| BR-02 | Nhóm có 1–10 thành viên, cần tối thiểu 2 để làm nhiệm vụ (QĐ-20 sửa đổi, BR-09 của APP-16). Nhập đúng mã chưa vào nhóm ngay mà phải được trưởng nhóm duyệt, theo BR-05. |
| BR-03 | Mỗi người chỉ ở 1 nhóm cho mỗi thành phố (để không làm trùng nhiệm vụ). Muốn vào hoặc tạo nhóm khác cùng thành phố thì phải rời nhóm hiện tại. |
| BR-04 | Vào nhóm giữa tuần: các nhiệm vụ nhóm đã hoàn thành trước đó không tính cho người mới; người mới được tính từ nhiệm vụ tiếp theo của nhóm. |
| BR-05 | Khi có yêu cầu mới, trưởng nhóm nhận thông báo “{tên} xin vào nhóm {tên nhóm}” (mở APP-16). Sau khi được duyệt, mọi thành viên nhận thông báo “{tên} vừa vào nhóm {tên nhóm}”. |
| BR-06 | Nhập đúng mã không vào nhóm ngay: hệ thống tạo yêu cầu ở trạng thái “Chờ duyệt” và báo MSG-14-09 (toàn màn hình). Trưởng nhóm duyệt ở APP-16 thì người dùng nhận thông báo và vào nhóm; bị từ chối thì nhận MSG-14-10. |
| BR-07 | Giới hạn thử sai mã: tối đa 10 lần trong 10 phút, tính theo tài khoản đang đăng nhập và theo thiết bị. Vượt giới hạn thì khóa ô nhập trong 10 phút (MSG-14-06). |
| BR-09 | Cảnh báo khi rời nhóm (áp dụng mọi trường hợp rời nhóm ở APP-12, APP-14, APP-16): trước khi rời, popup nêu rõ 4 hệ quả — (1) vẫn giữ 100% tem trong Hộ chiếu cá nhân (APP-22) và vẫn mở xem được chi tiết tem kèm ảnh kép đã chụp tới thời điểm rời nhóm (APP-23); (2) mất quyền dùng các voucher chưa dùng của nhóm cũ (APP-32); (3) không còn xem, tải Album nhóm (APP-24) và các ảnh nhóm phát sinh sau khi rời; (4) nếu là thành viên cuối cùng thì nhóm giải tán và điểm mùa bị xóa. Popup không nhắc gói Premium vì gói đi theo tài khoản cá nhân, rời nhóm không ảnh hưởng (QĐ-05). |
| BR-08 | Mỗi người chỉ có 1 yêu cầu chờ duyệt cho mỗi thành phố. Đang chờ duyệt mà nhập mã nhóm khác cùng thành phố thì yêu cầu cũ bị hủy và thay bằng yêu cầu mới. |
| BR-10 | Giới hạn đổi nhóm (QĐ-52): trong cùng một thành phố, mỗi người chỉ được chuyển sang nhóm khác (được duyệt vào nhóm mới, hoặc tạo nhóm mới, sau khi rời nhóm cũ) tối đa 1 lần mỗi tuần chơi (tuần tính từ ngày bắt đầu mùa, QĐ-75; số lần chỉnh ở ADM-22). Vượt giới hạn thì không gửi được yêu cầu, hiện MSG-14-12. Lần vào nhóm đầu tiên ở một thành phố không tính. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

> **QĐ-76:** chỉ còn mã nhóm, bỏ chế độ mở từ link / QR, nút “Để sau” và dòng “Có mã QR?”. Wireframe bên dưới còn vẽ các phần đã bỏ, không làm theo phần đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-14.jpg" width="250" alt="APP-14 – Nhập mã nhóm">

_Nhập mã nhóm_

### 5.1 Trạng thái: Mở từ link mời hoặc QR (`gjoin`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Tham gia nhóm</div></div><div style="position:absolute;left:24px;right:24px;top:128px;border-radius:28px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:28px 20px 24px;text-align:center"><div style="display:inline-block"><div style="width:88px;height:88px;border-radius:26px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:28px"><svg width="44" height="44" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div></div><div style="font-size:23px;font-weight:900;color:#1E2A4A;margin-top:14px">Nhóm Đi Đâu Đó</div><div style="font-size:14px;font-weight:750;color:#6A7390;margin-top:2px">5 thành viên, ở Hà Nội</div><div style="font-size:13.5px;font-weight:700;color:#6A7390;margin-top:12px">Trưởng nhóm: <b style="color:#1E2A4A">Minh Anh</b></div></div><div style="position:absolute;left:24px;right:24px;top:440px;font-size:14px;font-weight:650;line-height:1.5;color:#6A7390;text-align:center">Vào nhóm để cùng làm nhiệm vụ, sưu tầm tem và đua bảng xếp hạng.</div><div class="btn-p" style="position:absolute;left:24px;top:666px;width:327px">Gửi yêu cầu tham gia</div><div style="position:absolute;left:0;right:0;top:736px;text-align:center;font-size:15.5px;font-weight:900;color:#6A7390">Để sau</div><div class="hi"></div><span class="pin" style="left:30px;top:140px">1</span><span class="pin" style="left:300px;top:270px">2</span><span class="pin" style="left:300px;top:330px">3</span><span class="pin" style="left:8px;top:680px">4</span><span class="pin" style="left:110px;top:734px">5</span></div>
```

### 5.2 Trạng thái: Nhập mã, mã không đúng (`gjoin-code`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Tham gia nhóm</div></div><div style="position:absolute;left:24px;right:24px;top:120px;font-size:26px;font-weight:900;color:#1E2A4A">Nhập mã nhóm</div><div style="position:absolute;left:24px;right:24px;top:160px;font-size:15.5px;font-weight:600;line-height:1.5;color:#6A7390">Mã gồm 6 chữ cái và số, bạn nhận từ người trong nhóm.</div><div style="position:absolute;left:24px;top:220px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="font-size:24px;font-weight:900;letter-spacing:6px">K7M2QX</span></div></div><div style="position:absolute;left:24px;right:24px;top:284px;font-size:13.5px;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Không tìm thấy nhóm với mã này. Bạn kiểm tra lại nhé.</div><div style="position:absolute;left:24px;right:24px;top:338px;display:flex;gap:10px;align-items:center;font-size:14px;font-weight:750;color:#6A7390"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2" stroke-linecap="round"><path d="M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3M7 12h10"/></svg>Có mã QR? Mở camera điện thoại để quét.</div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Tìm nhóm</div><div class="hi"></div><span class="pin" style="left:340px;top:232px">6</span><span class="pin" style="left:8px;top:284px">7</span><span class="pin" style="left:8px;top:738px">8</span></div>
```

### 5.3 Trạng thái: MSG-14-07 Đã có nhóm ở cùng thành phố (cảnh báo hệ quả) (`gjoin-conflict`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Tham gia nhóm</div></div><div style="position:absolute;left:24px;right:24px;top:128px;border-radius:28px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:28px 20px 24px;text-align:center"><div style="display:inline-block"><div style="width:88px;height:88px;border-radius:26px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:28px"><svg width="44" height="44" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div></div><div style="font-size:23px;font-weight:900;color:#1E2A4A;margin-top:14px">Nhóm Đi Đâu Đó</div><div style="font-size:14px;font-weight:750;color:#6A7390;margin-top:2px">5 thành viên, ở Hà Nội</div><div style="font-size:13.5px;font-weight:700;color:#6A7390;margin-top:12px">Trưởng nhóm: <b style="color:#1E2A4A">Minh Anh</b></div></div><div style="position:absolute;left:24px;right:24px;top:440px;font-size:14px;font-weight:650;line-height:1.5;color:#6A7390;text-align:center">Vào nhóm để cùng làm nhiệm vụ, sưu tầm tem và đua bảng xếp hạng.</div><div class="btn-p" style="position:absolute;left:24px;top:666px;width:327px">Gửi yêu cầu tham gia</div><div style="position:absolute;left:0;right:0;top:736px;text-align:center;font-size:15.5px;font-weight:900;color:#6A7390">Để sau</div><div class="hi"></div><div style="position:absolute;inset:0;background:rgba(30,42,74,.55)"></div><div class="dlg"><div class="dlg-t">Bạn đang ở nhóm Team Bánh Mì</div><div class="dlg-b" style="text-align:left;font-size:13.5px">Nhóm Đi Đâu Đó là nhóm ở Hà Nội, muốn vào thì bạn phải rời Team Bánh Mì.<br>• Bạn vẫn giữ 100% tem trong Hộ chiếu, xem lại được ảnh của tem đã đạt.<br>• Bạn mất quyền dùng voucher chưa dùng của nhóm cũ.<br>• Bạn không xem được album nhóm cũ từ lúc rời.<br>• Nếu bạn là người cuối cùng, nhóm cũ giải tán và mất điểm mùa.</div><div class="dlg-acts"><div class="btn-s" style="flex:1">Hủy</div><div class="btn-p" style="flex:1;background:#D63A2A">Rời và gửi yêu cầu</div></div></div><span class="pin" style="left:14px;top:300px">9</span></div>
```

### 5.4 Trạng thái: MSG-14-09 Đã gửi yêu cầu tham gia (`gjoin-wait`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;right:24px;top:210px;text-align:center"><div style="width:96px;height:96px;border-radius:50%;background:#FFF1CC;margin:0 auto;display:grid;place-items:center"><svg width="46" height="46" viewBox="0 0 24 24" fill="none" stroke="#A37400" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M12 7.5V12l3 1.8"/></svg></div><div style="font-size:24px;font-weight:900;color:#1E2A4A;margin-top:18px">Đã gửi yêu cầu tham gia</div><div style="font-size:15.5px;font-weight:650;color:#6A7390;line-height:1.5;margin-top:8px">Trưởng nhóm <b style="color:#1E2A4A">Nhóm Đi Đâu Đó</b> sẽ duyệt yêu cầu của bạn. Mình sẽ báo bạn ngay khi có kết quả.</div></div><div class="btn-p" style="position:absolute;left:24px;top:700px;width:327px">Về trang chủ</div><div class="hi"></div><span class="pin" style="left:344px;top:300px">5</span></div>
```

## 6. Mô tả thành phần

> APP-14 có 1 ô nhập ở chế độ nhập mã: mã nhóm (mục 6).

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Ảnh nhóm | Ảnh | Khi đã có thông tin nhóm | Không |  |  |
| 2 | Tên nhóm và số thành viên | Text | Khi đã có thông tin nhóm | Không | “{tên nhóm}”; “{số} thành viên, ở {thành phố của nhóm}” |  |
| 3 | Trưởng nhóm | Text | Khi đã có thông tin nhóm | Không | “Trưởng nhóm: {tên}” | Không hiện avatar thành viên (QĐ-38). |
| 4 | Nút “Gửi yêu cầu tham gia” | Nút chính | Khi chưa là thành viên | Không | “Gửi yêu cầu tham gia” | Vào nhóm phải được trưởng nhóm duyệt (BR-02, BR-05). |
| 5 | (đã bỏ) Nút “Để sau” |  |  |  |  | Chỉ dùng khi mở từ link (QĐ-76). |
| 6 | Ô mã nhóm | Ô nhập (input) | Chế độ nhập mã | Có | Trống; gợi ý mờ “Ví dụ: K7M2QP” | Tối đa 6 ký tự chữ và số, tự in hoa. |
| 7 | Dòng báo lỗi | Text | Không | Không | Ẩn | MSG-14-02, 05, 06, 11. |
| 8 | Nút “Tìm nhóm” | Nút chính | Chế độ nhập mã | Không | “Tìm nhóm” |  |
| 9 | Màn hình chờ duyệt | Màn hình toàn phần | Sau khi gửi yêu cầu | Không | MSG-14-09 kèm nút “Về trang chủ” | Thay cho việc vào thẳng APP-15. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Gửi yêu cầu tham gia” | Chưa là thành viên | Tạo yêu cầu ở trạng thái “Chờ duyệt”, báo cho trưởng nhóm (BR-05), hiện MSG-14-09 rồi về APP-07. Trưởng nhóm duyệt thì người dùng vào nhóm và thấy MSG-14-01 ở APP-15. |
| AC-02 | Bấm “Tìm nhóm” | Chế độ nhập mã | Kiểm tra định dạng, tìm nhóm, hiện thẻ nhóm hoặc lỗi. |
| AC-03 | Bấm quay lại | Bất kỳ | Về màn hình trước. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Định dạng mã | Đủ 6 chữ cái hoặc số. | MSG-14-02 |
| V-02 | Mã tồn tại | Có nhóm khớp mã. | MSG-14-02 |
| V-03 | (đã bỏ) Mã còn hiệu lực | Mã mời cố định, không bị đổi (QĐ-17). |  |
| V-04 | Nhóm còn hoạt động | Chưa giải tán. | MSG-14-05 |
| V-05 | Số lần thử | Dưới 10 lần trong 10 phút. | MSG-14-06 |
| V-06 | Nhóm còn chỗ | Nhóm có dưới 10 thành viên. | MSG-14-11 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-14-01 | Thông báo | Toast trên APP-15 |  | Đã vào nhóm {tên nhóm}. Rủ cả nhóm đi làm nhiệm vụ thôi! |  |
| MSG-14-02 | Lỗi | Dòng báo lỗi dưới ô |  | Không tìm thấy nhóm với mã này. Bạn kiểm tra lại nhé. |  |
| MSG-14-03 | (đã bỏ) |  |  | Không còn link mời, chỉ nhập mã (QĐ-76). |  |
| MSG-14-04 | (đã bỏ) |  |  | Mã mời cố định suốt vòng đời nhóm nên không còn trường hợp link hết hiệu lực do đổi mã (QĐ-17). |  |
| MSG-14-05 | Lỗi | Dòng báo lỗi / Popup | Nhóm không còn hoạt động | Nhóm này đã giải tán. | Đã hiểu |
| MSG-14-06 | Lỗi | Dòng báo lỗi dưới ô |  | Bạn thử sai quá nhiều lần. Thử lại sau {số phút} phút nhé. |  |
| MSG-14-07 | Xác nhận | Popup | Bạn đang ở nhóm {tên nhóm cũ} | Bạn sẽ rời {tên nhóm cũ} ngay khi gửi yêu cầu, kể cả khi {Tên nhóm mới} chưa duyệt hoặc từ chối. Mỗi thành phố bạn chỉ ở 1 nhóm. Bạn vẫn giữ 100% tem trong Hộ chiếu của tôi và vẫn xem được ảnh của các tem đã đạt trước khi rời, nhưng không xem được album nhóm từ lúc rời. Nếu bạn là thành viên cuối cùng, nhóm sẽ giải tán và điểm mùa bị xóa. | Hủy, Rời và gửi yêu cầu |
| MSG-14-08 | Lỗi | Banner đầu màn hình — dùng MSG-47-01 của APP-47 (không khóa app) | Mất kết nối mạng | Bạn kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại nhé. | Thử lại, × |
| MSG-14-09 | Thông báo | Toàn màn hình | Đã gửi yêu cầu tham gia | Trưởng nhóm {tên nhóm} sẽ duyệt yêu cầu của bạn. Mình sẽ báo bạn ngay khi có kết quả. | Về trang chủ |
| MSG-14-10 | Thông báo | Thông báo đẩy |  | Yêu cầu tham gia {tên nhóm} chưa được duyệt. |  |
| MSG-14-11 | Lỗi | Dòng báo lỗi dưới ô / Popup | Nhóm đã đủ người | Nhóm {tên nhóm} đã đủ {số thành viên tối đa} thành viên nên chưa nhận thêm người. Bạn hỏi trưởng nhóm hoặc tham gia nhóm khác nhé. | Đã hiểu |
| MSG-14-12 | Lỗi | Popup; ở APP-12 là dòng lỗi dưới ô thành phố | Bạn đã đổi nhóm tuần này | Mỗi tuần chơi bạn chỉ được đổi nhóm {số lần} lần ở mỗi thành phố. Bạn thử lại từ tuần sau nhé. | Đã hiểu |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Người dùng đã rời nhóm A và vào nhóm B ở Hà Nội trong tuần này | Gửi yêu cầu vào nhóm C ở Hà Nội cùng tuần | Hiện MSG-14-12, không tạo yêu cầu; sang tuần chơi sau thì gửi được |
| AT-02 | Người dùng là trưởng nhóm A, nhóm A còn thành viên khác | Gửi yêu cầu vào nhóm B cùng thành phố, đồng ý MSG-14-07, chọn người kế nhiệm ở MSG-16-07 | Người được chọn thành trưởng nhóm A và thấy các yêu cầu chờ; người dùng rời nhóm A, có yêu cầu chờ duyệt ở nhóm B, hiện MSG-16-13 (A4) |
| AT-03 | Như AT-02 | Bấm “Hủy” ở MSG-16-07, hoặc người được chọn không còn trong nhóm A | Vẫn là trưởng nhóm A, không tạo yêu cầu ở nhóm B (A4) |
| AT-04 | Người dùng là thành viên thường, hoặc là người cuối cùng của nhóm A | Đồng ý MSG-14-07 | Không hiện MSG-16-07, gửi yêu cầu ngay (A4) |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Thông tin xem trước của nhóm theo mã (ảnh nhóm, tên, số thành viên, thành phố, trưởng nhóm), trạng thái nhóm; tạo yêu cầu tham gia “Chờ duyệt”. |

## 12. Yêu cầu phi chức năng riêng

- Thẻ nhóm hiển thị trong 1,5 giây sau khi bấm “Tìm nhóm”.

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| group_join_view | Mở APP-14 |  |
| group_join_request | Gửi yêu cầu tham gia thành công | Số thành viên hiện tại, có rời nhóm cũ hay không |
| group_join | Được duyệt vào nhóm | Số thành viên sau khi vào |
| group_join_fail | Lỗi | Mã lỗi |

## 14. Màn hình liên quan

- APP-01 – Màn hình chờ (file `APP-01.md`)
- APP-11 – Nhóm của tôi (file `APP-11.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)
- APP-15 – Chi tiết nhóm (file `APP-15.md`)
- APP-13 – Mời thành viên (file `APP-13.md`)
- APP-16 – Quản lý nhóm (file `APP-16.md`)

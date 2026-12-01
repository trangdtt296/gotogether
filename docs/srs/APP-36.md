# APP-36 – Chung kết mùa

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Voucher, Premium và vé
- **Màn hình làm gì:** Giới thiệu sự kiện offline cuối mùa của thành phố và mua vé.
- **Thành phần chính:** Thời gian, địa điểm, nội dung chương trình, đếm ngược, quyền mua sớm của tôi, giá vé (kèm dòng giảm giá nếu có Premium), ghi chú biên lai và hoàn tiền, nút Mua vé mở thẳng APP-35.
- **Ghi chú từ danh sách màn hình:** Mỗi tài khoản mua duy nhất 01 vé đơn {gia_ve} mỗi mùa mỗi thành phố; Premium mua sớm {gio_mua_som} giờ và giảm {muc_giam}% (cấu hình từng sự kiện ở ADM-12). Tối đa 1 sự kiện chính + 1 sự kiện thay thế mỗi thành phố mỗi mùa; 24 giờ ưu tiên cho người có vé bị hủy (QĐ-61).
- **Phiên bản SRS:** 1.2 · Phát triển sau (QĐ-65) – Cập nhật theo review SRS v1.1 (QĐ-61, GT-018, GT-019, GT-043, GT-051, GT-052) · cập nhật 30/11/2026

> ⚠️ **PHÁT TRIỂN SAU (QĐ-65).** Tạm hoãn sang giai đoạn sau theo QĐ-65 (chức năng liên quan đến tiền). Đặc tả bên dưới được giữ nguyên để phát triển sau, không xóa. Ở MVP: không mở bán vé chung kết trong app, ẩn banner chung kết ở APP-07 và mục “Chung kết mùa” ở APP-40. Đội vận hành có thể tự tổ chức và truyền thông sự kiện ngoài app.
> Không code chức năng thu tiền / hoàn tiền của màn hình này ở MVP. Chỉ làm phần ghi trong câu “Ở MVP” (nếu có) và để chỗ nối sẵn.

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-08, BR-05, BR-06, BR-09, BR-07, BR-10, BR-11.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-09.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-36 |
| Tên màn hình | Chung kết mùa |
| Phân hệ | Voucher, Premium và vé |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-07 (banner), APP-40 Hồ sơ cá nhân (mục Chung kết mùa), APP-38 Vé của tôi, APP-39 (thông báo mở bán, lịch thay thế) |
| Màn hình tiếp theo | APP-35 Thanh toán vé (01 vé), APP-38 Vé của tôi (đã có vé), APP-34 (người chưa Premium bấm “Xem quyền mua sớm”) |
| Màn hình liên quan | ADM-12 Sự kiện chung kết |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-36 giới thiệu sự kiện offline cuối mùa của thành phố: trao giải top nhóm của thành phố, triển lãm poster, mini game, tem “Chung kết”.

**Điều kiện trước**

- Admin đã tạo sự kiện cho thành phố.

**Sự kiện kích hoạt**

- Bấm banner ở APP-07 hoặc thông báo.

## 3. Luồng xử lý

### Luồng chính

1. Hiển thị thành phố, đếm ngược, thời gian, địa điểm, nội dung, quyền mua sớm và suất giảm {muc_giam}% của người dùng (Premium), giá vé đơn, số vé còn.
2. Thanh dưới cùng hiện giá vé đơn {gia_ve}; tài khoản Premium thấy thêm dòng “Premium giảm {muc_giam}%: {gia_ve} → {gia_sau_giam}” (BR-06), kèm ghi chú biên lai, hóa đơn VAT và không hoàn tiền ngay trên nút (BR-07).
3. Bấm “Mua vé”: máy chủ tạo đơn 01 Vé đơn tiêu chuẩn và bắt đầu giữ chỗ 5 phút (BR-09 của APP-35), app chuyển thẳng sang APP-35, không qua màn chọn vé (APP-37 đã bỏ).

### Luồng thay thế – A1. Trạng thái sự kiện

1. Chưa mở bán: nút “Báo tôi khi mở bán”. Đang mở bán sớm: chỉ người có quyền mua sớm mua được; người chưa có Premium thấy dòng “Đang mở bán sớm cho Premium. Mở bán cho mọi người lúc {giờ mở bán công khai}” kèm nút “Báo tôi khi mở bán” và nút chữ “Xem quyền mua sớm” (mở APP-34) (BR-11). Hết vé: nút “Báo tôi khi có vé” (vé được nhả lại khi người khác hết 5 phút giữ chỗ, BR-09 của APP-35). Bấm một trong hai nút nhắc này thì hiện toast MSG-36-01. Đã diễn ra: ẩn nút, hiện ảnh sự kiện (nếu có).

### Luồng thay thế – A4. Có sự kiện thay thế

1. Ban tổ chức mở sự kiện thay thế cho sự kiện đã hủy của mùa, thành phố này: APP-36 hiện thời gian mới (ghi “sự kiện thay thế”) và dòng giải thích người có vé bị hủy được mua lại 01 vé.
2. Người có vé bị hủy được mở lại nút “Mua vé” (suất mua đã được trả, BR-05 của APP-38) và được mua trong 24 giờ ưu tiên đầu tiên trước mọi người (BR-10), rồi đi tiếp APP-35 → APP-38 như luồng chính.
3. Giá: theo công thức BR-08 của APP-35 — mức giảm cao hơn giữa cờ bảo lưu và Premium hiện tại, tính trên giá vé của sự kiện thay thế; dùng cờ bảo lưu thì ghi MSG-35-05.

### Luồng thay thế – A3. Đã mua vé

1. Tài khoản đã mua vé của mùa ở thành phố này: thanh dưới cùng ghi “Bạn đã có vé”, nút đổi thành “Xem vé của tôi” mở APP-38 (BR-05).

### Luồng thay thế – A2. (đã bỏ) Có vé mời

1. Đã bỏ vé mời cho top 3 nhóm (QĐ-31). Mọi người dùng đều mua vé theo BR-05.

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); thông tin sự kiện phía dưới để rỗng (QĐ-15, QĐ-16).
2. Nút mua vé không bị khóa sẵn: bấm mới báo lỗi mạng (BR-14 của APP-47).

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; danh sách phía dưới để rỗng (QĐ-16).

### Luồng ngoại lệ – E3. Thành phố chưa công bố sự kiện

1. Hiện khối trống: “Chung kết mùa của {thành phố} sẽ được công bố sau.” và nút “Báo tôi khi có lịch”.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mua sớm: tài khoản Premium mua trước giờ mở bán công khai {số giờ mua sớm} giờ và được giảm {mức giảm}% cho tối đa 01 vé của mùa này ở thành phố này (BR-06, QĐ-05). Số giờ mua sớm {gio_mua_som} và mức giảm {muc_giam} cấu hình theo từng sự kiện ở ADM-12 (QĐ-41); app không ghi cứng. |
| BR-02 | Mỗi thành phố có tối đa 1 sự kiện chính thức đang hiệu lực mỗi mùa (cộng tối đa 1 sự kiện thay thế nếu sự kiện chính bị hủy) (QĐ-61). |
| BR-03 | (đã bỏ) Vé mời cho top 3 nhóm của thành phố. Đã bỏ theo QĐ-31. |
| BR-04 | Người dùng chưa có nhóm vẫn xem được trang sự kiện và vẫn mua vé thường được. |
| BR-08 | Sự kiện thay thế (QĐ-39): người có vé bị hủy được mua lại 01 vé qua đúng luồng APP-36 → APP-35 → APP-38, không có màn hình riêng. Giá mua lại theo BR-08 của APP-35: mức giảm cao hơn giữa cờ bảo lưu (đúng % đã hưởng ở vé bị hủy, kể cả khi gói Premium đã hết hạn) và % Premium hiện tại, tính trên giá vé của sự kiện thay thế; dùng cờ bảo lưu thì kèm dòng MSG-35-05. Cờ bảo lưu không cộng dồn sang mùa sau. |
| BR-05 | Mỗi tài khoản chỉ mua duy nhất 01 vé đơn tiêu chuẩn (giá {gia_ve} theo ADM-12) cho sự kiện của 1 mùa tại 1 thành phố (ngoại lệ: vé mua lại cho sự kiện thay thế khi vé cũ bị hủy, BR-08); không mua nhiều vé, không chọn số lượng. Vì vậy bấm “Mua vé” chuyển thẳng sang APP-35 (APP-37 đã bỏ, QĐ-27). Không có 2 vé trong cùng 1 đơn; người dùng chỉ có từ 2 vé trở lên khi mua vé chung kết cho các thành phố khác nhau (ví dụ Hà Nội, TP.HCM, Đà Nẵng). |
| BR-06 | Tài khoản Premium: đơn tự áp dụng mức giảm {muc_giam}% của sự kiện (−{so_tien_giam}) cho vé duy nhất này; dòng giảm giá hiện ngay ở thanh dưới cùng của APP-36 và trong tóm tắt đơn APP-35. |
| BR-09 | Giá vé, số giờ mua sớm và mức giảm cho Premium do admin đặt cho từng sự kiện ở ADM-12 và bị khóa kể từ khi mở bán sớm: mọi người mua cùng một sự kiện trả theo cùng một mức giá, số tiền hoàn khi sự kiện bị hủy luôn là số đã thanh toán. App lấy các giá trị này từ máy chủ, không ghi cứng (QĐ-41). |
| BR-07 | Ghi chú ngay trên nút “Mua vé” (QĐ-28): biên lai điện tử gửi qua email đăng ký; cần hóa đơn VAT công ty thì liên hệ hotro@gotogether.vn trong 24 giờ sau khi mua; vé không hoàn tiền vì lý do cá nhân; muốn nhường vé thì lưu ảnh vé và gửi mã QR cho người đi thay, mã chỉ quét vào cửa 01 lần (BR-05, BR-06 của APP-35). |
| BR-10 | Mở bán ưu tiên cho sự kiện thay thế (QĐ-61): 24 giờ đầu sau khi mở bán sự kiện thay thế chỉ dành cho tài khoản có vé bị hủy ở sự kiện chính của mùa, thành phố đó; sau 24 giờ mới tới mở bán sớm cho Premium và mở bán công khai theo cấu hình ở ADM-12. |
| BR-11 | Người chưa có Premium trong giai đoạn mở bán sớm không bấm “Mua vé” được; thấy giờ mở bán công khai và nút nhắc (A1). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: Mở bán sớm cho Premium: 01 vé, giảm 20% (`finale`)

```html
<div class="screen" style="background:#FFF8EE"><div style="position:absolute;left:0;right:0;top:0;height:300px;background:#FF5A47"><svg width="375" height="300" style="position:absolute;inset:0"><circle cx="40" cy="90" r="6" fill="#FFC83A" opacity=".8"/><circle cx="320" cy="80" r="4" fill="#fff" opacity=".8"/><circle cx="290" cy="210" r="8" fill="#FFC83A" opacity=".8"/><circle cx="60" cy="230" r="5" fill="#fff" opacity=".8"/><circle cx="200" cy="60" r="4" fill="#1E2A4A" opacity=".8"/></svg><div style="position:absolute;left:0;right:0;top:96px;text-align:center;color:#fff"><div style="font-size:13px;font-weight:900;letter-spacing:2px;opacity:.85">CHUNG KẾT MÙA 1</div><div style="font-size:34px;font-weight:900;line-height:1.1;margin-top:6px">Hà Nội</div><div style="display:flex;justify-content:center;gap:8px;margin-top:16px"><div style="width:62px;border-radius:14px;background:rgba(255,255,255,.18);padding:6px 0"><div style="font-size:22px;font-weight:900">12</div><div style="font-size:11px;font-weight:800;opacity:.85">ngày</div></div><div style="width:62px;border-radius:14px;background:rgba(255,255,255,.18);padding:6px 0"><div style="font-size:22px;font-weight:900">05</div><div style="font-size:11px;font-weight:800;opacity:.85">giờ</div></div><div style="width:62px;border-radius:14px;background:rgba(255,255,255,.18);padding:6px 0"><div style="font-size:22px;font-weight:900">31</div><div style="font-size:11px;font-weight:800;opacity:.85">phút</div></div></div></div></div><div class="sb" style="color:#fff"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#fff"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#fff"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#fff"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#fff"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#fff"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#fff"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#fff" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;right:24px;top:304px"><div style="display:flex;gap:10px;padding:8px 0"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/></svg></span><div><div style="font-size:12.5px;font-weight:800;color:#6A7390">Thời gian</div><div style="font-size:14.5px;font-weight:850;color:#1E2A4A;line-height:1.4">18:00, Thứ Bảy 06/12/2026</div></div></div><div style="display:flex;gap:10px;padding:8px 0"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="13" height="13" viewBox="-16 -16 32 48"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#1E2A4A"/><circle r="5.5" fill="#F4EADB"/></svg></span><div><div style="font-size:12.5px;font-weight:800;color:#6A7390">Địa điểm</div><div style="font-size:14.5px;font-weight:850;color:#1E2A4A;line-height:1.4">Nhà văn hóa Thanh niên, Hoàn Kiếm</div></div></div><div style="display:flex;gap:10px;padding:8px 0"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="9" cy="8.5" r="3"/><path d="M3.5 19c.8-3 3-4.6 5.5-4.6s4.7 1.6 5.5 4.6M15.5 6a3 3 0 0 1 0 5.6M17 14.6c1.9.6 3 2.1 3.5 4.4"/></svg></span><div><div style="font-size:12.5px;font-weight:800;color:#6A7390">Nội dung</div><div style="font-size:14.5px;font-weight:850;color:#1E2A4A;line-height:1.4">Trao giải top nhóm của thành phố, triển lãm poster mùa, mini game, tem “Chung kết”</div></div></div></div><div style="position:absolute;left:24px;right:24px;top:530px;border-radius:16px;background:#FFF1CC;padding:8px 14px;font-size:13.5px;font-weight:800;color:#1E2A4A;line-height:1.45">Premium: bạn mua sớm từ hôm nay, giảm 20%. Mở bán cho mọi người sau 48 giờ.</div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:10px 24px 30px"><div style="display:flex;justify-content:space-between;align-items:baseline;font-size:14px;font-weight:900;color:#1E2A4A"><span>1 vé đơn</span><span><s style="color:#B7AE9F;font-size:12.5px;font-weight:700">99.000đ</s> <span style="color:#109A70">79.200đ</span></span></div><div style="display:flex;justify-content:space-between;font-size:12px;font-weight:800;color:#109A70;margin-top:2px"><span>Premium giảm 20% (−19.800đ)</span><span style="color:#6A7390">Còn 312/400 vé</span></div><div style="font-size:11px;font-weight:700;color:#6A7390;line-height:1.4;margin:6px 0 8px">Biên lai điện tử gửi qua email đăng ký. Cần hóa đơn VAT công ty: liên hệ hotro@gotogether.vn trong 24 giờ sau khi mua. Vé không hoàn tiền vì lý do cá nhân. Muốn nhường vé: lưu ảnh vé về máy và gửi mã QR cho người đi thay (mã QR chỉ quét vào cửa 01 lần).</div><div class="btn-p" style="height:50px">Mua vé</div></div><div class="hi"></div><span class="pin" style="left:8px;top:110px">1</span><span class="pin" style="left:8px;top:330px">2</span><span class="pin" style="left:4px;top:534px">3</span><span class="pin" style="left:4px;top:762px">4</span><span class="pin" style="left:342px;top:652px">5</span><span class="pin" style="left:342px;top:690px">6</span></div>
```

### 5.2 Trạng thái: A4 Có sự kiện thay thế: mua lại 01 vé với mức giảm bảo lưu (MSG-35-05, số liệu minh họa) (`finale-repl`)

```html
<div class="screen" style="background:#FFF8EE"><div style="position:absolute;left:0;right:0;top:0;height:300px;background:#FF5A47"><svg width="375" height="300" style="position:absolute;inset:0"><circle cx="40" cy="90" r="6" fill="#FFC83A" opacity=".8"/><circle cx="320" cy="80" r="4" fill="#fff" opacity=".8"/><circle cx="290" cy="210" r="8" fill="#FFC83A" opacity=".8"/><circle cx="60" cy="230" r="5" fill="#fff" opacity=".8"/><circle cx="200" cy="60" r="4" fill="#1E2A4A" opacity=".8"/></svg><div style="position:absolute;left:0;right:0;top:96px;text-align:center;color:#fff"><div style="font-size:13px;font-weight:900;letter-spacing:2px;opacity:.85">CHUNG KẾT MÙA 1</div><div style="font-size:34px;font-weight:900;line-height:1.1;margin-top:6px">Hà Nội</div><div style="display:flex;justify-content:center;gap:8px;margin-top:16px"><div style="width:62px;border-radius:14px;background:rgba(255,255,255,.18);padding:6px 0"><div style="font-size:22px;font-weight:900">12</div><div style="font-size:11px;font-weight:800;opacity:.85">ngày</div></div><div style="width:62px;border-radius:14px;background:rgba(255,255,255,.18);padding:6px 0"><div style="font-size:22px;font-weight:900">05</div><div style="font-size:11px;font-weight:800;opacity:.85">giờ</div></div><div style="width:62px;border-radius:14px;background:rgba(255,255,255,.18);padding:6px 0"><div style="font-size:22px;font-weight:900">31</div><div style="font-size:11px;font-weight:800;opacity:.85">phút</div></div></div></div></div><div class="sb" style="color:#fff"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#fff"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#fff"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#fff"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#fff"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#fff"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#fff"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#fff" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;right:24px;top:304px"><div style="display:flex;gap:10px;padding:8px 0"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/></svg></span><div><div style="font-size:12.5px;font-weight:800;color:#6A7390">Thời gian (sự kiện thay thế)</div><div style="font-size:14.5px;font-weight:850;color:#1E2A4A;line-height:1.4">18:00, Chủ nhật 21/12/2026</div></div></div><div style="display:flex;gap:10px;padding:8px 0"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="13" height="13" viewBox="-16 -16 32 48"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#1E2A4A"/><circle r="5.5" fill="#F4EADB"/></svg></span><div><div style="font-size:12.5px;font-weight:800;color:#6A7390">Địa điểm</div><div style="font-size:14.5px;font-weight:850;color:#1E2A4A;line-height:1.4">Nhà văn hóa Thanh niên, Hoàn Kiếm</div></div></div><div style="display:flex;gap:10px;padding:8px 0"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="9" cy="8.5" r="3"/><path d="M3.5 19c.8-3 3-4.6 5.5-4.6s4.7 1.6 5.5 4.6M15.5 6a3 3 0 0 1 0 5.6M17 14.6c1.9.6 3 2.1 3.5 4.4"/></svg></span><div><div style="font-size:12.5px;font-weight:800;color:#6A7390">Nội dung</div><div style="font-size:14.5px;font-weight:850;color:#1E2A4A;line-height:1.4">Trao giải top nhóm của thành phố, triển lãm poster mùa, mini game, tem “Chung kết”</div></div></div></div><div style="position:absolute;left:24px;right:24px;top:530px;border-radius:16px;background:#FFF1CC;padding:8px 14px;font-size:13.5px;font-weight:800;color:#1E2A4A;line-height:1.45">Sự kiện thay thế cho lịch 06/12 đã hủy. Ai có vé bị hủy được mua lại 01 vé.</div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:10px 24px 30px"><div style="display:flex;justify-content:space-between;align-items:baseline;font-size:14px;font-weight:900;color:#1E2A4A"><span>1 vé đơn</span><span><s style="color:#B7AE9F;font-size:12.5px;font-weight:700">99.000đ</s> <span style="color:#109A70">79.200đ</span></span></div><div style="display:flex;justify-content:space-between;font-size:12px;font-weight:800;color:#109A70;margin-top:2px"><span>Ưu đãi giảm 20% từ vé trước bị hủy</span><span style="color:#6A7390">Còn 312/400 vé</span></div><div style="font-size:11px;font-weight:700;color:#6A7390;line-height:1.4;margin:6px 0 8px">Biên lai điện tử gửi qua email đăng ký. Cần hóa đơn VAT công ty: liên hệ hotro@gotogether.vn trong 24 giờ sau khi mua. Vé không hoàn tiền vì lý do cá nhân. Muốn nhường vé: lưu ảnh vé về máy và gửi mã QR cho người đi thay (mã QR chỉ quét vào cửa 01 lần).</div><div class="btn-p" style="height:50px">Mua vé</div></div><div class="hi"></div><span class="pin" style="left:342px;top:652px">5</span></div>
```

### 5.3 Trạng thái: A3 Đã mua vé: nút Xem vé của tôi (`finale-bought`)

```html
<div class="screen" style="background:#FFF8EE"><div style="position:absolute;left:0;right:0;top:0;height:300px;background:#FF5A47"><svg width="375" height="300" style="position:absolute;inset:0"><circle cx="40" cy="90" r="6" fill="#FFC83A" opacity=".8"/><circle cx="320" cy="80" r="4" fill="#fff" opacity=".8"/><circle cx="290" cy="210" r="8" fill="#FFC83A" opacity=".8"/><circle cx="60" cy="230" r="5" fill="#fff" opacity=".8"/><circle cx="200" cy="60" r="4" fill="#1E2A4A" opacity=".8"/></svg><div style="position:absolute;left:0;right:0;top:96px;text-align:center;color:#fff"><div style="font-size:13px;font-weight:900;letter-spacing:2px;opacity:.85">CHUNG KẾT MÙA 1</div><div style="font-size:34px;font-weight:900;line-height:1.1;margin-top:6px">Hà Nội</div><div style="display:flex;justify-content:center;gap:8px;margin-top:16px"><div style="width:62px;border-radius:14px;background:rgba(255,255,255,.18);padding:6px 0"><div style="font-size:22px;font-weight:900">12</div><div style="font-size:11px;font-weight:800;opacity:.85">ngày</div></div><div style="width:62px;border-radius:14px;background:rgba(255,255,255,.18);padding:6px 0"><div style="font-size:22px;font-weight:900">05</div><div style="font-size:11px;font-weight:800;opacity:.85">giờ</div></div><div style="width:62px;border-radius:14px;background:rgba(255,255,255,.18);padding:6px 0"><div style="font-size:22px;font-weight:900">31</div><div style="font-size:11px;font-weight:800;opacity:.85">phút</div></div></div></div></div><div class="sb" style="color:#fff"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#fff"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#fff"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#fff"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#fff"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#fff"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#fff"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#fff" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;right:24px;top:304px"><div style="display:flex;gap:10px;padding:8px 0"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/></svg></span><div><div style="font-size:12.5px;font-weight:800;color:#6A7390">Thời gian</div><div style="font-size:14.5px;font-weight:850;color:#1E2A4A;line-height:1.4">18:00, Thứ Bảy 06/12/2026</div></div></div><div style="display:flex;gap:10px;padding:8px 0"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="13" height="13" viewBox="-16 -16 32 48"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#1E2A4A"/><circle r="5.5" fill="#F4EADB"/></svg></span><div><div style="font-size:12.5px;font-weight:800;color:#6A7390">Địa điểm</div><div style="font-size:14.5px;font-weight:850;color:#1E2A4A;line-height:1.4">Nhà văn hóa Thanh niên, Hoàn Kiếm</div></div></div><div style="display:flex;gap:10px;padding:8px 0"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="9" cy="8.5" r="3"/><path d="M3.5 19c.8-3 3-4.6 5.5-4.6s4.7 1.6 5.5 4.6M15.5 6a3 3 0 0 1 0 5.6M17 14.6c1.9.6 3 2.1 3.5 4.4"/></svg></span><div><div style="font-size:12.5px;font-weight:800;color:#6A7390">Nội dung</div><div style="font-size:14.5px;font-weight:850;color:#1E2A4A;line-height:1.4">Trao giải top nhóm của thành phố, triển lãm poster mùa, mini game, tem “Chung kết”</div></div></div></div><div style="position:absolute;left:24px;right:24px;top:530px;border-radius:16px;background:#FFF1CC;padding:8px 14px;font-size:13.5px;font-weight:800;color:#1E2A4A;line-height:1.45">Premium: bạn mua sớm từ hôm nay, giảm 20%. Mở bán cho mọi người sau 48 giờ.</div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div style="display:flex;justify-content:space-between;font-size:14px;font-weight:900;color:#109A70;margin-bottom:8px"><span>Bạn đã có vé của mùa này ở Hà Nội</span></div><div style="font-size:12px;font-weight:700;color:#6A7390;line-height:1.4;margin-bottom:8px">Mỗi tài khoản mua 01 vé mỗi mùa mỗi thành phố.</div><div class="btn-p" style="height:50px">Xem vé của tôi</div></div><div class="hi"></div><span class="pin" style="left:4px;top:762px">4</span></div>
```

## 6. Mô tả thành phần

> APP-36 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Đầu trang và đếm ngược | Text + ô số | Có | Không | Tên sự kiện, thành phố, ngày giờ phút còn lại |  |
| 2 | Thông tin sự kiện | Danh sách dòng | Có | Không | Thời gian, Địa điểm, Nội dung |  |
| 3 | Quyền mua sớm | Ô thông tin | Khi người dùng có quyền | Không |  |  |
| 4 | Giá, số vé, nút chính | Text + nút | Có | Không | “1 vé đơn {gia_ve}”, “Còn x/y vé”, “Mua vé” | Theo A1, A3. Bấm “Mua vé” mở thẳng APP-35. |
| 5 | Dòng giảm giá Premium | Text | Khi tài khoản có Premium hoặc có cờ bảo lưu giảm giá | Không | “Premium giảm {muc_giam}%: {gia_ve} → {gia_sau_giam}” hoặc MSG-35-05 “Áp dụng lại ưu đãi giảm {muc_giam}% từ vé sự kiện trước bị hủy (−{so_tien_giam})” | BR-06, BR-08. |
| 6 | Ghi chú biên lai và hoàn tiền | Text nhỏ | Có | Không | MSG-35-04 | Ngay trên nút “Mua vé” (BR-07). |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm nút chính | Theo trạng thái | Mua vé: mở thẳng APP-35 với 01 vé / Đã có vé: mở APP-38 / Chưa mở bán, hết vé: đăng ký nhận thông báo. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-36-01 | Thông báo | Toast |  | Đã bật nhắc. Mình sẽ báo bạn khi mở bán / có vé. |  |
| MSG-36-02 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |
| MSG-36-03 | (đã bỏ) |  |  | Màn hình không còn khối báo lỗi riêng. Máy chủ lỗi thì hiện banner MSG-47-08, lỗi mạng thì MSG-47-01; danh sách phía dưới để rỗng (QĐ-16). |  |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Sự kiện (ADM-12), vé còn, quyền mua sớm, vé người dùng đã mua ở thành phố này. |

## 10. Yêu cầu phi chức năng riêng

- Ảnh sự kiện tải chậm không chặn phần chữ của trang.

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| finale_view | Mở APP-36 | Trạng thái sự kiện |

## 12. Màn hình liên quan

- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-40 – Hồ sơ cá nhân (file `APP-40.md`)
- APP-38 – Vé của tôi (file `APP-38.md`)
- APP-39 – Thông báo (file `APP-39.md`)
- APP-35 – Thanh toán vé (giả lập) (file `APP-35.md`)
- APP-34 – Giới thiệu Premium (file `APP-34.md`)
- ADM-12 – Sự kiện chung kết (file `ADM-12.md`)
- APP-37 – (đã bỏ) Chọn vé (file `APP-37.md`)

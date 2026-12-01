# APP-35 – Thanh toán vé (giả lập)

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Voucher, Premium và vé
- **Màn hình làm gì:** Thanh toán vé chung kết (giả lập trong bản demo).
- **Thành phần chính:** Đồng hồ giữ chỗ, tóm tắt đơn (01 vé, giá {gia_ve}, dòng giảm {muc_giam}% nếu có), chọn phương thức thanh toán, ghi chú biên lai / hóa đơn VAT / không hoàn tiền, nút Thanh toán, màn hình thành công.
- **Ghi chú từ danh sách màn hình:** Chỉ còn đơn vé (Premium mua ở APP-34). Giữ chỗ 5 phút tính từ lúc bấm Mua vé tạo đơn; giá khóa theo trạng thái Premium lúc tạo đơn. Cổng thanh toán, hoàn tiền, VAT: Áp dụng khi vận hành thật (QĐ-60).
- **Phiên bản SRS:** 1.2 · Phát triển sau (QĐ-65) – Cập nhật theo review SRS v1.1 (QĐ-54, QĐ-60, GT-017, GT-018, GT-019, GT-052, GT-082, GT-086) · cập nhật 30/11/2026

> ⚠️ **PHÁT TRIỂN SAU (QĐ-65).** Tạm hoãn sang giai đoạn sau theo QĐ-65 (chức năng liên quan đến tiền). Đặc tả bên dưới được giữ nguyên để phát triển sau, không xóa. Ở MVP: không bán vé, không có màn thanh toán.
> Không code chức năng thu tiền / hoàn tiền của màn hình này ở MVP. Chỉ làm phần ghi trong câu “Ở MVP” (nếu có) và để chỗ nối sẵn.

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-05, BR-06, BR-07, BR-08, BR-09, BR-04.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-01, BR-08, BR-09.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-35 |
| Tên màn hình | Thanh toán vé (giả lập) |
| Phân hệ | Voucher, Premium và vé |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người mua vé chung kết |
| Màn hình trước | APP-36 Chung kết mùa (nút “Mua vé”) |
| Màn hình tiếp theo | Màn hình thành công → APP-38 Vé của tôi; APP-36 (hết giờ giữ chỗ, hoặc quay lại) |
| Màn hình liên quan | ADM-13 Đơn hàng |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-35 là màn thanh toán vé chung kết. Premium không còn thanh toán ở đây mà mua qua In-App Purchase ở APP-34 (QĐ-54).

Phạm vi MVP (QĐ-60): thanh toán vé là giả lập trong bản demo (tóm tắt đơn, phương thức, xác nhận, màn hình thành công, không trừ tiền thật). Các yêu cầu chỉ có ý nghĩa khi tích hợp cổng thanh toán thật được ghi nhãn “(Áp dụng khi vận hành thật)”: tích hợp MoMo / ZaloPay / thẻ qua cổng, webhook, đối soát, hoàn tiền 7–14 ngày, hóa đơn VAT, lưu chứng từ 5 năm, chịu tải 3.000 người dùng đồng thời lúc mở bán.

**Sự kiện kích hoạt**

- Bấm “Mua vé” ở APP-36: máy chủ tạo đơn 01 vé đơn tiêu chuẩn và giữ chỗ 5 phút ngay lúc này (BR-09).

**Kết quả sau khi hoàn thành**

- Đơn vé được ghi nhận (dữ liệu giả lập trong bản demo), vé xuất hiện ở APP-38.

## 3. Luồng xử lý

### Luồng chính

1. Hiển thị dải “Bản demo…”, đồng hồ giữ chỗ, tóm tắt đơn (01 vé, sự kiện, giá {gia_ve}, dòng giảm giá nếu có, tổng), phương thức.
2. Bấm nút “Thanh toán {tổng}”: giả lập xử lý 1,5 giây, mở màn hình thành công MSG-35-01 (01 vé, số tiền, nút “Xem vé” mở APP-38).

### Luồng thay thế – A1. Thanh toán vé

1. Mở từ “Mua vé” ở APP-36: đơn hàng mặc định là 01 Vé đơn tiêu chuẩn giá {gia_ve}, không có bước chọn số lượng (APP-37 đã bỏ).
2. Tài khoản Premium (trạng thái lúc tạo đơn) chưa dùng suất giảm của mùa ở thành phố này: tóm tắt đơn tự thêm dòng “Premium giảm {muc_giam}%” −{so_tien_giam} (BR-08). Mua lại cho sự kiện thay thế mà tài khoản có cờ bảo lưu: dòng giảm giá theo công thức BR-08, ghi MSG-35-05 khi mức giảm đến từ cờ bảo lưu.
3. Giữ chỗ 5 phút tính từ lúc bấm “Mua vé” ở APP-36 (máy chủ tạo đơn); đồng hồ đếm ngược hiện trong tóm tắt đơn. Hết 5 phút chưa thanh toán thì nhả vé và hiện MSG-35-03 (BR-09).
4. Phương thức: MoMo, ZaloPay, thẻ ATM nội địa, Visa / Mastercard. Ngay trên nút thanh toán có ghi chú biên lai, hóa đơn VAT và không hoàn tiền (BR-05, BR-06). Thành công: nút “Xem vé” mở APP-38.

### Luồng thay thế – A2. (đã chuyển) Thanh toán Premium

1. Chuyển sang In-App Purchase ở APP-34 (QĐ-54).

### Luồng ngoại lệ – E1. Thanh toán thất bại (giả lập)

1. Bản demo có thêm phương thức “Giả lập thất bại” ở cuối danh sách phương thức (chỉ có trong bản demo, ẩn ở bản vận hành thật) để kiểm thử: chọn phương thức này rồi bấm thanh toán thì hiện MSG-35-02 với nút “Thử lại”; giữ chỗ vẫn chạy tiếp theo đồng hồ.
2. Bản vận hành thật: cổng thanh toán báo thất bại thì hiện MSG-35-02 (Áp dụng khi vận hành thật).

### Luồng ngoại lệ – E2. Hết giờ giữ chỗ

1. Đồng hồ về 0 khi chưa thanh toán xong: máy chủ nhả vé, app hiện MSG-35-03, bấm “Về trang chung kết” mở APP-36.

### Luồng ngoại lệ – E3. Thanh toán ví ngoài về trễ (Áp dụng khi vận hành thật)

1. Ví điện tử báo thanh toán thành công sau khi đã hết 5 phút giữ chỗ: còn vé thì xuất vé bình thường; hết vé thì hệ thống tự hoàn tiền về phương thức ban đầu và gửi thông báo luôn gửi “Đã hoàn tiền vé” (BR-09).

### Luồng ngoại lệ – E4. Mất mạng, máy chủ lỗi

1. Banner MSG-47-01 / MSG-47-08; đơn và giữ chỗ trên máy chủ không bị hủy, người dùng bấm “Thử lại” trong thời gian giữ chỗ.

### Luồng ngoại lệ – E5. Danh sách trống (trạng thái rỗng)

1. Đơn hàng không còn (mở lại từ thông báo cũ): hiện “Đơn này không còn” và nút quay về màn hình trước.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Phạm vi MVP (QĐ-60): bản demo không gọi cổng thanh toán thật. (Áp dụng khi vận hành thật) Tích hợp cổng thanh toán (MoMo, ZaloPay, thẻ nội địa, Visa / Mastercard): máy chủ tạo giao dịch với cổng, nhận kết quả qua webhook có ký số, chỉ coi là thành công khi webhook xác nhận; đối soát tự động hằng ngày giữa đơn ở ADM-13 và báo cáo của cổng, lệch thì cảnh báo đội vận hành. |
| BR-02 | Premium không thanh toán ở APP-35 mà mua qua In-App Purchase ở APP-34 (QĐ-54); vé sự kiện (dịch vụ ngoài đời) thanh toán qua ví điện tử, thẻ. |
| BR-03 | Mỗi đơn có mã đơn, lưu ở ADM-13. |
| BR-05 | Biên lai và hóa đơn VAT (QĐ-28; phần hóa đơn VAT và lưu chứng từ 5 năm: Áp dụng khi vận hành thật): giao dịch qua App Store / Google Play hoặc cổng thanh toán gửi biên lai điện tử qua email đăng ký. Khách cần xuất hóa đơn VAT công ty thì liên hệ bộ phận hỗ trợ (hotro@gotogether.vn) trong vòng 24 giờ sau khi mua. Nội dung này hiện thành dòng ghi chú ngay trên nút thanh toán. |
| BR-06 | Chính sách không hoàn tiền (QĐ-28): vé đã mua (tối đa 01 vé / tài khoản / mùa / thành phố, trừ vé mua lại cho sự kiện thay thế) không hoàn trả với lý do cá nhân; app không có chức năng chuyển vé; nếu muốn nhường vé cho người khác, người giữ lưu ảnh vé về máy và gửi mã QR cho người đó đi quét (mã QR chỉ quét vào cửa 01 lần, BR-06 của APP-38). Trường hợp sự kiện bị Ban tổ chức hủy thì hoàn đúng số tiền đã thanh toán (sau giảm giá nếu có) theo BR-05 của APP-38. |
| BR-07 | Mỗi tài khoản chỉ mua được 01 vé cho sự kiện chung kết của 1 mùa tại 1 thành phố. Đã có vé thì APP-36 đổi nút thành “Xem vé của tôi”, không mở được APP-35 cho đơn vé thứ 2. Ngoại lệ: vé đã bị hủy do Ban tổ chức hủy sự kiện thì không tính vào giới hạn này; tài khoản được mua lại 01 vé cho sự kiện thay thế của đúng mùa, thành phố đó, giá theo BR-08 (BR-05 của APP-38). |
| BR-08 | Giảm giá vé (QĐ-61): tài khoản Premium (trạng thái lúc tạo đơn, BR-09) được giảm {muc_giam}% của sự kiện ở ADM-12, số tiền giảm {so_tien_giam} = {gia_ve} × {muc_giam}%, tự áp dụng vào đơn, hiện rõ ở APP-36 và trong tóm tắt đơn APP-35. Mua lại cho sự kiện thay thế: mức giảm áp dụng = mức cao hơn giữa (a) % của cờ bảo lưu (đúng % đã hưởng ở vé bị hủy) và (b) % Premium của sự kiện thay thế nếu tài khoản đang có Premium; tính trên giá vé của sự kiện thay thế. Khi mức (a) được dùng, dòng giảm giá ghi MSG-35-05. Thanh toán xong thì cờ bảo lưu được dùng hết (BR-05 của APP-38). App không ghi cứng giá hay %; mọi con số lấy từ máy chủ. |
| BR-09 | Giữ chỗ vé 5 phút tính từ lúc bấm “Mua vé” ở APP-36 và máy chủ tạo đơn giữ chỗ (khớp NFR-08), để chống bán lố số vé (QĐ-61). Quyền mua sớm và mức giảm được khóa theo trạng thái Premium tại thời điểm tạo đơn: Premium hết hạn hoặc mới mua trong 5 phút giữ chỗ không làm đổi giá đơn đó. Thanh toán thất bại hoặc hết giờ thì nhả chỗ ngay. (Áp dụng khi vận hành thật) Ví ngoài báo thành công sau khi hết giữ chỗ mà vé đã hết thì tự hoàn tiền (E3). |
| BR-04 | (đã chuyển) Đơn Premium chuyển sang In-App Purchase ở APP-34 (QĐ-54). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: A1 Thanh toán 01 vé từ APP-36 (Premium giảm 20%) (`pay-ticket`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Thanh toán</div></div><div style="position:absolute;left:24px;right:24px;top:108px;border-radius:14px;background:#FFF1CC;padding:9px 14px;font-size:12.5px;font-weight:800;color:#1E2A4A">Bản demo: thanh toán giả lập, không trừ tiền thật.</div><div style="position:absolute;left:24px;top:156px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:12px 16px;box-sizing:border-box"><div style="display:flex;justify-content:space-between;font-size:13px;font-weight:800;color:#6A7390"><span>Đơn hàng</span><span style="color:#E0402F">Giữ vé cho bạn 04:59</span></div><div style="display:flex;justify-content:space-between;margin-top:6px;font-size:14.5px;font-weight:850;color:#1E2A4A"><span>01 Vé đơn tiêu chuẩn</span><span style="white-space:nowrap">99.000đ</span></div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Chung kết mùa 1, Hà Nội, 18:00 Thứ Bảy 06/12</div><div style="display:flex;justify-content:space-between;margin-top:6px;font-size:14.5px;font-weight:850;color:#109A70"><span>Premium giảm 20%</span><span style="white-space:nowrap">−19.800đ</span></div><div style="border-top:1.5px solid #F0E4D2;margin-top:10px;padding-top:8px;display:flex;justify-content:space-between;font-size:17px;font-weight:900;color:#1E2A4A"><span>Tổng</span><span>79.200đ</span></div></div><div style="position:absolute;left:24px;top:352px;font-size:15px;font-weight:900;color:#1E2A4A">Phương thức</div><div style="position:absolute;left:24px;top:378px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px;box-sizing:border-box"><div style="height:54px;display:flex;align-items:center;gap:12px;"><span style="width:34px;height:34px;border-radius:10px;background:#F4EADB;flex:none"></span><div style="flex:1"><div style="font-size:14.5px;font-weight:900;color:#1E2A4A">Ví MoMo</div><div style="font-size:12px;font-weight:700;color:#6A7390">Thanh toán nhanh qua ví</div></div><svg width="22" height="22" viewBox="0 0 24 24"><circle cx="12" cy="12" r="11" fill="#FF5A47"/><circle cx="12" cy="12" r="4.5" fill="#fff"/></svg></div><div style="height:54px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:34px;height:34px;border-radius:10px;background:#F4EADB;flex:none"></span><div style="flex:1"><div style="font-size:14.5px;font-weight:900;color:#1E2A4A">ZaloPay</div><div style="font-size:12px;font-weight:700;color:#6A7390">Thanh toán qua Zalo</div></div><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8"></span></div><div style="height:54px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:34px;height:34px;border-radius:10px;background:#F4EADB;flex:none"></span><div style="flex:1"><div style="font-size:14.5px;font-weight:900;color:#1E2A4A">Thẻ ATM, Visa, Mastercard</div><div style="font-size:12px;font-weight:700;color:#6A7390">Thẻ nội địa và quốc tế</div></div><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8"></span></div></div><div style="position:absolute;left:24px;right:24px;top:624px;font-size:11.5px;font-weight:700;color:#6A7390;line-height:1.45">Biên lai điện tử gửi qua email đăng ký. Cần hóa đơn VAT công ty: liên hệ hotro@gotogether.vn trong 24 giờ sau khi mua. Vé không hoàn tiền vì lý do cá nhân. Muốn nhường vé: lưu ảnh vé về máy và gửi mã QR cho người đi thay (mã QR chỉ quét vào cửa 01 lần).</div><div class="btn-p" style="position:absolute;left:24px;top:716px;width:327px">Thanh toán 79.200đ</div><div class="hi"></div><span class="pin" style="left:4px;top:164px">2</span><span class="pin" style="left:150px;top:150px">7</span><span class="pin" style="left:4px;top:386px">3</span><span class="pin" style="left:342px;top:628px">6</span><span class="pin" style="left:4px;top:724px">4</span></div>
```

### 5.2 Trạng thái: Mua lại cho sự kiện thay thế, không còn Premium nhưng có bảo lưu giảm 20% (MSG-35-05) (`pay-ticket-carry`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Thanh toán</div></div><div style="position:absolute;left:24px;right:24px;top:108px;border-radius:14px;background:#FFF1CC;padding:9px 14px;font-size:12.5px;font-weight:800;color:#1E2A4A">Bản demo: thanh toán giả lập, không trừ tiền thật.</div><div style="position:absolute;left:24px;top:156px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:12px 16px;box-sizing:border-box"><div style="display:flex;justify-content:space-between;font-size:13px;font-weight:800;color:#6A7390"><span>Đơn hàng</span><span style="color:#E0402F">Giữ vé cho bạn 04:59</span></div><div style="display:flex;justify-content:space-between;margin-top:6px;font-size:14.5px;font-weight:850;color:#1E2A4A"><span>01 Vé đơn tiêu chuẩn</span><span style="white-space:nowrap">99.000đ</span></div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Chung kết mùa 1, Hà Nội, 18:00 Chủ nhật 21/12 (sự kiện thay thế)</div><div style="margin-top:6px;font-size:13px;font-weight:850;color:#109A70;line-height:1.4">Áp dụng lại ưu đãi giảm 20% từ vé sự kiện trước bị hủy (−19.800đ)</div><div style="border-top:1.5px solid #F0E4D2;margin-top:10px;padding-top:8px;display:flex;justify-content:space-between;font-size:17px;font-weight:900;color:#1E2A4A"><span>Tổng</span><span>79.200đ</span></div></div><div style="position:absolute;left:24px;top:352px;font-size:15px;font-weight:900;color:#1E2A4A">Phương thức</div><div style="position:absolute;left:24px;top:378px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px;box-sizing:border-box"><div style="height:54px;display:flex;align-items:center;gap:12px;"><span style="width:34px;height:34px;border-radius:10px;background:#F4EADB;flex:none"></span><div style="flex:1"><div style="font-size:14.5px;font-weight:900;color:#1E2A4A">Ví MoMo</div><div style="font-size:12px;font-weight:700;color:#6A7390">Thanh toán nhanh qua ví</div></div><svg width="22" height="22" viewBox="0 0 24 24"><circle cx="12" cy="12" r="11" fill="#FF5A47"/><circle cx="12" cy="12" r="4.5" fill="#fff"/></svg></div><div style="height:54px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:34px;height:34px;border-radius:10px;background:#F4EADB;flex:none"></span><div style="flex:1"><div style="font-size:14.5px;font-weight:900;color:#1E2A4A">ZaloPay</div><div style="font-size:12px;font-weight:700;color:#6A7390">Thanh toán qua Zalo</div></div><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8"></span></div><div style="height:54px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="width:34px;height:34px;border-radius:10px;background:#F4EADB;flex:none"></span><div style="flex:1"><div style="font-size:14.5px;font-weight:900;color:#1E2A4A">Thẻ ATM, Visa, Mastercard</div><div style="font-size:12px;font-weight:700;color:#6A7390">Thẻ nội địa và quốc tế</div></div><span style="width:20px;height:20px;border-radius:50%;box-shadow:inset 0 0 0 2px #D9CDB8"></span></div></div><div style="position:absolute;left:24px;right:24px;top:624px;font-size:11.5px;font-weight:700;color:#6A7390;line-height:1.45">Biên lai điện tử gửi qua email đăng ký. Cần hóa đơn VAT công ty: liên hệ hotro@gotogether.vn trong 24 giờ sau khi mua. Vé không hoàn tiền vì lý do cá nhân. Muốn nhường vé: lưu ảnh vé về máy và gửi mã QR cho người đi thay (mã QR chỉ quét vào cửa 01 lần).</div><div class="btn-p" style="position:absolute;left:24px;top:716px;width:327px">Thanh toán 79.200đ</div><div class="hi"></div><span class="pin" style="left:4px;top:164px">2</span></div>
```

### 5.3 Trạng thái: Thanh toán vé thành công (MSG-35-01) (`pay-ok`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:190px;display:flex;justify-content:center"><div style="width:120px;height:120px;border-radius:50%;background:#DDF7EC;display:grid;place-items:center"><svg width="60" height="60" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div></div><div style="position:absolute;left:32px;right:32px;top:340px;text-align:center"><div style="font-size:26px;font-weight:900;color:#1E2A4A">Thanh toán thành công</div><div style="font-size:15.5px;font-weight:650;color:#6A7390;line-height:1.5;margin-top:8px">Bạn đã có 01 vé Chung kết mùa 1, Hà Nội (79.200đ). Biên lai điện tử đã gửi tới email của bạn.</div><div style="display:inline-block;margin-top:14px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#F4EADB;color:#6A7390;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Bản demo: không trừ tiền thật</span></div></div><div class="btn-p" style="position:absolute;left:24px;top:650px;width:327px">Xem vé</div><div style="position:absolute;left:0;right:0;top:724px;text-align:center;font-size:15.5px;font-weight:900;color:#6A7390">Về trang chủ</div><div class="hi"></div><span class="pin" style="left:8px;top:348px">5</span></div>
```

## 6. Mô tả thành phần

> APP-35 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Dải demo | Ô thông tin | Có | Không | “Bản demo: thanh toán giả lập, không trừ tiền thật.” |  |
| 2 | Tóm tắt đơn | Thẻ | Có | Không | 01 Vé đơn tiêu chuẩn {gia_ve}, sự kiện, dòng giảm giá (nếu có), tổng |  |
| 3 | Phương thức | Danh sách chọn 1 | Có | Có | MoMo | MoMo, ZaloPay, thẻ ATM nội địa, Visa / Mastercard; bản demo có thêm “Giả lập thất bại” (E1). |
| 4 | Nút xác nhận | Nút chính | Có | Không | “Thanh toán {tổng}” |  |
| 6 | Ghi chú biên lai và hoàn tiền | Text nhỏ | Có (đơn vé); đơn Premium chỉ có câu biên lai | Không | MSG-35-04 | Ngay trên nút thanh toán (BR-05, BR-06). |
| 7 | Đồng hồ giữ chỗ | Text | Đơn vé | Không | “Giữ vé cho bạn 04:59” | Đếm ngược 5 phút (BR-09). |
| 5 | Màn hình thành công | Toàn màn hình | Sau khi xác nhận | Không | “Thanh toán thành công” + nội dung theo đơn | 01 vé, {số tiền đã thanh toán}, nút “Xem vé” (GT-082). |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Chọn phương thức | Bất kỳ | Đổi phương thức. |
| AC-02 | Bấm “Thanh toán {tổng}” | Còn thời gian giữ chỗ | Giả lập, mở thành công; phương thức “Giả lập thất bại” thì MSG-35-02 (E1). |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-35-01 | Thông báo | Toàn màn hình | Thanh toán thành công | {Nội dung theo đơn} |  |
| MSG-35-02 | Lỗi | Popup | Thanh toán chưa thành công | Bạn thử lại nhé. | Thử lại |
| MSG-35-03 | Thông báo | Popup | Hết thời gian giữ vé | Vé đã được nhả sau 5 phút chưa thanh toán. Bạn quay lại trang chung kết để mua lại nếu còn vé. | Về trang chung kết |
| MSG-35-05 | Thông tin | Dòng giảm giá trong tóm tắt đơn (và ở thanh dưới APP-36) |  | Áp dụng lại ưu đãi giảm {muc_giam}% từ vé sự kiện trước bị hủy (−{so_tien_giam}) |  |
| MSG-35-04 | Thông tin | Dòng chữ nhỏ ngay trên nút thanh toán (đơn vé) |  | Biên lai điện tử gửi qua email đăng ký. Cần hóa đơn VAT công ty: liên hệ hotro@gotogether.vn trong 24 giờ sau khi mua. Vé không hoàn tiền vì lý do cá nhân. Muốn nhường vé: lưu ảnh vé về máy và gửi mã QR cho người đi thay (mã QR chỉ quét vào cửa 01 lần). |  |

## 9. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Bấm “Mua vé” lúc 20:00:00, đơn được tạo và giữ chỗ | Chưa thanh toán tới 20:05:00 | Máy chủ nhả vé; app hiện MSG-35-03; số vé còn ở APP-36 tăng lại 1 |
| AT-02 | Bản demo, đang giữ chỗ | Chọn phương thức “Giả lập thất bại” và bấm thanh toán | Hiện MSG-35-02; giữ chỗ vẫn chạy; chọn phương thức khác và bấm lại thì thành công nếu còn giờ |
| AT-03 | Tài khoản Premium tạo đơn lúc 20:00 (giá đã giảm); gói hết hạn lúc 20:02 | Thanh toán lúc 20:03 | Vẫn thanh toán giá đã giảm (giá khóa theo trạng thái lúc tạo đơn, BR-09) |
| AT-04 | Vé cũ bị hủy đã mua với giảm 20% (cờ bảo lưu 20%); sự kiện thay thế giảm 25% cho Premium; tài khoản đang có Premium | Tạo đơn mua lại | Đơn áp dụng 25% (mức cao hơn), không ghi MSG-35-05 |
| AT-05 | Như AT-04 nhưng tài khoản không còn Premium | Tạo đơn mua lại | Đơn áp dụng 20% từ cờ bảo lưu, dòng giảm giá ghi MSG-35-05 |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Ghi nhận | Đơn vé (giả lập trong bản demo): người mua, sự kiện, giá vé, mức giảm và nguồn giảm (Premium / cờ bảo lưu), số tiền, phương thức, thời điểm tạo đơn và hết giữ chỗ, trạng thái Premium lúc tạo đơn, trạng thái đơn. |

## 11. Yêu cầu phi chức năng riêng

- Mọi đơn có mã đơn riêng để đối soát (Áp dụng khi vận hành thật: đối soát với cổng thanh toán hằng ngày).
- (Áp dụng khi vận hành thật) Chịu tải 3.000 người dùng đồng thời lúc mở bán, không bán lố vé (NFR-08).

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| checkout_confirm | Xác nhận | Loại đơn, số tiền |

## 13. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Chọn cổng thanh toán nào khi vận hành thật (MoMo, ZaloPay hay cổng tổng hợp như VNPay / PayOS)?

## 14. Màn hình liên quan

- APP-36 – Chung kết mùa (file `APP-36.md`)
- APP-38 – Vé của tôi (file `APP-38.md`)
- ADM-13 – Đơn hàng (file `ADM-13.md`)

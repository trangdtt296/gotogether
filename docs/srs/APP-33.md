# APP-33 – Chi tiết voucher

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Voucher, Premium và vé
- **Màn hình làm gì:** Đưa mã QR cho nhân viên quán quét.
- **Thành phần chính:** Mã QR cố định, mã chữ số dự phòng, điều kiện áp dụng, hạn dùng, địa chỉ quán.
- **Ghi chú từ danh sách màn hình:** Chấp nhận rủi ro mã cố định: ảnh chụp mã bị người ngoài quét trước thì voucher thành đã dùng cho cả nhóm.
- **Phiên bản SRS:** 1.0 · Đã cập nhật theo review · cập nhật 27/11/2026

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
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-02.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-33 |
| Tên màn hình | Chi tiết voucher |
| Phân hệ | Voucher, Premium và vé |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Thành viên của nhóm nhận voucher |
| Màn hình trước | APP-32, APP-20 |
| Màn hình tiếp theo | APP-32 |
| Màn hình liên quan | ADM-09 (quét và đối chiếu mã) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-33 dùng voucher tại quầy. Màn hình hiện sẵn mã QR của voucher; nhân viên quán quét mã thì voucher mới chuyển sang “Đã dùng”. Người dùng không cần bấm nút nào để kích hoạt, nên không có chuyện lỡ tay bấm là mất voucher.

Dưới mã QR có mã chữ số để nhân viên nhập tay khi máy quét lỗi. Vì trạng thái do máy chủ quyết tại thời điểm quét, ảnh chụp màn hình của mã đã dùng quét lại sẽ bị từ chối.

**Điều kiện trước**

- Voucher còn hạn, chưa dùng.

**Sự kiện kích hoạt**

- Bấm voucher ở APP-32.

**Kết quả sau khi hoàn thành**

- Quán quét mã thành công thì voucher chuyển “Đã dùng”, và chuyển cùng lúc trong ví của mọi thành viên trong nhóm vì cả nhóm chỉ có 1 voucher này.

## 3. Luồng xử lý

### Luồng chính

1. Hiển thị ưu đãi, quán, mã QR, mã chữ số dự phòng, điều kiện, hạn, nhiệm vụ đã nhận.
2. Người dùng đưa màn hình cho nhân viên quán. Dưới mã QR có dòng MSG-33-01 nhắc cả nhóm dùng chung 1 voucher.
3. Nhân viên quét mã QR, hoặc nhập mã chữ số vào ADM-09 khi máy quét lỗi.
4. Máy chủ ghi nhận lần quét đầu tiên: voucher chuyển “Đã dùng”; ví của mọi thành viên trong nhóm cũng hiện “Đã dùng”.

### Luồng thay thế – A1. Máy quét lỗi

1. Nhân viên nhập mã chữ số dưới mã QR vào ADM-09; kết quả giống như quét.

### Luồng thay thế – A2. Thành viên khác đang mở màn hình lúc mã được quét

1. Màn hình tự chuyển sang trạng thái “Đã dùng” ở lần làm mới kế tiếp.

### Luồng ngoại lệ – E1. Mã quét lần thứ hai

1. ADM-09 báo voucher đã dùng, kèm thời điểm quét lần đầu. Không trừ thêm lần nào.

### Luồng ngoại lệ – E2. Máy người dùng mất mạng

1. Màn hình đã mở trước khi mất mạng: mã QR đang hiện vẫn quét được, vì việc ghi nhận nằm ở phía quán.
2. Mở mới khi mất mạng: hiện banner MSG-47-01, khu mã để rỗng vì app không lưu voucher trên máy (QĐ-15).

### Luồng ngoại lệ – E3. Voucher hết hạn hoặc bị thu hồi

1. Không hiện mã QR; màn hình báo lý do, MSG-33-02.

### Luồng ngoại lệ – E4. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; nội dung phía dưới để rỗng, bấm “Thử lại” để gọi lại.

### Luồng ngoại lệ – E5. Danh sách trống (trạng thái rỗng)

1. Không có dữ liệu voucher (bị thu hồi hoặc không còn trong nhóm): khu mã để rỗng, hiện MSG-33-02.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi voucher dùng 1 lần cho cả nhóm. Voucher chỉ chuyển “Đã dùng” khi quán quét mã (hoặc nhập mã) thành công, không phải khi người dùng mở màn hình. |
| BR-02 | Máy chủ là nơi quyết định duy nhất: lần quét đầu tiên được ghi nhận, các lần sau bị từ chối. Mọi thành viên trong nhóm thấy cùng một trạng thái. |
| BR-03 | Mã QR hiện sẵn với mọi voucher còn hạn và chưa dùng; không giới hạn thời gian hiển thị. |
| BR-04 | Điều kiện áp dụng do nhà tài trợ đặt (ADM-09). |
| BR-05 | Chấp nhận rủi ro với mã QR cố định (QĐ-06): nếu mã bị chụp màn hình gửi ra ngoài và người ngoài quét dùng trước thì voucher chuyển sang trạng thái “Đã dùng” cho cả nhóm, không cấp lại. Màn hình hiện dòng nhắc MSG-33-03 để người dùng không chia sẻ ảnh mã. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: Chưa dùng, hiện mã QR (`voucher`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Voucher</div></div><div style="position:absolute;left:24px;top:116px;width:327px;border-radius:24px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:22px 20px;box-sizing:border-box;text-align:center"><div style="display:inline-grid;place-items:center;width:64px;height:64px;border-radius:20px;background:#FFF1CC"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#A37400" stroke-width="2.1" stroke-linejoin="round"><rect x="3.5" y="9" width="17" height="11.5" rx="2"/><path d="M3 9h18v-3H3zM12 6v14.5M12 6c-1.5-3-5.5-3-5 0M12 6c1.5-3 5.5-3 5 0"/></svg></div><div style="font-size:23px;font-weight:900;color:#1E2A4A;margin-top:12px">Giảm 20% hóa đơn</div><div style="font-size:14px;font-weight:750;color:#6A7390">Quán chè Nhà Mây, 12 Hàng Bè, Hoàn Kiếm</div><div style="margin:18px 0 6px;border-top:2px dashed #F0E4D2"></div><div style="font-size:13px;font-weight:800;color:#6A7390;margin-top:10px">Đưa mã này cho nhân viên quét</div><div style="margin-top:10px"><svg width="168" height="168" viewBox="0 0 168 168"><rect width="168" height="168" fill="#fff"/><rect x="60.48" y="0" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="100.8" y="0" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="107.52" y="0" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="67.2" y="6.72" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="73.92" y="6.72" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="100.8" y="6.72" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="53.76" y="13.44" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="80.64" y="13.44" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="87.36" y="13.44" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="107.52" y="13.44" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="67.2" y="20.16" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="73.92" y="20.16" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="94.08" y="20.16" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="53.76" y="26.88" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="73.92" y="26.88" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="100.8" y="26.88" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="53.76" y="33.6" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="73.92" y="33.6" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="87.36" y="33.6" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="94.08" y="33.6" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="80.64" y="40.32" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="87.36" y="40.32" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="94.08" y="40.32" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="67.2" y="47.04" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="100.8" y="47.04" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="6.72" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="13.44" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="20.16" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="26.88" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="33.6" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="40.32" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="47.04" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="53.76" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="94.08" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="100.8" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="114.24" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="134.4" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="154.56" y="53.76" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="0" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="6.72" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="26.88" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="33.6" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="60.48" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="67.2" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="73.92" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="80.64" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="94.08" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="127.67999999999999" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="134.4" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="141.12" y="60.48" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="40.32" y="67.2" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="100.8" y="67.2" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="147.84" y="67.2" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="161.28" y="67.2" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="6.72" y="73.92" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="13.44" y="73.92" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="20.16" y="73.92" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="47.04" y="73.92" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="120.96" y="73.92" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="141.12" y="73.92" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="147.84" y="73.92" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="154.56" y="73.92" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="6.72" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="13.44" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="26.88" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="33.6" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="47.04" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="53.76" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="107.52" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="114.24" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="120.96" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="127.67999999999999" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="134.4" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="141.12" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="147.84" y="80.64" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="0" y="87.36" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="6.72" y="87.36" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="13.44" y="87.36" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="26.88" y="87.36" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="33.6" y="87.36" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="53.76" y="87.36" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="60.48" y="87.36" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="120.96" y="87.36" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="127.67999999999999" y="87.36" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="141.12" y="87.36" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="161.28" y="87.36" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="13.44" y="94.08" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="47.04" y="94.08" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="60.48" y="94.08" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="107.52" y="94.08" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="114.24" y="94.08" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="127.67999999999999" y="94.08" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="154.56" y="94.08" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="161.28" y="94.08" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="60.48" y="100.8" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="73.92" y="100.8" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="80.64" y="100.8" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="127.67999999999999" y="100.8" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="134.4" y="100.8" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="147.84" y="100.8" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="6.72" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="26.88" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="33.6" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="40.32" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="53.76" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="60.48" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="94.08" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="100.8" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="107.52" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="141.12" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="147.84" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="154.56" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="161.28" y="107.52" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="60.48" y="114.24" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="73.92" y="114.24" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="80.64" y="114.24" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="87.36" y="114.24" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="107.52" y="114.24" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="114.24" y="114.24" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="134.4" y="114.24" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="141.12" y="114.24" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="147.84" y="114.24" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="154.56" y="114.24" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="161.28" y="114.24" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="80.64" y="120.96" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="87.36" y="120.96" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="94.08" y="120.96" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="107.52" y="120.96" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="127.67999999999999" y="120.96" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="60.48" y="127.67999999999999" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="67.2" y="127.67999999999999" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="73.92" y="127.67999999999999" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="80.64" y="127.67999999999999" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="127.67999999999999" y="127.67999999999999" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="134.4" y="127.67999999999999" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="147.84" y="127.67999999999999" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="154.56" y="127.67999999999999" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="87.36" y="134.4" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="120.96" y="134.4" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="127.67999999999999" y="134.4" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="134.4" y="134.4" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="154.56" y="134.4" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="161.28" y="134.4" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="53.76" y="141.12" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="60.48" y="141.12" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="67.2" y="141.12" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="73.92" y="141.12" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="94.08" y="141.12" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="107.52" y="141.12" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="127.67999999999999" y="141.12" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="134.4" y="141.12" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="147.84" y="141.12" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="154.56" y="141.12" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="94.08" y="147.84" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="100.8" y="147.84" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="107.52" y="147.84" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="73.92" y="154.56" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="94.08" y="154.56" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="100.8" y="154.56" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="114.24" y="154.56" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="134.4" y="154.56" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="147.84" y="154.56" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="53.76" y="161.28" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="87.36" y="161.28" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="94.08" y="161.28" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="107.52" y="161.28" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="127.67999999999999" y="161.28" width="6.92" height="6.92" fill="#1E2A4A"/><rect x="0" y="0" width="47.04" height="47.04" fill="#1E2A4A"/><rect x="6.72" y="6.72" width="33.6" height="33.6" fill="#fff"/><rect x="13.44" y="13.44" width="20.16" height="20.16" fill="#1E2A4A"/><rect x="120.96" y="0" width="47.04" height="47.04" fill="#1E2A4A"/><rect x="127.67999999999999" y="6.72" width="33.6" height="33.6" fill="#fff"/><rect x="134.4" y="13.44" width="20.16" height="20.16" fill="#1E2A4A"/><rect x="0" y="120.96" width="47.04" height="47.04" fill="#1E2A4A"/><rect x="6.72" y="127.67999999999999" width="33.6" height="33.6" fill="#fff"/><rect x="13.44" y="134.4" width="20.16" height="20.16" fill="#1E2A4A"/><g transform="translate(62 62)"><rect width="44" height="44" rx="8" fill="#fff"/><g transform="translate(4 4)"><svg width="36" height="36" viewBox="0 0 100 100" role="img" aria-label="Logo GoTogether"><defs><mask id="gt21m"><rect width="100" height="100" fill="#fff"/><g fill="#000"><circle cx="6" cy="6" r="3.4"/><circle cx="6" cy="94" r="3.4"/><circle cx="6" cy="6" r="3.4"/><circle cx="94" cy="6" r="3.4"/><circle cx="14" cy="6" r="3.4"/><circle cx="14" cy="94" r="3.4"/><circle cx="6" cy="14" r="3.4"/><circle cx="94" cy="14" r="3.4"/><circle cx="22" cy="6" r="3.4"/><circle cx="22" cy="94" r="3.4"/><circle cx="6" cy="22" r="3.4"/><circle cx="94" cy="22" r="3.4"/><circle cx="30" cy="6" r="3.4"/><circle cx="30" cy="94" r="3.4"/><circle cx="6" cy="30" r="3.4"/><circle cx="94" cy="30" r="3.4"/><circle cx="38" cy="6" r="3.4"/><circle cx="38" cy="94" r="3.4"/><circle cx="6" cy="38" r="3.4"/><circle cx="94" cy="38" r="3.4"/><circle cx="46" cy="6" r="3.4"/><circle cx="46" cy="94" r="3.4"/><circle cx="6" cy="46" r="3.4"/><circle cx="94" cy="46" r="3.4"/><circle cx="54" cy="6" r="3.4"/><circle cx="54" cy="94" r="3.4"/><circle cx="6" cy="54" r="3.4"/><circle cx="94" cy="54" r="3.4"/><circle cx="62" cy="6" r="3.4"/><circle cx="62" cy="94" r="3.4"/><circle cx="6" cy="62" r="3.4"/><circle cx="94" cy="62" r="3.4"/><circle cx="70" cy="6" r="3.4"/><circle cx="70" cy="94" r="3.4"/><circle cx="6" cy="70" r="3.4"/><circle cx="94" cy="70" r="3.4"/><circle cx="78" cy="6" r="3.4"/><circle cx="78" cy="94" r="3.4"/><circle cx="6" cy="78" r="3.4"/><circle cx="94" cy="78" r="3.4"/><circle cx="86" cy="6" r="3.4"/><circle cx="86" cy="94" r="3.4"/><circle cx="6" cy="86" r="3.4"/><circle cx="94" cy="86" r="3.4"/><circle cx="94" cy="6" r="3.4"/><circle cx="94" cy="94" r="3.4"/><circle cx="6" cy="94" r="3.4"/><circle cx="94" cy="94" r="3.4"/></g></mask></defs><rect x="6" y="6" width="88" height="88" rx="2" fill="#FF5A47" mask="url(#gt21m)"/><rect x="14.5" y="14.5" width="71" height="71" rx="2" fill="none" stroke="#FFFFFF" stroke-opacity=".6" stroke-width="1.3" stroke-dasharray="2.2 2.4"/><path d="M26 79Q28 61 50 59" fill="none" stroke="#FFFFFF" stroke-width="6" stroke-linecap="round" stroke-dasharray="0.1 9.5"/><path d="M74 79Q72 61 50 59" fill="none" stroke="#FFC83A" stroke-width="6" stroke-linecap="round" stroke-dasharray="0.1 9.5"/><circle cx="26" cy="79" r="6.5" fill="#FFFFFF"/><circle cx="74" cy="79" r="6.5" fill="#FFC83A"/><g transform="translate(50 32) scale(.8)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FFFFFF"/><circle r="6.5" fill="#FF5A47"/></g></svg></g></g></svg></div><div style="font-size:19px;font-weight:900;letter-spacing:3px;color:#1E2A4A;margin-top:10px">NM-7K2Q9</div><div style="font-size:13px;font-weight:650;color:#6A7390">Nhân viên nhập mã này nếu máy quét lỗi.</div></div><div style="position:absolute;left:24px;right:24px;top:620px;font-size:14px;font-weight:650;color:#1E2A4A;line-height:1.6"><b>Dùng chung:</b> cả nhóm dùng chung 1 voucher này. Quán quét mã xong thì cả nhóm thấy đã dùng.<br><b>Điều kiện:</b> áp dụng cho hóa đơn từ 50.000đ, không cộng gộp khuyến mãi khác.<br><b>Hạn dùng:</b> đến 23:59 ngày 26/11/2026.<br><b>Nhận từ:</b> nhiệm vụ “Thử món mới ở quán chè Nhà Mây”.</div><div class="hi"></div><span class="pin" style="left:8px;top:130px">1</span><span class="pin" style="left:8px;top:300px">2</span><span class="pin" style="left:8px;top:530px">3</span><span class="pin" style="left:8px;top:624px">4</span></div>
```

### 5.2 Trạng thái: Đã dùng (`voucher-used`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Voucher</div></div><div style="position:absolute;left:24px;top:116px;width:327px;border-radius:24px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:22px 20px;box-sizing:border-box;text-align:center"><div style="display:inline-grid;place-items:center;width:64px;height:64px;border-radius:20px;background:#FFF1CC"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#A37400" stroke-width="2.1" stroke-linejoin="round"><rect x="3.5" y="9" width="17" height="11.5" rx="2"/><path d="M3 9h18v-3H3zM12 6v14.5M12 6c-1.5-3-5.5-3-5 0M12 6c1.5-3 5.5-3 5 0"/></svg></div><div style="font-size:23px;font-weight:900;color:#1E2A4A;margin-top:12px">Giảm 20% hóa đơn</div><div style="font-size:14px;font-weight:750;color:#6A7390">Quán chè Nhà Mây, 12 Hàng Bè, Hoàn Kiếm</div><div style="margin:18px 0 6px;border-top:2px dashed #F0E4D2"></div><div style="font-size:13px;font-weight:800;color:#6A7390;margin-top:10px">Đã dùng voucher này.</div><div style="font-size:13px;font-weight:650;color:#6A7390;margin-top:2px">Voucher dùng chung của nhóm, không dùng lại được.</div></div><div style="position:absolute;left:24px;right:24px;top:400px;font-size:14px;font-weight:650;color:#1E2A4A;line-height:1.6"><b>Dùng chung:</b> cả nhóm dùng chung 1 voucher này. Quán quét mã xong thì cả nhóm thấy đã dùng.<br><b>Điều kiện:</b> áp dụng cho hóa đơn từ 50.000đ, không cộng gộp khuyến mãi khác.<br><b>Hạn dùng:</b> đến 23:59 ngày 26/11/2026.<br><b>Nhận từ:</b> nhiệm vụ “Thử món mới ở quán chè Nhà Mây”.</div><div class="hi"></div><span class="pin" style="left:8px;top:300px">5</span></div>
```

## 6. Mô tả thành phần

> APP-33 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Ưu đãi và quán | Text | Có | Không |  |  |
| 2 | Mã QR | Ảnh mã | Khi chưa dùng và còn hạn | Không |  | Sinh từ mã voucher trên máy chủ. |
| 3 | Mã chữ số dự phòng | Text | Khi chưa dùng và còn hạn | Không | “NM-7K2Q9” | Nhân viên nhập tay khi máy quét lỗi. |
| 4 | Dùng chung, điều kiện, hạn, nguồn | Text | Có | Không | “Cả nhóm {tên nhóm} dùng chung 1 voucher này. Quán quét mã xong thì cả nhóm thấy đã dùng.” |  |
| 5 | Trạng thái đã dùng | Text | Khi đã dùng | Không | “Đã dùng voucher này.” | Thay chỗ mã QR. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Mở màn hình | Voucher còn hạn, chưa dùng | Hiện mã QR và mã chữ số. |
| AC-02 | Quán quét mã (phía ADM-09) | Lần quét đầu tiên | Voucher chuyển “Đã dùng” với cả nhóm. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Còn hạn, chưa dùng |  | MSG-33-02 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-33-01 | Thông tin | Dòng chữ trên màn hình |  | Cả nhóm dùng chung 1 voucher này. Quán quét mã xong thì cả nhóm thấy đã dùng. |  |
| MSG-33-03 | Cảnh báo | Dòng chữ dưới mã QR |  | Đừng gửi ảnh mã này cho người ngoài nhóm. Ai quét trước thì voucher tính là đã dùng cho cả nhóm. |  |
| MSG-33-02 | Lỗi | Popup | Voucher không còn dùng được | Voucher đã dùng, đã hết hạn hoặc đã bị thu hồi. | Đã hiểu |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Mã voucher, trạng thái, thời điểm quét, người quét (tài khoản quán). |

## 11. Yêu cầu phi chức năng riêng

- Mã QR hiện rõ ở độ sáng màn hình bình thường, quét được ở khoảng cách 20–50 cm.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| voucher_redeem | Quán quét mã thành công | Mã nhà tài trợ, mã nhiệm vụ |

## 13. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Quán quét bằng trang ADM-09 trên điện thoại, hay cần app riêng cho nhân viên?

## 14. Màn hình liên quan

- APP-32 – Ví voucher (file `APP-32.md`)
- APP-20 – Hoàn thành nhiệm vụ (file `APP-20.md`)
- ADM-09 – Voucher (file `ADM-09.md`)

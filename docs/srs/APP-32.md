# APP-32 – Ví voucher

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Voucher, Premium và vé
- **Màn hình làm gì:** Xem các voucher nhóm nhận từ nhiệm vụ tài trợ.
- **Thành phần chính:** Danh sách voucher: quán, giá trị, hạn dùng, trạng thái Chưa dùng / Đã dùng / Hết hạn.
- **Ghi chú từ danh sách màn hình:** Mỗi nhiệm vụ tài trợ sinh 1 voucher cho cả nhóm. Rời nhóm thì mất quyền dùng voucher chưa dùng của nhóm đó.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-047, GT-081) · cập nhật 30/11/2026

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
| Mã màn hình | APP-32 |
| Tên màn hình | Ví voucher |
| Phân hệ | Voucher, Premium và vé |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-40, APP-20 (Xem voucher) |
| Màn hình tiếp theo | APP-33 Chi tiết voucher |
| Màn hình liên quan | ADM-09 Voucher |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-32 gom các voucher nhóm của người dùng nhận được từ nhiệm vụ tài trợ. Mỗi nhiệm vụ tài trợ hoàn thành chỉ sinh ra 1 voucher cho cả nhóm; voucher đó hiện trong ví của mọi thành viên nhưng chỉ dùng được một lần.

**Sự kiện kích hoạt**

- Bấm “Ví voucher” ở APP-40 hoặc “Xem” ở APP-20.

## 3. Luồng xử lý

### Luồng chính

1. Tab “Dùng được”: voucher còn hạn, chưa dùng, sắp hết hạn lên đầu. Trước ngày hết hạn 1 ngày, máy chủ gửi thông báo đẩy MSG-32-01 cho các thành viên của nhóm.
2. Tab “Đã dùng, hết hạn”: voucher đã dùng hoặc quá hạn, làm mờ.
3. Bấm một voucher: mở APP-33.

### Luồng thay thế – A1. (đã gộp) Ví trống

1. Gộp vào E3, chỉ giữ 1 trạng thái trống (GT-081).

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); ví voucher phía dưới hiện danh sách rỗng. Mã QR cũng không mở xem được vì voucher lấy từ máy chủ mỗi lần mở (QĐ-15).

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; danh sách phía dưới để rỗng (QĐ-16).

### Luồng ngoại lệ – E3. Chưa có voucher nào

1. Hiện khối trống: “Nhóm bạn chưa có voucher nào. Hoàn thành nhiệm vụ có nhà tài trợ để nhận nhé.” và nút “Xem nhiệm vụ tuần này”.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi lần nhóm hoàn thành một nhiệm vụ tài trợ, cả nhóm nhận chung đúng 1 voucher (khi đợt voucher còn số lượng), không phải mỗi thành viên một cái. |
| BR-02 | Voucher thuộc về nhóm. Người có quyền dùng voucher (QĐ-55) = những người có trong danh sách thành viên chụp lại lúc hoàn thành nhiệm vụ (BR-02 của APP-19) và hiện vẫn còn trong nhóm. Người vào nhóm sau lúc hoàn thành không thấy voucher đó. Voucher chỉ dùng được 1 lần: ai dùng trước thì voucher chuyển sang “đã dùng” trong ví của mọi người có quyền. |
| BR-03 | Còn dưới 3 ngày tới hạn: dòng hạn đổi màu cảnh báo; app gửi thông báo nhắc 1 ngày trước hạn. |
| BR-04 | Voucher thuộc về nhóm, không tặng hay chuyển ra ngoài nhóm. Người rời nhóm (tự rời, bị xóa) mất quyền dùng mọi voucher chưa dùng của nhóm đó; voucher biến khỏi ví của họ ngay khi rời (BR-12 của APP-16). Nhóm giải tán: mọi voucher chưa dùng của nhóm bị thu hồi, trạng thái ở ADM-09 là “Thu hồi do nhóm giải tán”; suất voucher không trả lại đợt của nhà tài trợ (popup MSG-16-05 đã cảnh báo). |
| BR-05 | Nhắc hạn MSG-32-01 chỉ gửi cho người còn quyền dùng voucher theo BR-02, 1 ngày trước hạn. |
| BR-06 | Ví trống có đúng 1 trạng thái trống (E3); A1 cũ gộp vào E3 (GT-081). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: Voucher dùng được (`wallet`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Ví voucher</div></div><div style="position:absolute;left:24px;top:112px;width:327px;height:44px;border-radius:14px;background:#F4EADB;display:flex;gap:4px;padding:4px;box-sizing:border-box"><div style="flex:1;border-radius:11px;display:grid;place-items:center;font-size:14.5px;font-weight:900;background:#fff;color:#1E2A4A;box-shadow:0 1px 3px rgba(30,42,74,.12)">Dùng được (2)</div><div style="flex:1;border-radius:11px;display:grid;place-items:center;font-size:14.5px;font-weight:900;color:#6A7390">Đã dùng, hết hạn</div></div><div style="position:absolute;left:24px;top:172px;width:327px"><div style="position:relative;display:flex;background:#FFFFFF;border-radius:18px;box-shadow:inset 0 0 0 1.5px #F0E4D2;margin-bottom:10px;overflow:hidden;opacity:1"><div style="width:84px;background:#FFF1CC;display:grid;place-items:center"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#A37400" stroke-width="2.1" stroke-linejoin="round"><rect x="3.5" y="9" width="17" height="11.5" rx="2"/><path d="M3 9h18v-3H3zM12 6v14.5M12 6c-1.5-3-5.5-3-5 0M12 6c1.5-3 5.5-3 5 0"/></svg></div><div style="flex:1;padding:12px 14px"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Giảm 20% hóa đơn</div><div style="font-size:13px;font-weight:750;color:#6A7390;margin-top:2px">Quán chè Nhà Mây, Hoàn Kiếm</div><div style="font-size:12.5px;font-weight:800;color:#D63A2A;margin-top:6px">Hết hạn sau 3 ngày</div></div><i style="position:absolute;left:76px;top:-8px;width:16px;height:16px;border-radius:50%;background:#FFF8EE"></i><i style="position:absolute;left:76px;bottom:-8px;width:16px;height:16px;border-radius:50%;background:#FFF8EE"></i></div><div style="position:relative;display:flex;background:#FFFFFF;border-radius:18px;box-shadow:inset 0 0 0 1.5px #F0E4D2;margin-bottom:10px;overflow:hidden;opacity:1"><div style="width:84px;background:#FFF1CC;display:grid;place-items:center"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#A37400" stroke-width="2.1" stroke-linejoin="round"><rect x="3.5" y="9" width="17" height="11.5" rx="2"/><path d="M3 9h18v-3H3zM12 6v14.5M12 6c-1.5-3-5.5-3-5 0M12 6c1.5-3 5.5-3 5 0"/></svg></div><div style="flex:1;padding:12px 14px"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Tặng 1 vé vào cửa</div><div style="font-size:13px;font-weight:750;color:#6A7390;margin-top:2px">Bảo tàng Phụ nữ Việt Nam</div><div style="font-size:12.5px;font-weight:800;color:#6A7390;margin-top:6px">Hạn đến 31/12/2026</div></div><i style="position:absolute;left:76px;top:-8px;width:16px;height:16px;border-radius:50%;background:#FFF8EE"></i><i style="position:absolute;left:76px;bottom:-8px;width:16px;height:16px;border-radius:50%;background:#FFF8EE"></i></div></div><div style="position:absolute;left:24px;right:24px;top:400px;font-size:13px;font-weight:700;color:#6A7390;line-height:1.5">Mỗi nhiệm vụ tài trợ hoàn thành, cả nhóm nhận chung 1 voucher.</div><div class="hi"></div><span class="pin" style="left:8px;top:122px">1</span><span class="pin" style="left:8px;top:182px">2</span><span class="pin" style="left:300px;top:230px">3</span></div>
```

## 6. Mô tả thành phần

> APP-32 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Chọn tab | Thanh chọn 2 mục | Có | Có | “Dùng được (x)” \| “Đã dùng, hết hạn” |  |
| 2 | Thẻ voucher | Thẻ có thể bấm | Có | Không | Ưu đãi, tên quán / đơn vị, hạn, dòng “Cả nhóm {tên nhóm} dùng chung” | Bấm mở APP-33. |
| 3 | Dòng hạn | Text | Có | Không | “Hết hạn sau x ngày” / “Hạn đến dd/mm/yyyy” | Theo BR-03. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm thẻ | Bất kỳ | Mở APP-33. |
| AC-02 | Đổi tab | Bất kỳ | Đổi danh sách. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-32-01 | Thông báo | Thông báo đẩy |  | Voucher {ưu đãi} tại {quán} hết hạn ngày mai. Dùng ngay nhé! |  |
| MSG-32-02 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |
| MSG-32-03 | (đã bỏ) |  |  | Màn hình không còn khối báo lỗi riêng. Máy chủ lỗi thì hiện banner MSG-47-08, lỗi mạng thì MSG-47-01; danh sách phía dưới để rỗng (QĐ-16). |  |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Voucher của các nhóm người dùng đang tham gia (không gồm nhóm đã rời): ưu đãi, quán, điều kiện, hạn, trạng thái, nhóm nhận, ai đã dùng. |

## 10. Yêu cầu phi chức năng riêng

- Danh sách voucher và mã QR đều lấy từ máy chủ mỗi lần mở; mất mạng thì không xem được mã (QĐ-15).

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| wallet_view | Mở APP-32 | Số voucher dùng được |

## 12. Màn hình liên quan

- APP-40 – Hồ sơ cá nhân (file `APP-40.md`)
- APP-20 – Hoàn thành nhiệm vụ (file `APP-20.md`)
- APP-33 – Chi tiết voucher (file `APP-33.md`)
- ADM-09 – Voucher (file `ADM-09.md`)

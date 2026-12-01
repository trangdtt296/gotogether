# APP-09 – Chi tiết nhiệm vụ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Trang chủ và nhiệm vụ
- **Màn hình làm gì:** Cho nhóm đủ thông tin để quyết định đi làm nhiệm vụ.
- **Thành phần chính:** Tên, mô tả, độ khó và điểm, loại nhiệm vụ (một điểm hoặc tự do), bản đồ và vùng check-in, chi phí ước tính, nhãn Tài trợ và voucher, dòng “Đề xuất bởi …”, trạng thái của nhóm, nút chính.
- **Ghi chú từ danh sách màn hình:** Dễ/Vừa/Khó = 1/2/3 điểm. Chưa có nhóm: 2 nút “Tạo nhóm” và “Tham gia nhóm”. Nhóm mới có 1 người: nút chính đổi thành “Mời thêm bạn”. Hết hạn thì khóa nút.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-038, GT-071) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, BR-11, BR-12, V-01, V-02, V-03, V-05, V-04.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): V-04.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-09 |
| Tên màn hình | Chi tiết nhiệm vụ |
| Phân hệ | Trang chủ và nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-07 Trang chủ, link chia sẻ nhiệm vụ, thông báo đẩy |
| Màn hình tiếp theo | APP-17 Check-in vị trí (Làm nhiệm vụ), APP-23 Chi tiết tem (Xem tem), APP-12 Tạo nhóm, APP-14 Tham gia nhóm (chưa có nhóm), APP-13 Mời thành viên (nhóm 1 người), ứng dụng bản đồ (Chỉ đường) |
| Màn hình liên quan | ADM-04 Tạo / sửa nhiệm vụ, ADM-09 Voucher |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-09 cho nhóm đủ thông tin để quyết định đi làm một nhiệm vụ: làm gì, ở đâu, hạn khi nào, tốn bao nhiêu, được bao nhiêu điểm, có voucher không. Đây cũng là nơi bắt đầu làm nhiệm vụ: khi đã tới nơi, một người trong nhóm bấm “Làm nhiệm vụ”.

Nhóm tự hẹn nhau ngoài app (Zalo, Messenger); app không có chức năng hẹn kèo ở MVP.

**Điều kiện trước**

- Nhiệm vụ thuộc tuần hiện tại hoặc đã hết hạn (xem lại).

**Sự kiện kích hoạt**

- Bấm thẻ nhiệm vụ ở APP-07.
- Mở link chia sẻ nhiệm vụ.
- Bấm thông báo liên quan tới nhiệm vụ.

**Kết quả sau khi hoàn thành**

- Bấm “Làm nhiệm vụ”: người dùng ở APP-17 cùng mã nhiệm vụ và nhóm đang chọn.

## 3. Luồng xử lý

### Luồng chính

1. App tải chi tiết nhiệm vụ và trạng thái của nhóm đang chọn.
2. Phần trên hiển thị bản đồ: nhiệm vụ một điểm có ghim và vùng check-in; nhiệm vụ tự do có vùng thành phố và nhãn “Bất kỳ đâu ở {thành phố}”.
3. Phần dưới hiển thị: các nhãn, tên, mô tả, thông tin (địa điểm hoặc khu vực, hạn, chi phí, số người tối thiểu), hộp voucher (nhiệm vụ tài trợ), lưu ý (nhiệm vụ app không kiểm tra được), người đề xuất (nhiệm vụ do người chơi đề xuất).
4. Thanh dưới cùng hiển thị trạng thái của nhóm và nút chính theo BR-05.
5. Đã tới nơi, một thành viên bấm “Làm nhiệm vụ”: chuyển sang APP-17.

### Luồng thay thế – A1. Chỉ đường

1. Bấm “Chỉ đường” (nhiệm vụ một điểm): mở ứng dụng bản đồ mặc định của điện thoại (Google Maps, Apple Maps) với điểm đến là địa điểm nhiệm vụ.

### Luồng thay thế – A2. Chia sẻ nhiệm vụ

1. Bấm nút chia sẻ: mở bảng chia sẻ của điện thoại với link nhiệm vụ và câu mời “Tuần này đi cái này không? {tên nhiệm vụ}”. Người nhận mở link sẽ vào APP-09 (hoặc tải app).

### Luồng thay thế – A3. (đã bỏ) Báo cáo nhiệm vụ

1. Đã bỏ nút báo cáo trên thẻ nhiệm vụ (QĐ-11). Người dùng báo sự cố ở APP-43, mở từ Cài đặt (APP-42).

### Luồng thay thế – A4. Nhóm đã hoàn thành

1. Thanh dưới hiện “{Tên nhóm} đã hoàn thành lúc {giờ, ngày}” và nút phụ “Xem tem” mở APP-23.

### Luồng thay thế – A5. Chưa có nhóm

1. Thanh dưới hiện MSG-09-01 “Bạn cần có nhóm để làm nhiệm vụ.” và hai nút tách biệt giống APP-07: “Tạo nhóm” mở thẳng APP-12, “Tham gia nhóm / Nhập mã nhóm” mở thẳng APP-14. Không đi vòng qua APP-11.
2. Tạo nhóm thành công ở APP-12 (sau APP-13): quay lại đúng APP-09 đã xuất phát, với nhóm mới đã được chọn.
3. Gửi yêu cầu tham gia ở APP-14: hiện màn hình chờ duyệt MSG-14-09, rồi quay lại đúng APP-09 đã xuất phát; thanh dưới hiện trạng thái “Đang chờ trưởng nhóm duyệt” (nút chính khóa) cho tới khi được duyệt (GT-038).

### Luồng thay thế – A6. Nhiệm vụ đã hết hạn

1. Mở từ link cũ sau hạn: nút chính đổi thành MSG-09-02 “Đã hết hạn” và không bấm được; nếu nhóm đã làm thì vẫn có “Xem tem”.

### Luồng thay thế – A7. Nhóm chưa đủ 2 thành viên

1. Thanh dưới hiện MSG-09-05 “Nhiệm vụ cần ít nhất 2 người trong nhóm.” và nút chính “Mời thêm bạn” mở APP-13 (BR-11). Người dùng bị chặn ngay tại đây, không đi tiếp tới APP-17.

### Luồng ngoại lệ – E1. Nhiệm vụ không còn tồn tại

1. Nhiệm vụ bị admin gỡ (V-01): hiện MSG-09-03, bấm “Đã hiểu” quay về APP-07.

### Luồng ngoại lệ – E2. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); chi tiết nhiệm vụ phía dưới để rỗng, không có nội dung cũ vì app không lưu dữ liệu trên máy (QĐ-15, QĐ-16).

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Loại nhiệm vụ: “Một điểm” (check-in trong bán kính {ban_kinh} m quanh địa điểm; mặc định 100 m, admin đặt riêng cho từng nhiệm vụ ở ADM-04) hoặc “Tự do” (check-in ở bất kỳ đâu trong thành phố của nhiệm vụ). |
| BR-02 | Điểm: Dễ +1, Vừa +2, Khó +3. Nhiệm vụ có yêu cầu app không kiểm tra được (ví dụ quãng đường, số món) luôn là mức Dễ và hiện dòng lưu ý “App không kiểm tra …, nhóm tự giác”. |
| BR-03 | Nhiệm vụ tài trợ có nhãn “Tài trợ” và hộp voucher mô tả ưu đãi. Mỗi lần hoàn thành, cả nhóm nhận chung 1 voucher, không phải mỗi thành viên một cái. |
| BR-04 | Nhiệm vụ do người chơi đề xuất hiện dòng “Đề xuất: {tên}”; nếu người đề xuất chọn ẩn tên thì không hiện dòng này. |
| BR-05 | Nút chính theo trạng thái: chưa làm, còn hạn, nhóm từ 2 người → “Làm nhiệm vụ”; nhóm mới có 1 người → “Mời thêm bạn” (BR-11, MSG-09-05); nhóm đã hoàn thành → “Xem tem” (nút phụ); chưa có nhóm → 2 nút “Tạo nhóm” và “Tham gia nhóm / Nhập mã nhóm” (MSG-09-01); hết hạn → “Đã hết hạn” (MSG-09-02, không bấm được); nhiệm vụ bí mật mở từ link hoặc thông báo mà tài khoản chưa có Premium (và nhóm chưa hoàn thành) → không hiện nội dung, nút “Mở khóa bằng Premium” (mở APP-34), giống APP-10 (GT-012); đang chờ trưởng nhóm duyệt → nút khóa “Đang chờ trưởng nhóm duyệt” (GT-038). |
| BR-06 | Mỗi nhóm làm mỗi nhiệm vụ 1 lần. Trạng thái tính theo nhóm của người dùng ở thành phố của nhiệm vụ (mỗi thành phố tối đa 1 nhóm, BR-01 của APP-11). |
| BR-07 | Nút “Làm nhiệm vụ” không kiểm tra vị trí ở màn hình này; việc kiểm tra đúng thành phố, đúng địa điểm diễn ra ở APP-17 tới APP-19. |
| BR-08 | Hạn hiển thị dạng “23:59 {thứ}, {ngày/tháng}” theo giờ Việt Nam. |
| BR-09 | Chi phí ước tính do admin nhập; không có thì ẩn dòng chi phí. |
| BR-10 | Nhóm chỉ làm nhiệm vụ của thành phố của nhóm. Mở nhiệm vụ của thành phố khác: dòng trạng thái “{Tên nhóm} là nhóm ở {thành phố nhóm}. Nhiệm vụ ở {thành phố} cần nhóm ở {thành phố}.”, nút chính “Chuyển sang {nhóm của bạn ở thành phố đó}” hoặc “Tạo nhóm ở {thành phố}”. |
| BR-11 | Nhóm chưa đủ 2 thành viên: nút chính của APP-09 đổi thành “Mời thêm bạn” (mở APP-13), kèm dòng trạng thái “Nhiệm vụ cần ít nhất 2 người trong nhóm.” Người dùng không đi tới APP-17 được, nên không mất công tới nơi rồi mới bị chặn. |
| BR-12 | Phạm vi MVP (QĐ-65): không có nhiệm vụ bí mật nên không có trạng thái “Mở khóa bằng Premium”; phần đặc tả liên quan giữ nguyên để phát triển sau. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: Một điểm, có tài trợ, chưa làm (`mdetail`)

```html
<div class="screen" style="background:#FFF8EE"><svg width="375" height="300" viewBox="0 0 375 300" style="position:absolute;left:0;top:0"><rect width="375" height="300" fill="#FFF4E6"/><g fill="#FFE9D2"><rect x="-10" y="70" width="120" height="80" rx="12"/><rect x="130" y="70" width="110" height="80" rx="12"/><rect x="260" y="70" width="130" height="80" rx="12"/><rect x="-10" y="170" width="120" height="90" rx="12"/><rect x="130" y="170" width="110" height="90" rx="12"/><rect x="260" y="170" width="130" height="90" rx="12"/></g><path d="M150 190c0-14 14-22 30-22 12 0 16 6 28 6 10 0 14 8 14 15 0 14-14 22-32 22-12 0-16-6-26-6-9 0-14-6-14-15z" fill="#BDE6FF"/><circle cx="188" cy="158" r="62" fill="#FF5A47" fill-opacity=".14" stroke="#FF5A47" stroke-width="2.5" stroke-dasharray="6 6"/><g transform="translate(188 122) scale(1.15)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="6" fill="#fff"/></g></svg><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;right:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="#1E2A4A"><circle cx="5" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="19" cy="12" r="2"/></svg></div><div style="position:absolute;right:68px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M12 15V3.5M7.5 8L12 3.5 16.5 8M5 12.5V19a1.5 1.5 0 0 0 1.5 1.5h11A1.5 1.5 0 0 0 19 19v-6.5"/></svg></div><div style="position:absolute;left:0;right:0;top:270px;bottom:0;background:#FFF8EE;border-radius:28px 28px 0 0;padding:20px 24px 0;box-sizing:border-box"><div style="display:flex;gap:6px;flex-wrap:wrap"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">+2 điểm</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#E1F2FF;color:#1E7FCC;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Một điểm</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#fff;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tài trợ</span></div><div style="font-size:23px;font-weight:900;color:#1E2A4A;line-height:1.22;margin-top:10px;letter-spacing:-.01em">Thử món mới ở quán chè Nhà Mây</div><div style="font-size:14.5px;font-weight:600;color:#6A7390;line-height:1.5;margin-top:6px">Cả nhóm gọi mỗi người một món chè chưa từng ăn rồi đổi cho nhau nếm thử.</div><div style="margin-top:10px"><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="13" height="13" viewBox="-16 -16 32 48"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#1E2A4A"/><circle r="5.5" fill="#F4EADB"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Địa điểm</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Quán chè Nhà Mây, 12 Hàng Bè</span><span style="font-size:13.5px;font-weight:900;color:#E0402F;white-space:nowrap">Chỉ đường</span></div><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Hạn</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">23:59:59 Chủ nhật, 23/11</span></div><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M14.5 9.2c-.5-.9-1.4-1.3-2.5-1.3-1.5 0-2.6.8-2.6 1.9 0 2.6 5.4 1.3 5.4 4.2 0 1.2-1.2 2-2.8 2-1.2 0-2.2-.5-2.7-1.4M12 6.5v1.4M12 16.6V18"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Chi phí</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">30.000–50.000đ/người</span></div></div><div style="margin-top:8px;border-radius:16px;background:#FFF1CC;padding:11px 14px;display:flex;gap:10px;align-items:center"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#A37400" stroke-width="2.1" stroke-linejoin="round"><rect x="3.5" y="9" width="17" height="11.5" rx="2"/><path d="M3 9h18v-3H3zM12 6v14.5M12 6c-1.5-3-5.5-3-5 0M12 6c1.5-3 5.5-3 5 0"/></svg><span style="font-size:13.5px;font-weight:800;color:#1E2A4A">Hoàn thành nhận 1 voucher giảm 20% cho cả nhóm</span></div></div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div style="font-size:13px;font-weight:750;color:#6A7390;margin-bottom:8px">Nhóm Đi Đâu Đó chưa làm. Chụp ảnh kép tại nơi làm nhiệm vụ là xong.</div><div class="btn-p" style="height:50px">Làm nhiệm vụ</div></div><div class="hi"></div><span class="pin" style="left:8px;top:54px">1</span><span class="pin" style="left:248px;top:54px">2</span><span class="pin" style="left:300px;top:54px">3</span><span class="pin" style="left:8px;top:150px">4</span><span class="pin" style="left:8px;top:286px">5</span><span class="pin" style="left:340px;top:330px">6</span><span class="pin" style="left:340px;top:376px">7</span><span class="pin" style="left:8px;top:432px">8</span><span class="pin" style="left:250px;top:412px">9</span><span class="pin" style="left:8px;top:600px">10</span><span class="pin" style="left:8px;top:700px">11</span><span class="pin" style="left:8px;top:742px">12</span></div>
```

### 5.2 Trạng thái: Tự do, nhiệm vụ đề xuất, nhóm đã hoàn thành (`mdetail-done`)

```html
<div class="screen" style="background:#FFF8EE"><svg width="375" height="300" viewBox="0 0 375 300" style="position:absolute;left:0;top:0"><rect width="375" height="300" fill="#FFF4E6"/><g fill="#FFE9D2"><rect x="-10" y="70" width="120" height="80" rx="12"/><rect x="130" y="70" width="110" height="80" rx="12"/><rect x="260" y="70" width="130" height="80" rx="12"/><rect x="-10" y="170" width="120" height="90" rx="12"/><rect x="130" y="170" width="110" height="90" rx="12"/><rect x="260" y="170" width="130" height="90" rx="12"/></g><path d="M150 190c0-14 14-22 30-22 12 0 16 6 28 6 10 0 14 8 14 15 0 14-14 22-32 22-12 0-16-6-26-6-9 0-14-6-14-15z" fill="#BDE6FF"/><path d="M40 96l90-26 120 10 95 40-14 120-120 34-150-20z" fill="#4CB8FF" fill-opacity=".12" stroke="#4CB8FF" stroke-width="3" stroke-dasharray="8 7"/><g transform="translate(188 132)"><rect x="-74" y="-17" width="148" height="34" rx="17" fill="#fff"/><text y="5.5" text-anchor="middle" font-family="Nunito,sans-serif" font-size="14" font-weight="900" fill="#1E2A4A">Bất kỳ đâu ở Hà Nội</text></g></svg><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;right:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="#1E2A4A"><circle cx="5" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="19" cy="12" r="2"/></svg></div><div style="position:absolute;right:68px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M12 15V3.5M7.5 8L12 3.5 16.5 8M5 12.5V19a1.5 1.5 0 0 0 1.5 1.5h11A1.5 1.5 0 0 0 19 19v-6.5"/></svg></div><div style="position:absolute;left:0;right:0;top:270px;bottom:0;background:#FFF8EE;border-radius:28px 28px 0 0;padding:20px 24px 0;box-sizing:border-box"><div style="display:flex;gap:6px;flex-wrap:wrap"><span style="height:26px;padding:0 10px;border-radius:13px;background:#DDF7EC;color:#109A70;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Dễ</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#DDF7EC;color:#109A70;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">+1 điểm</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#E1F2FF;color:#1E7FCC;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tự do</span></div><div style="font-size:23px;font-weight:900;color:#1E2A4A;line-height:1.22;margin-top:10px;letter-spacing:-.01em">Thử 3 món chè chưa từng ăn</div><div style="font-size:14.5px;font-weight:600;color:#6A7390;line-height:1.5;margin-top:6px">Đi đâu cũng được trong thành phố, miễn là cả nhóm cùng thử 3 món chè mới.</div><div style="margin-top:10px"><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="13" height="13" viewBox="-16 -16 32 48"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#1E2A4A"/><circle r="5.5" fill="#F4EADB"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Khu vực</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Bất kỳ đâu ở Hà Nội</span></div><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Hạn</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">23:59:59 Chủ nhật, 23/11</span></div><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M12 11v5M12 8h.01"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Lưu ý</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">App không kiểm tra số món, nhóm tự giác</span></div><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="3.6"/><path d="M5 19.5c1.1-3.4 3.7-5 7-5s5.9 1.6 7 5"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Đề xuất</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Hoàng Nam</span></div></div></div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div style="font-size:13px;font-weight:800;color:#109A70;margin-bottom:8px;display:flex;gap:6px;align-items:center"><svg width="16" height="16" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>Nhóm Đi Đâu Đó đã hoàn thành lúc 19:42, 18/11</div><div class="btn-s" style="height:50px">Xem tem</div></div><div class="hi"></div><span class="pin" style="left:8px;top:522px">13</span><span class="pin" style="left:8px;top:560px">14</span><span class="pin" style="left:8px;top:700px">15</span></div>
```

### 5.3 Trạng thái: Người dùng chưa có nhóm: 2 nút Tạo nhóm, Nhập mã nhóm (`mdetail-nogroup`)

```html
<div class="screen" style="background:#FFF8EE"><svg width="375" height="300" viewBox="0 0 375 300" style="position:absolute;left:0;top:0"><rect width="375" height="300" fill="#FFF4E6"/><g fill="#FFE9D2"><rect x="-10" y="70" width="120" height="80" rx="12"/><rect x="130" y="70" width="110" height="80" rx="12"/><rect x="260" y="70" width="130" height="80" rx="12"/><rect x="-10" y="170" width="120" height="90" rx="12"/><rect x="130" y="170" width="110" height="90" rx="12"/><rect x="260" y="170" width="130" height="90" rx="12"/></g><path d="M150 190c0-14 14-22 30-22 12 0 16 6 28 6 10 0 14 8 14 15 0 14-14 22-32 22-12 0-16-6-26-6-9 0-14-6-14-15z" fill="#BDE6FF"/><circle cx="188" cy="158" r="62" fill="#FF5A47" fill-opacity=".14" stroke="#FF5A47" stroke-width="2.5" stroke-dasharray="6 6"/><g transform="translate(188 122) scale(1.15)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="6" fill="#fff"/></g></svg><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;right:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="#1E2A4A"><circle cx="5" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="19" cy="12" r="2"/></svg></div><div style="position:absolute;right:68px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M12 15V3.5M7.5 8L12 3.5 16.5 8M5 12.5V19a1.5 1.5 0 0 0 1.5 1.5h11A1.5 1.5 0 0 0 19 19v-6.5"/></svg></div><div style="position:absolute;left:0;right:0;top:270px;bottom:0;background:#FFF8EE;border-radius:28px 28px 0 0;padding:20px 24px 0;box-sizing:border-box"><div style="display:flex;gap:6px;flex-wrap:wrap"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">+2 điểm</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#E1F2FF;color:#1E7FCC;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Một điểm</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#fff;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tài trợ</span></div><div style="font-size:23px;font-weight:900;color:#1E2A4A;line-height:1.22;margin-top:10px;letter-spacing:-.01em">Thử món mới ở quán chè Nhà Mây</div><div style="font-size:14.5px;font-weight:600;color:#6A7390;line-height:1.5;margin-top:6px">Cả nhóm gọi mỗi người một món chè chưa từng ăn rồi đổi cho nhau nếm thử.</div><div style="margin-top:10px"><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="13" height="13" viewBox="-16 -16 32 48"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#1E2A4A"/><circle r="5.5" fill="#F4EADB"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Địa điểm</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Quán chè Nhà Mây, 12 Hàng Bè</span><span style="font-size:13.5px;font-weight:900;color:#E0402F;white-space:nowrap">Chỉ đường</span></div><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Hạn</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">23:59:59 Chủ nhật, 23/11</span></div><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M14.5 9.2c-.5-.9-1.4-1.3-2.5-1.3-1.5 0-2.6.8-2.6 1.9 0 2.6 5.4 1.3 5.4 4.2 0 1.2-1.2 2-2.8 2-1.2 0-2.2-.5-2.7-1.4M12 6.5v1.4M12 16.6V18"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Chi phí</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">30.000–50.000đ/người</span></div></div><div style="margin-top:8px;border-radius:16px;background:#FFF1CC;padding:11px 14px;display:flex;gap:10px;align-items:center"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#A37400" stroke-width="2.1" stroke-linejoin="round"><rect x="3.5" y="9" width="17" height="11.5" rx="2"/><path d="M3 9h18v-3H3zM12 6v14.5M12 6c-1.5-3-5.5-3-5 0M12 6c1.5-3 5.5-3 5 0"/></svg><span style="font-size:13.5px;font-weight:800;color:#1E2A4A">Hoàn thành nhận 1 voucher giảm 20% cho cả nhóm</span></div></div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div style="font-size:13px;font-weight:750;color:#6A7390;margin-bottom:8px">Bạn cần có nhóm để làm nhiệm vụ.</div><div style="display:flex;gap:10px"><div class="btn-p" style="flex:1;height:50px">Tạo nhóm</div><div class="btn-s" style="flex:1;height:50px">Nhập mã nhóm</div></div></div><div class="hi"></div></div>
```

### 5.4 Trạng thái: Nhóm mới có 1 người: nút Mời thêm bạn (BR-11) (`mdetail-solo`)

```html
<div class="screen" style="background:#FFF8EE"><svg width="375" height="300" viewBox="0 0 375 300" style="position:absolute;left:0;top:0"><rect width="375" height="300" fill="#FFF4E6"/><g fill="#FFE9D2"><rect x="-10" y="70" width="120" height="80" rx="12"/><rect x="130" y="70" width="110" height="80" rx="12"/><rect x="260" y="70" width="130" height="80" rx="12"/><rect x="-10" y="170" width="120" height="90" rx="12"/><rect x="130" y="170" width="110" height="90" rx="12"/><rect x="260" y="170" width="130" height="90" rx="12"/></g><path d="M150 190c0-14 14-22 30-22 12 0 16 6 28 6 10 0 14 8 14 15 0 14-14 22-32 22-12 0-16-6-26-6-9 0-14-6-14-15z" fill="#BDE6FF"/><circle cx="188" cy="158" r="62" fill="#FF5A47" fill-opacity=".14" stroke="#FF5A47" stroke-width="2.5" stroke-dasharray="6 6"/><g transform="translate(188 122) scale(1.15)"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="6" fill="#fff"/></g></svg><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;right:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="#1E2A4A"><circle cx="5" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="19" cy="12" r="2"/></svg></div><div style="position:absolute;right:68px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M12 15V3.5M7.5 8L12 3.5 16.5 8M5 12.5V19a1.5 1.5 0 0 0 1.5 1.5h11A1.5 1.5 0 0 0 19 19v-6.5"/></svg></div><div style="position:absolute;left:0;right:0;top:270px;bottom:0;background:#FFF8EE;border-radius:28px 28px 0 0;padding:20px 24px 0;box-sizing:border-box"><div style="display:flex;gap:6px;flex-wrap:wrap"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">+2 điểm</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#E1F2FF;color:#1E7FCC;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Một điểm</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#fff;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tài trợ</span></div><div style="font-size:23px;font-weight:900;color:#1E2A4A;line-height:1.22;margin-top:10px;letter-spacing:-.01em">Thử món mới ở quán chè Nhà Mây</div><div style="font-size:14.5px;font-weight:600;color:#6A7390;line-height:1.5;margin-top:6px">Cả nhóm gọi mỗi người một món chè chưa từng ăn rồi đổi cho nhau nếm thử.</div><div style="margin-top:10px"><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="13" height="13" viewBox="-16 -16 32 48"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#1E2A4A"/><circle r="5.5" fill="#F4EADB"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Địa điểm</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Quán chè Nhà Mây, 12 Hàng Bè</span><span style="font-size:13.5px;font-weight:900;color:#E0402F;white-space:nowrap">Chỉ đường</span></div><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Hạn</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">23:59:59 Chủ nhật, 23/11</span></div><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M14.5 9.2c-.5-.9-1.4-1.3-2.5-1.3-1.5 0-2.6.8-2.6 1.9 0 2.6 5.4 1.3 5.4 4.2 0 1.2-1.2 2-2.8 2-1.2 0-2.2-.5-2.7-1.4M12 6.5v1.4M12 16.6V18"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Chi phí</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">30.000–50.000đ/người</span></div></div><div style="margin-top:8px;border-radius:16px;background:#FFF1CC;padding:11px 14px;display:flex;gap:10px;align-items:center"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#A37400" stroke-width="2.1" stroke-linejoin="round"><rect x="3.5" y="9" width="17" height="11.5" rx="2"/><path d="M3 9h18v-3H3zM12 6v14.5M12 6c-1.5-3-5.5-3-5 0M12 6c1.5-3 5.5-3 5 0"/></svg><span style="font-size:13.5px;font-weight:800;color:#1E2A4A">Hoàn thành nhận 1 voucher giảm 20% cho cả nhóm</span></div></div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div style="font-size:13px;font-weight:750;color:#6A7390;margin-bottom:8px">Nhiệm vụ cần ít nhất 2 người trong nhóm. Mời thêm bạn để bắt đầu nhé.</div><div class="btn-p" style="height:50px">Mời thêm bạn</div></div><div class="hi"></div></div>
```

## 6. Mô tả thành phần

> APP-09 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nút quay lại | Nút biểu tượng | Có | Không |  | Về màn hình trước; mở từ link thì về APP-07. |
| 2 | Nút chia sẻ | Nút biểu tượng | Có | Không |  | Theo A2. |
| 3 | (đã bỏ) Nút “…” |  |  |  |  | Đã bỏ cùng chức năng báo cáo nhiệm vụ (QĐ-11). |
| 4 | Bản đồ | Ảnh bản đồ | Có | Không | Ghim + vùng check-in (một điểm); vùng thành phố + “Bất kỳ đâu ở {thành phố}” (tự do) | Chỉ để xem, không phóng to, kéo trong MVP. |
| 5 | Các nhãn | Nhãn | Có | Không | Độ khó, điểm, loại nhiệm vụ, “Tài trợ” (nếu có) |  |
| 6 | Tên nhiệm vụ | Text | Có | Không | Tên do admin nhập | Tối đa 2 dòng hiển thị, đầy đủ không cắt (tên tối đa 60 ký tự do ADM-04 giới hạn). |
| 7 | Mô tả | Text | Có | Không | Mô tả do admin nhập | Hiển thị đầy đủ. |
| 8 | Thông tin nhiệm vụ | Danh sách dòng | Có | Không | Địa điểm / Khu vực, Hạn, Chi phí | Mỗi dòng: biểu tượng, nhãn, giá trị. Giá trị dài tự xuống dòng, luôn hiển thị đầy đủ, không cắt chữ; màn hình cuộn được để xem hết. Dòng chi phí ẩn khi không có (BR-09). |
| 9 | Nút “Chỉ đường” | Nút chữ | Nhiệm vụ một điểm | Không | “Chỉ đường” | Theo A1. |
| 10 | Hộp voucher | Ô thông tin | Nhiệm vụ tài trợ | Không | Mô tả ưu đãi | Ví dụ: “Hoàn thành nhận 1 voucher giảm 20% cho cả nhóm”. |
| 11 | Trạng thái nhóm | Text | Có | Không | Theo BR-05 | Ví dụ: “{Tên nhóm} chưa làm. Chụp ảnh kép tại nơi làm nhiệm vụ là xong.” |
| 12 | Nút chính | Nút | Có | Không | Theo BR-05 | Ghim ở cuối màn hình, không cuộn theo nội dung. |
| 13 | Dòng lưu ý | Dòng thông tin | Nhiệm vụ app không kiểm tra được | Không | “App không kiểm tra …, nhóm tự giác” | Theo BR-02. |
| 14 | Người đề xuất | Dòng thông tin | Nhiệm vụ do người chơi đề xuất | Không | “Đề xuất: {tên}” | Theo BR-04. |
| 15 | Trạng thái đã hoàn thành | Text + nút phụ | Khi nhóm đã hoàn thành | Không | “{Tên nhóm} đã hoàn thành lúc {giờ, ngày}”, nút “Xem tem” | Thay cho mục 11, 12. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Làm nhiệm vụ” | Có nhóm, chưa làm, còn hạn | Mở APP-17 với nhiệm vụ và nhóm đang chọn. |
| AC-02 | Bấm “Xem tem” | Nhóm đã hoàn thành | Mở APP-23. |
| AC-03 | Bấm “Tạo nhóm” / “Tham gia nhóm” | Chưa có nhóm | Mở thẳng APP-12 / APP-14; xong thì quay lại đúng APP-09 này (A5). |
| AC-04 | Bấm “Chỉ đường” | Nhiệm vụ một điểm | Mở ứng dụng bản đồ. |
| AC-05 | Bấm chia sẻ | Bất kỳ | Mở bảng chia sẻ của điện thoại. |
| AC-06 | (đã bỏ) Báo cáo nhiệm vụ |  | Đã bỏ (QĐ-11). |
| AC-08 | Bấm “Mời thêm bạn” | Nhóm mới có 1 người | Mở APP-13 (BR-11). |
| AC-07 | Bấm quay lại / Back | Bất kỳ | Về màn hình trước. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Nhiệm vụ tồn tại | Nhiệm vụ chưa bị gỡ. | MSG-09-03 |
| V-02 | Còn hạn | Chưa quá 23:59:59 Chủ nhật của tuần nhiệm vụ. | Nút “Đã hết hạn” (MSG-09-02) |
| V-03 | Có nhóm | Người dùng có nhóm ở thành phố của nhiệm vụ. | 2 nút “Tạo nhóm”, “Tham gia nhóm” (MSG-09-01) |
| V-05 | Nhóm đủ người | Nhóm có từ 2 thành viên. | Nút “Mời thêm bạn” (MSG-09-05) |
| V-04 | Kết nối mạng | Gọi được máy chủ khi tải. | MSG-09-04 (banner MSG-47-01) |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-09-01 | Thông báo | Dòng trên nút chính |  | Bạn cần có nhóm để làm nhiệm vụ. |  |
| MSG-09-02 | Thông báo | Nút chính bị khóa |  | Đã hết hạn |  |
| MSG-09-03 | Lỗi | Popup | Nhiệm vụ không còn tồn tại | Nhiệm vụ này đã được gỡ. Bạn xem các nhiệm vụ khác trong tuần nhé. | Đã hiểu |
| MSG-09-04 | Lỗi | Banner đầu màn hình — dùng MSG-47-01 của APP-47 (không khóa app) | Mất kết nối mạng | Bạn kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại nhé. | Thử lại, × |
| MSG-09-05 | Thông báo | Dòng trên nút chính |  | Nhiệm vụ cần ít nhất 2 người trong nhóm. Mời thêm bạn để bắt đầu nhé. | Mời thêm bạn |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ (nhiệm vụ) | Tên, mô tả, độ khó, điểm, loại, tọa độ và bán kính hoặc thành phố, hạn, chi phí, cờ tài trợ và nội dung voucher, cờ “app không kiểm tra được” và câu lưu ý, người đề xuất và lựa chọn ẩn tên. |
| Máy chủ (nhóm) | Trạng thái của nhóm đang chọn với nhiệm vụ: chưa làm / đã hoàn thành (thời điểm, mã tem). |

## 11. Yêu cầu phi chức năng riêng

- Ảnh bản đồ tạo sẵn ở máy chủ hoặc dùng bản đồ tĩnh để mở nhanh; không bắt buộc tải bản đồ tương tác.
- Link chia sẻ mở được trên điện thoại chưa cài app (dẫn tới cửa hàng ứng dụng).

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| mission_view | Mở APP-09 | Mã nhiệm vụ, nguồn mở (trang chủ / link / thông báo), trạng thái nhóm |
| mission_start | Bấm “Làm nhiệm vụ” | Mã nhiệm vụ, mã nhóm |
| mission_directions | Bấm “Chỉ đường” | Mã nhiệm vụ |
| mission_share | Chia sẻ nhiệm vụ | Mã nhiệm vụ, ứng dụng được chọn (nếu hệ điều hành cho biết) |

## 13. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Có cần bản đồ tương tác (phóng to, kéo) không, hay ảnh bản đồ tĩnh là đủ cho MVP?

## 14. Màn hình liên quan

- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-17 – Check-in vị trí (file `APP-17.md`)
- APP-23 – Chi tiết tem (file `APP-23.md`)
- APP-12 – Tạo nhóm (file `APP-12.md`)
- APP-14 – Tham gia nhóm (file `APP-14.md`)
- APP-13 – Mời thành viên (file `APP-13.md`)
- ADM-04 – Tạo / sửa nhiệm vụ (file `ADM-04.md`)
- ADM-09 – Voucher (file `ADM-09.md`)

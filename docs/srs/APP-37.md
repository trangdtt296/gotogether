# APP-37 – (đã bỏ) Chọn vé

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Voucher, Premium và vé
- **Màn hình làm gì:** Đã bỏ: mỗi tài khoản chỉ mua duy nhất 01 vé nên bấm Mua vé ở APP-36 chuyển thẳng sang APP-35 Thanh toán.
- **Thành phần chính:** —
- **Ghi chú từ danh sách màn hình:** Giữ nguyên mã APP-37 để không gãy truy vết APP-38 → APP-47 (QĐ-27).
- **Phiên bản SRS:** 1.0 · Đã bỏ · cập nhật 27/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-37 |
| Tên màn hình | (đã bỏ) Chọn vé |
| Phân hệ | Voucher, Premium và vé |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Trạng thái | Đã bỏ (QĐ-27). Giữ nguyên mã để không gãy truy vết APP-38 → APP-47. |
| Thay thế bởi | APP-36 Chung kết mùa → APP-35 Thanh toán |

## 2. Mô tả nghiệp vụ

Đã bỏ: mỗi tài khoản chỉ mua duy nhất 01 vé nên bấm Mua vé ở APP-36 chuyển thẳng sang APP-35 Thanh toán.

Lý do nghiệp vụ: mỗi tài khoản chỉ được mua 01 vé đơn tiêu chuẩn (giá {gia_ve}) cho sự kiện chung kết của 1 mùa tại 1 thành phố, không mua nhiều vé và không chọn số lượng, nên màn hình chọn vé trung gian không còn cần thiết.

Các quy tắc cũ của APP-37 đã chuyển sang: giá vé và giảm giá cho Premium → BR-05, BR-06 của APP-36 và BR-08 của APP-35; giới hạn mua → BR-05 của APP-36. Các mã BR, AC, V, MSG của APP-37 không còn dùng.

## 3. Màn hình liên quan

- APP-38 – Vé của tôi (file `APP-38.md`)
- APP-47 – Trạng thái hệ thống (file `APP-47.md`)
- APP-36 – Chung kết mùa (file `APP-36.md`)
- APP-35 – Thanh toán vé (giả lập) (file `APP-35.md`)

# Quyết định lệch SRS và ghi chú cho BA

Các quyết định đã chốt nhưng **chưa có trong SRS** (`docs/srs/`). Khi code, đọc file này cùng SRS: quyết định ở đây được ưu tiên hơn SRS. BA sửa SRS xong (và xuất lại `contracts/messages/msg-catalog.json` nếu có đổi MSG) thì chuyển trạng thái sang "Đã sửa SRS".

| Ngày | Màn hình | Quyết định | Cần sửa trong SRS | Trạng thái |
|---|---|---|---|---|
| 04/12/2026 | Quy tắc chung (lỗi) | Lỗi kỹ thuật không có MSG trong SRS (dữ liệu sai định dạng, không có quyền, không tìm thấy, lỗi hệ thống) trả mã `ERR_BAD_REQUEST`, `ERR_VALIDATION`, `ERR_FORBIDDEN`, `ERR_NOT_FOUND`, `ERR_CONFLICT`, `ERR_INTERNAL`; app / web hiện nội dung `detail` của máy chủ. | Chốt câu chữ / cách hiện cho từng mã, hoặc gán vào MSG chung (vd MSG-47-08) | Đã code, chờ BA |
| 04/12/2026 | APP-49 | SRS chưa có mục "Tiêu chí nghiệm thu"; test tự động đang dựa theo V-06, V-12, BR-10. | Bổ sung mục Tiêu chí nghiệm thu (AT-xx) | Chờ BA |
| 04/12/2026 | APP-52 | Bỏ kiểm tra tên đăng nhập đã có người dùng khi rời ô. Tên trùng do máy chủ báo khi bấm "Hoàn tất". | Xóa BR-06, AC-02, E6, V-08, MSG-52-07 | Đã code, chờ sửa SRS |
| 04/12/2026 | APP-49 | Máy chủ báo thiếu đồng ý trong khi cả 2 ô đã tích (trạng thái lệch): hiện banner lỗi máy chủ chung MSG-47-08. | Ghi cách xử lý MSG-49-12 khi trạng thái lệch | Đã code, chờ sửa SRS |
| 04/12/2026 | APP-47 | Banner lỗi chung tự ẩn khi chuyển sang màn khác. | Bổ sung vào APP-47 | Đã code, chờ BA xác nhận |
| 04/12/2026 | MSG-05-13 | Nhãn nút "Đúng, ngày sinh này" chứa dấu phẩy, trùng ký tự ngăn cách các nút, nên app hiện 3 nút thay vì 2. | Đổi chữ trên nút, hoặc đổi ký tự ngăn cách nút trong danh mục MSG | Chờ BA |
| 04/12/2026 | ADM-08, ADM-09, ADM-10, APP-32, APP-33 | MVP chưa làm nhà tài trợ và voucher (gồm vai trò Tài trợ, Nhân viên quán), vì chưa chốt cách quán quét QR voucher để cập nhật DB. Các màn khác bỏ phần nhắc tới tài trợ / voucher. | Gắn nhãn "Phát triển sau" cho các màn này. Đưa bản chữ MVP (không nhắc voucher) cho các MSG / nhãn của APP-12, APP-14, APP-16, APP-42, ADM-15 | Chờ BA |
| 04/12/2026 | ADM-09 | Trước khi làm voucher phải chốt kênh quán xác nhận voucher đã dùng: tài khoản Nhân viên quán (như SRS hiện tại), link riêng cho quán, hoặc người dùng quét QR của quán. Đường dẫn trang quét `/vouchers/scan` trong web admin chỉ là tạm. | Viết lại luồng quét | Chờ quyết định |
| 04/12/2026 | ADM-23 | MVP ẩn vai trò Tài trợ, Nhân viên quán, Nhân viên soát vé ở ô chọn vai trò khi thêm tài khoản, vì các màn của họ đều phát triển sau. Bảng vai trò trong `contracts/permissions` giữ nguyên. | Ghi chú "Ở MVP" cho danh sách vai trò | Chờ BA (chưa có code) |
| 04/12/2026 | Web admin (menu) | Mục "Phát triển sau" trên menu hiện mờ, không bấm được (chưa có trang). | Bổ sung hành vi cho nhãn "Sau" trong mockup menu | Đã code, chờ sửa SRS |
| 04/12/2026 | ADM-01 BR-05, ADM-22 | Thời hạn phiên Web admin (8 giờ từ lúc đăng nhập, 30 phút không thao tác) cấu hình ở backend (`app.admin-session.*`), chưa chỉnh được trên ADM-22 vì ADM-22 không có tham số này. | Chốt có thêm 2 tham số vào ADM-22 không; nếu có thì thêm vào danh sách tham số | Đã code, chờ BA |
| 04/12/2026 | ADM-05 | Bỏ quy tắc tối đa 1 nhiệm vụ tài trợ mỗi tuần mỗi thành phố, và bỏ kiểm tra đợt voucher còn hiệu lực suốt tuần khi xếp lịch. Không bắt buộc tuần nào cũng có nhiệm vụ tài trợ. | Xóa BR-02, V-03, MSG-A05-02, AT-01; sửa ghi chú "Tối đa 1 nhiệm vụ tài trợ/tuần/thành phố" ở đầu file | Chờ BA (chưa có code) |

---
name: "gotogether-code-from-srs"
description: "Dùng khi code một chức năng GoTogether (FE và/hoặc BE) từ file APP-xx.md / ADM-xx.md và GoTogether_00_Quy-tac-chung.md xuất từ SRS."
---

# Code một chức năng GoTogether từ SRS (.md)

Bộ tài liệu đầu vào được xuất từ SRS GoTogether (nút “Tải … .md” trên từng trang SRS):
- `GoTogether_00_Quy-tac-chung.md`: design tokens, CSS wireframe, quy ước mã, Web admin, quy ước chung, danh sách màn hình, luồng, NFR, quyết định QĐ, hạng mục hoãn.
- `APP-xx.md` / `ADM-xx.md`: đặc tả đầy đủ của 1 màn hình (checklist FE/BE, thông tin, luồng, BR, wireframe HTML, thành phần, hành động AC, kiểm tra V, thông báo MSG, tiêu chí AT, dữ liệu, NFR riêng, sự kiện, câu hỏi mở, màn hình liên quan).

## Bước 0 – Đủ tài liệu chưa
1. Trong repo, SRS nằm ở `docs/srs/`: `GoTogether_00_Quy-tac-chung.md` và file màn hình `APP-xx.md` / `ADM-xx.md`. Đọc từ đây, không code từ trí nhớ hay đoán.
2. Mục “Màn hình liên quan” cần dữ liệu / điều hướng của màn hình khác: mở thêm file `.md` của màn hình đó trong `docs/srs/`.
3. Stack đã chốt (xem `CLAUDE.md`): Flutter + Riverpod (app), Next.js (web admin), Spring Boot + PostgreSQL (backend). Lược đồ dữ liệu ở `docs/architecture/database-v1.md`, quy ước ở `docs/conventions/`. Dùng đúng cấu trúc thư mục, quy ước đặt tên đang có trong repo.

## Bước 1 – Đọc và chốt phạm vi
1. Đọc file quy tắc chung trước, rồi file màn hình.
2. Ưu tiên khi mâu thuẫn: file màn hình > quy tắc chung; QĐ mới hơn > QĐ cũ; mục ghi “(đã bỏ)”, “(đã thay thế)”, “(đã chuyển)”, “(đã gộp)” không làm.
3. Màn hình có nhãn “PHÁT TRIỂN SAU (QĐ-65)”: không code phần thu tiền / hoàn tiền / Premium; chỉ làm phần ghi “Ở MVP” (nếu có) và để chỗ nối (interface, feature flag tắt).
4. Yêu cầu có nhãn “(Áp dụng khi vận hành thật)” (QĐ-60): không làm ở MVP, để TODO kèm mã.
5. Mục “Câu hỏi mở”: liệt kê cho người dùng, không tự chọn đáp án. Chỉ code phần không phụ thuộc câu hỏi đó.
6. Trước khi viết code, trả lời ngắn: danh sách AC, V, BR, MSG, AT sẽ làm; phần bỏ qua (hoãn / câu hỏi mở); API dự kiến. Chờ người dùng đồng ý nếu phạm vi lớn hoặc có điểm chưa rõ.

## Bước 2 – Front-end
- App người dùng: UI phải giống wireframe trong mục “Thiết kế màn hình”. Lấy số đo, màu, bo góc, font, khoảng cách từ HTML wireframe và CSS ở mục 4 của quy tắc chung (`.screen`, `.sb`, `.hi`, `.btn-p`, `.btn-s`, `.dlg*`, ô nhập…). Chuyển sang style của framework, giữ nguyên giá trị.
- Màu chỉ lấy từ token `GT` (red #FF5A47, redText #E0402F, ink #1E2A4A, mustard #FFC83A, mint #2ED3A0, sky #4CB8FF, cream #FFF8EE, paper #FFFFFF, sub #6A7390, line #F0E4D2); khai báo token một lần trong theme, không rải mã màu. Font Nunito / Be Vietnam Pro.
- Mỗi wireframe (caption) là một trạng thái: dựng đủ mọi trạng thái (bình thường, đang tải, lỗi, rỗng…).
- Số xanh (class `pin`) chỉ là chú thích, ứng với cột STT ở “Mô tả thành phần”; không đưa vào UI. Dùng bảng thành phần để biết loại control, luôn hiển thị hay không, sửa được hay không, giá trị mặc định.
- Web admin: chưa có wireframe chi tiết; dựng theo “Mô tả thành phần” bằng cùng token màu / font, trình duyệt và độ rộng ghi ở mục 5 quy tắc chung.
- Mỗi AC-xx là một handler; mỗi MSG dùng đúng loại, cách hiển thị, tiêu đề, nội dung, nút như bảng Thông báo. Chuỗi hiển thị để trong file i18n tiếng Việt, khóa chứa mã MSG.
- Lỗi mạng: banner đầu màn hình, không khóa app (QĐ-22).
- Giá, ưu đãi, bán kính… dùng biến trong ngoặc nhọn ({gia_thang}, {ban_kinh}…), đọc từ cấu hình / API, không ghi cứng.

## Bước 3 – Back-end
- Làm mọi kiểm tra ở máy chủ, đặc biệt các mã được liệt kê ở “Quy tắc SRS ghi rõ phía máy chủ”; FE kiểm tra chỉ để trải nghiệm tốt hơn.
- Endpoint theo AC; mã lỗi trả về ánh xạ 1-1 được sang MSG của FE (ví dụ `{ code: "MSG-17-03" }`).
- Mô hình dữ liệu theo mục “Dữ liệu sử dụng”; tham số vận hành (giới hạn, thời gian, bán kính) đọc từ cấu hình ADM tương ứng, không hằng số cứng.
- Thời gian theo giờ máy chủ; tuần chơi 00:00:00 Thứ Hai – 23:59:59 Chủ nhật (QĐ-50).
- Ghi sự kiện đo lường đúng tên và thuộc tính ở mục “Sự kiện đo lường”; thao tác quản trị ghi nhật ký (ADM-25, NFR-08).
- Tuân thủ NFR chung (hiệu năng, bảo mật, dữ liệu cá nhân) ở mục 9 quy tắc chung.

## Bước 4 – Truy vết và test
- Comment ngắn tại chỗ xử lý: `// BR-03, V-02 (APP-17)`; `// QĐ-50` khi code theo quyết định.
- Mỗi AT-xx có ít nhất 1 test tự động, tên test bắt đầu bằng mã: `AT-04 (APP-17): ngoài bán kính thì hiện MSG-17-03`. Viết Given/When/Then đúng như bảng.
- Thêm test cho mỗi V-xx quan trọng ở BE (dữ liệu sai bị từ chối dù FE bỏ qua).

## Bước 5 – Bàn giao
Trả về:
1. Danh sách file đã tạo / sửa.
2. Bảng truy vết: mã (AC / V / BR / MSG / AT) → file / hàm / test.
3. Phần chưa làm và lý do (Phát triển sau, vận hành thật, câu hỏi mở).
4. Điểm SRS chưa rõ hoặc mâu thuẫn phát hiện khi code, để BA cập nhật SRS (không tự sửa nghiệp vụ).

## Không làm
- Không thêm chức năng, trường, màn hình không có trong SRS.
- Không đổi nội dung thông báo, màu, bố cục khác wireframe vì “trông đẹp hơn”.
- Không code chức năng gắn nhãn “Phát triển sau” hoặc mục đã bỏ.
# ADM-24 – Yêu cầu xóa tài khoản và dữ liệu

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 01/12/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Trang web công khai
- **Màn hình làm gì:** Cho người dùng yêu cầu xóa tài khoản và dữ liệu mà không cần mở app.
- **Thành phần chính:** Nội dung giải thích dữ liệu bị xóa / được giữ, ô Email, ô tích xác nhận, mã OTP qua email, nút Xác nhận xóa; lối vào yêu cầu gỡ ảnh có mặt mình.
- **Ghi chú từ danh sách màn hình:** Theo yêu cầu khai báo Data deletion của Google Play (NFR-07, GT-003). Kết quả giống xóa trong app: chờ xóa 30 ngày, đăng nhập app để khôi phục.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 01/12/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, V-01, V-02, V-03, V-04.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-24 |
| Tên màn hình | Trang web yêu cầu xóa tài khoản và dữ liệu |
| Phân hệ | Trang web công khai |
| Nền tảng | Trang web công khai Responsive (gotogether.vn/delete-account), không cần đăng nhập |
| Vai trò được phép truy cập | Bất kỳ ai có email của một tài khoản GoTogether |
| Màn hình trước | Link trong Chính sách quyền riêng tư và khai báo Data safety của Google Play |
| Màn hình tiếp theo | — |
| Màn hình liên quan | APP-42, APP-03 (khôi phục), ADM-15 (gỡ ảnh), ADM-16 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-24 cho người dùng yêu cầu xóa tài khoản và dữ liệu mà không cần mở app, theo yêu cầu Data deletion của Google Play (NFR-07, GT-003). Xác thực bằng OTP qua email; kết quả giống xóa trong app (chờ xóa 30 ngày). Có lối vào gửi yêu cầu gỡ ảnh có mặt mình.

**Điều kiện trước**

- Có tài khoản GoTogether gắn với email đó.

**Sự kiện kích hoạt**

- Mở trang web.

**Kết quả sau khi hoàn thành**

- Tài khoản ở trạng thái chờ xóa 30 ngày; người dùng nhận email xác nhận.

## 3. Luồng xử lý

### Luồng chính

1. Trang nêu dữ liệu bị xóa, được giữ và thời hạn (BR-03 của APP-42, NFR-06).
2. Nhập email (mọi định dạng email hợp lệ, so khớp email chuẩn hóa, QĐ-43, QĐ-44), tích “Tôi hiểu tài khoản sẽ bị xóa sau 30 ngày”, bấm “Gửi mã xác nhận”.
3. Nhập mã OTP 6 số (quy tắc mã như BR-01 tới BR-04 của APP-04).
4. Mã đúng: hiện tóm tắt (tên đăng nhập, nhóm, trưởng nhóm của nhóm nào), bấm “Xác nhận xóa”: tài khoản chờ xóa, mọi phiên bị đăng xuất, gửi email kèm ngày xóa vĩnh viễn. Là trưởng nhóm thì nhắc quyền trưởng nhóm chuyển ngay và không lấy lại được khi khôi phục (BR-08 của APP-16).

### Luồng thay thế – A2. Yêu cầu bản sao dữ liệu cá nhân

1. Chọn “Yêu cầu bản sao dữ liệu của tôi”, nhập email, nhập mã OTP như luồng chính (không có ô tích, không có bước xác nhận riêng). Mã đúng: hiện MSG-A24-07 kèm hạn gửi, yêu cầu vào tab “Yêu cầu bản sao dữ liệu” ở ADM-16.
2. Đội vận hành bấm “Tạo tệp và gửi” ở ADM-16: người dùng nhận email có link tải (BR-09).
3. Mở link, trang “Bản sao dữ liệu của bạn” hiện nút “Tải tệp”. Bấm để tải một tệp HTML (BR-10).

### Luồng thay thế – A1. Chỉ yêu cầu gỡ ảnh có mặt mình

1. Chọn “Chỉ yêu cầu gỡ ảnh có mặt tôi”: nhập email liên hệ (mọi định dạng), mô tả ảnh (10–500 ký tự), ảnh minh họa không bắt buộc (tối đa 3 ảnh JPG / PNG, mỗi ảnh 10 MB). Không cần mã xác nhận, không cần có tài khoản (chốt 24/12/2026).
2. Yêu cầu vào tab Yêu cầu gỡ ảnh của ADM-15, xử lý trong 7 ngày làm việc (NFR-06). Hiện MSG-A24-04. Đội vận hành trả lời qua email người gửi đã nhập.

### Luồng ngoại lệ – E1. Email không có tài khoản

1. Vẫn hiện MSG-A24-01, không gửi gì, không lộ tài khoản.

### Luồng ngoại lệ – E2. Tài khoản đang chờ xóa

1. Sau khi mã đúng, hiện MSG-A24-06: ngày xóa vĩnh viễn và hướng dẫn đăng nhập app để khôi phục.

### Luồng ngoại lệ – E3. Mã sai / hết hạn / gửi quá nhiều

1. Dòng lỗi như MSG-04-01, 02, 03, 05.

### Luồng ngoại lệ – E4. Tài khoản đang bị khóa

1. Sau khi mã đúng, hiện MSG-01-05, không cho xóa (BR-07).

### Luồng ngoại lệ – E5. Phiên xác nhận hết hạn

1. Quá 10 phút từ lúc mã đúng (cùng tham số ADM-22 với phiên đặt lại mật khẩu) mà chưa bấm “Xác nhận xóa”: hiện MSG-A24-03.

### Luồng ngoại lệ – E6. Link tải hết hạn hoặc không đúng

1. Bấm “Tải tệp”: hiện MSG-A24-08. Bấm “Gửi yêu cầu mới” để về A2.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Giới hạn gửi mã như BR-03 của APP-04 (theo email và theo địa chỉ IP). CAPTCHA để phát triển sau (chốt 24/12/2026). Email không có tài khoản cũng bị giới hạn và đếm lượt nhập sai y hệt, để không lộ tài khoản (E1). |
| BR-02 | Không hỏi mật khẩu; chỉ xác thực bằng OTP email. |
| BR-03 | Hiệu lực như xóa trong app: chờ 30 ngày, đăng nhập app để khôi phục (A8 của APP-03); email không đăng ký mới được trong 30 ngày (BR-12 của APP-49). |
| BR-04 | HTTPS, không cookie theo dõi; nhật ký yêu cầu lưu 90 ngày (NFR-06). Yêu cầu gỡ ảnh đã xử lý xong quá 90 ngày thì xóa email và IP người gửi khi admin bấm “Dọn dữ liệu đến hạn” (ADM-22). |
| BR-05 | Phạm vi MVP (QĐ-65): tóm tắt trước khi xóa không có mục vé và Premium. |
| BR-06 | Giới hạn yêu cầu gỡ ảnh trong 24 giờ: theo email bằng giới hạn báo cáo của APP-43 (mặc định 5), theo địa chỉ IP mặc định 20. Cả hai chỉnh ở ADM-22. |
| BR-07 | Tài khoản bị admin khóa không xóa được trên trang này: nếu cho chờ xóa rồi khôi phục trong app thì sẽ thoát được khóa (BR-01 của ADM-16). Người dùng liên hệ hotro@gotogether.vn. |
| BR-08 | Bản sao dữ liệu: hạn xử lý mặc định 10 ngày từ lúc yêu cầu, chỉnh ở ADM-22 (chốt 24/12/2026, pháp chế xác nhận theo Điều 5 NĐ 356/2025). Mỗi tài khoản một yêu cầu đang chờ; gửi lại thì giữ yêu cầu cũ và hạn cũ. Tài khoản bị khóa hoặc đang chờ xóa vẫn yêu cầu được. |
| BR-09 | Link tải dùng được 7 ngày từ lúc gửi (chỉnh ở ADM-22), tải lại được trong thời hạn. Tài khoản đã xóa vĩnh viễn thì link hết dùng ngay. Máy chủ chỉ lưu mã đã băm; mã nằm sau dấu # của link nên không vào nhật ký truy cập. |
| BR-10 | Tệp HTML tiếng Việt gồm: hồ sơ, cách đăng nhập, nhóm, tem, đề xuất, các lần đồng ý điều khoản. Không có ảnh, không có thông tin thành viên khác. Tệp dựng lúc người dùng bấm tải, không lưu trên máy chủ. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Trang công khai – bước 1 (`a24-req`)

```html
<div class="aw pub"><div class="ph1"><b>G</b>GoTogether<span style="margin-left:auto;font:600 13px 'Be Vietnam Pro',sans-serif;color:#6A7390">Tiếng Việt</span></div><div class="box"><h1>Yêu cầu xóa tài khoản và dữ liệu</h1><div class="mu" style="font-size:13.5px">Bạn có thể yêu cầu xóa tài khoản GoTogether mà không cần mở app. Tài khoản chuyển sang trạng thái chờ xóa và bị xóa vĩnh viễn sau 30 ngày; trong thời gian này bạn đăng nhập lại để khôi phục.</div><div class="fd"><label>Email của tài khoản</label><span class="inp">minhanh.98@gmail.com</span></div><span class="ck"><i class="on">✓</i>Tôi hiểu tài khoản sẽ bị xóa sau 30 ngày</span><span class="bt d" style="justify-content:center;height:44px">Gửi mã xác nhận</span><span style="text-align:center;font-weight:700;font-size:13px">Chỉ yêu cầu gỡ ảnh có mặt tôi</span></div></div>
```

### 5.2 Trạng thái: Trang công khai – bước 2 (nhập OTP) (`a24-otp`)

```html
<div class="aw pub"><div class="ph1"><b>G</b>GoTogether<span style="margin-left:auto;font:600 13px 'Be Vietnam Pro',sans-serif;color:#6A7390">Tiếng Việt</span></div><div class="box"><h1>Nhập mã xác nhận</h1><div class="mu" style="font-size:13.5px">Mã 6 số đã gửi tới minhanh.98@gmail.com, hiệu lực 10 phút.</div><div class="otp"><span class="f">2</span><span class="f">7</span><span class="f">0</span><span class="f">4</span><span class="f">1</span><span class="f">9</span></div><span class="bt d" style="justify-content:center;height:44px;background:#E0402F;color:#fff">Xác nhận xóa</span><span class="mu" style="text-align:center">Gửi lại mã sau 00:45</span></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nội dung giải thích | Text | Có | Không |  | Nêu rõ ảnh chụp chung và tem của nhóm được giữ cho các thành viên khác (BR-03 của APP-42). |
| 2 | Ô Email | Ô nhập | Có | Có | Trống |  |
| 3 | Ô tích xác nhận | Ô tích | Có | Có | Chưa chọn | “Tôi hiểu tài khoản sẽ bị xóa sau 30 ngày”. |
| 4 | 6 ô mã OTP | Ô nhập | Sau khi gửi mã | Có |  |  |
| 5 | Nút “Xác nhận xóa” | Nút cảnh báo | Sau khi mã đúng | Không |  |  |
| 6 | Liên kết “Chỉ yêu cầu gỡ ảnh có mặt tôi” | Nút chữ | Có | Không |  | A1. |
| 7 | Liên kết “Yêu cầu bản sao dữ liệu của tôi” | Nút chữ | Có | Không |  | A2. |
| 8 | Trang tải bản sao dữ liệu, nút “Tải tệp” | Trang riêng (/data-export) | Khi mở link trong email | Không |  | A2 bước 3. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Gửi mã xác nhận” | Đã nhập email, đã tích | Gửi mã (E1 nếu không có tài khoản). |
| AC-02 | Bấm “Xác nhận xóa” | Mã đúng | Chờ xóa, gửi email. |
| AC-03 | Bấm “Tải tệp” | Link còn hạn | Tải tệp HTML (E6 nếu link không dùng được). |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Email đúng định dạng (mọi tên miền) |  | MSG-48-01, MSG-48-02 |
| V-02 | Mã OTP đúng, còn hạn |  | Như MSG-04-01, 02, 03 |
| V-03 | Mô tả ảnh cần gỡ | 10–500 ký tự | MSG-43-07, MSG-43-08 |
| V-04 | Ảnh minh họa | Tối đa 3 ảnh JPG hoặc PNG, mỗi ảnh không quá 10 MB | MSG-43-05 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A24-01 | Thông báo | Khung |  | Nếu email có tài khoản GoTogether, mã xác nhận đã được gửi tới hộp thư. |  |
| MSG-A24-02 | Thông báo | Khung | Đã nhận yêu cầu xóa | Tài khoản sẽ bị xóa vĩnh viễn vào {ngày}. Đăng nhập app trước ngày này nếu bạn đổi ý. |  |
| MSG-A24-03 | Lỗi | Khung | Phiên xác nhận đã hết hạn | Bạn gửi mã mới để làm lại nhé. | Gửi mã mới |
| MSG-A24-04 | Thông báo | Khung | Đã nhận yêu cầu gỡ ảnh | Đội GoTogether xử lý trong 7 ngày làm việc và trả lời qua email bạn đã nhập. |  |
| MSG-A24-05 | Lỗi | Khung |  | Bạn đã gửi khá nhiều yêu cầu. Bạn quay lại sau 24 giờ nhé. |  |
| MSG-A24-06 | Thông báo | Khung | Tài khoản đang chờ xóa | Tài khoản sẽ bị xóa vĩnh viễn vào {ngày}. Muốn giữ lại, bạn đăng nhập app trước ngày này và chọn “Khôi phục tài khoản”. |  |
| MSG-A24-07 | Thông báo | Khung | Đã nhận yêu cầu bản sao dữ liệu | GoTogether gửi link tải tới email của bạn, chậm nhất ngày {ngày}. |  |
| MSG-A24-08 | Lỗi | Khung | Link không còn dùng được | Link đã hết hạn hoặc không đúng. Bạn gửi yêu cầu mới để nhận link khác nhé. | Gửi yêu cầu mới |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Tài khoản đăng ký bằng email công ty ten@congty.vn | Yêu cầu xóa trên ADM-24 | Nhận mã OTP, xác nhận được; tài khoản chờ xóa 30 ngày |
| AT-02 | Email không có tài khoản | Gửi mã | Hiện MSG-A24-01, không có email nào được gửi |
| AT-03 | Tài khoản đã yêu cầu xóa qua ADM-24 10 ngày trước | Đăng nhập app | Hiện MSG-03-12 hỏi khôi phục |
| AT-04 | Tài khoản đang hoạt động | Yêu cầu bản sao dữ liệu, nhập đúng mã | Hiện MSG-A24-07 với hạn 10 ngày; yêu cầu có ở tab “Yêu cầu bản sao dữ liệu” của ADM-16 |
| AT-05 | Admin đã gửi link | Mở link, bấm “Tải tệp” | Tải được tệp HTML có hồ sơ, nhóm, đề xuất của mình; không có tên thành viên khác |
| AT-06 | Link đã quá 7 ngày hoặc sai | Bấm “Tải tệp” | Hiện MSG-A24-08, không tải được gì |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Yêu cầu xóa (email chuẩn hóa, thời điểm, IP), yêu cầu gỡ ảnh, yêu cầu bản sao dữ liệu, trạng thái chờ xóa. |

## 12. Yêu cầu phi chức năng riêng

- Trang tải ≤ 2 giây, dùng tốt trên điện thoại.

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| web_delete_request | Xác nhận xóa trên web |  |
| web_data_export_request | Nhận yêu cầu bản sao dữ liệu |  |

## 14. Màn hình liên quan

- APP-42 – Cài đặt (file `APP-42.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- ADM-15 – Báo cáo vi phạm (file `ADM-15.md`)
- ADM-16 – Người dùng (file `ADM-16.md`)
- APP-04 – Nhập mã OTP (file `APP-04.md`)

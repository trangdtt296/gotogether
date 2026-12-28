# APP-07 – Trang chủ (Tuần này)

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 02/12/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Trang chủ và nhiệm vụ
- **Màn hình làm gì:** Cho thấy ngay tuần này chơi gì và nhóm đang tới đâu.
- **Thành phần chính:** Thành phố đang xem, 3 nhiệm vụ tuần (Dễ, Vừa, Khó), đếm ngược tới cuối tuần chơi, nhóm đang chọn, thẻ nhiệm vụ bí mật, lối vào Premium và chung kết mùa.
- **Ghi chú từ danh sách màn hình:** Chưa có nhóm: 2 nút tách biệt “Tạo nhóm” (APP-12) và “Nhập mã nhóm” (APP-14). Thiếu nhiệm vụ tuần thì ô của mức đó ghi chữ (E3).
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-034, GT-038, GT-059, GT-070, GT-086); CR-01 (QĐ-71): nhận kiểm tra phiên từ APP-01 · cập nhật 02/12/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, BR-11, BR-12, BR-13, BR-14, BR-15, V-01, V-02, V-03, V-04, V-05, V-06, V-07.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-14, BR-15, V-01, V-02, V-04.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-07 |
| Tên màn hình | Trang chủ (tab “Trang chủ”) |
| Phân hệ | Trang chủ và nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng có phiên đăng nhập trên máy. Khi vào từ APP-01, phiên, tài khoản, điều khoản và hồ sơ được kiểm tra ngay tại APP-07 (BR-14) |
| Màn hình trước | APP-01 (mở app khi đã có phiên trên máy), APP-06 (xong luồng làm quen), hoặc bấm tab “Trang chủ” từ bất kỳ màn hình chính nào |
| Màn hình tiếp theo | APP-08 Chọn thành phố, APP-09 Chi tiết nhiệm vụ, APP-10 Nhiệm vụ bí mật, APP-11 Nhóm của tôi, APP-12 Tạo nhóm, APP-14 Tham gia nhóm, APP-39 Thông báo, APP-22 Hộ chiếu của tôi, APP-27 Bảng xếp hạng, APP-34 Giới thiệu Premium, APP-36 Chung kết mùa; APP-03 Đăng nhập (phiên hết hạn, chờ xóa, bị khóa), APP-05 Tạo hồ sơ (hồ sơ chưa hoàn tất) theo BR-14 |
| Màn hình liên quan | APP-01 Màn hình chờ (kiểm tra phiên làm ở APP-07, QĐ-71), APP-47 Trạng thái hệ thống, ADM-05 Lịch nhiệm vụ (nhiệm vụ hiển thị ở đây), ADM-19 Mùa chơi, ADM-26 Điều khoản và chính sách |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-07 là màn hình chính của app, trả lời ngay câu “Tuần này mình đi đâu?”: thành phố đang xem, 3 nhiệm vụ của tuần, thời gian còn lại, nhóm đang chơi và tiến độ của nhóm trong tuần.

Màn hình cũng là tab đầu tiên của thanh điều hướng dưới cùng (dùng chung cho 5 màn hình chính: Tuần này, Nhóm, Hộ chiếu, Xếp hạng, Tôi).

Từ CR-01 (QĐ-71), APP-01 không gọi API. Vì vậy khi vào từ APP-01, APP-07 là nơi đầu tiên xác nhận phiên đăng nhập với máy chủ và xử lý tài khoản bị khóa, đang chờ xóa, điều khoản mới cần đồng ý lại, hồ sơ chưa hoàn tất (A7, BR-14).

**Điều kiện trước**

- Người dùng có phiên đăng nhập trên máy. Vào từ APP-06 hoặc từ tab: phiên, hồ sơ đã được xác nhận. Vào từ APP-01: phiên chưa được xác nhận, APP-07 kiểm tra theo BR-14.

**Sự kiện kích hoạt**

- Mở app khi đã đăng nhập (APP-01).
- Bấm “Bắt đầu chơi” ở APP-06.
- Bấm tab “Trang chủ” trên thanh điều hướng.
- Bấm thông báo “Nhiệm vụ mới” (07:00 ngày đầu tuần chơi, app tự nhắc trên máy, BR-03 của APP-39).

**Kết quả sau khi hoàn thành**

- Người dùng thấy nhiệm vụ tuần của thành phố đang xem và trạng thái theo nhóm đang chọn.

## 3. Luồng xử lý

### Luồng chính

1. App xác định thành phố đang xem theo BR-01 và nhóm đang chọn theo BR-04.
2. App tải nhiệm vụ tuần của thành phố đó và trạng thái của nhóm đang chọn; trong lúc tải hiện khung chờ (khối xám) ở vị trí các thẻ.
3. App hiển thị: chọn thành phố, chuông thông báo, lời chào, thẻ nhóm (ảnh nhóm hoặc avatar mặc định của nhóm, tên, số thành viên) kèm tiến độ tuần, tiêu đề “Nhiệm vụ tuần này” và đồng hồ đếm ngược, 3 thẻ nhiệm vụ theo thứ tự Dễ, Vừa, Khó, thẻ nhiệm vụ bí mật.
4. Cuộn xuống: banner chung kết mùa (khi đã mở bán vé), banner Premium (tài khoản chưa có Premium).
5. Người dùng bấm một thẻ nhiệm vụ: mở APP-09. Bấm thẻ nhiệm vụ bí mật: mở APP-10 (tài khoản chưa có Premium) hoặc APP-09 (đã có Premium).

### Luồng thay thế – A1. Đổi thành phố

1. Bấm nút chọn thành phố: mở APP-08. Chọn xong, APP-07 tải lại nhiệm vụ của thành phố mới.

### Luồng thay thế – A2. Đổi nhóm

1. Bấm “Đổi nhóm”: bảng chọn nhóm hiện danh sách nhóm của người dùng (ảnh, tên, thành phố, tiến độ tuần), không có lựa chọn tạo nhóm (theo APP-46).
2. Chọn nhóm khác: tiến độ tuần, trạng thái nhiệm vụ và thẻ nhiệm vụ bí mật cập nhật theo nhóm mới.

### Luồng thay thế – A3. Chưa có nhóm

1. Thẻ nhóm thay bằng thẻ “Bạn chưa có nhóm” với 2 nút tách biệt: “Tạo nhóm” mở thẳng APP-12 và “Nhập mã nhóm” mở thẳng APP-14, không đi vòng qua APP-11.
2. Tạo nhóm xong (sau APP-13): quay lại APP-07 với nhóm mới được chọn. Gửi yêu cầu tham gia xong (APP-14): sau màn hình chờ duyệt MSG-14-09, quay lại APP-07; thẻ nhóm hiện trạng thái “Đang chờ trưởng nhóm duyệt” cho tới khi được duyệt hoặc bị từ chối (GT-038).
3. Thẻ nhiệm vụ vẫn hiện và vẫn mở xem chi tiết được; không hiện dấu “Đã xong”.

### Luồng thay thế – A4. Đang ở thành phố khác

1. Có quyền vị trí và vị trí hiện tại nằm trong một thành phố đang hoạt động khác thành phố đang xem: hiện banner MSG-07-03 ở đầu màn hình, tối đa 1 lần mỗi lần mở app.
2. Bấm “Xem”: chuyển sang thành phố đó. Bấm “×”: ẩn banner.

### Luồng thay thế – A5. Làm mới

1. Kéo màn hình xuống để tải lại. Quay lại app sau hơn 5 phút ở nền thì app tự tải lại.

### Luồng thay thế – A6. Giao tuần (00:00:00 ngày đầu tuần chơi)

1. Tuần chơi là 7 ngày tính từ ngày bắt đầu mùa, từ 00:00:00 ngày đầu tới 23:59:59 ngày thứ 7 (giờ máy chủ, múi giờ Việt Nam), các tuần nối liền nhau (QĐ-75).
2. Đúng 00:00:00 ngày đầu tuần chơi, app đang mở APP-07 tự tải lại; trong lúc máy chủ chưa trả về nhiệm vụ tuần mới, khu nhiệm vụ hiện MSG-07-02.
3. App đang chạy nền quá 5 phút thì tải lại khi mở lên (A5).

### Luồng thay thế – A7. Vào từ APP-01: kiểm tra phiên, tài khoản, điều khoản, hồ sơ

1. Ngay khi APP-07 hiện lên sau APP-01, app gọi `GET /app/auth/session` song song với các API tải trang chủ (bước 2 luồng chính); khu nội dung hiện khung chờ.
2. Máy chủ trả trạng thái phiên, trạng thái tài khoản (`ACTIVE` / `LOCKED` / `PENDING_DELETION`), cờ `consentRequired` và cờ `profileCompleted` (V-04 tới V-07).
3. App xét theo thứ tự ở BR-14, gặp điều kiện đúng đầu tiên thì xử lý: phiên hết hạn hoặc chờ xóa (E4), bị khóa (E5), điều khoản mới (A8), hồ sơ chưa hoàn tất (A9), lỗi mạng (E1), máy chủ lỗi (E2).
4. Mọi điều kiện đều ổn: app hiện dữ liệu trang chủ như luồng chính. Dữ liệu thật chỉ thay khung chờ sau khi lệnh kiểm tra phiên trả về ổn, để người dùng không thấy trang chủ rồi bị đẩy sang màn hình khác.

### Luồng thay thế – A8. Có phiên bản điều khoản mới bắt đồng ý lại (ADM-26)

1. `consentRequired` = true: app hiện bảng đồng ý MSG-03-13 (A10 của APP-03) đè lên APP-07, trang chủ phía sau không thao tác được.
2. Bấm “Đồng ý và tiếp tục”: máy chủ lưu phiên bản đã đồng ý, bảng đóng, app xét tiếp điều kiện hồ sơ (A9) rồi hiện trang chủ. Bấm “Đăng xuất”: xóa phiên trên máy, về APP-03 (BR-10 của APP-03).

### Luồng thay thế – A9. Hồ sơ chưa hoàn tất

1. `profileCompleted` = false (chưa đủ 4 trường bắt buộc theo BR-07 của APP-01): app chuyển sang APP-05 Tạo hồ sơ, thay APP-07 trong ngăn điều hướng (Back không quay lại APP-07).
2. Link đang chờ mở (nếu có) được giữ và mở sau khi tạo hồ sơ xong.
3. Lưu hồ sơ xong, vào lại APP-07 trong cùng lần mở app thì ở lại APP-07, không đưa về APP-05 nữa.

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung hoặc khi kiểm tra phiên

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); khu nhiệm vụ và thẻ nhóm phía dưới để rỗng (QĐ-15, QĐ-16).
2. Nếu lệnh kiểm tra phiên ở A7 thất bại vì lỗi mạng: giữ nguyên phiên trên máy, không đẩy về APP-03 (BR-15). Kéo xuống hoặc bấm “Thử lại” thì gọi lại cả kiểm tra phiên lẫn nội dung.
3. Đóng banner thì vẫn chuyển tab, mở Cài đặt, đổi thành phố được (BR-14 của APP-47).

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; khu nhiệm vụ để rỗng, kéo xuống để thử lại.
2. Nếu lệnh kiểm tra phiên ở A7 nhận lỗi 5xx hoặc quá thời gian chờ: giữ nguyên phiên trên máy, không khóa app (BR-15).

### Luồng ngoại lệ – E3. Thành phố chưa có đủ nhiệm vụ tuần

1. Khu nhiệm vụ luôn có 3 ô theo thứ tự Dễ, Vừa, Khó. Dưới tiêu đề ghi “Mỗi tuần 3 nhiệm vụ: Dễ, Vừa, Khó” (chốt 14/12/2026).
2. Mức nào đã có nhiệm vụ thì hiện thẻ và làm được bình thường. Mức chưa có thì ô viền nét đứt, không bấm được, ghi nhãn mức và điểm, “Chưa có nhiệm vụ {mức} tuần này” và “Đang cập nhật, bạn quay lại sau nhé.” Không còn khung thông báo MSG-07-05.

### Luồng ngoại lệ – E4. Phiên đăng nhập hết hạn, không hợp lệ hoặc tài khoản đang chờ xóa

1. Lệnh kiểm tra phiên (hoặc bất kỳ API nào, qua `AuthInterceptor`) nhận 401 hoặc trạng thái `PENDING_DELETION`.
2. App xóa phiên trên máy (giữ cờ đã xem giới thiệu và link đang chờ mở), chuyển về APP-03 và xóa APP-07 khỏi ngăn điều hướng.
3. 401 phiên hết hạn: APP-03 hiện toast MSG-01-04 (A5 của APP-03). `PENDING_DELETION`: không hiện toast; người dùng đăng nhập lại sẽ được hỏi khôi phục theo A8 của APP-03.

### Luồng ngoại lệ – E5. Tài khoản bị khóa

1. Lệnh kiểm tra phiên (hoặc bất kỳ API nào, qua `AuthInterceptor`) nhận 403 `LOCKED`.
2. App xóa phiên trên máy, chuyển về APP-03 và hiện popup MSG-01-05 kèm kênh liên hệ hỗ trợ.
3. Người dùng bấm “Đã hiểu”: đóng popup, ở lại APP-03.

### Luồng ngoại lệ – E6. Thành phố chưa mở mùa

1. “Chưa mở mùa”: thành phố đang không có mùa nào chạy.
2. Hiện MSG-07-06 ở giữa màn hình, thay tiêu đề “Nhiệm vụ tuần này”, đồng hồ đếm ngược và 3 thẻ nhiệm vụ. Chọn thành phố, chuông và thẻ nhóm giữ nguyên.
3. Mùa đang chạy mà thiếu nhiệm vụ (kể cả chưa xếp nhiệm vụ nào) thì theo E3.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Thành phố đang xem: nếu người dùng đã tự chọn ở APP-08 thì giữ lựa chọn đó (lưu trên máy). Nếu chưa: lấy thành phố theo vị trí hiện tại khi có quyền vị trí và vị trí nằm trong một thành phố đang hoạt động; nếu không thì dùng thành phố chính trong hồ sơ. Vị trí gửi lên máy chủ được làm tròn khoảng 1 km. |
| BR-02 | Mỗi tuần mỗi thành phố có 3 nhiệm vụ: Dễ (+1), Vừa (+2), Khó (+3), hiển thị đúng thứ tự này. Phát hành 00:00:00 ngày đầu tuần chơi, hạn chót 23:59:59 ngày cuối tuần chơi (giờ Việt Nam, QĐ-75). |
| BR-03 | Đồng hồ đếm ngược: còn từ 1 ngày trở lên hiện “Còn x ngày y giờ”; dưới 24 giờ hiện “Còn x giờ y phút”. |
| BR-04 | Nhóm đang chọn: nhóm của thành phố đang xem (mỗi thành phố người dùng có tối đa 1 nhóm). Đổi thành phố thì app tự chuyển sang nhóm của thành phố đó; chọn nhóm khác ở “Đổi nhóm” thì thành phố đang xem đổi theo nhóm. Nút “Đổi nhóm” hiện khi người dùng có ít nhất 1 nhóm khác nhóm đang chọn, kể cả nhóm ở thành phố khác. Chưa có nhóm ở thành phố đang xem: thẻ nhóm đổi thành “Bạn chưa có nhóm ở {thành phố}” với 2 nút chính “Tạo nhóm”, “Nhập mã nhóm”; thẻ này không có nút “Đổi nhóm” (người dùng chốt 15/12/2026), muốn đổi sang nhóm ở thành phố khác thì đổi thành phố ở chọn thành phố. Trạng thái nhiệm vụ, tiến độ tuần và nhiệm vụ bí mật đều tính theo nhóm đang chọn. |
| BR-05 | Tiến độ tuần: số nhiệm vụ nhóm đã hoàn thành trên 3 và tổng điểm tuần của nhóm, gồm cả điểm nhiệm vụ bí mật. Nhiệm vụ bí mật không tính vào con số “x/3”. |
| BR-06 | Thẻ nhiệm vụ: nhãn độ khó và điểm; nhãn “Tài trợ” nếu là nhiệm vụ tài trợ; tên nhiệm vụ (1 dòng, dài quá thì cắt và thêm “…”); địa điểm (nhiệm vụ một điểm) hoặc khu vực (nhiệm vụ tự do); bên phải là dấu “Đã xong” khi nhóm đã hoàn thành, nếu không là mũi tên. |
| BR-07 | Thẻ nhiệm vụ bí mật chỉ hiện khi thành phố có nhiệm vụ bí mật tuần đó (thống nhất với BR-04, BR-05 của APP-10, GT-034): (1) Nhóm đang chọn đã hoàn thành nhiệm vụ bí mật tuần này: mọi thành viên, có hay không có Premium, thấy thẻ “Đã hoàn thành” kèm tên nhiệm vụ; bấm mở APP-09 (xem tem). (2) Chưa hoàn thành, tài khoản Premium: thẻ hiện tên nhiệm vụ, độ khó, điểm, nhãn “Bí mật”; bấm mở APP-09 với đầy đủ nội dung. (3) Chưa hoàn thành, tài khoản chưa có Premium: thẻ khóa (ô ngôi sao) với nút “Mở khóa”, bấm mở APP-10. |
| BR-08 | Banner Premium chỉ hiện cho tài khoản chưa có Premium; người dùng ẩn được, ẩn rồi thì 7 ngày sau mới hiện lại. Banner chung kết mùa chỉ hiện khi sự kiện của thành phố đang mở bán vé. |
| BR-09 | Chuông thông báo có chấm đỏ khi có thông báo chưa đọc. |
| BR-10 | Thanh điều hướng dưới cùng có 5 tab: Trang chủ (APP-07), Nhóm (APP-11), Hộ chiếu (APP-22), Xếp hạng (APP-27), Hồ sơ (APP-40). Bấm lại tab đang mở thì cuộn lên đầu màn hình. |
| BR-11 | (đã bỏ) Dữ liệu trang chủ không lưu tạm trên máy (QĐ-15). Mất mạng thì hiện banner MSG-47-01 và khu nhiệm vụ để rỗng. |
| BR-12 | Thẻ nhóm đang chọn dùng ảnh đại diện của nhóm (ảnh nhóm do trưởng nhóm đặt ở APP-12, APP-16); nhóm chưa có ảnh thì dùng avatar mặc định: biểu tượng nhóm trên nền màu của nhóm. Thẻ không hiện dãy avatar xếp chồng của thành viên. |
| BR-13 | Phạm vi MVP (QĐ-65): ẩn banner Premium, banner chung kết mùa và thẻ nhiệm vụ bí mật (BR-07, BR-08) vì thuộc chức năng liên quan đến tiền, phát triển sau. Đặc tả các phần này giữ nguyên. |
| BR-14 | Kiểm tra khi vào app (QĐ-71): mỗi lần app khởi động mới mà APP-01 chuyển sang APP-07 (dòng 4 Bảng điều hướng của APP-01) hoặc sang màn hình đích của link (dòng 3), màn hình đó gọi `GET /app/auth/session` một lần (song song với API tải nội dung) và xét theo thứ tự: (1) 401 hoặc `PENDING_DELETION` → E4; (2) 403 `LOCKED` → E5; (3) `consentRequired` → A8; (4) `profileCompleted` = false → A9; (5) lỗi mạng → E1; (6) 5xx hoặc quá thời gian chờ → E2; (7) còn lại: hiện trang chủ. Máy chủ luôn kiểm tra lại ở mọi API: 401 / 403 `LOCKED` ở bất kỳ lệnh gọi nào sau đó cũng được `AuthInterceptor` xử lý như E4 / E5. Các màn hình đích của link dùng chung bước kiểm tra này, không tự viết lại. |
| BR-15 | Lỗi mạng hoặc 5xx khi kiểm tra phiên không phải là phiên hết hạn: app giữ phiên trên máy, không đăng xuất, không khóa app; hiện banner MSG-47-01 (mạng) hoặc MSG-47-08 (máy chủ) của APP-47, khu nội dung để rỗng vì app không lưu dữ liệu nghiệp vụ (QĐ-15). Lần gọi lại thành công thì xét tiếp theo BR-14 (thay cho BR-10 của APP-01). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-07.jpg" width="250" alt="APP-07 – Có nhóm, đã xong 1 nhiệm vụ tuần này">

_Có nhóm, đã xong 1 nhiệm vụ tuần này_

Màn hẹp hoặc cỡ chữ hệ thống lớn: đồng hồ đếm ngược xuống dòng dưới tiêu đề, chữ tiến độ xuống dưới thanh 3 đoạn; nhãn tab phóng to tối đa 1,2 lần để không bị cắt.

### 5.1 Trạng thái: Bình thường (có nhóm, đã xong 1 nhiệm vụ) (`home`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:56px;height:40px;padding:0 12px 0 10px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:6px;align-items:center;font-size:15.5px;font-weight:900;color:#1E2A4A"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hà Nội<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></div><div style="position:absolute;right:24px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"/><path d="M10 20.5a2.2 2.2 0 0 0 4 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/></svg><i style="position:absolute;top:10px;right:11px;width:9px;height:9px;border-radius:50%;background:#FF5A47;box-shadow:0 0 0 2px #fff"></i></div><div style="position:absolute;left:24px;top:108px;font-size:25px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Chào Minh Anh!</div><div style="position:absolute;left:24px;top:150px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2"><div style="display:flex;gap:12px;align-items:center"><div style="width:44px;height:44px;border-radius:13px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:14px"><svg width="22" height="22" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:16px;font-weight:900;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Nhóm Đi Đâu Đó</div><div style="font-size:13px;font-weight:700;color:#6A7390">Hà Nội, 5/10 thành viên</div></div><span style="height:30px;padding:0 8px;border-radius:10px;background:#F4EADB;font-size:12.5px;font-weight:900;color:#1E2A4A;display:inline-flex;align-items:center;gap:2px;white-space:nowrap;flex:none">Đổi nhóm<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="display:flex;gap:6px;align-items:center;margin-top:12px"><div style="flex:1;display:flex;gap:4px"><i style="flex:1;height:6px;border-radius:3px;background:#2ED3A0"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i></div><span style="font-size:12.5px;font-weight:900;color:#1E2A4A;white-space:nowrap">1/3 nhiệm vụ, +1 điểm</span></div></div></div><div style="position:absolute;left:24px;right:24px;top:272px;display:flex;justify-content:space-between;align-items:center"><span style="font-size:18px;font-weight:900;color:#1E2A4A">Nhiệm vụ tuần này</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap"><svg width="13" height="13" viewBox="0 0 20 20" style="margin-right:4px"><circle cx="10" cy="10" r="8" fill="none" stroke="#D63A2A" stroke-width="2.2"/><path d="M10 5.5V10l3 2" stroke="#D63A2A" stroke-width="2.2" fill="none" stroke-linecap="round"/></svg>Còn 3 ngày 14 giờ</span></div><div style="position:absolute;left:24px;top:306px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#DDF7EC;color:#109A70;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Dễ +1</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Đi bộ 5 km quanh hồ</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hồ Tây, Tây Hồ</div></div><div style="display:flex;flex-direction:column;align-items:center;gap:2px;transform:rotate(-8deg)"><div style="width:40px;height:40px;border-radius:50%;border:2.5px solid #2ED3A0;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 20 20"><path d="M5 10.4l3.2 3.2L15 6.8" stroke="#2ED3A0" stroke-width="2.6" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div><span style="font-size:10.5px;font-weight:900;color:#109A70">Đã xong</span></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa +2</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#FFFFFF;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tài trợ</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Thử món mới ở quán chè Nhà Mây</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Quán chè Nhà Mây, Hoàn Kiếm</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Khó +3</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Ngắm bình minh trên cầu Long Biên</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Cầu Long Biên, Ba Đình</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="border-radius:20px;padding:14px 16px;background:#FFFBEB;box-shadow:inset 0 0 0 2px #FFC83A;display:flex;gap:12px;align-items:center"><div style="width:40px;height:40px;border-radius:12px;background:#FFC83A;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"><rect x="5" y="10.5" width="14" height="10" rx="2.5"/><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"/></svg></div><div style="flex:1"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Nhiệm vụ bí mật</div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Tài khoản Premium: thêm điểm và tem hiếm</div></div><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#fff;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Mở khóa</span></div></div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><span class="pin" style="left:8px;top:62px">1</span><span class="pin" style="left:300px;top:54px">2</span><span class="pin" style="left:230px;top:110px">3</span><span class="pin" style="left:8px;top:160px">4</span><span class="pin" style="left:228px;top:158px">5</span><span class="pin" style="left:130px;top:236px">6</span><span class="pin" style="left:300px;top:300px">7</span><span class="pin" style="left:8px;top:330px">8</span><span class="pin" style="left:8px;top:640px">9</span><span class="pin" style="left:8px;top:742px">10</span></div>
```

### 5.2 Trạng thái: Chưa có nhóm (`home-nogroup`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:56px;height:40px;padding:0 12px 0 10px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:6px;align-items:center;font-size:15.5px;font-weight:900;color:#1E2A4A"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hà Nội<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></div><div style="position:absolute;right:24px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"/><path d="M10 20.5a2.2 2.2 0 0 0 4 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/></svg><i style="position:absolute;top:10px;right:11px;width:9px;height:9px;border-radius:50%;background:#FF5A47;box-shadow:0 0 0 2px #fff"></i></div><div style="position:absolute;left:24px;top:108px;font-size:25px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Chào Minh Anh!</div><div style="position:absolute;left:24px;top:150px;width:327px"><div style="background:#FFF1CC;border-radius:20px;padding:16px"><div style="font-size:16px;font-weight:900;color:#1E2A4A">Bạn chưa có nhóm</div><div style="font-size:13.5px;font-weight:650;color:#6A7390;margin:2px 0 12px">Rủ bạn bè lập nhóm để bắt đầu làm nhiệm vụ.</div><div style="display:flex;gap:8px"><span style="flex:1;height:40px;border-radius:12px;background:#FF5A47;color:#fff;font-size:14.5px;font-weight:900;display:grid;place-items:center">Tạo nhóm</span><span style="flex:1;height:40px;border-radius:12px;box-shadow:inset 0 0 0 2px #1E2A4A;font-size:14.5px;font-weight:900;color:#1E2A4A;display:grid;place-items:center">Nhập mã nhóm</span></div></div></div><div style="position:absolute;left:24px;right:24px;top:300px;display:flex;justify-content:space-between;align-items:center"><span style="font-size:18px;font-weight:900;color:#1E2A4A">Nhiệm vụ tuần này</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap"><svg width="13" height="13" viewBox="0 0 20 20" style="margin-right:4px"><circle cx="10" cy="10" r="8" fill="none" stroke="#D63A2A" stroke-width="2.2"/><path d="M10 5.5V10l3 2" stroke="#D63A2A" stroke-width="2.2" fill="none" stroke-linecap="round"/></svg>Còn 3 ngày 14 giờ</span></div><div style="position:absolute;left:24px;top:334px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#DDF7EC;color:#109A70;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Dễ +1</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Đi bộ 5 km quanh hồ</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hồ Tây, Tây Hồ</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa +2</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#FFFFFF;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tài trợ</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Thử món mới ở quán chè Nhà Mây</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Quán chè Nhà Mây, Hoàn Kiếm</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Khó +3</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Ngắm bình minh trên cầu Long Biên</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Cầu Long Biên, Ba Đình</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="border-radius:20px;padding:14px 16px;background:#FFFBEB;box-shadow:inset 0 0 0 2px #FFC83A;display:flex;gap:12px;align-items:center"><div style="width:40px;height:40px;border-radius:12px;background:#FFC83A;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"><rect x="5" y="10.5" width="14" height="10" rx="2.5"/><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"/></svg></div><div style="flex:1"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Nhiệm vụ bí mật</div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Tài khoản Premium: thêm điểm và tem hiếm</div></div><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#fff;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Mở khóa</span></div></div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><span class="pin" style="left:8px;top:160px">11</span></div>
```

### 5.3 Trạng thái: MSG-07-03 Đang ở thành phố khác (`home-banner`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:56px;height:40px;padding:0 12px 0 10px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:6px;align-items:center;font-size:15.5px;font-weight:900;color:#1E2A4A"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hà Nội<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></div><div style="position:absolute;right:24px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"/><path d="M10 20.5a2.2 2.2 0 0 0 4 0" fill="none" stroke="#1E2A4A" stroke-width="2" stroke-linecap="round"/></svg><i style="position:absolute;top:10px;right:11px;width:9px;height:9px;border-radius:50%;background:#FF5A47;box-shadow:0 0 0 2px #fff"></i></div><div style="position:absolute;left:24px;top:108px;font-size:25px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Chào Minh Anh!</div><div style="position:absolute;left:24px;top:150px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2"><div style="display:flex;gap:12px;align-items:center"><div style="width:44px;height:44px;border-radius:13px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:14px"><svg width="22" height="22" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div style="flex:1;min-width:0"><div style="font-size:16px;font-weight:900;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Nhóm Đi Đâu Đó</div><div style="font-size:13px;font-weight:700;color:#6A7390">Hà Nội, 5/10 thành viên</div></div><span style="height:30px;padding:0 8px;border-radius:10px;background:#F4EADB;font-size:12.5px;font-weight:900;color:#1E2A4A;display:inline-flex;align-items:center;gap:2px;white-space:nowrap;flex:none">Đổi nhóm<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="display:flex;gap:6px;align-items:center;margin-top:12px"><div style="flex:1;display:flex;gap:4px"><i style="flex:1;height:6px;border-radius:3px;background:#2ED3A0"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i></div><span style="font-size:12.5px;font-weight:900;color:#1E2A4A;white-space:nowrap">1/3 nhiệm vụ, +1 điểm</span></div></div></div><div style="position:absolute;left:24px;right:24px;top:272px;display:flex;justify-content:space-between;align-items:center"><span style="font-size:18px;font-weight:900;color:#1E2A4A">Nhiệm vụ tuần này</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap"><svg width="13" height="13" viewBox="0 0 20 20" style="margin-right:4px"><circle cx="10" cy="10" r="8" fill="none" stroke="#D63A2A" stroke-width="2.2"/><path d="M10 5.5V10l3 2" stroke="#D63A2A" stroke-width="2.2" fill="none" stroke-linecap="round"/></svg>Còn 3 ngày 14 giờ</span></div><div style="position:absolute;left:24px;top:306px;width:327px"><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#DDF7EC;color:#109A70;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Dễ +1</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Đi bộ 5 km quanh hồ</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Hồ Tây, Tây Hồ</div></div><div style="display:flex;flex-direction:column;align-items:center;gap:2px;transform:rotate(-8deg)"><div style="width:40px;height:40px;border-radius:50%;border:2.5px solid #2ED3A0;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 20 20"><path d="M5 10.4l3.2 3.2L15 6.8" stroke="#2ED3A0" stroke-width="2.6" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div><span style="font-size:10.5px;font-weight:900;color:#109A70">Đã xong</span></div></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa +2</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#FFFFFF;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tài trợ</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Thử món mới ở quán chè Nhà Mây</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Quán chè Nhà Mây, Hoàn Kiếm</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="background:#FFFFFF;border-radius:20px;padding:14px 14px 14px 16px;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:flex;gap:10px;align-items:center;margin-bottom:8px"><div style="flex:1;min-width:0"><div style="display:flex;gap:6px;margin-bottom:7px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Khó +3</span></div><div style="font-size:16px;font-weight:900;color:#1E2A4A;line-height:1.25;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Ngắm bình minh trên cầu Long Biên</div><div style="display:flex;gap:5px;align-items:center;margin-top:4px;font-size:13px;font-weight:700;color:#6A7390;white-space:nowrap;overflow:hidden"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FF5A47"/><circle r="5.5" fill="#fff"/></svg>Cầu Long Biên, Ba Đình</div></div><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="border-radius:20px;padding:14px 16px;background:#FFFBEB;box-shadow:inset 0 0 0 2px #FFC83A;display:flex;gap:12px;align-items:center"><div style="width:40px;height:40px;border-radius:12px;background:#FFC83A;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round"><rect x="5" y="10.5" width="14" height="10" rx="2.5"/><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"/></svg></div><div style="flex:1"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A">Nhiệm vụ bí mật</div><div style="font-size:12.5px;font-weight:700;color:#6A7390">Tài khoản Premium: thêm điểm và tem hiếm</div></div><span style="height:26px;padding:0 10px;border-radius:13px;background:#1E2A4A;color:#fff;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Mở khóa</span></div></div><div style="position:absolute;left:16px;right:16px;top:100px;background:#1E2A4A;color:#fff;border-radius:18px;padding:14px 14px 14px 16px;display:flex;gap:10px;align-items:center;box-shadow:0 10px 28px rgba(30,42,74,.3)"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#FFC83A"/><circle r="5.5" fill="#fff"/></svg><div style="flex:1;font-size:14.5px;font-weight:800;line-height:1.35">Bạn đang ở Đà Nẵng. Xem nhiệm vụ Đà Nẵng?</div><span style="height:34px;padding:0 14px;border-radius:11px;background:#FF5A47;font-size:14px;font-weight:900;display:grid;place-items:center">Xem</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><span class="pin" style="left:8px;top:96px">12</span></div>
```

## 6. Mô tả thành phần

> APP-07 không có ô nhập liệu. Người dùng chỉ bấm, chọn và kéo để làm mới.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Chọn thành phố | Nút (tên thành phố + mũi tên) | Có | Không | Thành phố theo BR-01 | Bấm để mở APP-08. |
| 2 | Chuông thông báo | Nút biểu tượng | Có | Không |  | Có chấm đỏ khi có thông báo chưa đọc (BR-09). Bấm mở APP-39. |
| 3 | Lời chào | Text | Có | Không | “Chào {tên hiển thị}!” | Tên dài thì cắt và thêm “…”. |
| 4 | Thẻ nhóm đang chọn | Thẻ thông tin | Khi có nhóm | Không | Nhóm theo BR-04 | Ảnh đại diện của nhóm (ảnh nhóm nếu có; chưa có ảnh thì avatar mặc định: biểu tượng nhóm trên nền màu của nhóm), tên nhóm, thành phố và số thành viên dạng “x/10 thành viên”. Không hiện dãy avatar thành viên. Bấm vào thẻ mở APP-15 Chi tiết nhóm (BR-12). |
| 5 | Nút “Đổi nhóm” (chỉ biểu tượng hai mũi tên đổi chiều) | Nút biểu tượng | Khi người dùng có ít nhất 1 nhóm khác nhóm đang chọn (kể cả ở thành phố khác) | Không | “Đổi nhóm” | Mở bảng chọn nhóm (mục 14). Khi đang hiện thẻ “Bạn chưa có nhóm” (mục 11) thì nút nằm phía trên 2 nút của thẻ (BR-04). |
| 6 | Tiến độ tuần | Thanh 3 đoạn + text | Khi có nhóm | Không | “x/3 nhiệm vụ, +y điểm” | Mỗi đoạn ứng với 1 nhiệm vụ đã hoàn thành (BR-05). |
| 7 | Đồng hồ đếm ngược | Nhãn | Có | Không | “Còn x ngày y giờ” | Theo BR-03, cập nhật mỗi phút. |
| 8 | Thẻ nhiệm vụ (3 thẻ) | Thẻ có thể bấm | Có | Không | Nhiệm vụ tuần của thành phố đang xem | Nội dung theo BR-06. Bấm mở APP-09. |
| 9 | Thẻ nhiệm vụ bí mật | Thẻ có thể bấm | Theo BR-07 | Không | Chưa Premium: “Nhiệm vụ bí mật”, “Premium: thêm điểm và tem hiếm”, nút “Mở khóa”. Premium: tên, độ khó, điểm, nhãn “Bí mật”. Nhóm đã hoàn thành: “Đã hoàn thành” | Bấm mở APP-10 (chưa Premium, chưa hoàn thành) hoặc APP-09 (các trường hợp còn lại). |
| 10 | Thanh điều hướng dưới | Thanh tab | Có | Không | Tab “Trang chủ” đang chọn | Theo BR-10. Dùng chung cho 5 màn hình chính. |
| 11 | Thẻ “Bạn chưa có nhóm” | Thẻ + 2 nút | Khi chưa có nhóm | Không | “Bạn chưa có nhóm”; “Rủ bạn bè lập nhóm để bắt đầu làm nhiệm vụ.” | Nút “Tạo nhóm” (APP-12), “Nhập mã nhóm” (APP-14). Thay cho mục 4, 5, 6. |
| 12 | Banner đang ở thành phố khác | Banner | Theo luồng A4 | Không | MSG-07-03 | Nút “Xem” và nút đóng “×”. |
| 13 | Banner chung kết mùa / Premium (phần cuộn) | Banner | Theo BR-08 | Không |  | Banner chung kết mở APP-36; banner Premium mở APP-34, có nút ẩn. |
| 14 | Bảng chọn nhóm | Bảng trượt từ dưới lên | Không | Có | Ẩn | Danh sách nhóm của người dùng, dấu chọn ở nhóm đang chọn (APP-46). |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm chọn thành phố | Bất kỳ | Mở APP-08. |
| AC-02 | Bấm chuông | Bất kỳ | Mở APP-39. |
| AC-03 | Bấm thẻ nhóm | Có nhóm | Mở APP-15 của nhóm đang chọn. |
| AC-04 | Bấm “Đổi nhóm” rồi chọn nhóm | Có từ 2 nhóm | Đóng bảng, cập nhật dữ liệu theo nhóm mới, lưu lựa chọn. |
| AC-05 | Bấm thẻ nhiệm vụ | Bất kỳ | Mở APP-09 của nhiệm vụ đó. |
| AC-06 | Bấm thẻ nhiệm vụ bí mật | Thẻ đang hiện | Mở APP-10 hoặc APP-09 (BR-07). |
| AC-07 | Bấm “Tạo nhóm” / “Nhập mã nhóm” | Chưa có nhóm | Mở thẳng APP-12 / APP-14; xong thì quay lại APP-07 (A3). |
| AC-08 | Bấm “Xem” trên banner thành phố | Banner đang hiện | Đổi thành phố đang xem sang thành phố hiện tại, tải lại. |
| AC-09 | Kéo xuống | Đang ở đầu màn hình | Tải lại dữ liệu. |
| AC-10 | Bấm tab trên thanh điều hướng | Bất kỳ | Mở màn hình của tab; bấm lại tab đang mở thì cuộn lên đầu. |
| AC-11 | Bấm nút Back (Android) | Không có bảng nào mở | Thoát app (Trang chủ là màn hình gốc). |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Dữ liệu nhiệm vụ tuần | Có đủ 3 nhiệm vụ đang trong hạn của thành phố. | MSG-07-02 (trong vài giây giao tuần lúc 00:00:00 ngày đầu tuần chơi khi máy chủ chưa trả nhiệm vụ mới) / ô ghi chữ theo E3 (ngoài khung giao tuần); MSG-07-06 (thành phố chưa mở mùa, E6) |
| V-02 | Kết nối mạng | Gọi được máy chủ khi tải. | MSG-47-01 của APP-47, khu nhiệm vụ để rỗng (QĐ-16) |
| V-03 | Vị trí so với thành phố đang xem | Vị trí hiện tại cùng thành phố đang xem. | MSG-07-03 |
| V-04 | Phiên đăng nhập (chuyển từ V-05 của APP-01) | Máy chủ xác nhận phiên trên máy còn hiệu lực và tài khoản không ở trạng thái `PENDING_DELETION`. | E4: về APP-03, kèm MSG-01-04 nếu phiên hết hạn |
| V-05 | Trạng thái tài khoản (chuyển từ V-06 của APP-01) | Tài khoản không bị khóa. | E5: về APP-03, popup MSG-01-05 |
| V-06 | Phiên bản điều khoản | Tài khoản đã đồng ý phiên bản điều khoản đang hiệu lực có bắt đồng ý lại (ADM-26). | A8: bảng đồng ý MSG-03-13 |
| V-07 | Hồ sơ hoàn tất | Hồ sơ đủ 4 trường bắt buộc (BR-07 của APP-01). | A9: chuyển sang APP-05 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-07-01 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |
| MSG-07-02 | Thông báo | Thay khu nhiệm vụ | Đang cập nhật nhiệm vụ mới | Nhiệm vụ tuần mới sắp có, bạn quay lại sau ít phút nhé. |  |
| MSG-07-03 | Gợi ý | Banner đầu màn hình |  | Bạn đang ở {thành phố}. Xem nhiệm vụ {thành phố}? | Xem, × |
| MSG-07-05 | (đã bỏ) |  |  | Thay bằng chữ trong ô của mức còn thiếu (E3, chốt 14/12/2026). |  |
| MSG-07-06 | Thông báo | Giữa màn hình, thay khu nhiệm vụ và đồng hồ | Chưa có mùa ở thành phố này | {thành phố} chưa mở mùa chơi nên chưa có nhiệm vụ. Bạn quay lại sau nhé. |  |
| MSG-07-04 | (đã bỏ) |  |  | Màn hình không còn khối báo lỗi riêng. Máy chủ lỗi thì hiện banner MSG-47-08, lỗi mạng thì MSG-47-01; danh sách phía dưới để rỗng (QĐ-16). |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Máy có token phiên đã hết hạn ở máy chủ | Mở app, APP-01 chuyển sang APP-07, `GET /app/auth/session` trả 401 | Token bị xóa khỏi máy; app ở APP-03 kèm toast MSG-01-04; Back không quay lại APP-07 |
| AT-02 | Tài khoản bị admin khóa khi đang có phiên trên máy | Mở app | App về APP-03, hiện popup MSG-01-05; token bị xóa |
| AT-03 | Tài khoản đã yêu cầu xóa, còn trong 30 ngày chờ | Mở app | App về APP-03, không hiện toast; đăng nhập lại thì thấy MSG-03-12 khôi phục |
| AT-04 | Admin đăng phiên bản điều khoản có bắt đồng ý lại (ADM-26), người dùng chưa đồng ý | Mở app | Bảng đồng ý MSG-03-13 hiện trên APP-07; chưa đồng ý thì chỉ có thể đăng xuất |
| AT-05 | Tài khoản có phiên nhưng hồ sơ chưa đủ 4 trường bắt buộc | Mở app | App chuyển sang APP-05, không hiện dữ liệu trang chủ trước đó |
| AT-06 | Máy có token phiên, tắt mạng | Mở app | App vào APP-07, hiện banner MSG-47-01, danh sách rỗng; token vẫn còn; bật mạng rồi kéo xuống thì tải bình thường |
| AT-07 | Máy có token phiên, máy chủ trả 500 cho `/app/auth/session` | Mở app | App ở APP-07 với banner MSG-47-08, không đăng xuất |
| AT-08 | Cỡ chữ hệ thống lớn (gấp đôi) | Mở APP-07 | Tiêu đề “Nhiệm vụ tuần này”, đồng hồ, tiến độ tuần và nhãn 5 tab hiện đủ chữ, không tràn khung; đồng hồ xuống dòng riêng khi không đủ chỗ (STT 6, 7, 10) |
| AT-09 | Mở app khi hồ sơ chưa đủ, app đưa tới APP-05 | Lưu hồ sơ, qua APP-06, bấm “Bắt đầu chơi” | Vào APP-07 và ở lại, không quay về APP-05 (A9 bước 3) |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ (nhiệm vụ) | Nhiệm vụ tuần theo thành phố (ADM-05): tên, độ khó, điểm, loại, địa điểm / khu vực, cờ tài trợ, cờ bí mật. |
| Máy chủ (nhóm) | Danh sách nhóm của người dùng, thành viên, trạng thái Premium, nhiệm vụ đã hoàn thành trong tuần, điểm tuần, hạng mùa. |
| Máy chủ (khác) | Số thông báo chưa đọc, sự kiện chung kết đang mở bán (ADM-12), thông tin mùa (ADM-19): hạn chót tuần này và giờ bắt đầu tuần chơi kế tiếp (không có khi mùa đã công bố hết tuần), để app tự đặt nhắc tuần (APP-39 BR-03, QĐ-82). |
| Máy chủ (phiên) | `GET /app/auth/session`: phiên còn hiệu lực, trạng thái tài khoản (`ACTIVE` / `LOCKED` / `PENDING_DELETION`), `consentRequired` kèm tóm tắt thay đổi điều khoản (ADM-26), `profileCompleted`. |
| Lưu trên điện thoại | Thành phố người dùng tự chọn (nhóm đang chọn suy ra từ thành phố theo BR-04; đăng xuất thì xóa), thời điểm ẩn banner Premium; token phiên (xóa khi E4, E5); lịch nhắc tuần đã hẹn trên hệ điều hành (APP-39 BR-03, hủy khi đăng xuất). Không lưu dữ liệu nhiệm vụ (QĐ-15). |

## 12. Yêu cầu phi chức năng riêng

- Đếm ngược cập nhật ngay khi mở lại app, tính lại theo giờ máy chủ. Dữ liệu nhiệm vụ và banner chỉ tự tải lại khi app ở nền quá 5 phút (A5); dưới 5 phút thì người dùng kéo xuống để làm mới (GT-059).

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| home_view | Mở APP-07 | Thành phố, có nhóm hay không, số nhiệm vụ đã xong tuần này |
| mission_card_tap | Bấm thẻ nhiệm vụ | Mã nhiệm vụ, độ khó, tài trợ hay không |
| secret_card_tap | Bấm thẻ nhiệm vụ bí mật | Tài khoản có Premium hay không |
| group_switch | Đổi nhóm | Số nhóm của người dùng, thành phố nguồn, thành phố đích |
| city_banner | Bấm trên banner thành phố khác | Hành động (xem / đóng) |
| session_check_error | Khi kiểm tra phiên ở BR-14 không ra kết quả “ổn” | Kết quả (401_expired, pending_deletion, locked, consent_required, profile_incomplete, network, server_5xx), màn hình đang kiểm tra (APP-07 hay màn hình đích) |

## 14. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. (Đã chốt 25/12/2026) `GET /app/auth/session` dùng thời gian chờ chung của app: kết nối 10 giây, nhận dữ liệu 20 giây; quá thời gian thì xử lý theo E2. APP-43 giữ 15 giây.

## 15. Màn hình liên quan

- APP-01 – Màn hình chờ (file `APP-01.md`)
- APP-06 – Xin quyền truy cập (file `APP-06.md`)
- APP-08 – Chọn thành phố (file `APP-08.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)
- APP-10 – Nhiệm vụ bí mật (file `APP-10.md`)
- APP-11 – Nhóm của tôi (file `APP-11.md`)
- APP-12 – Tạo nhóm (file `APP-12.md`)
- APP-14 – Tham gia nhóm (file `APP-14.md`)
- APP-39 – Thông báo (file `APP-39.md`)
- APP-22 – Hộ chiếu của tôi (file `APP-22.md`)
- APP-27 – Bảng xếp hạng (file `APP-27.md`)
- APP-34 – Giới thiệu Premium (file `APP-34.md`)
- APP-36 – Chung kết mùa (file `APP-36.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-05 – Tạo hồ sơ (file `APP-05.md`)
- APP-47 – Trạng thái hệ thống (file `APP-47.md`)
- ADM-05 – Lịch nhiệm vụ (file `ADM-05.md`)
- ADM-19 – Mùa chơi (file `ADM-19.md`)
- ADM-26 – Điều khoản và chính sách (file `ADM-26.md`)

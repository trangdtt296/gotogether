# APP-42 – Cài đặt

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Cá nhân và thông báo
- **Màn hình làm gì:** Tùy chỉnh app và quản lý tài khoản.
- **Thành phần chính:** 4 công tắc thông báo, thông tin tài khoản (tên đăng nhập, email), Đổi mật khẩu (chỉ tài khoản có mật khẩu), liên kết / hủy liên kết Google và Apple (iOS), Gói Premium của tôi, Báo cáo sự cố và Hỗ trợ, giao diện, hướng dẫn, số phiên bản, đăng xuất, xóa tài khoản.
- **Ghi chú từ danh sách màn hình:** Xóa tài khoản phải xác thực lại bằng mật khẩu hoặc OTP; cảnh báo theo vai trò (Premium, trưởng nhóm, vé chưa dùng); chờ xóa 30 ngày, đăng nhập lại để khôi phục. Bảng ánh xạ thông báo dùng chung bảng gốc ở APP-39.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (QĐ-43, QĐ-46, GT-004, GT-053, GT-084) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-08, BR-07, BR-09, BR-10, BR-11, BR-12, BR-14.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-10.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-42 |
| Tên màn hình | Cài đặt |
| Phân hệ | Cá nhân và thông báo |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-40 |
| Màn hình tiếp theo | APP-02 (Hướng dẫn cách chơi), APP-51 Đổi mật khẩu, APP-43 Báo cáo sự cố và Hỗ trợ, APP-34 (Gói Premium của tôi khi chưa có gói), Cài đặt điện thoại, trang điều khoản, APP-03 (sau đăng xuất) |
| Màn hình liên quan | APP-39 |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-42 cho bật tắt từng loại thông báo, quản lý tài khoản (xem tên đăng nhập và email, đổi mật khẩu, liên kết và hủy liên kết Google, Apple trên iOS), xem gói Premium đang đăng ký, mở Báo cáo sự cố và Hỗ trợ (APP-43), xem hướng dẫn và điều khoản, đăng xuất, xóa tài khoản.

**Sự kiện kích hoạt**

- Bấm “Cài đặt” ở APP-40.

## 3. Luồng xử lý

### Luồng chính

1. 4 nhóm: Thông báo (4 công tắc, kèm dòng ghi chú về nhóm thông báo luôn gửi), Tài khoản (dòng thông tin tên đăng nhập và email chỉ để xem; “Đổi mật khẩu” chỉ hiện với tài khoản có mật khẩu (BR-09); dòng Google và dòng Apple (chỉ iOS) có Liên kết / Hủy liên kết; Gói Premium của tôi), Hỗ trợ (Báo cáo sự cố và Hỗ trợ), Khác (giao diện, hướng dẫn, quyền truy cập, điều khoản, số phiên bản ở dòng cuối, chỉ để xem); cuối màn hình là “Đăng xuất” và “Xóa tài khoản” (căn giữa). Không còn dòng số điện thoại (QĐ-40).

### Luồng thay thế – A1. Liên kết Google

1. Dòng Google chưa liên kết có nút “Liên kết”: bấm thì mở hộp chọn tài khoản Google. Tài khoản Google phải có email trùng email của tài khoản GoTogether (BR-02). Liên kết thành công thì hiện toast MSG-42-01.
2. Email Google khác email tài khoản, hoặc tài khoản Google đã gắn với tài khoản GoTogether khác: MSG-42-02.

### Luồng thay thế – A2. Đăng xuất

1. Xác nhận MSG-42-03, xóa phiên trên máy, về APP-03.

### Luồng thay thế – A3. Xóa tài khoản

1. Hiện MSG-42-04 với nội dung thay đổi theo vai trò (BR-07): người đang trả Premium, trưởng nhóm, người còn vé chưa dùng, hoặc thành viên thường.
2. Người dùng bấm “Tiếp tục”: app hiện bảng xác thực lại MSG-42-11 (BR-10). Tài khoản có mật khẩu: nhập mật khẩu hiện tại (sai thì MSG-42-12, tính vào bộ đếm BR-05 của APP-03). Tài khoản chưa có mật khẩu: bấm “Gửi mã” để nhận OTP qua email và nhập 6 số ngay trong bảng (theo quy tắc mã BR-01 tới BR-04 của APP-04), có “Gửi lại mã” đếm ngược. Lỗi khác trong bảng (QĐ ngày 11/12/2026): sai mật khẩu quá số lần thì popup MSG-51-04 (khóa tạm như APP-51) và đóng bảng; mã sai quá số lần MSG-04-02; mã hết hạn MSG-04-03; gửi mã quá giới hạn MSG-04-05 (dòng báo lỗi trong bảng); dịch vụ email lỗi popup MSG-04-09. Ô mật khẩu trống không tính là lần sai.
3. Xác thực đúng: tài khoản vào trạng thái chờ xóa 30 ngày (BR-11) và bị đăng xuất trên mọi thiết bị, hiện toast MSG-42-05 ở APP-03, gửi email xác nhận yêu cầu xóa kèm ngày xóa vĩnh viễn (BR-13). Đăng nhập lại trong 30 ngày thì được hỏi khôi phục (A8 của APP-03).

### Luồng thay thế – A4. Hủy liên kết Google

1. Bấm “Hủy liên kết” ở dòng Google: xác nhận MSG-42-06; xác nhận thì gỡ liên kết, người dùng tiếp tục đăng nhập bằng tên đăng nhập / email và mật khẩu.
2. Tài khoản chưa có mật khẩu và đây là liên kết cuối cùng (chỉ đăng nhập bằng Google): ẩn nút “Hủy liên kết”, MSG-42-07 không còn dùng ở app (BR-02); máy chủ vẫn chặn nếu gọi trực tiếp.

### Luồng thay thế – A5. (đã bỏ) Đổi số điện thoại hoặc email

1. Đã bỏ theo QĐ-40: không còn đăng nhập bằng số điện thoại; tên đăng nhập và email chỉ để xem, chưa cho đổi trong MVP.

### Luồng thay thế – A6. Gói Premium của tôi

1. Bấm mục này: hiện trạng thái gói theo BR-05, nút “Quản lý trong cửa hàng ứng dụng” mở trang đăng ký của App Store hoặc Google Play, nút “Khôi phục giao dịch” đọc lại trạng thái từ cửa hàng.

### Luồng thay thế – A7. Báo cáo sự cố và Hỗ trợ

1. Bấm mục này: mở APP-43.

### Luồng thay thế – A8. Đổi mật khẩu

1. Bấm “Đổi mật khẩu” (chỉ có ở tài khoản có mật khẩu, BR-09): mở APP-51. Đổi thành công thì về APP-42 với toast MSG-51-06.

### Luồng thay thế – A9. Tạo mật khẩu (đã bỏ)

Không còn mục “Tạo mật khẩu” ở APP-42. Tài khoản chỉ đăng nhập bằng Google muốn có mật khẩu thì dùng “Quên mật khẩu?” ở APP-03 (APP-48, BR-04).

### Luồng thay thế – A10. Liên kết / hủy liên kết Apple (chỉ iOS)

1. Như A1 và A4 nhưng với Apple ID. Apple ID có email ẩn (…@privaterelay.appleid.com) được liên kết khi người dùng xác nhận trong hộp đăng nhập Apple, không bắt trùng email (BR-02).

### Luồng thay thế – A11. Đổi giao diện

1. Bấm “Giao diện” ở nhóm Khác: mở bảng trượt “Giao diện” có 6 bộ chia 2 nhóm: “Nền sáng” (Cam nắng, Soda chanh, Matcha dâu) và “Nền tối” (Đêm neon, Tím neon, Hoàng hôn), mỗi bộ có hình thu nhỏ, tên và mô tả; bộ đang dùng có dấu ✓.
2. Bấm một bộ: cả app đổi màu ngay và lưu trên máy (BR-14); bảng vẫn mở để thử bộ khác.
3. Vuốt xuống, bấm ra ngoài hoặc Back: đóng bảng, giữ bộ vừa chọn.

### Luồng ngoại lệ – E1. Mất mạng

1. Gạt công tắc thông báo mà lệnh gọi thất bại: công tắc trả về trạng thái trước đó và app hiện banner MSG-47-01 ở đầu màn hình (không khóa app). App không lưu thay đổi trên máy để gửi lại sau (QĐ-15).
2. Các thao tác liên kết, hủy liên kết Google / Apple, xóa tài khoản cũng hiện MSG-47-01 và không thực hiện.

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; công tắc trả về trạng thái trước đó.

### Luồng ngoại lệ – E3. Không đọc được trạng thái gói Premium

1. Mục “Gói Premium của tôi” hiện “Chưa đọc được trạng thái gói” kèm nút “Khôi phục giao dịch”.

### Luồng ngoại lệ – E4. Danh sách trống (trạng thái rỗng)

1. Chưa liên kết Google: dòng Google ghi “Chưa liên kết” kèm nút “Liên kết”; tài khoản chưa có mật khẩu thì không có dòng “Đổi mật khẩu”; chưa có gói Premium thì dòng Gói Premium ghi “Chưa có”.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Loại thông báo và công tắc tương ứng, xem bảng ánh xạ ở mục Quy tắc nghiệp vụ của APP-39. Bốn công tắc: Nhiệm vụ mới và nhắc hạn; Hoạt động của nhóm; Đề xuất, huy hiệu, voucher; Sự kiện và vé. Mặc định bật hết. Ở MVP chỉ hiện 3 công tắc đầu, "Sự kiện và vé" ẩn (BA chốt 21/12/2026). |
| BR-02 | Cách đăng nhập (QĐ-40, QĐ-46): (1) Tên đăng nhập hoặc Email kèm Mật khẩu; (2) Google; (3) Apple (chỉ iOS). Mỗi tên đăng nhập, email, tài khoản Google, Apple ID chỉ gắn với 1 tài khoản. Tên đăng nhập và email hiển thị để xem, không đổi được trong MVP. Không còn liên kết số điện thoại. Liên kết Google chỉ nhận tài khoản Google có email (chuẩn hóa) trùng email của tài khoản; liên kết Apple chấp nhận email ẩn của Apple. Phải giữ ít nhất 1 cách đăng nhập: tài khoản chưa có mật khẩu không hủy được liên kết cuối cùng còn lại (A4, MSG-42-07). |
| BR-03 | Xóa tài khoản và ẩn danh hóa dữ liệu (N-03, NFR-06), tách 3 nhóm dữ liệu: (1) Dữ liệu định danh cá nhân (PII): tên hiển thị, tên đăng nhập, email, mật khẩu đã băm, ngày sinh, giới tính, ảnh đại diện, lịch sử tọa độ check-in → xóa vĩnh viễn sau 30 ngày kể từ lúc xác nhận; đăng nhập lại trong 30 ngày thì hủy lệnh xóa và khôi phục tài khoản. Việc xóa chạy khi admin bấm “Dọn dữ liệu đến hạn” ở ADM-22 (ít nhất mỗi tuần, QĐ-82), hoặc ngay khi có người đăng ký bằng email của tài khoản đã hết 30 ngày (BR-12 của APP-49); hết 30 ngày thì tài khoản coi như đã xóa dù dữ liệu chưa được dọn (BR-15 của APP-03). (2) Dữ liệu giao dịch và chứng từ kế toán: lịch sử đơn vé (APP-35), giao dịch Premium (APP-34), mã giao dịch cổng thanh toán, số tiền, thời gian → lưu tối thiểu 5 năm theo Luật Kế toán / Thuế, nhưng ẩn danh hóa ngay sau 30 ngày: gỡ hẳn liên kết với User ID thật và gán mã ẩn danh “Deleted_User_#xxxx”. (3) Kỷ niệm chung của nhóm: ảnh kép đã chụp cùng nhóm và tem của nhóm giữ nguyên trong Album / Hộ chiếu của các thành viên còn lại; tên người đã xóa hiện là “Người dùng đã rời đi”. Quyền trưởng nhóm chuyển ngay lúc xác nhận xóa cho thành viên vào nhóm sớm nhất (BR-08 của APP-16; khôi phục tài khoản không lấy lại quyền), người dùng vẫn giữ chỗ trong nhóm trong 30 ngày chờ; khi xóa vĩnh viễn thì rời khỏi mọi nhóm (nhóm chỉ còn người này thì tự giải tán) và các yêu cầu vào nhóm đang chờ bị hủy. (4) Vé chưa dùng và hoàn tiền đang chờ: mã QR vé, đơn vé và dữ liệu đối soát hoàn tiền được giữ nguyên (gắn với tài khoản) tới khi sự kiện kết thúc hoặc khoản hoàn tiền đã xử lý xong, sau đó mới ẩn danh hóa như nhóm (2) (GT-053). Sau khi xóa vĩnh viễn, tên đăng nhập và email được giải phóng để đăng ký lại; trong 30 ngày chờ xóa, email không đăng ký mới được (BR-12 của APP-49). Người không còn cài app có thể yêu cầu xóa tài khoản và dữ liệu qua trang web công khai ADM-24 (NFR-07). |
| BR-04 | “Hướng dẫn cách chơi” mở APP-02 ở chế độ xem lại. |
| BR-05 | Mục “Gói Premium của tôi” hiện trạng thái gói theo bảng vòng đời 6 trạng thái ở BR-07 của APP-34 (Dùng thử còn n ngày; Hiệu lực tới ngày; Đã hủy, còn hạn tới ngày; Gia hạn lỗi, cập nhật phương thức thanh toán trong cửa hàng; Hết hạn; Đã hoàn tiền) hoặc “Chưa có”, kèm nút “Quản lý trong cửa hàng ứng dụng” và nút “Khôi phục giao dịch” (A2 của APP-34). App không tự hủy gói thay người dùng (BR-03 của APP-34). |
| BR-06 | Mục “Báo cáo sự cố và Hỗ trợ” mở APP-43. |
| BR-08 | Bảng ánh xạ thông báo có một bảng gốc duy nhất ở mục Quy tắc nghiệp vụ của APP-39 (BR-01, BR-05 của APP-39, GT-084): mỗi loại thông báo gắn với đúng 1 trong 4 công tắc; nhóm thông báo luôn gửi (xem APP-39) không có công tắc và không tắt được. APP-42 không lặp lại bảng. |
| BR-07 | Nội dung MSG-42-04 theo vai trò: nếu tài khoản đang có gói Premium còn hiệu lực thì thêm câu nhắc tự hủy gia hạn trong cửa hàng ứng dụng vì xóa tài khoản không tự hủy gói; nếu là trưởng nhóm của một hay nhiều nhóm thì nói rõ tên người sẽ tự động nhận quyền trưởng nhóm ở từng nhóm theo BR-08 của APP-16, hoặc nhóm sẽ giải tán nếu là thành viên cuối cùng; nếu còn vé chung kết chưa dùng (sự kiện chưa diễn ra) thì nhắc số vé, tên sự kiện và nói rõ vé vẫn dùng được nếu khôi phục trong 30 ngày, quá hạn thì vé bị hủy và không hoàn tiền (trừ khi Ban tổ chức hủy sự kiện, QĐ-39). |
| BR-09 | Mục mật khẩu đổi theo tài khoản (QĐ-43): tài khoản có đặt mật khẩu (đăng ký qua APP-49, APP-52, hoặc tài khoản Google / Apple đã tạo mật khẩu) thấy “Đổi mật khẩu” (mở APP-51); tài khoản chưa có mật khẩu (chỉ Google / Apple) không thấy mục mật khẩu nào, không còn “Tạo mật khẩu” (đã bỏ). |
| BR-10 | Xác thực lại trước khi xóa tài khoản (GT-004): bắt buộc nhập mật khẩu hiện tại, hoặc mã OTP gửi tới email tài khoản nếu tài khoản chưa có mật khẩu. Thiếu bước này thì máy chủ từ chối yêu cầu xóa. |
| BR-11 | Thời gian chờ xóa 30 ngày: tài khoản ở trạng thái “Chờ xóa”, không hiện với người khác như thành viên đang hoạt động (vẫn giữ chỗ trong nhóm như A8 của APP-03 mô tả), không nhận thông báo đẩy. Đăng nhập lại trong 30 ngày thì được hỏi khôi phục (A8, BR-15 của APP-03); dữ liệu khôi phục và không khôi phục theo BR-15 của APP-03. Email không đăng ký tài khoản mới được trong 30 ngày (BR-12 của APP-49). Hết 30 ngày: xóa vĩnh viễn theo BR-03 (thời điểm dọn theo QĐ-82). Trong thời gian chờ xóa, app hủy các lịch nhắc cục bộ (BR-03 của APP-39). Thời gian chờ cố định 30 ngày (ghi trong MSG-42-04, MSG-42-05), không phải tham số ADM-22. |
| BR-13 | Email xác nhận yêu cầu xóa (A3 bước 3), gửi sau khi đã lưu yêu cầu; gửi lỗi thì yêu cầu xóa vẫn giữ. Tiêu đề: “Yêu cầu xóa tài khoản GoTogether”. Nội dung: “Xin chào, Chúng tôi đã nhận yêu cầu xóa tài khoản GoTogether của bạn. Thông tin cá nhân của bạn sẽ bị xóa vĩnh viễn vào ngày {dd/MM/yyyy}. Trước ngày này, bạn chỉ cần đăng nhập lại và chọn “Khôi phục tài khoản” để hủy yêu cầu xóa. Nếu không phải bạn thực hiện, hãy đăng nhập lại ngay để khôi phục và liên hệ hotro@gotogether.vn. GoTogether”. Ngày theo giờ Việt Nam. |
| BR-12 | Phạm vi MVP (QĐ-65): ẩn mục “Gói Premium của tôi” và nút “Khôi phục giao dịch” (BR-05); MSG-42-04 bỏ các câu nhắc về Premium và vé. Phát triển sau, đặc tả giữ nguyên. |
| BR-14 | Bộ giao diện (người dùng chốt 23/12/2026): mặc định Cam nắng. Lựa chọn lưu trên máy (NFR-02 mục 8), không theo tài khoản: đăng xuất vẫn giữ, sang máy khác phải chọn lại, không cần mạng. App đọc lựa chọn trước khi vẽ khung hình đầu tiên; chưa chọn hoặc không đọc được thì dùng Cam nắng. Màu các bộ ở mục bộ nhận diện của Quy tắc chung. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-42.jpg" width="250" alt="APP-42 – Cài đặt">

_Cài đặt_

### 5.1 Trạng thái: Tài khoản có mật khẩu (`settings`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Cài đặt</div></div><div style="position:absolute;left:24px;top:100px;width:327px"><div style="font-size:12.5px;font-weight:900;color:#6A7390;margin:0 0 6px 4px">Thông báo</div><div style="border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="min-height:44px;display:flex;align-items:center;gap:10px;"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Nhiệm vụ mới, nhắc hạn</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative;flex:none"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Hoạt động của nhóm</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative;flex:none"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Đề xuất, huy hiệu, voucher</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative;flex:none"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Sự kiện và vé</span><span style="width:46px;height:28px;border-radius:14px;background:#E3D8C6;position:relative;flex:none"><i style="position:absolute;left:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="padding:6px 0 10px;font-size:11.5px;font-weight:700;color:#6A7390;line-height:1.35">Thông báo về Premium, lượt hoàn thành bị hủy và tài khoản luôn được gửi.</div></div></div><div style="position:absolute;left:24px;top:384px;width:327px"><div style="font-size:12.5px;font-weight:900;color:#6A7390;margin:0 0 6px 4px">Tài khoản</div><div style="border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="min-height:44px;display:flex;align-items:center;gap:10px;"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Tài khoản<div style="font-size:12px;font-weight:700;color:#6A7390">minhanh_hn · minhanh@gmail.com</div></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Đổi mật khẩu</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Google<div style="font-size:12px;font-weight:700;color:#6A7390">minhanh@gmail.com</div></span><span style="font-size:13px;font-weight:900;color:#6A7390">Hủy liên kết</span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Gói Premium của tôi<div style="font-size:12px;font-weight:700;color:#6A7390">Có hiệu lực tới 28/02/2027</div></span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div></div></div><div style="position:absolute;left:24px;top:600px;width:327px"><div style="font-size:12.5px;font-weight:900;color:#6A7390;margin:0 0 6px 4px">Hỗ trợ và khác</div><div style="border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="min-height:44px;display:flex;align-items:center;gap:10px;"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Báo cáo sự cố và Hỗ trợ</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Hướng dẫn cách chơi</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Điều khoản và quyền riêng tư</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div></div></div><div style="position:absolute;left:24px;top:752px;width:327px;display:flex;gap:10px"><div class="btn-s" style="flex:1;height:40px;font-size:15px">Đăng xuất</div><div style="flex:1;height:40px;font-size:15px !important;border-radius:18px;box-shadow:inset 0 0 0 2px #D63A2A;color:#D63A2A;font-size:16px;font-weight:900;display:grid;place-items:center">Xóa tài khoản</div></div><div class="hi"></div><span class="pin" style="left:8px;top:110px">1</span><span class="pin" style="left:8px;top:410px">2</span><span class="pin" style="left:8px;top:458px">9</span><span class="pin" style="left:8px;top:504px">10</span><span class="pin" style="left:8px;top:556px">7</span><span class="pin" style="left:8px;top:610px">8</span><span class="pin" style="left:8px;top:656px">3</span><span class="pin" style="left:8px;top:752px">4</span><span class="pin" style="left:190px;top:752px">5</span></div>
```

### 5.2 Trạng thái: Tài khoản chỉ đăng nhập bằng Google (không có mục Đổi mật khẩu, BR-09) (`settings-google`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Cài đặt</div></div><div style="position:absolute;left:24px;top:100px;width:327px"><div style="font-size:12.5px;font-weight:900;color:#6A7390;margin:0 0 6px 4px">Thông báo</div><div style="border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="min-height:44px;display:flex;align-items:center;gap:10px;"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Nhiệm vụ mới, nhắc hạn</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative;flex:none"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Hoạt động của nhóm</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative;flex:none"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Đề xuất, huy hiệu, voucher</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative;flex:none"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Sự kiện và vé</span><span style="width:46px;height:28px;border-radius:14px;background:#E3D8C6;position:relative;flex:none"><i style="position:absolute;left:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="padding:6px 0 10px;font-size:11.5px;font-weight:700;color:#6A7390;line-height:1.35">Thông báo về Premium, lượt hoàn thành bị hủy và tài khoản luôn được gửi.</div></div></div><div style="position:absolute;left:24px;top:384px;width:327px"><div style="font-size:12.5px;font-weight:900;color:#6A7390;margin:0 0 6px 4px">Tài khoản</div><div style="border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="min-height:44px;display:flex;align-items:center;gap:10px;"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Tài khoản<div style="font-size:12px;font-weight:700;color:#6A7390">minhanh2481 · minhanh@gmail.com</div></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Google<div style="font-size:12px;font-weight:700;color:#6A7390">minhanh@gmail.com</div></span><span style="font-size:13px;font-weight:900;color:#C9BDA9">Hủy liên kết</span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Gói Premium của tôi<div style="font-size:12px;font-weight:700;color:#6A7390">Có hiệu lực tới 28/02/2027</div></span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div></div></div><div style="position:absolute;left:24px;top:600px;width:327px"><div style="font-size:12.5px;font-weight:900;color:#6A7390;margin:0 0 6px 4px">Hỗ trợ và khác</div><div style="border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="min-height:44px;display:flex;align-items:center;gap:10px;"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Báo cáo sự cố và Hỗ trợ</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Hướng dẫn cách chơi</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Điều khoản và quyền riêng tư</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div></div></div><div style="position:absolute;left:24px;top:752px;width:327px;display:flex;gap:10px"><div class="btn-s" style="flex:1;height:40px;font-size:15px">Đăng xuất</div><div style="flex:1;height:40px;font-size:15px !important;border-radius:18px;box-shadow:inset 0 0 0 2px #D63A2A;color:#D63A2A;font-size:16px;font-weight:900;display:grid;place-items:center">Xóa tài khoản</div></div><div class="hi"></div><span class="pin" style="left:8px;top:410px">2</span><span class="pin" style="left:8px;top:460px">10</span></div>
```

### 5.3 Trạng thái: Xác nhận xóa tài khoản (`settings-del`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Cài đặt</div></div><div style="position:absolute;left:24px;top:100px;width:327px"><div style="font-size:12.5px;font-weight:900;color:#6A7390;margin:0 0 6px 4px">Thông báo</div><div style="border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="min-height:44px;display:flex;align-items:center;gap:10px;"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Nhiệm vụ mới, nhắc hạn</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative;flex:none"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Hoạt động của nhóm</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative;flex:none"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Đề xuất, huy hiệu, voucher</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative;flex:none"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Sự kiện và vé</span><span style="width:46px;height:28px;border-radius:14px;background:#E3D8C6;position:relative;flex:none"><i style="position:absolute;left:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div style="padding:6px 0 10px;font-size:11.5px;font-weight:700;color:#6A7390;line-height:1.35">Thông báo về Premium, lượt hoàn thành bị hủy và tài khoản luôn được gửi.</div></div></div><div style="position:absolute;left:24px;top:384px;width:327px"><div style="font-size:12.5px;font-weight:900;color:#6A7390;margin:0 0 6px 4px">Tài khoản</div><div style="border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="min-height:44px;display:flex;align-items:center;gap:10px;"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Tài khoản<div style="font-size:12px;font-weight:700;color:#6A7390">minhanh_hn · minhanh@gmail.com</div></span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Đổi mật khẩu</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Google<div style="font-size:12px;font-weight:700;color:#6A7390">minhanh@gmail.com</div></span><span style="font-size:13px;font-weight:900;color:#6A7390">Hủy liên kết</span></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Gói Premium của tôi<div style="font-size:12px;font-weight:700;color:#6A7390">Có hiệu lực tới 28/02/2027</div></span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div></div></div><div style="position:absolute;left:24px;top:600px;width:327px"><div style="font-size:12.5px;font-weight:900;color:#6A7390;margin:0 0 6px 4px">Hỗ trợ và khác</div><div style="border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="min-height:44px;display:flex;align-items:center;gap:10px;"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Báo cáo sự cố và Hỗ trợ</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Hướng dẫn cách chơi</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div><div style="min-height:44px;display:flex;align-items:center;gap:10px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:850;color:#1E2A4A">Điều khoản và quyền riêng tư</span><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></div></div></div><div style="position:absolute;left:24px;top:752px;width:327px;display:flex;gap:10px"><div class="btn-s" style="flex:1;height:40px;font-size:15px">Đăng xuất</div><div style="flex:1;height:40px;font-size:15px !important;border-radius:18px;box-shadow:inset 0 0 0 2px #D63A2A;color:#D63A2A;font-size:16px;font-weight:900;display:grid;place-items:center">Xóa tài khoản</div></div><div style="position:absolute;inset:0;background:rgba(30,42,74,.55)"></div><div class="dlg"><div class="dlg-ic"><svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="#E0402F" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 7h16M9 7V4.5h6V7M6.5 7l1 13h9l1-13"/></svg></div><div class="dlg-t">Xóa tài khoản?</div><div class="dlg-b" style="text-align:left;font-size:13.5px">Thông tin cá nhân của bạn sẽ bị xóa vĩnh viễn sau 30 ngày (dữ liệu giao dịch vé/Premium được ẩn danh hóa để lưu chứng từ theo quy định pháp luật). Ảnh kép và tem đã góp cho nhóm vẫn được giữ lại cho các thành viên khác.<br>• Bạn đang có Premium: vào App Store / Google Play để hủy gia hạn.<br>• Quyền trưởng nhóm “Nhóm Đi Đâu Đó” tự chuyển cho <b>Hoàng Nam</b> (vào nhóm sớm nhất).</div><div class="dlg-acts"><div class="btn-s" style="flex:1">Hủy</div><div class="btn-p" style="flex:1;background:#D63A2A">Xóa</div></div></div><div class="hi"></div><span class="pin" style="left:14px;top:270px">6</span></div>
```

## 6. Mô tả thành phần

> APP-42 chỉ có công tắc; ô nhập duy nhất nằm trong bảng xác thực lại khi xóa tài khoản (mục 12). Đổi mật khẩu thực hiện ở APP-51.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Công tắc thông báo | 4 công tắc + dòng ghi chú | Có | Có | Bật | Nhiệm vụ mới và nhắc hạn; Hoạt động của nhóm; Đề xuất, huy hiệu, voucher; Sự kiện và vé (MVP ẩn, chỉ hiện 3 công tắc đầu, BA chốt 21/12/2026). Dưới cùng ghi “Thông báo về Premium, lượt hoàn thành bị hủy và tài khoản luôn được gửi.” (BR-08). |
| 2 | Thông tin tài khoản | Dòng thông tin | Có | Không | “Email” + {email}; tài khoản có mật khẩu thêm dòng “Tên đăng nhập” + {tên đăng nhập} | Chỉ để xem, không bấm được (BR-02). Ảnh và tên hiển thị nằm ở APP-40, không lặp lại ở đây; tài khoản Google không hiện tên đăng nhập tự sinh. |
| 9 | Đổi mật khẩu | Dòng có thể bấm | Có | Không | “Đổi mật khẩu”; ẩn với tài khoản chưa có mật khẩu | Mở APP-51 (A8), theo BR-09. |
| 10 | Google | Dòng có nút | Có | Không | “Google” + email Google đã liên kết, nút “Hủy liên kết” ở bên phải dòng; chưa liên kết thì ghi “Chưa liên kết” kèm nút “Liên kết” | A1, A4. Tài khoản chưa có mật khẩu và đây là liên kết cuối cùng: nút “Hủy liên kết” bị ẩn. |
| 11 | Apple (chỉ iOS) | Dòng có nút | Chỉ trên iOS | Không | “Apple” + email Apple đã liên kết (có thể là email ẩn), nút “Hủy liên kết”; chưa liên kết thì nút “Liên kết” | A10. |
| 12 | Bảng xác thực lại | Bảng trượt (bottom sheet) | Không | Có | Ẩn | MSG-42-11: ô mật khẩu hiện tại, hoặc với tài khoản chưa có mật khẩu: câu “Bấm “Gửi mã” để nhận mã 6 số qua email {email}.” + nút “Gửi mã”, gửi xong thì 6 ô mã OTP và “Gửi lại mã” đếm ngược (BR-10). |
| 7 | Gói Premium của tôi | Dòng có thể bấm | Có | Không | Trạng thái gói theo 6 trạng thái ở BR-07 của APP-34, hoặc “Chưa có” | Theo A6, BR-05. Chưa có gói thì mở APP-34. |
| 8 | Báo cáo sự cố và Hỗ trợ | Dòng có thể bấm | Có | Không | “Báo cáo sự cố và Hỗ trợ” | Mở APP-43 (màn hình độc lập). |
| 3 | Mục khác | Danh sách | Có | Không | Hướng dẫn cách chơi, Quyền truy cập, Điều khoản và quyền riêng tư |  |
| 13 | Giao diện | Dòng có thể bấm + bảng trượt | Có | Có | “Giao diện” + tên bộ đang dùng; mặc định “Cam nắng” | Dòng đầu nhóm Khác. A11, BR-14. |
| 4 | Nút “Đăng xuất” | Nút phụ | Có | Không |  |  |
| 5 | Nút “Xóa tài khoản” | Nút chữ (ghost) | Có | Không |  | Nằm dưới “Đăng xuất”; luôn qua MSG-42-04 và bảng xác thực lại. |
| 6 | Hộp xác nhận | Popup | Không | Không | Ẩn | MSG-42-03, MSG-42-04. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bật / tắt công tắc | Bất kỳ | Lưu ngay. |
| AC-02 | Bấm “Liên kết” ở dòng Google | Chưa liên kết Google | A1. |
| AC-03 | Bấm “Đăng xuất” | Bất kỳ | A2. |
| AC-04 | Bấm “Xóa tài khoản” | Bất kỳ | A3, MSG-42-04 theo vai trò (BR-07). |
| AC-05 | Bấm “Hủy liên kết” ở dòng Google | Tài khoản có mật khẩu | A4, MSG-42-06; tài khoản chưa có mật khẩu thì không có nút này. |
| AC-06 | (đã bỏ) Bấm “Đổi” số điện thoại / email |  | Đã bỏ theo QĐ-40. |
| AC-07 | Bấm “Gói Premium của tôi” | Bất kỳ | A6: có gói thì hiện trạng thái và nút quản lý; chưa có thì mở APP-34. |
| AC-08 | Bấm “Báo cáo sự cố và Hỗ trợ” | Bất kỳ | Mở APP-43 (A7). |
| AC-09 | Bấm “Đổi mật khẩu” | Tài khoản có mật khẩu | Mở APP-51 (A8). |
| AC-10 | (đã bỏ) | | |
| AC-11 | Bấm “Liên kết” / “Hủy liên kết” ở dòng Apple | iOS | A10. |
| AC-12 | Bấm “Xác nhận xóa” trong bảng xác thực lại | Đã nhập mật khẩu hoặc đủ 6 số mã | Máy chủ kiểm tra (BR-10); đúng thì chờ xóa và đăng xuất (A3); sai thì MSG-42-12. |
| AC-13 | Bấm “Giao diện”, chọn một bộ | Bất kỳ | A11: đổi ngay và lưu trên máy (BR-14). |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-42-01 | Thông báo | Toast |  | Đã liên kết Google. |  |
| MSG-42-02 | Lỗi | Popup | Không liên kết được | Tài khoản Google này đã thuộc một tài khoản khác, hoặc có email khác email tài khoản của bạn. | Đã hiểu |
| MSG-42-03 | Xác nhận | Popup | Đăng xuất? | Bạn có chắc chắn muốn đăng xuất không? | Không, Có |
| MSG-42-04 | Xác nhận | Popup | Xóa tài khoản? | Thông tin cá nhân của bạn sẽ bị xóa vĩnh viễn sau 30 ngày (dữ liệu giao dịch vé/Premium được ẩn danh hóa để lưu chứng từ theo quy định pháp luật). Ảnh kép và tem đã góp cho nhóm vẫn được giữ lại cho các thành viên khác. Đăng nhập lại trong 30 ngày để hủy xóa. [Nếu đang có Premium] Xóa tài khoản không tự hủy gói: bạn vào App Store / Google Play để hủy gia hạn trước nhé. [Nếu là trưởng nhóm] Quyền trưởng nhóm {tên nhóm} sẽ tự chuyển cho {tên người vào nhóm sớm nhất}. [Nếu còn vé chưa dùng] Bạn còn {n} vé {tên sự kiện} chưa dùng. Vé vẫn dùng được nếu bạn khôi phục tài khoản trong 30 ngày; quá hạn thì vé bị hủy và không hoàn tiền. | Hủy, Tiếp tục |
| MSG-42-05 | Thông báo | Toast |  | Đã gửi yêu cầu xóa tài khoản. Bạn còn 30 ngày để hủy. |  |
| MSG-42-06 | Xác nhận | Popup | Hủy liên kết Google? | Bạn sẽ không đăng nhập bằng Google được nữa. Bạn vẫn đăng nhập bằng tên đăng nhập hoặc email và mật khẩu. | Hủy, Hủy liên kết |
| MSG-42-07 | Lỗi | Toast |  | Tài khoản của bạn chưa có mật khẩu nên cần giữ liên kết Google để đăng nhập. |  |
| MSG-42-08 | (đã bỏ) |  |  | Đổi số điện thoại / email đã bỏ (QĐ-40). |  |
| MSG-42-09 | (đã bỏ) |  |  | Lỗi mạng dùng banner MSG-47-01 của APP-47 (QĐ-16). |  |
| MSG-42-10 | (đã bỏ) |  |  | Máy chủ lỗi dùng banner MSG-47-08 của APP-47 (QĐ-16). |  |
| MSG-42-11 | Xác nhận | Bảng trượt từ dưới lên | Xác nhận đây là bạn | Nhập mật khẩu hiện tại để xóa tài khoản. (Tài khoản chưa có mật khẩu: “Nhập mã 6 số vừa gửi tới {email}.”) | Hủy, Xác nhận xóa |
| MSG-42-12 | Lỗi | Dòng báo lỗi trong bảng xác thực lại |  | Mật khẩu (hoặc mã) chưa đúng. Bạn còn {n} lần thử. |  |

## 8b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Tài khoản có mật khẩu, đăng ký bằng email | Mở APP-42 | Nhóm Thông báo có 3 công tắc (MVP ẩn “Sự kiện và vé”) đều bật mặc định, dòng ghi chú “Thông báo về Premium, lượt hoàn thành bị hủy và tài khoản luôn được gửi.”; nhóm Tài khoản có “Email” và “Tên đăng nhập”, “Đổi mật khẩu”, Google; nhóm Hỗ trợ; nhóm Khác; cuối màn có “Đăng xuất”, “Xóa tài khoản” căn giữa (luồng chính, BR-01, BR-06 của APP-39) |
| AT-02 | Tài khoản chỉ đăng nhập bằng Google, chưa có mật khẩu | Mở APP-42 | Không có dòng “Tên đăng nhập” và “Đổi mật khẩu”; dòng Google ghi “Đã liên kết” và không có nút “Hủy liên kết” (BR-09, A4 bước 2, ba-notes 12/12/2026) |
| AT-03 | Tài khoản có mật khẩu, chưa liên kết Google | Xem dòng Google | Ghi “Chưa liên kết” kèm nút “Liên kết” (E4, STT 10) |
| AT-04 | Đang ở APP-42 | Gạt một công tắc thông báo | Lưu ngay, trạng thái giữ nguyên khi mở lại (AC-01) |
| AT-05 | Mất mạng hoặc máy chủ lỗi | Gạt công tắc | Công tắc trả về trạng thái trước, hiện banner MSG-47-01 hoặc MSG-47-08, app không lưu để gửi lại sau (E1, E2) |
| AT-06 | Chưa liên kết Google, email Google trùng email tài khoản | Bấm “Liên kết”, chọn tài khoản Google | Toast MSG-42-01 “Đã liên kết Google.” (A1, AC-02) |
| AT-07 | Email Google khác email tài khoản, hoặc tài khoản Google đã gắn với tài khoản khác | Bấm “Liên kết” | Popup MSG-42-02 có nút “Đã hiểu” (A1 bước 2, BR-02) |
| AT-08 | Tài khoản có mật khẩu, đã liên kết Google | Bấm “Hủy liên kết” | Popup MSG-42-06; “Hủy liên kết” gỡ liên kết và dòng Google về “Chưa liên kết”, vẫn đăng nhập bằng mật khẩu (A4, AC-05) |
| AT-09 | Tài khoản chưa có mật khẩu, Google là cách đăng nhập duy nhất, gọi hủy liên kết trực tiếp lên máy chủ | Gửi yêu cầu | Máy chủ từ chối, liên kết giữ nguyên (A4 bước 2, BR-02) |
| AT-10 | Tài khoản có mật khẩu | Bấm “Đổi mật khẩu” | Mở APP-51; đổi xong về APP-42 với toast MSG-51-06 (A8, AC-09) |
| AT-11 | Đang ở APP-42 | Bấm “Hướng dẫn cách chơi” | Mở APP-02 ở chế độ xem lại; bấm “Đã hiểu” về APP-42 (BR-04) |
| AT-12 | Đang ở APP-42 | Bấm “Điều khoản và quyền riêng tư” | Mở trang web công khai của phiên bản đang hiệu lực trong trình duyệt trong app (ba-notes 04/12/2026) |
| AT-13 | Đang ở APP-42 | Xem dòng cuối nhóm “Khác” | Hiện số phiên bản app, chỉ để xem (luồng chính) |
| AT-14 | Đang ở APP-42 | Bấm “Báo cáo sự cố và Hỗ trợ” | Mở APP-43 (A7, AC-08) |
| AT-15 | Ở MVP | Xem APP-42 | Không có “Gói Premium của tôi”, “Khôi phục giao dịch”, nút Apple (BR-12, QĐ-65, ba-notes 08/12/2026) |
| AT-16 | Đang ở APP-42 | Bấm “Đăng xuất” | Popup MSG-42-03 “Đăng xuất?” với “Không”, “Có”; “Có” xóa phiên trên máy và về APP-03; “Không” ở lại (A2, AC-03) |
| AT-17 | Thành viên thường | Bấm “Xóa tài khoản” | Popup MSG-42-04 chỉ có đoạn chung, không nhắc Premium, vé (A3, BR-07, BR-12) |
| AT-18 | Là trưởng nhóm của nhóm “Đi Đâu Đó”, thành viên vào sớm nhất là An | Bấm “Xóa tài khoản” | MSG-42-04 thêm câu quyền trưởng nhóm “Đi Đâu Đó” sẽ tự chuyển cho An; là thành viên cuối cùng thì nói nhóm sẽ giải tán (BR-07, BR-08 của APP-16) |
| AT-19 | Popup MSG-42-04 đang mở, tài khoản có mật khẩu | Bấm “Tiếp tục”, nhập đúng mật khẩu, “Xác nhận xóa” | Tài khoản vào chờ xóa 30 ngày, đăng xuất mọi thiết bị, toast MSG-42-05 ở APP-03, gửi email “Yêu cầu xóa tài khoản GoTogether” kèm ngày xóa vĩnh viễn (A3, BR-10, BR-11, BR-13, AC-12) |
| AT-20 | Tài khoản chưa có mật khẩu | Bấm “Tiếp tục” ở MSG-42-04 | Bảng xác thực lại hiện “Bấm “Gửi mã” để nhận mã 6 số qua email {email}.”; gửi mã xong có 6 ô mã và “Gửi lại mã” đếm ngược; nhập đúng mã thì xóa (A3 bước 2, BR-10) |
| AT-21 | Bảng xác thực lại đang mở | Nhập sai mật khẩu hoặc mã | Dòng lỗi MSG-42-12 “… Bạn còn {n} lần thử.”; ô mật khẩu trống không tính là lần sai (MSG-42-12, ba-notes 11/12/2026) |
| AT-22 | Bảng xác thực lại đang mở | Sai mật khẩu quá số lần; mã sai quá số lần; mã hết hạn; gửi mã quá giới hạn; dịch vụ email lỗi | Popup MSG-51-04 và đóng bảng; MSG-04-02; MSG-04-03; MSG-04-05; popup MSG-04-09 (A3 bước 2) |
| AT-23 | Chưa xác thực lại | Gọi yêu cầu xóa trực tiếp lên máy chủ | Máy chủ từ chối (BR-10) |
| AT-24 | Email xác nhận xóa gửi lỗi | Yêu cầu xóa đã xác thực | Yêu cầu xóa vẫn giữ (BR-13) |
| AT-25 | Mất mạng | Bấm “Liên kết”, “Hủy liên kết”, “Xóa tài khoản” | Hiện MSG-47-01 và không thực hiện (E1 bước 2) |
| AT-26 | Đang ở APP-42, chưa đổi giao diện | Bấm “Giao diện”, chọn “Soda chanh” | Bảng có 6 bộ, Cam nắng đang chọn; bấm xong cả app đổi màu ngay, bảng vẫn mở, dòng “Giao diện” ghi “Soda chanh” (A11, AC-13) |
| AT-27 | Đã chọn “Matcha dâu” | Đăng xuất rồi mở lại app | Vẫn là Matcha dâu (BR-14) |
| AT-28 | Chưa chọn bộ nào, hoặc dữ liệu trên máy không đọc được | Mở app | Dùng bộ Cam nắng, app mở bình thường (BR-14) |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Cài đặt thông báo, tên đăng nhập, email, tài khoản có mật khẩu hay không, Google và Apple đã liên kết, trạng thái chờ xóa và ngày xóa vĩnh viễn, vé chưa dùng (để cảnh báo khi xóa). |
| Trên máy | Bộ giao diện đã chọn (NFR-02 mục 8). |

## 10. Yêu cầu phi chức năng riêng

- Gạt công tắc phản hồi ngay trên giao diện, việc đồng bộ lên máy chủ chạy nền.

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| settings_toggle | Đổi công tắc | Loại, bật / tắt |
| account_delete | Yêu cầu xóa |  |
| link_google | Liên kết / hủy liên kết Google (tên theo QĐ-81) | Hành động, kết quả |
| link_apple | Liên kết / hủy liên kết Apple (tên theo QĐ-81) | Hành động, kết quả |

## 12. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Giai đoạn sau có cho đổi email tài khoản không? Nếu có, cần thêm luồng OTP thứ 3 ở APP-04 (xác thực email mới).

## 13. Màn hình liên quan

- APP-40 – Hồ sơ cá nhân (file `APP-40.md`)
- APP-02 – Giới thiệu cách chơi (file `APP-02.md`)
- APP-51 – Đổi mật khẩu (file `APP-51.md`)
- APP-48 – Quên mật khẩu (file `APP-48.md`)
- APP-43 – Báo cáo sự cố và Hỗ trợ (file `APP-43.md`)
- APP-34 – Giới thiệu Premium (file `APP-34.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-39 – Thông báo (file `APP-39.md`)

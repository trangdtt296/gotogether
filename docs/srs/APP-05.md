# APP-05 – Tạo hồ sơ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 02/12/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bắt đầu và tài khoản
- **Màn hình làm gì:** Lấy thông tin cơ bản ở lần đăng nhập đầu tiên.
- **Thành phần chính:** Tên hiển thị, ảnh đại diện, ngày sinh, giới tính, thành phố chính (Hà Nội, TP.HCM, Đà Nẵng), nút Tiếp tục.
- **Ghi chú từ danh sách màn hình:** Bắt buộc từ đủ 16 tuổi trở lên, kiểm tra cả trên máy (MSG-05-13) và trên máy chủ; chưa đủ tuổi thì không lưu hồ sơ (quyết định 05/12/2026). Ngày sinh khóa sau khi lưu. Ảnh đại diện tải thẳng lên, tự cắt vuông ở giữa.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (QĐ-48 kiểm tra tuổi phía máy chủ, GT-064) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, BR-11, V-01, V-02, V-03, V-04, V-05, V-06, V-07, V-08, V-09, V-10, V-11.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-03, BR-11, V-04, V-11.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-05 |
| Tên màn hình | Tạo hồ sơ (bước 1 trên 2 của luồng làm quen) |
| Phân hệ | Bắt đầu và tài khoản |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng vừa đăng nhập lần đầu, hoặc đã đăng nhập nhưng hồ sơ chưa hoàn tất |
| Màn hình trước | APP-52 Tạo tên đăng nhập và mật khẩu (vừa tạo tài khoản), APP-03 (đăng nhập Google / Apple, hoặc đăng nhập khi hồ sơ chưa hoàn tất), APP-07 hoặc màn hình đích của link (mở lại app khi hồ sơ chưa hoàn tất, A9 của APP-07, QĐ-71) |
| Màn hình tiếp theo | APP-06 Xin quyền truy cập (hoặc màn hình đích / APP-07 nếu đã đủ 3 quyền) |
| Màn hình liên quan | APP-41 Chỉnh sửa hồ sơ (sửa sau), ADM-18 Danh mục thành phố, ADM-22 Tham số hệ thống (danh sách từ cấm trong tên) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-05 thu 4 thông tin bắt buộc để hồ sơ được tính là hoàn tất: tên hiển thị, ngày sinh, giới tính, thành phố chính. Ảnh đại diện không bắt buộc. Bạn bè trong nhóm thấy tên và ảnh; ngày sinh và giới tính không hiển thị công khai, chỉ dùng để thống kê người chơi.

Đây là bước 1 trong luồng làm quen 2 bước (APP-05 → APP-06). Người dùng chưa lưu hồ sơ thì chưa vào được app.

**Điều kiện trước**

- Người dùng đã đăng nhập (có phiên đăng nhập hợp lệ).
- Hồ sơ chưa hoàn tất (thiếu ít nhất 1 trong 4 thông tin bắt buộc).

**Sự kiện kích hoạt**

- APP-04 (kích hoạt tài khoản) chuyển sang APP-05 theo BR-06 của APP-04, hoặc APP-03 chuyển sang theo BR-08 của APP-03.
- APP-07 (hoặc màn hình đích của link) chuyển sang APP-05 khi kiểm tra phiên thấy hồ sơ chưa hoàn tất (A9 của APP-07, QĐ-71).

**Kết quả sau khi hoàn thành**

- Hồ sơ được lưu và tính là hoàn tất; người dùng ở APP-06.

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị APP-05 với thanh “Bước 1 trên 2”. Nếu đăng nhập bằng Google, tên và ảnh được điền sẵn (BR-06).
2. Người dùng bấm vào ảnh hoặc “Thêm ảnh” để thêm ảnh đại diện (không bắt buộc), theo luồng A1.
3. Người dùng nhập tên hiển thị. Bộ đếm ký tự cập nhật khi gõ.
4. Người dùng bấm ô Ngày sinh; bảng chọn ngày hiện lên. Người dùng chọn ngày, tháng, năm rồi bấm “Xong”.
5. Người dùng chọn giới tính.
6. Người dùng chọn 1 trong các thành phố.
7. Người dùng bấm “Tiếp tục”. App kiểm tra cả 4 thông tin bắt buộc và độ tuổi (V-01 tới V-10; MSG-05-01 tới MSG-05-07, MSG-05-12, MSG-05-13).
8. Hợp lệ: app gửi hồ sơ lên máy chủ (ảnh đại diện đã được tải lên ngay khi chọn ở A1). Máy chủ kiểm tra lại tuổi (BR-11), lưu hồ sơ.
9. App chuyển sang APP-06 (chỉ ở lần tạo hồ sơ đầu tiên; bỏ qua nếu đã đủ 3 quyền, xem BR-01 của APP-06).

### Luồng thay thế – A1. Thêm, đổi hoặc xóa ảnh đại diện

1. Người dùng bấm vào ảnh hoặc dòng “Thêm ảnh / Đổi ảnh”: bảng chọn ảnh hiện lên với “Chụp ảnh”, “Chọn từ thư viện”, “Xóa ảnh” (chỉ hiện khi đã có ảnh), “Hủy”.
2. Chụp ảnh hoặc chọn ảnh: chụp ảnh thì app xin quyền camera ngay lúc này nếu chưa có; chọn ảnh thì mở trình chọn ảnh của hệ điều hành, không cần quyền thư viện ảnh. Sau đó tải thẳng ảnh đã chọn lên. App không có màn hình cắt ảnh; ảnh được cắt tự động theo khung vuông ở giữa.
3. Ảnh mới hiện ngay ở vị trí ảnh đại diện (đã cắt vuông ở giữa). Ảnh được tải lên máy chủ ngay sau khi chọn và gắn vào hồ sơ khi bấm “Tiếp tục”; lỗi định dạng, dung lượng: MSG-05-08; tải lên lỗi: MSG-05-11.
4. Xóa ảnh: quay về ảnh mặc định (chữ cái đầu của tên trên nền màu).

### Luồng thay thế – A2. Đăng nhập bằng Google

1. Tên hiển thị và ảnh đại diện lấy từ tài khoản Google được điền sẵn. Người dùng sửa hoặc xóa được.
2. Nếu tên lấy từ Google dài hơn 30 ký tự, app cắt bớt còn 30 ký tự.

### Luồng thay thế – A3. Thoát app giữa chừng

1. Thông tin chưa bấm “Tiếp tục” không được lưu. Lần mở app sau, APP-07 lại đưa người dùng tới APP-05 (A9 của APP-07) với ô trống (trừ phần điền sẵn từ Google).

### Luồng ngoại lệ – E1. Thông tin chưa hợp lệ

1. Bấm “Tiếp tục” khi có thông tin thiếu hoặc sai: app hiện lỗi dưới từng ô có vấn đề cùng lúc và cuộn tới ô lỗi đầu tiên. Không gửi lên máy chủ.
2. Người dùng sửa ô nào thì lỗi của ô đó tự ẩn.

### Luồng ngoại lệ – E2. Tên chứa từ không phù hợp

1. (Phát triển sau) MVP không kiểm tra danh sách từ cấm ở tên hiển thị (quyết định 05/12/2026).

### Luồng ngoại lệ – E3. Ảnh không hợp lệ

1. Ảnh sai định dạng hoặc quá dung lượng (BR-05): hiện MSG-05-08, giữ ảnh cũ.

### Luồng ngoại lệ – E4. Chưa có quyền camera

1. Người dùng đã từ chối quyền trước đó: hiện MSG-05-09 với nút “Mở Cài đặt”.

### Luồng ngoại lệ – E5. Tải ảnh lên thất bại

1. Hồ sơ vẫn được lưu không kèm ảnh, app hiện MSG-05-11 và chuyển sang APP-06. Người dùng thêm ảnh sau ở APP-41.

### Luồng ngoại lệ – E6. Mất mạng

1. Bấm “Tiếp tục” mà lệnh gọi thất bại vì lỗi mạng: hiện banner MSG-05-10 (dùng MSG-47-01), không khóa app, giữ nguyên thông tin đã nhập.

### Luồng ngoại lệ – E7. Chưa đủ 16 tuổi

1. Ngày sinh cho thấy người dùng chưa đủ 16 tuổi (V-10): app hiện popup MSG-05-13 chỉ có nút “Sửa ngày sinh”, không gửi hồ sơ lên máy chủ; ô ngày sinh báo lỗi bằng tiêu đề MSG-05-13.
2. Bấm “Sửa ngày sinh”: đóng popup, ô ngày sinh có viền báo lỗi để sửa nếu nhập nhầm.

### Luồng ngoại lệ – E8. Máy chủ phát hiện chưa đủ 16 tuổi

1. Kể cả khi app bị can thiệp để bỏ qua kiểm tra trên máy, máy chủ luôn tính lại tuổi từ ngày sinh nhận được (BR-11). Chưa đủ 16 tuổi: máy chủ trả MSG-05-13 và không lưu hồ sơ.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Bắt buộc: tên hiển thị, ngày sinh, giới tính, thành phố chính. Không bắt buộc: ảnh đại diện. Hồ sơ hoàn tất khi đã lưu đủ 4 thông tin bắt buộc. |
| BR-02 | Tên hiển thị: 2 đến 30 ký tự sau khi bỏ khoảng trắng đầu, cuối; nhiều khoảng trắng liền nhau gộp thành một. Được dùng chữ (có dấu), số, khoảng trắng và các dấu . _ -. Không cần duy nhất, hai người được trùng tên. |
| BR-03 | Ngày sinh: phải là ngày có thật, không ở tương lai, tuổi không quá 100. Người dùng phải từ đủ 16 tuổi trở lên (QĐ-09); kiểm tra 2 lớp: trên máy (MSG-05-13) và trên máy chủ (BR-11, QĐ-48). Ngày sinh không hiển thị cho người khác, chỉ dùng để kiểm tra độ tuổi và để thống kê theo năm sinh; máy chủ lưu ngày sinh dạng mã hóa cấp trường (NFR-06). Sau khi lưu, ngày sinh bị khóa, không tự sửa ở APP-41 (muốn sửa thì gửi yêu cầu qua APP-43). Bảng xếp hạng chỉ hiện tên nhóm nên không có cơ chế ẩn tên thật. |
| BR-04 | Thành phố chính: chọn 1 trong các thành phố đang hoạt động (ADM-18; hiện có Hà Nội, TP.HCM, Đà Nẵng). Dùng làm thành phố mặc định ở Trang chủ khi chưa lấy được vị trí; không giới hạn nơi làm nhiệm vụ. |
| BR-05 | Ảnh đại diện: JPG, PNG hoặc HEIC, tối đa 10 MB. App tự cắt hình vuông ở giữa (không có bước chỉnh, cắt bằng tay) và nén trước khi tải lên ngay sau khi chọn. Không có ảnh thì hiển thị chữ cái đầu của tên trên nền màu. |
| BR-06 | Đăng nhập Google: điền sẵn tên và ảnh từ Google, người dùng sửa được. Tài khoản đăng ký bằng tên đăng nhập, email (APP-49): các ô để trống. |
| BR-07 | Hồ sơ chỉ được lưu khi bấm “Tiếp tục” và tất cả thông tin hợp lệ. |
| BR-08 | Sau này người dùng sửa tên, ảnh, ngày sinh, giới tính, thành phố ở APP-41. |
| BR-09 | Nút Back (Android) và vuốt lùi (iOS) không quay về APP-03, APP-04. Back trên Android thoát app. |
| BR-10 | Giới tính: chọn 1 trong 4 lựa chọn “Nam”, “Nữ”, “Khác”, “Không nói”. “Không nói” là lựa chọn hợp lệ cho người không muốn tiết lộ. Giới tính không hiển thị cho người khác, chỉ dùng để thống kê tỷ lệ người chơi trên dashboard (ADM-02). |
| BR-11 | Kiểm tra tuổi phía máy chủ: máy chủ tự tính tuổi từ ngày sinh nhận được ở APP-05 và APP-41, không tin kết quả kiểm tra của app. Chưa đủ 16 tuổi: trả MSG-05-13 và không lưu hồ sơ. MVP không khóa tài khoản, không xóa dữ liệu, không ghi nhật ký ẩn danh (quyết định 05/12/2026). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-05.jpg" width="250" alt="APP-05 – Tạo hồ sơ, bước 1">

_Tạo hồ sơ, bước 1_

### 5.1 Trạng thái: Mặc định (vừa kích hoạt tài khoản đăng ký bằng email) (`profile`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:60px;width:327px;display:flex;gap:6px"><i style="flex:1;height:6px;border-radius:3px;background:#FF5A47"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i></div><div style="position:absolute;left:24px;top:76px;font-size:13px;font-weight:800;color:#6A7390">Bước 1 trên 2</div><div style="position:absolute;left:24px;right:24px;top:104px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Tạo hồ sơ của bạn</div><div style="position:absolute;left:24px;right:24px;top:144px;font-size:15.5px;font-weight:600;color:#6A7390">Bạn bè sẽ thấy tên và ảnh này trong nhóm.</div><div style="position:absolute;left:143px;top:178px"><div style="width:88px;height:88px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="38" height="38" viewBox="0 0 24 24" fill="none" stroke="#C9BDA9" stroke-width="1.8" stroke-linecap="round"><circle cx="12" cy="9" r="4"/><path d="M4.5 20c1.2-3.6 4-5.5 7.5-5.5s6.3 1.9 7.5 5.5"/></svg></div><div style="position:absolute;right:-4px;bottom:0;width:30px;height:30px;border-radius:50%;background:#1E2A4A;box-shadow:0 0 0 3px #FFF8EE;display:grid;place-items:center"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"><path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/></svg></div></div><div style="position:absolute;left:0;right:0;top:274px;text-align:center;font-size:14px;font-weight:900;color:#E0402F">Thêm ảnh (không bắt buộc)</div><div style="position:absolute;left:24px;top:306px;font-size:14px;font-weight:800;color:#1E2A4A">Tên hiển thị <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:330px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="color:#B7AE9F;font-weight:600">Ví dụ: Minh Anh</span></div></div><div style="position:absolute;right:24px;top:392px;font-size:13px;font-weight:700;color:#6A7390">0/30</div><div style="position:absolute;left:24px;top:414px;font-size:14px;font-weight:800;color:#1E2A4A">Ngày sinh <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:438px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="color:#B7AE9F;font-weight:600">Ngày / tháng / năm</span><span style="margin-left:auto;line-height:0"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2" stroke-linecap="round"><rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/></svg></span></div></div><div style="position:absolute;left:24px;top:500px;font-size:13px;font-weight:700;color:#6A7390">Ngày sinh và giới tính không hiển thị công khai.</div><div style="position:absolute;left:24px;top:526px;font-size:14px;font-weight:800;color:#1E2A4A">Giới tính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:550px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Nam</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Nữ</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Khác</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Không nói</div></div><div style="position:absolute;left:24px;top:624px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố chính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:648px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Hà Nội</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">TP.HCM</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Đà Nẵng</div></div><div class="btn-p" style="position:absolute;left:24px;top:730px;width:327px;height:52px">Tiếp tục</div><div class="hi"></div><span class="pin" style="left:300px;top:70px">1</span><span class="pin" style="left:300px;top:106px">2</span><span class="pin" style="left:340px;top:146px">3</span><span class="pin" style="left:240px;top:180px">4</span><span class="pin" style="left:64px;top:272px">5</span><span class="pin" style="left:340px;top:344px">6</span><span class="pin" style="left:340px;top:452px">7</span><span class="pin" style="left:340px;top:498px">8</span><span class="pin" style="left:8px;top:560px">9</span><span class="pin" style="left:8px;top:658px">10</span><span class="pin" style="left:8px;top:742px">12</span></div>
```

### 5.2 Trạng thái: Chọn ngày sinh (tên, ảnh lấy sẵn từ Google) (`profile-dob`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:60px;width:327px;display:flex;gap:6px"><i style="flex:1;height:6px;border-radius:3px;background:#FF5A47"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i></div><div style="position:absolute;left:24px;top:76px;font-size:13px;font-weight:800;color:#6A7390">Bước 1 trên 2</div><div style="position:absolute;left:24px;right:24px;top:104px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Tạo hồ sơ của bạn</div><div style="position:absolute;left:24px;right:24px;top:144px;font-size:15.5px;font-weight:600;color:#6A7390">Bạn bè sẽ thấy tên và ảnh này trong nhóm.</div><div style="position:absolute;left:143px;top:178px"><div style="width:88px;height:88px;border-radius:50%;background:#FF5A47;display:grid;place-items:center;color:#fff;font-size:30px;font-weight:900">MA</div><div style="position:absolute;right:-4px;bottom:0;width:30px;height:30px;border-radius:50%;background:#1E2A4A;box-shadow:0 0 0 3px #FFF8EE;display:grid;place-items:center"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"><path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/></svg></div></div><div style="position:absolute;left:0;right:0;top:274px;text-align:center;font-size:14px;font-weight:900;color:#E0402F">Đổi ảnh</div><div style="position:absolute;left:24px;top:306px;font-size:14px;font-weight:800;color:#1E2A4A">Tên hiển thị <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:330px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span>Minh Anh</span></div></div><div style="position:absolute;right:24px;top:392px;font-size:13px;font-weight:700;color:#6A7390">8/30</div><div style="position:absolute;left:24px;top:414px;font-size:14px;font-weight:800;color:#1E2A4A">Ngày sinh <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:438px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #1E2A4A;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="color:#B7AE9F;font-weight:600">Ngày / tháng / năm</span><span style="margin-left:auto;line-height:0"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2" stroke-linecap="round"><rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/></svg></span></div></div><div style="position:absolute;left:24px;top:500px;font-size:13px;font-weight:700;color:#6A7390">Ngày sinh và giới tính không hiển thị công khai.</div><div style="position:absolute;left:24px;top:526px;font-size:14px;font-weight:800;color:#1E2A4A">Giới tính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:550px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Nam</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#1E2A4A;color:#FFFFFF">Nữ</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Khác</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Không nói</div></div><div style="position:absolute;left:24px;top:624px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố chính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:648px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#1E2A4A;color:#FFFFFF">Hà Nội</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">TP.HCM</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Đà Nẵng</div></div><div class="btn-p" style="position:absolute;left:24px;top:730px;width:327px;height:52px">Tiếp tục</div><div class="hi"></div><div style="position:absolute;inset:0;background:rgba(30,42,74,.5)"></div><div style="position:absolute;left:0;right:0;bottom:0;height:392px;background:#FFFFFF;border-radius:28px 28px 0 0;padding:12px 24px 0;box-sizing:border-box"><div style="width:40px;height:5px;border-radius:3px;background:#E3D8C6;margin:0 auto 16px"></div><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:14px"><span style="font-size:16px;font-weight:800;color:#6A7390">Hủy</span><span style="font-size:18px;font-weight:900;color:#1E2A4A">Chọn ngày sinh</span><span style="font-size:16px;font-weight:900;color:#E0402F">Xong</span></div><div style="position:relative;display:flex;gap:8px"><div style="position:absolute;left:0;right:0;top:80px;height:40px;border-radius:12px;background:#F4EADB"></div><div style="position:relative;display:flex;gap:8px;width:100%"><div style="flex:1;text-align:center"><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">10</div><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">11</div><div style="height:40px;line-height:40px;font-size:21px;font-weight:900;color:#1E2A4A">12</div><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">13</div><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">14</div></div><div style="flex:1;text-align:center"><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">Tháng 6</div><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">Tháng 7</div><div style="height:40px;line-height:40px;font-size:21px;font-weight:900;color:#1E2A4A">Tháng 8</div><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">Tháng 9</div><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">Tháng 10</div></div><div style="flex:1;text-align:center"><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">2003</div><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">2004</div><div style="height:40px;line-height:40px;font-size:21px;font-weight:900;color:#1E2A4A">2005</div><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">2006</div><div style="height:40px;line-height:40px;font-size:17px;font-weight:600;color:#B7AE9F">2007</div></div></div></div><div style="margin-top:22px;font-size:13.5px;font-weight:700;color:#6A7390;text-align:center">Ngày sinh không hiển thị công khai.</div></div><span class="pin" style="left:8px;top:424px">13</span></div>
```

### 5.3 Trạng thái: Lỗi khi bấm Tiếp tục (`profile-err`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:60px;width:327px;display:flex;gap:6px"><i style="flex:1;height:6px;border-radius:3px;background:#FF5A47"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i></div><div style="position:absolute;left:24px;top:76px;font-size:13px;font-weight:800;color:#6A7390">Bước 1 trên 2</div><div style="position:absolute;left:24px;right:24px;top:104px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Tạo hồ sơ của bạn</div><div style="position:absolute;left:24px;right:24px;top:144px;font-size:15.5px;font-weight:600;color:#6A7390">Bạn bè sẽ thấy tên và ảnh này trong nhóm.</div><div style="position:absolute;left:143px;top:178px"><div style="width:88px;height:88px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="38" height="38" viewBox="0 0 24 24" fill="none" stroke="#C9BDA9" stroke-width="1.8" stroke-linecap="round"><circle cx="12" cy="9" r="4"/><path d="M4.5 20c1.2-3.6 4-5.5 7.5-5.5s6.3 1.9 7.5 5.5"/></svg></div><div style="position:absolute;right:-4px;bottom:0;width:30px;height:30px;border-radius:50%;background:#1E2A4A;box-shadow:0 0 0 3px #FFF8EE;display:grid;place-items:center"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"><path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/></svg></div></div><div style="position:absolute;left:0;right:0;top:274px;text-align:center;font-size:14px;font-weight:900;color:#E0402F">Thêm ảnh (không bắt buộc)</div><div style="position:absolute;left:24px;top:306px;font-size:14px;font-weight:800;color:#1E2A4A">Tên hiển thị <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:330px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span>A</span></div></div><div style="position:absolute;left:24px;right:24px;top:392px;font-size:13.5px;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Tên cần từ 2 đến 30 ký tự.</div><div style="position:absolute;left:24px;top:414px;font-size:14px;font-weight:800;color:#1E2A4A">Ngày sinh <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:438px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="color:#B7AE9F;font-weight:600">Ngày / tháng / năm</span><span style="margin-left:auto;line-height:0"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2" stroke-linecap="round"><rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:500px;font-size:13.5px;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Bạn chọn ngày sinh nhé.</div><div style="position:absolute;left:24px;top:526px;font-size:14px;font-weight:800;color:#1E2A4A">Giới tính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:550px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #FF5A47">Nam</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #FF5A47">Nữ</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #FF5A47">Khác</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #FF5A47">Không nói</div></div><div style="position:absolute;left:24px;right:24px;top:600px;font-size:13.5px;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Bạn chọn giới tính nhé.</div><div style="position:absolute;left:24px;top:624px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố chính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:648px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #FF5A47">Hà Nội</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #FF5A47">TP.HCM</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #FF5A47">Đà Nẵng</div></div><div style="position:absolute;left:24px;right:24px;top:698px;font-size:13.5px;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Bạn chọn thành phố chính nhé.</div><div class="btn-p" style="position:absolute;left:24px;top:730px;width:327px;height:52px">Tiếp tục</div><div class="hi"></div><span class="pin" style="left:340px;top:390px">11</span></div>
```

### 5.4 Trạng thái: MSG-05-13 Chưa đủ 16 tuổi (`profile-age`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:60px;width:327px;display:flex;gap:6px"><i style="flex:1;height:6px;border-radius:3px;background:#FF5A47"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i></div><div style="position:absolute;left:24px;top:76px;font-size:13px;font-weight:800;color:#6A7390">Bước 1 trên 2</div><div style="position:absolute;left:24px;right:24px;top:104px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Tạo hồ sơ của bạn</div><div style="position:absolute;left:24px;right:24px;top:144px;font-size:15.5px;font-weight:600;color:#6A7390">Bạn bè sẽ thấy tên và ảnh này trong nhóm.</div><div style="position:absolute;left:143px;top:178px"><div style="width:88px;height:88px;border-radius:50%;background:#FF5A47;display:grid;place-items:center;color:#fff;font-size:30px;font-weight:900">MA</div><div style="position:absolute;right:-4px;bottom:0;width:30px;height:30px;border-radius:50%;background:#1E2A4A;box-shadow:0 0 0 3px #FFF8EE;display:grid;place-items:center"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"><path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/></svg></div></div><div style="position:absolute;left:0;right:0;top:274px;text-align:center;font-size:14px;font-weight:900;color:#E0402F">Đổi ảnh</div><div style="position:absolute;left:24px;top:306px;font-size:14px;font-weight:800;color:#1E2A4A">Tên hiển thị <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:330px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span>Minh Anh</span></div></div><div style="position:absolute;right:24px;top:392px;font-size:13px;font-weight:700;color:#6A7390">8/30</div><div style="position:absolute;left:24px;top:414px;font-size:14px;font-weight:800;color:#1E2A4A">Ngày sinh <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:438px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span>12/03/2012</span><span style="margin-left:auto;line-height:0"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2" stroke-linecap="round"><rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:500px;font-size:13.5px;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Ứng dụng dành cho người từ đủ 16 tuổi.</div><div style="position:absolute;left:24px;top:526px;font-size:14px;font-weight:800;color:#1E2A4A">Giới tính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:550px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Nam</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#1E2A4A;color:#FFFFFF">Nữ</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Khác</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Không nói</div></div><div style="position:absolute;left:24px;top:624px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố chính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:648px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#1E2A4A;color:#FFFFFF">Hà Nội</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">TP.HCM</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Đà Nẵng</div></div><div class="btn-p" style="position:absolute;left:24px;top:730px;width:327px;height:52px">Tiếp tục</div><div class="hi"></div><div style="position:absolute;inset:0;background:rgba(31,42,68,.55)"></div><div class="dlg"><div class="dlg-ic"><svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="#E0402F" stroke-width="2.2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 7.5v5.5M12 16.5h.01"/></svg></div><div class="dlg-t">Ứng dụng dành cho người từ 16 tuổi</div><div class="dlg-b">GoTogether có thu thập vị trí và ảnh nên chỉ dành cho người từ đủ 16 tuổi trở lên. Nếu bạn nhập nhầm ngày sinh, bạn sửa lại nhé.</div><div class="dlg-acts"><div class="btn-s" style="flex:1;font-size:14.5px;padding:0 6px">Sửa ngày sinh</div><div class="btn-p" style="flex:1;font-size:14.5px;padding:0 6px">Đúng ngày này</div></div></div></div>
```

### 5.5 Trạng thái: Chọn ảnh đại diện (tự cắt vuông, không có bước cắt ảnh) (`profile-photo`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;top:60px;width:327px;display:flex;gap:6px"><i style="flex:1;height:6px;border-radius:3px;background:#FF5A47"></i><i style="flex:1;height:6px;border-radius:3px;background:#EBDCC8"></i></div><div style="position:absolute;left:24px;top:76px;font-size:13px;font-weight:800;color:#6A7390">Bước 1 trên 2</div><div style="position:absolute;left:24px;right:24px;top:104px;font-size:28px;font-weight:900;color:#1E2A4A;letter-spacing:-.01em">Tạo hồ sơ của bạn</div><div style="position:absolute;left:24px;right:24px;top:144px;font-size:15.5px;font-weight:600;color:#6A7390">Bạn bè sẽ thấy tên và ảnh này trong nhóm.</div><div style="position:absolute;left:143px;top:178px"><div style="width:88px;height:88px;border-radius:50%;background:#FF5A47;display:grid;place-items:center;color:#fff;font-size:30px;font-weight:900">MA</div><div style="position:absolute;right:-4px;bottom:0;width:30px;height:30px;border-radius:50%;background:#1E2A4A;box-shadow:0 0 0 3px #FFF8EE;display:grid;place-items:center"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"><path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/></svg></div></div><div style="position:absolute;left:0;right:0;top:274px;text-align:center;font-size:14px;font-weight:900;color:#E0402F">Đổi ảnh</div><div style="position:absolute;left:24px;top:306px;font-size:14px;font-weight:800;color:#1E2A4A">Tên hiển thị <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:330px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span>Minh Anh</span></div></div><div style="position:absolute;right:24px;top:392px;font-size:13px;font-weight:700;color:#6A7390">8/30</div><div style="position:absolute;left:24px;top:414px;font-size:14px;font-weight:800;color:#1E2A4A">Ngày sinh <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:438px;width:327px"><div style="height:56px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="color:#B7AE9F;font-weight:600">Ngày / tháng / năm</span><span style="margin-left:auto;line-height:0"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2" stroke-linecap="round"><rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/></svg></span></div></div><div style="position:absolute;left:24px;top:500px;font-size:13px;font-weight:700;color:#6A7390">Ngày sinh và giới tính không hiển thị công khai.</div><div style="position:absolute;left:24px;top:526px;font-size:14px;font-weight:800;color:#1E2A4A">Giới tính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:550px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Nam</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#1E2A4A;color:#FFFFFF">Nữ</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Khác</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Không nói</div></div><div style="position:absolute;left:24px;top:624px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố chính <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:648px;width:327px;display:flex;gap:7px"><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Hà Nội</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">TP.HCM</div><div style="flex:1;height:44px;border-radius:13px;display:grid;place-items:center;font-size:14.5px;font-weight:800;white-space:nowrap;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 2px #F0E4D2">Đà Nẵng</div></div><div class="btn-p" style="position:absolute;left:24px;top:730px;width:327px;height:52px">Tiếp tục</div><div class="hi"></div><div style="position:absolute;inset:0;background:rgba(30,42,74,.5)"></div><div style="position:absolute;left:0;right:0;bottom:0;height:330px;background:#FFFFFF;border-radius:28px 28px 0 0;padding:12px 24px 0;box-sizing:border-box"><div style="width:40px;height:5px;border-radius:3px;background:#E3D8C6;margin:0 auto 16px"></div><div style="font-size:18px;font-weight:900;color:#1E2A4A;text-align:center;margin-bottom:12px">Ảnh đại diện</div><div style="height:54px;border-bottom:1.5px solid #F0E4D2;display:flex;align-items:center;font-size:17px;font-weight:800;color:#1E2A4A">Chụp ảnh</div><div style="height:54px;border-bottom:1.5px solid #F0E4D2;display:flex;align-items:center;font-size:17px;font-weight:800;color:#1E2A4A">Chọn từ thư viện</div><div style="height:54px;border-bottom:1.5px solid #F0E4D2;display:flex;align-items:center;font-size:17px;font-weight:800;color:#E0402F">Xóa ảnh</div><div style="height:54px;margin-top:14px;border-radius:16px;background:#F4EADB;display:grid;place-items:center;font-size:17px;font-weight:900;color:#1E2A4A">Hủy</div></div><span class="pin" style="left:8px;top:488px">14</span></div>
```

## 6. Mô tả thành phần

> APP-05 có 5 thông tin người dùng nhập: ảnh đại diện (không bắt buộc), tên hiển thị, ngày sinh, giới tính, thành phố chính (bắt buộc).

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Thanh tiến độ | Thanh 2 đoạn + text | Có | Không | “Bước 1 trên 2” | Cho biết vị trí trong luồng làm quen. |
| 2 | Tiêu đề | Text | Có | Không | “Tạo hồ sơ của bạn” |  |
| 3 | Mô tả | Text | Có | Không | “Bạn bè sẽ thấy tên và ảnh này trong nhóm.” |  |
| 4 | Ảnh đại diện | Ảnh | Có | Có | Hình người mặc định; ảnh Google nếu đăng nhập Google | Hình tròn, kèm biểu tượng máy ảnh. Bấm vào để mở bảng chọn ảnh (mục 14). Chọn xong ảnh tự cắt vuông ở giữa, không có màn hình cắt ảnh. |
| 5 | Nút chữ thêm ảnh | Nút chữ | Có | Không | “Thêm ảnh (không bắt buộc)”; “Đổi ảnh” khi đã có ảnh | Giống bấm vào ảnh đại diện. |
| 6 | Tên hiển thị | Ô nhập (input) | Có | Có | Trống; gợi ý mờ “Ví dụ: Minh Anh”; tên Google nếu đăng nhập Google | Bắt buộc. Tối đa 30 ký tự (không cho gõ quá). Bàn phím chữ, tự viết hoa chữ cái đầu mỗi từ. Bộ đếm “x/30” bên dưới. |
| 7 | Ngày sinh | Ô chọn ngày | Có | Có | Trống; gợi ý mờ “Ngày / tháng / năm” | Bắt buộc. Không gõ tay; bấm vào để mở bảng chọn ngày (mục 13). Hiển thị dạng dd/mm/yyyy. |
| 8 | Ghi chú riêng tư | Text | Có | Không | “Ngày sinh và giới tính không hiển thị công khai.” | Thay bằng dòng báo lỗi khi ô ngày sinh có lỗi. |
| 9 | Giới tính | Nhóm lựa chọn (chọn 1) | Có | Có | Chưa chọn | Bắt buộc. 4 nút: “Nam”, “Nữ”, “Khác”, “Không nói”; chọn nút này thì bỏ chọn nút khác. |
| 10 | Thành phố chính | Nhóm lựa chọn (chọn 1) | Có | Có | Chưa chọn | Bắt buộc. Mỗi thành phố là một nút; chọn nút này thì bỏ chọn nút khác. Danh sách lấy từ ADM-18. |
| 11 | Dòng báo lỗi | Text | Không | Không | Ẩn | Hiện dưới ô có lỗi khi bấm “Tiếp tục” (MSG-05-01 tới MSG-05-07, MSG-05-12). Ô lỗi đổi viền sang màu báo lỗi. |
| 12 | Nút “Tiếp tục” | Nút chính | Có | Không | “Tiếp tục” | Luôn bấm được (trừ lúc đang lưu). Lúc đang lưu hiện vòng xoay, khóa bấm lặp. |
| 13 | Bảng chọn ngày sinh | Bảng trượt từ dưới lên | Không | Có | Lần đầu mở: 01/01 của năm hiện tại trừ 18 | 3 cột cuộn: ngày, tháng, năm; dòng đang chọn nằm giữa, có nền nổi bật. Chọn bằng cách vuốt, con lăn chuột hoặc bấm thẳng vào số. Số ngày tự đổi theo tháng, năm (tháng 2 năm nhuận có 29 ngày). Nút “Hủy” (đóng, không đổi) và “Xong” (điền vào ô). Không cho chọn ngày trong tương lai; năm từ hiện tại lùi 100 năm. |
| 14 | Bảng chọn ảnh | Bảng trượt từ dưới lên | Không | Không | Ẩn | Các lựa chọn: “Chụp ảnh”, “Chọn từ thư viện”, “Xóa ảnh” (chỉ khi đã có ảnh), “Hủy”. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm ảnh đại diện hoặc “Thêm ảnh / Đổi ảnh” | Bất kỳ | Mở bảng chọn ảnh (mục 14). |
| AC-02 | Chọn “Chụp ảnh” / “Chọn từ thư viện” | Bảng chọn ảnh đang mở | Mở camera (xin quyền nếu cần) hoặc trình chọn ảnh của hệ điều hành (không cần quyền), rồi tải thẳng ảnh lên; app tự cắt vuông ở giữa, không có bước chỉnh ảnh. |
| AC-03 | Chọn “Xóa ảnh” | Đã có ảnh | Về ảnh mặc định. |
| AC-04 | Gõ tên hiển thị | Bất kỳ | Cập nhật bộ đếm; không cho gõ quá 30 ký tự; ẩn lỗi của ô tên. |
| AC-05 | Bấm ô Ngày sinh | Bất kỳ | Ẩn bàn phím, mở bảng chọn ngày (mục 13). |
| AC-06 | Bấm “Xong” / “Hủy” trên bảng chọn ngày | Bảng đang mở | “Xong”: điền ngày đã chọn, ẩn lỗi của ô. “Hủy” hoặc bấm ra ngoài: đóng, giữ giá trị cũ. |
| AC-07 | Bấm một thành phố hoặc một lựa chọn giới tính | Bất kỳ | Chọn mục đó, bỏ chọn mục khác trong cùng nhóm, ẩn lỗi của nhóm. |
| AC-08 | Bấm “Tiếp tục” | Không đang lưu | Kiểm tra V-01 tới V-10; hợp lệ thì lưu hồ sơ và chuyển APP-06; không hợp lệ thì hiện lỗi (E1, MSG-05-01 tới MSG-05-07, MSG-05-12); dưới 16 tuổi thì popup MSG-05-13 (E7). |
| AC-09 | Bấm nút Back (Android) | Không có bảng nào đang mở | Thoát app (BR-09). Có bảng đang mở thì đóng bảng. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Tên không trống | Còn ký tự sau khi bỏ khoảng trắng. | MSG-05-01 |
| V-02 | Độ dài tên | 2 đến 30 ký tự. | MSG-05-02 |
| V-03 | Ký tự trong tên | Chỉ gồm chữ, số, khoảng trắng và . _ - | MSG-05-03 |
| V-04 | (Phát triển sau) Từ cấm (máy chủ) | Tên không chứa từ trong danh sách cấm. | MSG-05-04 |
| V-05 | Ngày sinh đã chọn | Có giá trị. | MSG-05-05 |
| V-06 | Ngày sinh hợp lệ | Ngày có thật, không ở tương lai, tuổi không quá 100. | MSG-05-06 |
| V-07 | Thành phố đã chọn | Đã chọn 1 thành phố. | MSG-05-07 |
| V-08 | Ảnh hợp lệ | Đúng định dạng, không quá 10 MB. | MSG-05-08 |
| V-09 | Giới tính đã chọn | Đã chọn 1 trong 4 lựa chọn. | MSG-05-12 |
| V-10 | Độ tuổi (trên máy) | Từ đủ 16 tuổi trở lên tính theo ngày sinh đã nhập. | MSG-05-13 |
| V-11 | Độ tuổi (máy chủ) | Máy chủ tính lại, từ đủ 16 tuổi (BR-11). | MSG-05-13 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-05-01 | Lỗi | Dòng báo lỗi dưới ô |  | Bạn nhập tên hiển thị nhé. |  |
| MSG-05-02 | Lỗi | Dòng báo lỗi dưới ô |  | Tên cần từ 2 đến 30 ký tự. |  |
| MSG-05-03 | Lỗi | Dòng báo lỗi dưới ô |  | Tên chỉ gồm chữ, số, khoảng trắng và các dấu . _ - |  |
| MSG-05-04 | Lỗi (phát triển sau) | Dòng báo lỗi dưới ô |  | Tên này chưa phù hợp. Bạn chọn tên khác nhé. |  |
| MSG-05-05 | Lỗi | Dòng báo lỗi dưới ô |  | Bạn chọn ngày sinh nhé. |  |
| MSG-05-06 | Lỗi | Dòng báo lỗi dưới ô |  | Ngày sinh chưa hợp lệ. |  |
| MSG-05-07 | Lỗi | Dòng báo lỗi dưới nhóm thành phố |  | Bạn chọn thành phố chính nhé. |  |
| MSG-05-08 | Lỗi | Toast, tự ẩn sau 3 giây |  | Ảnh cần là JPG, PNG hoặc HEIC và không quá 10 MB. |  |
| MSG-05-09 | Lỗi | Popup | Chưa có quyền truy cập ảnh | Bạn mở Cài đặt để cho GoTogether dùng camera nhé. | Để sau, Mở Cài đặt |
| MSG-05-10 | Lỗi | Banner đầu màn hình — dùng MSG-47-01 của APP-47 (không khóa app) | Mất kết nối mạng | Bạn kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại nhé. | Thử lại |
| MSG-05-11 | Thông báo | Toast, tự ẩn sau 3 giây |  | Chưa tải được ảnh lên. Bạn thêm ảnh sau trong phần Hồ sơ nhé. |  |
| MSG-05-12 | Lỗi | Dòng báo lỗi dưới nhóm giới tính |  | Bạn chọn giới tính nhé. |  |
| MSG-05-13 | Lỗi | Popup | Ứng dụng dành cho người từ 16 tuổi | GoTogether có thu thập vị trí và ảnh nên chỉ dành cho người từ đủ 16 tuổi trở lên. Nếu bạn nhập nhầm ngày sinh, bạn sửa lại nhé. | Sửa ngày sinh |
| MSG-05-14 | Thông báo (phát triển sau) | Popup trên APP-03 | Chưa thể dùng GoTogether | Tài khoản chưa đủ điều kiện độ tuổi nên đã được xóa cùng dữ liệu đã thu thập. Hẹn gặp lại bạn khi đủ 16 tuổi nhé. | Đã hiểu |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Đăng nhập tên đăng nhập / email, mở APP-05 | Xem màn hình | Thanh “Bước 1 trên 2”, tiêu đề “Tạo hồ sơ của bạn”, các ô tên, ngày sinh, giới tính, thành phố đều trống và chưa chọn (BR-06, STT 1 đến 10) |
| AT-02 | Đăng nhập bằng Google | Mở APP-05 | Tên và ảnh lấy từ Google được điền sẵn, sửa hoặc xóa được; tên Google dài hơn 30 ký tự thì cắt còn 30 (A2, BR-06) |
| AT-03 | Chưa nhập gì | Bấm “Tiếp tục” | Hiện lỗi cùng lúc dưới tên (MSG-05-01), ngày sinh (MSG-05-05), giới tính (MSG-05-12), thành phố (MSG-05-07), cuộn tới ô lỗi đầu tiên, không gửi máy chủ (E1) |
| AT-04 | Đang có lỗi ở một ô | Sửa ô đó | Lỗi của ô đó tự ẩn (E1 bước 2, AC-04, AC-06, AC-07) |
| AT-05 | Nhập tên | Tên 1 ký tự; tên có ký tự lạ như @; tên 31 ký tự trở lên | 1 ký tự: MSG-05-02; ký tự lạ: MSG-05-03; không gõ quá 30 ký tự được, bộ đếm “x/30” cập nhật khi gõ (BR-02, V-02, V-03, AC-04) |
| AT-06 | Tên có khoảng trắng đầu, cuối và nhiều khoảng trắng liền nhau | Bấm “Tiếp tục” | Khoảng trắng đầu, cuối bị bỏ, nhiều khoảng trắng gộp một; hai người trùng tên vẫn lưu được (BR-02) |
| AT-07 | Mở bảng chọn ngày sinh lần đầu | Xem bảng | Mặc định 01/01 của năm hiện tại trừ 18; năm chọn được từ hiện tại lùi 100 năm; tháng 2 năm nhuận có 29 ngày; không chọn được ngày tương lai (STT 13) |
| AT-08 | Bảng chọn ngày đang mở | Bấm “Xong”, hoặc bấm “Hủy” | “Xong” điền ngày dạng dd/mm/yyyy và ẩn lỗi của ô; “Hủy” giữ giá trị cũ (AC-05, AC-06) |
| AT-09 | Ngày sinh cho thấy chưa đủ 16 tuổi | Bấm “Tiếp tục” | Hiện popup MSG-05-13 chỉ có nút “Sửa ngày sinh”, không gửi hồ sơ; bấm “Sửa ngày sinh” đóng popup, ô ngày sinh có viền lỗi (E7, V-10) |
| AT-10 | Ngày sinh vừa đủ 16 tuổi hôm nay | Bấm “Tiếp tục” | Không bị chặn tuổi (BR-03, V-10) |
| AT-11 | Ứng dụng bị can thiệp để bỏ qua kiểm tra tuổi, ngày sinh chưa đủ 16 tuổi | Gửi hồ sơ lên máy chủ | Máy chủ trả MSG-05-13 và không lưu hồ sơ (E8, BR-11, V-11) |
| AT-12 | Chọn giới tính hoặc thành phố | Bấm một nút rồi bấm nút khác trong cùng nhóm | Chỉ một nút được chọn trong mỗi nhóm; giới tính có 4 lựa chọn “Nam”, “Nữ”, “Khác”, “Không nói” (BR-10, AC-07) |
| AT-13 | Chưa có ảnh | Bấm ảnh đại diện | Hiện bảng “Chụp ảnh”, “Chọn từ thư viện”, “Hủy”, không có “Xóa ảnh” (A1, STT 14) |
| AT-14 | Đã có ảnh | Chọn “Xóa ảnh” | Về ảnh mặc định là chữ cái đầu của tên trên nền màu (A1 bước 4, AC-03) |
| AT-15 | Chọn ảnh sai định dạng hoặc quá 10 MB | Chọn ảnh | Toast MSG-05-08, giữ ảnh cũ (E3, BR-05, V-08) |
| AT-16 | Đã từ chối quyền camera | Chọn “Chụp ảnh” | Popup MSG-05-09 có “Để sau” và “Mở Cài đặt” (E4) |
| AT-17 | Hồ sơ hợp lệ, tải ảnh lên thất bại | Bấm “Tiếp tục” | Hồ sơ vẫn lưu không kèm ảnh, hiện toast MSG-05-11, chuyển sang APP-06 (E5) |
| AT-18 | Hồ sơ hợp lệ | Bấm “Tiếp tục” | Nút hiện vòng xoay và khóa bấm lặp; lưu xong chuyển sang APP-06 (BR-07, AC-08) |
| AT-19 | Mất mạng | Bấm “Tiếp tục” | Banner MSG-05-10 (dùng MSG-47-01), không khóa app, giữ nguyên thông tin đã nhập (E6) |
| AT-20 | Chưa bấm “Tiếp tục” | Thoát app rồi mở lại | Hồ sơ chưa lưu, APP-07 đưa lại tới APP-05 với ô trống (trừ phần điền sẵn từ Google) (A3) |
| AT-21 | Đang ở APP-05, không có bảng nào mở | Bấm Back (Android) | Thoát app, không quay về APP-03, APP-04; có bảng đang mở thì đóng bảng (BR-09, AC-09) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Nhận từ APP-03 (Google / Apple) | Tên, ảnh đại diện của tài khoản Google; tên của tài khoản Apple (nếu người dùng chia sẻ). |
| Máy chủ (hồ sơ) | Tên hiển thị, ngày sinh, giới tính, thành phố chính, đường dẫn ảnh đại diện, trạng thái hồ sơ (hoàn tất / chưa). |
| Máy chủ (cấu hình) | Danh sách thành phố đang hoạt động (ADM-18), danh sách từ cấm trong tên (ADM-22). |

## 11. Yêu cầu phi chức năng riêng

- Tải ảnh đại diện lên chạy song song với việc lưu hồ sơ, không chặn người dùng quá 5 giây.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| profile_view | Mở APP-05 | Cách đăng ký (email_password / google / apple) |
| profile_submit | Bấm “Tiếp tục” | Kết quả (thành công / lỗi), các ô lỗi, có ảnh hay không |
| profile_photo | Thêm ảnh | Nguồn (camera / thư viện / google) |

## 13. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Ai soạn và cập nhật danh sách từ cấm trong tên?

## 14. Màn hình liên quan

- APP-52 – Đăng ký – Bước 2: Tạo tên đăng nhập và mật khẩu (file `APP-52.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-06 – Xin quyền truy cập (file `APP-06.md`)
- APP-41 – Chỉnh sửa hồ sơ (file `APP-41.md`)
- ADM-18 – Danh mục (file `ADM-18.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)

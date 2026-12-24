# ADM-01 – Đăng nhập

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 01/12/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Tổng quan
- **Màn hình làm gì:** Cho team vận hành vào trang quản trị.
- **Thành phần chính:** Email, mật khẩu, nút Đăng nhập.
- **Ghi chú từ danh sách màn hình:** Chỉ tài khoản quản trị được tạo trong ADM-23.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 01/12/2026; bổ sung 04/12/2026 (MSG-A01-08 tới MSG-A01-17, xác thực 2 bước chuyển sang phát triển sau – docs/ba-notes.md); chốt 10/12/2026: thời hạn phiên 8 giờ / 30 phút cấu hình ở máy chủ, không chỉnh ở ADM-22

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, V-01, V-02, V-03, V-04.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-01 |
| Tên màn hình | Đăng nhập quản trị |
| Phân hệ | Web admin – Tổng quan |
| Nền tảng | Web Desktop / Responsive (dùng được trên trình duyệt điện thoại, rộng từ 360 px) |
| Vai trò được phép truy cập | Mọi tài khoản do ADM-23 tạo (Quản trị, Nội dung, Kiểm duyệt, Tài trợ, Nhân viên quán, Nhân viên soát vé) |
| Màn hình trước | Mở địa chỉ admin.gotogether.vn; hết phiên; đăng xuất |
| Màn hình tiếp theo | ADM-02 Dashboard (Quản trị); màn hình mặc định theo vai trò (BR-06) |
| Màn hình liên quan | ADM-23 Tài khoản quản trị, ADM-22 Tham số hệ thống |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-01 cho team vận hành và đối tác đăng nhập Web admin bằng Email và Mật khẩu quản trị. Không có tự đăng ký: chỉ tài khoản do Quản trị tạo ở ADM-23 mới đăng nhập được. Tài khoản quản trị tách hoàn toàn với tài khoản người chơi trên app.

**Điều kiện trước**

- Tài khoản đã được tạo và kích hoạt (đặt mật khẩu từ email mời) ở ADM-23.

**Sự kiện kích hoạt**

- Mở trang Web admin khi chưa có phiên.

**Kết quả sau khi hoàn thành**

- Đăng nhập thành công: có phiên quản trị, người dùng ở màn hình mặc định theo vai trò.

## 3. Luồng xử lý

### Luồng chính

1. Hiển thị ô Email, ô Mật khẩu (có ẩn / hiện), nút “Đăng nhập”, liên kết “Quên mật khẩu?”.
2. Người dùng nhập email (mọi định dạng email hợp lệ, QĐ-43) và mật khẩu, bấm “Đăng nhập”.
3. Máy chủ kiểm tra tài khoản tồn tại, chưa bị khóa, chưa bị khóa tạm, mật khẩu đúng (V-01 tới V-04).
4. Vai trò Quản trị, Nội dung, Kiểm duyệt, Tài trợ: nhập mã xác thực 2 bước 6 số từ ứng dụng xác thực (BR-04). **(Phát triển sau – quyết định ngày 04/12/2026: MVP chưa bật xác thực 2 bước, đúng mật khẩu thì vào thẳng bước 5.)**
5. Đăng nhập thành công, chuyển tới màn hình mặc định theo vai trò (BR-06), ghi nhật ký đăng nhập.

### Luồng thay thế – A1. Quên mật khẩu

1. Bấm “Quên mật khẩu?”, nhập email: hệ thống luôn báo MSG-A01-04 (không lộ email có tồn tại hay không); nếu email là tài khoản quản trị đang hoạt động thì gửi link đặt lại mật khẩu, hạn 30 phút, dùng 1 lần.

### Luồng thay thế – A3. Đổi mật khẩu của tôi

1. Đã đăng nhập: menu tài khoản (góc trên phải) → “Đổi mật khẩu”: nhập mật khẩu hiện tại, mật khẩu mới (BR-02, khác mật khẩu cũ), xác nhận. Thành công thì các phiên khác của tài khoản bị đăng xuất, gửi email thông báo bảo mật, ghi nhật ký (ADM-25).

### Luồng thay thế – A2. Lần đăng nhập đầu

1. Tài khoản vừa tạo đặt mật khẩu từ email mời (hạn 24 giờ) và cài xác thực 2 bước (với vai trò bắt buộc) trước khi vào trang. Trang đặt mật khẩu dùng chung với link quên mật khẩu (A1). Phần cài xác thực 2 bước: phát triển sau (quyết định ngày 04/12/2026).

### Luồng thay thế – A4. Xem hồ sơ

1. Đã đăng nhập: menu tài khoản (góc trên phải) → “Hồ sơ”: xem họ tên, email, vai trò (chỉ xem).

### Luồng thay thế – A5. Đổi giao diện

1. Đã đăng nhập: menu tài khoản (góc trên phải) → “Giao diện”: chọn 1 trong 6 bộ, chia 2 nhóm: “Nền sáng” (Cam nắng – mặc định, Soda chanh, Matcha dâu) và “Nền tối” (Đêm neon, Tím neon, Hoàng hôn). Bấm là đổi ngay, bấm “Xong” để đóng.
2. Lựa chọn lưu trên trình duyệt đang dùng, không lưu theo tài khoản; đăng xuất vẫn giữ. Trang công khai (xóa tài khoản, điều khoản) luôn dùng bộ của app.

### Luồng ngoại lệ – E1. Sai thông tin

1. Email không tồn tại hoặc sai mật khẩu: MSG-A01-01, không nói rõ sai ô nào.

### Luồng ngoại lệ – E2. Khóa tạm

1. Sai 5 lần liên tiếp: khóa đăng nhập 15 phút (MSG-A01-02), gửi email cảnh báo tới tài khoản.

### Luồng ngoại lệ – E3. Tài khoản bị khóa

1. Tài khoản bị Quản trị khóa ở ADM-23: MSG-A01-03.

### Luồng ngoại lệ – E4. Mất mạng / máy chủ lỗi

1. MSG-A01-05 / MSG-A01-06, giữ nội dung đã nhập.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Không có đăng ký tự do. Chỉ tài khoản tạo ở ADM-23 đăng nhập được; tài khoản người chơi (APP) không đăng nhập Web admin được. |
| BR-02 | Ô trống: MSG-A01-08 (Email), MSG-A01-09 (mật khẩu); email sai định dạng: MSG-A01-10; mật khẩu mới sai quy tắc: MSG-A01-14; trùng mật khẩu hiện tại: MSG-A01-13; nhập lại không khớp: MSG-A01-15. Email nhận mọi định dạng hợp lệ (QĐ-43), không phân biệt hoa thường. Mật khẩu quản trị dùng cùng quy tắc với mật khẩu app (BR-04 của APP-52): 8–20 ký tự, có ít nhất 1 chữ hoa, 1 chữ thường, 1 chữ số và 1 ký tự đặc biệt (ký tự không phải chữ cái, chữ số, ví dụ ! @ # $ % & *; chữ có dấu tính là chữ cái), không chứa dấu cách, phân biệt hoa thường (QĐ-70). Mọi ô nhập mật khẩu quản trị (đăng nhập, đặt mật khẩu qua link mời, quên mật khẩu, đổi mật khẩu) nhận tối đa 20 ký tự. |
| BR-03 | Khóa tạm: sai mật khẩu 5 lần liên tiếp thì khóa 15 phút (cùng tham số với app ở ADM-22); hết 15 phút hoặc đặt lại mật khẩu thì mở khóa. Sai mật khẩu và sai mã 2 bước (khi bật) dùng chung bộ đếm; nhập đúng mật khẩu thì bộ đếm về 0. Thứ tự kiểm tra: khóa tạm (V-02) → mật khẩu (V-01) → tài khoản bị khóa ở ADM-23 (V-03, chỉ báo khi mật khẩu đúng để không lộ email nào có tài khoản). |
| BR-04 | **(Phát triển sau – quyết định ngày 04/12/2026; MVP tắt bằng cấu hình `app.admin-auth.two-factor-enabled`.)** Xác thực 2 bước bắt buộc với Quản trị, Nội dung, Kiểm duyệt, Tài trợ; hai vai trò Nhân viên quán, Nhân viên soát vé dùng tại quầy nên không bắt buộc (BR-02 của ADM-23). |
| BR-05 | Phiên quản trị hết hạn sau 8 giờ hoặc 30 phút không thao tác; hết phiên thì về ADM-01, giữ trang đang mở để quay lại sau khi đăng nhập. Access token chỉ sống ngắn (15 phút); trong lúc phiên còn hiệu lực, Web admin tự đổi token mới bằng refresh token (giữ trong cookie HttpOnly), người dùng không bị đăng xuất giữa chừng và không phải đăng nhập lại. Refresh token không kéo dài phiên: quá 8 giờ, quá 30 phút không thao tác, đăng xuất, đổi mật khẩu hoặc tài khoản bị khóa thì không đổi được nữa. |
| BR-06 | Màn hình mặc định: Quản trị → ADM-02; Nội dung → ADM-03; Kiểm duyệt → ADM-15; Tài trợ → ADM-08; Nhân viên quán → trang Quét voucher (ADM-09); Nhân viên soát vé → ADM-14 (phát triển sau, QĐ-65). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-01 – Đăng nhập](images/ADM-01.jpg)

_Đăng nhập_

### 5.1 Trạng thái: Đăng nhập (`a01-login`)

```html
<div class="aw" style="display:grid;place-items:center;background:linear-gradient(135deg,#FFF8EE,#FFE9E5)"><div class="card" style="width:400px;padding:28px;display:flex;flex-direction:column;gap:14px"><div style="display:flex;align-items:center;gap:10px;font:900 20px Nunito,sans-serif"><b style="width:34px;height:34px;border-radius:9px;background:#FF5A47;color:#fff;display:grid;place-items:center;transform:rotate(-6deg)">G</b>GoTogether Admin</div><div class="mu">Đăng nhập bằng tài khoản quản trị được cấp.</div><div class="fd"><label>Email</label><span class="inp">linh.tran@gotogether.vn</span></div><div class="fd"><label>Mật khẩu</label><span class="inp">••••••••••<span style='margin-left:auto;color:#6A7390'>Hiện</span></span></div><span class="bt p" style="justify-content:center;height:44px">Đăng nhập</span><span style="text-align:center;font-weight:700;font-size:13px">Quên mật khẩu?</span></div></div>
```

### 5.2 Trạng thái: Xác thực 2 bước (vai trò Quản trị) (`a01-2fa`)

```html
<div class="aw" style="display:grid;place-items:center;background:linear-gradient(135deg,#FFF8EE,#FFE9E5)"><div class="card" style="width:400px;padding:28px;display:flex;flex-direction:column;gap:14px"><div style="font:900 20px Nunito,sans-serif">Nhập mã xác thực</div><div class="mu">Mở ứng dụng xác thực trên điện thoại và nhập mã 6 số.</div><div class="otp"><span class="f">4</span><span class="f">8</span><span class="f">1</span><span>|</span><span></span><span></span></div><span class="bt p x" style="justify-content:center;height:44px">Xác nhận</span><span style="text-align:center;font-weight:700;font-size:13px">Quay lại đăng nhập</span></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Ô Email | Ô nhập | Có | Có | Trống | Bắt buộc, tối đa 100 ký tự (QĐ-73). |
| 2 | Ô Mật khẩu | Ô nhập mật khẩu | Có | Có | Trống | Bắt buộc, tối đa 20 ký tự (QĐ-70), có nút ẩn / hiện. |
| 3 | Nút “Đăng nhập” | Nút chính | Có | Không |  | Khóa trong lúc xử lý. |
| 4 | Liên kết “Quên mật khẩu?” | Nút chữ | Có | Không |  | A1. |
| 5 | Ô mã xác thực 2 bước | Ô nhập 6 số | Với vai trò bắt buộc | Có | Trống |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Đăng nhập” | Đã nhập 2 ô | Kiểm tra V-01 tới V-04, vào bước xác thực 2 bước hoặc màn hình mặc định. |
| AC-02 | Bấm “Quên mật khẩu?” | Bất kỳ | A1. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Thông tin đăng nhập | Email tồn tại và mật khẩu khớp. | MSG-A01-01 |
| V-02 | Khóa tạm | Chưa sai 5 lần liên tiếp hoặc đã hết 15 phút. | MSG-A01-02 |
| V-03 | Trạng thái tài khoản | Không bị khóa ở ADM-23. | MSG-A01-03 |
| V-04 | Mã 2 bước (phát triển sau) | Đúng mã hiện hành (sai 5 lần thì khóa tạm như V-02). | MSG-A01-07 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A01-01 | Lỗi | Dòng lỗi dưới ô mật khẩu |  | Email hoặc mật khẩu chưa đúng. |  |
| MSG-A01-02 | Lỗi | Khung cảnh báo | Tạm khóa đăng nhập | Bạn đã nhập sai 5 lần. Thử lại sau {số phút} phút hoặc đặt lại mật khẩu. | Quên mật khẩu? |
| MSG-A01-03 | Lỗi | Khung cảnh báo | Tài khoản đã bị khóa | Liên hệ Quản trị viên để được mở khóa. |  |
| MSG-A01-04 | Thông báo | Khung thông tin |  | Nếu email có tài khoản quản trị, link đặt lại mật khẩu đã được gửi. Vui lòng kiểm tra hộp thư, kể cả mục Spam. |  |
| MSG-A01-05 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A01-06 | Lỗi | Banner đầu trang | Hệ thống đang bận | Máy chủ chưa phản hồi. Bạn thử lại sau ít phút. | Thử lại |
| MSG-A01-07 | Lỗi | Dòng lỗi |  | Mã xác thực chưa đúng. (phát triển sau) |  |
| MSG-A01-08 | Lỗi | Dòng lỗi dưới ô Email |  | Bạn nhập Email. |  |
| MSG-A01-09 | Lỗi | Dòng lỗi dưới ô mật khẩu |  | Bạn nhập mật khẩu. |  |
| MSG-A01-10 | Lỗi | Dòng lỗi dưới ô Email |  | Email chưa đúng định dạng. |  |
| MSG-A01-11 | Lỗi | Khung cảnh báo | Link đã hết hạn | Link đặt mật khẩu đã hết hạn hoặc đã được dùng. Bạn yêu cầu link mới. | Gửi link mới |
| MSG-A01-12 | Lỗi | Dòng lỗi dưới ô mật khẩu hiện tại |  | Mật khẩu hiện tại chưa đúng. |  |
| MSG-A01-13 | Lỗi | Dòng lỗi dưới ô mật khẩu mới |  | Mật khẩu mới phải khác mật khẩu hiện tại. |  |
| MSG-A01-14 | Lỗi | Dòng lỗi dưới ô mật khẩu mới |  | Mật khẩu 8–20 ký tự, có chữ hoa, chữ thường, chữ số và ký tự đặc biệt, không chứa dấu cách. |  |
| MSG-A01-15 | Lỗi | Dòng lỗi dưới ô nhập lại mật khẩu |  | Mật khẩu nhập lại chưa khớp. |  |
| MSG-A01-16 | Thành công | Toast | Đã đổi mật khẩu | Các phiên đăng nhập khác đã được đăng xuất. |  |
| MSG-A01-17 | Thành công | Khung thông tin |  | Đã đặt mật khẩu. Bạn đăng nhập bằng mật khẩu mới. | Đến trang đăng nhập |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Tài khoản quản trị đã sai mật khẩu 4 lần | Nhập sai lần thứ 5 | Hiện MSG-A01-02, khóa 15 phút, gửi email cảnh báo; nhập đúng trong 15 phút vẫn bị chặn |
| AT-02 | Email của người chơi app (không có tài khoản quản trị) | Đăng nhập | Hiện MSG-A01-01, không tạo phiên |
| AT-03 | Tài khoản vai trò Nhân viên quán | Đăng nhập đúng | Vào thẳng trang Quét voucher, không thấy menu khác |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Tài khoản quản trị, mật khẩu băm, khóa 2 bước, bộ đếm sai, nhật ký đăng nhập (thời gian, IP, kết quả). |

## 12. Yêu cầu phi chức năng riêng

- Chỉ chạy qua HTTPS; cookie phiên HttpOnly, Secure, SameSite=Strict.
- Kết quả đăng nhập ≤ 2 giây.

### Email bảo mật (chốt ngày 04/12/2026)

| Email | Khi nào | Tiêu đề | Nội dung chính |
| --- | --- | --- | --- |
| Cảnh báo khóa tạm | E2: sai 5 lần liên tiếp | GoTogether Admin: tạm khóa đăng nhập | Tài khoản bị nhập sai {n} lần liên tiếp, tạm khóa {số phút} phút; nếu không phải bạn, đặt lại mật khẩu và báo Quản trị viên. |
| Link đặt lại mật khẩu | A1 | GoTogether Admin: đặt lại mật khẩu | Link đặt lại mật khẩu, hết hạn sau 30 phút, dùng 1 lần; không yêu cầu thì bỏ qua. |
| Đã đổi mật khẩu | A1, A3 thành công | GoTogether Admin: mật khẩu đã được đổi | Mật khẩu vừa được đổi, các phiên khác đã đăng xuất; nếu không phải bạn, liên hệ Quản trị viên. |

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| admin_login | Đăng nhập | Vai trò, kết quả. Ở MVP (quyết định ngày 04/12/2026): nguồn đo là `admin_audit_log` (ADMIN_LOGIN_SUCCESS / ADMIN_LOGIN_FAILED / ADMIN_LOGIN_LOCK_STARTED) và log máy chủ `event=admin_login`. |

## 14. Màn hình liên quan

- ADM-23 – Tài khoản quản trị (file `ADM-23.md`)
- ADM-02 – Dashboard go/kill (file `ADM-02.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)

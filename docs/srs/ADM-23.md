# ADM-23 – Tài khoản quản trị

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 01/12/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cấu hình
- **Màn hình làm gì:** Phân quyền cho team vận hành.
- **Thành phần chính:** Thêm tài khoản, chọn vai trò: Quản trị, Nội dung, Kiểm duyệt, Tài trợ, Nhân viên quán, Nhân viên soát vé.
- **Ghi chú từ danh sách màn hình:** Hai vai trò giới hạn quyền mới (QĐ-63): Nhân viên quán gắn với 1 nhà tài trợ; Nhân viên soát vé gắn với 1 hoặc nhiều sự kiện.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 01/12/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, V-01, V-02, V-03.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-23 |
| Tên màn hình | Tài khoản quản trị |
| Phân hệ | Web admin – Cấu hình |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị |
| Màn hình trước | Menu Cấu hình |
| Màn hình tiếp theo | — |
| Màn hình liên quan | ADM-01, ADM-09, ADM-14 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-23 tạo tài khoản Web admin và phân quyền theo 6 vai trò: Quản trị, Nội dung, Kiểm duyệt, Tài trợ, Nhân viên quán, Nhân viên soát vé (QĐ-63).

> **MVP (10/12/2026):** chỉ chọn được 3 vai trò Quản trị, Nội dung, Kiểm duyệt; chưa làm V-02 / MSG-A23-02 và phạm vi tài trợ (làm cùng các vai trò Tài trợ, Nhân viên quán, Nhân viên soát vé). Có thêm "Gửi lại lời mời" cho tài khoản "Đã mời". Có thêm "Xóa" (A3, đổi 30/12/2026: xóa được cả tài khoản đã kích hoạt). Khóa tài khoản và đổi vai trò đều thu hồi mọi phiên của tài khoản đó. Xem `docs/ba-notes.md`.

**Sự kiện kích hoạt**

- Mở menu Cấu hình → Tài khoản quản trị.

**Kết quả sau khi hoàn thành**

- Tài khoản được tạo; người được mời nhận email đặt mật khẩu.

## 3. Luồng xử lý

### Luồng chính

1. Danh sách tài khoản: email, tên, vai trò, phạm vi (nhà tài trợ / sự kiện), trạng thái, lần đăng nhập gần nhất.
2. Bấm “Thêm tài khoản”: nhập email (mọi định dạng hợp lệ, QĐ-43), tên, vai trò; Nhân viên quán chọn 1 nhà tài trợ; Nhân viên soát vé chọn ≥ 1 sự kiện.
3. Bấm “Gửi lời mời”: email đặt mật khẩu, hạn 24 giờ.

> Ở MVP ô chọn vai trò ẩn Tài trợ, Nhân viên quán, Nhân viên soát vé (màn của các vai trò này phát triển sau); bảng vai trò giữ nguyên (quyết định 04/12/2026). Xác thực 2 bước (BR-02) phát triển sau.

### Luồng thay thế – A1. Khóa / mở khóa

1. Khóa thì đăng xuất ngay, không đăng nhập được (MSG-A01-03).

### Luồng thay thế – A2. Đổi vai trò / phạm vi

1. Áp dụng từ lần gọi kế tiếp.

### Luồng thay thế – A3. Xóa

1. Hỏi xác nhận. Lời mời chưa kích hoạt: link mời hết dùng được, xóa hẳn tài khoản.
2. Tài khoản đã kích hoạt: đăng xuất ngay, không đăng nhập được nữa, không còn trong danh sách. Nhật ký (ADM-25) và lịch sử xử lý vẫn giữ và hiện đúng người. Không khôi phục được; mời lại bằng email cũ được.

### Luồng ngoại lệ – E1. Email đã có tài khoản quản trị

1. MSG-A23-01.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi tài khoản đúng 1 vai trò. Vai trò giới hạn không xem được dữ liệu cá nhân người dùng ngoài thông tin trên kết quả quét. |
| BR-02 | Xác thực 2 bước bắt buộc trừ 2 vai trò Nhân viên quán, Nhân viên soát vé. |
| BR-03 | Tạo, khóa, đổi vai trò, xóa ghi nhật ký quản trị; luôn còn ít nhất 1 tài khoản Quản trị đang hoạt động. |
| BR-04 | Phạm vi MVP (QĐ-65): vai trò Nhân viên soát vé chưa dùng vì chưa bán vé. |
| BR-05 | Không ai tự khóa, đổi vai trò hoặc xóa tài khoản đang đăng nhập của mình. Dòng của mình ghi “(bạn)” và không có các nút này; máy chủ cũng từ chối (MSG-A23-04). Phải nhờ một Quản trị khác. |

### Bảng vai trò và quyền (QĐ-63)

| Vai trò | Quyền | Phạm vi |
| --- | --- | --- |
| Quản trị | Toàn quyền, gồm ADM-02, ADM-19, ADM-22, ADM-23, ADM-25, ADM-26 (và ADM-11 tới ADM-14 khi phát triển). Chỉ Quản trị dùng ADM-25, ADM-26. ADM-24 là trang web công khai cho người dùng, không cần tài khoản quản trị nên không thuộc bảng này (QĐ-69) |  |
| Nội dung | ADM-02 (xem), ADM-03 tới ADM-07, ADM-18 (xem), ADM-20, ADM-21 |  |
| Kiểm duyệt | ADM-02 (xem), ADM-15, ADM-16, ADM-17, ADM-27 |  |
| Tài trợ | ADM-08 tới ADM-10 |  |
| Nhân viên quán | Chỉ trang Quét voucher của ADM-09, chỉ voucher của nhà tài trợ được gắn | 1 nhà tài trợ |
| Nhân viên soát vé | Chỉ ADM-14, chỉ vé của sự kiện được phân công (phát triển sau, QĐ-65) | 1 hoặc nhiều sự kiện |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-23 – Tài khoản quản trị](images/ADM-23.jpg)

_Tài khoản quản trị_

### 5.1 Trạng thái: Danh sách tài khoản quản trị (`a23-list`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it on">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cấu hình / <b>Tài khoản quản trị</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Tài khoản quản trị</h1><div class="sp"></div><span class="bt p">+ Thêm tài khoản</span></div><table class="t"><thead><tr><th>Email</th><th>Tên</th><th>Vai trò</th><th>Phạm vi</th><th>Trạng thái</th><th>Đăng nhập gần nhất</th></tr></thead><tbody><tr><td>linh.tran@gotogether.vn</td><td>Trần Linh</td><td><span class="pl rd">Quản trị</span></td><td>Toàn hệ thống</td><td><span class="pl gr">Hoạt động</span></td><td>30/11/2026 21:40</td></tr><tr><td>noidung.01@gotogether.vn</td><td>Phạm Nga</td><td><span class="pl bl">Nội dung</span></td><td>Toàn hệ thống</td><td><span class="pl gr">Hoạt động</span></td><td>30/11/2026 17:02</td></tr><tr><td>kiemduyet.01@gotogether.vn</td><td>Lê Hùng</td><td><span class="pl yl">Kiểm duyệt</span></td><td>Toàn hệ thống</td><td><span class="pl gr">Hoạt động</span></td><td>30/11/2026 20:15</td></tr><tr><td>ha@nhamay.vn</td><td>Nguyễn Hà</td><td><span class="pl gy">Nhân viên quán</span></td><td>Chè Nhà Mây</td><td><span class="pl yl">Chờ kích hoạt</span></td><td>—</td></tr></tbody></table></div></div></div>
```

### 5.2 Trạng thái: Thêm tài khoản (`a23-add`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it on">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cấu hình / <b>Tài khoản quản trị</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Tài khoản quản trị</h1><div class="sp"></div><span class="bt p">+ Thêm tài khoản</span></div><table class="t"><thead><tr><th>Email</th><th>Vai trò</th><th>Trạng thái</th></tr></thead><tbody><tr><td>linh.tran@gotogether.vn</td><td><span class="pl rd">Quản trị</span></td><td><span class="pl gr">Hoạt động</span></td></tr></tbody></table></div></div><div class="ov"><div class="md"><h2>Thêm tài khoản quản trị</h2><div class="fd"><label>Email</label><span class="inp">lan.vu@kemtrangtien.vn</span><span class="hn">Mọi định dạng email hợp lệ (QĐ-43)</span></div><div class="fd"><label>Tên</label><span class="inp">Vũ Lan</span></div><div class="g2"><div class="fd"><label>Vai trò</label><span class="sel">Nhân viên quán</span></div><div class="fd"><label>Nhà tài trợ</label><span class="sel">Kem Tràng Tiền</span></div></div><div class="nt in">Hệ thống gửi email đặt mật khẩu, liên kết hết hạn sau 24 giờ.</div><div class="ac"><span class="bt g">Hủy</span><span class="bt p">Gửi lời mời</span></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Danh sách tài khoản | Bảng | Có | Không |  |  |
| 2 | Biểu mẫu thêm tài khoản | Biểu mẫu | Khi thêm | Có |  | Email, tên, vai trò, phạm vi. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Gửi lời mời” | Hợp lệ | Tạo tài khoản, gửi email. |
| AC-02 | Bấm “Khóa” / “Mở khóa” | Không phải tài khoản của mình | A1. |
| AC-03 | Bấm “Xóa” | Không phải tài khoản của mình | A3. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Email hợp lệ, chưa có tài khoản quản trị |  | MSG-A23-01 |
| V-02 | Vai trò giới hạn có phạm vi |  | MSG-A23-02 |
| V-03 | Còn ít nhất 1 Quản trị hoạt động |  | MSG-A23-03 |
| V-04 | Khóa, đổi vai trò, xóa | Không phải tài khoản đang đăng nhập | MSG-A23-04 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A23-01 | Lỗi | Dòng lỗi |  | Email này đã có tài khoản quản trị. |  |
| MSG-A23-02 | Lỗi | Dòng lỗi |  | Bạn chọn nhà tài trợ / sự kiện cho vai trò này. |  |
| MSG-A23-03 | Lỗi | Popup |  | Phải còn ít nhất 1 tài khoản Quản trị đang hoạt động. | Đã hiểu |
| MSG-A23-04 | Lỗi | Toast |  | Bạn không thể khóa, đổi vai trò hoặc xóa tài khoản đang đăng nhập. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Tạo tài khoản vai trò Nhân viên quán, chưa chọn nhà tài trợ | Bấm Gửi lời mời | Hiện MSG-A23-02 |
| AT-02 | Chỉ còn 1 Quản trị (vd hai Quản trị khóa lẫn nhau cùng lúc) | Khóa, hạ vai trò hoặc xóa tài khoản đó | Hiện MSG-A23-03 |
| AT-03 | Quản trị đang đăng nhập, còn Quản trị khác | Xem dòng của mình; gọi thẳng API khóa / đổi vai trò / xóa chính mình | Không có nút Đổi vai trò, Khóa, Xóa; API trả MSG-A23-04 |
| AT-04 | Có Quản trị khác đã kích hoạt | Xóa tài khoản đó | Người đó bị đăng xuất ngay, không còn trong danh sách; nhật ký vẫn hiện email; mời lại email đó được |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Tài khoản quản trị, vai trò, phạm vi, nhật ký quản trị. |

## 12. Màn hình liên quan

- ADM-01 – Đăng nhập (file `ADM-01.md`)
- ADM-09 – Voucher (file `ADM-09.md`)
- ADM-14 – Soát vé (file `ADM-14.md`)
- ADM-02 – Dashboard (file `ADM-02.md`)
- ADM-19 – Mùa chơi (file `ADM-19.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)
- ADM-25 – Nhật ký quản trị (file `ADM-25.md`)
- ADM-26 – Điều khoản và chính sách (file `ADM-26.md`)
- ADM-11 – Gói Premium (phát triển sau, QĐ-65) (file `ADM-11.md`)
- ADM-24 – Yêu cầu xóa tài khoản và dữ liệu (file `ADM-24.md`)
- ADM-03 – Kho nhiệm vụ (file `ADM-03.md`)
- ADM-07 – Duyệt đề xuất (file `ADM-07.md`)
- ADM-18 – Danh mục (file `ADM-18.md`)
- ADM-20 – Mẫu poster và tem (file `ADM-20.md`)
- ADM-21 – Thông báo (file `ADM-21.md`)
- ADM-15 – Báo cáo vi phạm (file `ADM-15.md`)
- ADM-16 – Người dùng (file `ADM-16.md`)
- ADM-17 – Nhóm (file `ADM-17.md`)
- ADM-08 – Nhà tài trợ (file `ADM-08.md`)
- ADM-10 – Báo cáo nhà tài trợ (file `ADM-10.md`)

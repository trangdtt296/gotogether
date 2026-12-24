# ADM-25 – Nhật ký quản trị

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cấu hình
- **Màn hình làm gì:** Tra cứu ai đã làm gì trên Web admin.
- **Thành phần chính:** Bảng nhật ký (thời gian, tài khoản, IP, thao tác, đối tượng, cũ → mới, lý do), bộ lọc, xuất CSV.
- **Ghi chú từ danh sách màn hình:** Chỉ ghi thêm, không sửa xóa, lưu tối thiểu 2 năm; chỉ Quản trị xem (NFR-08, QĐ-67).
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 (màn hình mới, QĐ-67) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-01.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-25 |
| Tên màn hình | Nhật ký quản trị |
| Phân hệ | Web admin – Cấu hình |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị |
| Màn hình trước | Menu Cấu hình; liên kết “Xem nhật ký” ở ADM-05, 07, 12, 13, 15, 16, 19, 22, 23, 26 |
| Màn hình tiếp theo | Màn hình của đối tượng bị tác động (bấm vào đối tượng) |
| Màn hình liên quan | NFR-08 mục 7 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-25 tra cứu nhật ký quản trị (audit log) mà NFR-08 bắt buộc ghi: ai làm gì, lúc nào, trên đối tượng nào, giá trị cũ → mới. Dùng khi có sự cố, khiếu nại hoặc kiểm tra định kỳ. Nhật ký chỉ đọc, không ai sửa hay xóa được.

**Sự kiện kích hoạt**

- Mở menu Cấu hình → Nhật ký quản trị, hoặc bấm “Xem nhật ký” trên một đối tượng.

## 3. Luồng xử lý

### Luồng chính

1. Bảng nhật ký, mới nhất trên cùng: thời gian, tài khoản quản trị (email, vai trò), IP, loại thao tác, đối tượng (mã + tên), giá trị cũ → mới, lý do (nếu có).
2. Bộ lọc: khoảng thời gian, tài khoản, vai trò, loại thao tác, loại đối tượng, mã đối tượng.
3. Bấm một dòng: xem chi tiết so sánh cũ / mới đầy đủ.

### Luồng thay thế – A1. Mở từ một đối tượng

1. Bấm “Xem nhật ký” trên một đối tượng (nhiệm vụ, người dùng, sự kiện, tham số…): ADM-25 mở với bộ lọc điền sẵn mã đối tượng.

### Luồng thay thế – A2. Xuất nhật ký

1. Bấm “Xuất CSV”: tải các dòng đang lọc, tối đa 50.000 dòng; việc xuất cũng được ghi nhật ký. Thao tác, loại đối tượng, vai trò ghi bằng tiếng Việt như trên màn hình.

### Luồng ngoại lệ – E1. Không có kết quả

1. MSG-A25-01.

### Luồng ngoại lệ – E2. Mất mạng

1. MSG-A25-02.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Nhật ký chỉ ghi thêm (append-only): không có thao tác sửa, xóa trên giao diện hay API; lưu tối thiểu 2 năm. |
| BR-02 | Các loại thao tác bắt buộc ghi (NFR-08 mục 7 và các màn hình): khóa / mở khóa tài khoản; hủy lượt hoàn thành, ẩn ảnh; chốt bảng xếp hạng; đổi tham số ADM-22; sửa lịch tuần, nhiệm vụ đang phát hành; quyết định đề xuất; sửa ngày sinh; tạo / khóa / đổi vai trò tài khoản quản trị; đăng phiên bản điều khoản (ADM-26); xuất nhật ký; và khi phát triển sau: giá vé, ưu đãi, hủy / dời sự kiện, xác nhận hoàn tiền. |
| BR-03 | Không ghi mật khẩu, mã OTP, mã voucher đầy đủ; dữ liệu cá nhân trong giá trị cũ / mới được che một phần (ví dụ email m***@gmail.com). |
| BR-04 | Chỉ vai trò Quản trị xem được. |

> Bản dựng thực tế: chi tiết cũ → mới mở ở ngăn bên phải; khoảng thời gian chọn 7 / 30 / 90 ngày, 1 năm hoặc chọn ngày (một ô “Từ ngày – đến ngày”, chọn ngày đầu và ngày cuối trên cùng lịch đôi); IP hiện đầy đủ (chỉ vai trò Quản trị xem được). Nút “Xem nhật ký” gắn theo từng màn khi màn đó được làm.

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-25 – Nhật ký quản trị](images/ADM-25.jpg)

_Nhật ký quản trị_

### 5.1 Trạng thái: Nhật ký quản trị (`a25-log`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it on">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cấu hình / <b>Nhật ký quản trị</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Nhật ký quản trị</h1><div class="sp"></div><span class="bt s">Xuất CSV</span></div><div class="fl"><span class="sel" style="width:160px">7 ngày gần nhất</span><span class="sel">Tài khoản: Tất cả</span><span class="sel">Vai trò: Tất cả</span><span class="sel">Thao tác: Tất cả</span><span class="inp ph" style="width:150px">Mã đối tượng</span></div><div style="display:grid;grid-template-columns:1.4fr 1fr;gap:14px"><table class="t"><thead><tr><th>Thời gian</th><th>Tài khoản</th><th>IP</th><th>Thao tác</th><th>Đối tượng</th></tr></thead><tbody><tr class="hl"><td>30/11 21:32</td><td>linh.tran (Quản trị)</td><td>113.161.x.x</td><td>Sửa tham số</td><td>Bán kính check-in</td></tr><tr><td>30/11 20:18</td><td>kiemduyet.01 (Kiểm duyệt)</td><td>14.232.x.x</td><td>Hủy lượt hoàn thành</td><td>LHT-88213</td></tr><tr><td>30/11 17:05</td><td>noidung.01 (Nội dung)</td><td>171.224.x.x</td><td>Lưu lịch tuần</td><td>Mùa Đông · Hà Nội</td></tr><tr><td>29/11 09:41</td><td>linh.tran (Quản trị)</td><td>113.161.x.x</td><td>Thêm tài khoản</td><td>ha@nhamay.vn</td></tr></tbody></table><div class="card"><h3>Chi tiết thay đổi</h3><dl class="dl" style="grid-template-columns:100px 1fr"><dt>Thao tác</dt><dd>Sửa tham số · ADM-22</dd><dt>Đối tượng</dt><dd>checkin.radius.default</dd><dt>Giá trị cũ</dt><dd style="color:#C2301F">100 m</dd><dt>Giá trị mới</dt><dd style="color:#0E7A57">120 m</dd><dt>Lý do</dt><dd style="font-weight:400">Nhiều quán trong ngõ, GPS lệch.</dd></dl></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Bộ lọc | Bộ lọc | Có | Có | 7 ngày gần nhất |  |
| 2 | Bảng nhật ký | Bảng | Có | Không |  |  |
| 3 | Chi tiết so sánh | Khối chỉ đọc | Khi bấm dòng | Không |  |  |
| 4 | Nút “Xuất CSV” | Nút phụ | Có | Không |  |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Đổi bộ lọc | Bất kỳ | Tải lại bảng. |
| AC-02 | Bấm dòng | Bất kỳ | Xem chi tiết. |
| AC-03 | Bấm “Xuất CSV” | Có kết quả | A2. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Khoảng thời gian | Tối đa 1 năm mỗi lần lọc. | MSG-A25-03 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A25-01 | Thông báo | Khung |  | Không có nhật ký phù hợp bộ lọc. |  |
| MSG-A25-02 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A25-03 | Lỗi | Dòng lỗi |  | Mỗi lần lọc tối đa 1 năm. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Quản trị A đổi số lần sai mật khẩu từ 5 thành 3 ở ADM-22 | Mở ADM-25 lọc loại “Đổi tham số” | Có dòng ghi A, thời gian, IP, tham số, 5 → 3 |
| AT-02 | Bất kỳ tài khoản quản trị nào | Tìm cách sửa / xóa một dòng nhật ký | Không có thao tác; API trả lỗi từ chối |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Bảng nhật ký quản trị (chỉ ghi thêm). |

## 12. Yêu cầu phi chức năng riêng

- Lọc 1 triệu dòng trả kết quả ≤ 3 giây (có chỉ mục theo thời gian, tài khoản, đối tượng).

## 13. Màn hình liên quan

- ADM-05 – Lịch nhiệm vụ (file `ADM-05.md`)

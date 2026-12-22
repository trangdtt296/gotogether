# ADM-03 – Kho nhiệm vụ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Nhiệm vụ
- **Màn hình làm gì:** Quản lý toàn bộ nhiệm vụ.
- **Thành phần chính:** Bảng nhiệm vụ, lọc theo thành phố, loại, độ khó, nguồn (admin hoặc người chơi đề xuất), tài trợ (ở MVP chưa có), trạng thái; nút Tạo nhiệm vụ, Nhân bản.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-03 |
| Tên màn hình | Kho nhiệm vụ |
| Phân hệ | Web admin – Nhiệm vụ |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Nội dung |
| Màn hình trước | Menu Nhiệm vụ, ADM-07 (sau khi duyệt đề xuất) |
| Màn hình tiếp theo | ADM-04 Tạo / sửa nhiệm vụ, ADM-05 Lịch nhiệm vụ |
| Màn hình liên quan | APP-07, APP-09 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-03 là kho tất cả nhiệm vụ: do team nội dung tạo hoặc chuyển từ đề xuất của người chơi (ADM-07). Từ đây mở ADM-04 để sửa, nhân bản sang thành phố bất kỳ, xóa nhiệm vụ chưa từng xếp lịch.

**Sự kiện kích hoạt**

- Mở menu Nhiệm vụ → Kho nhiệm vụ.

## 3. Luồng xử lý

### Luồng chính

1. Bảng nhiệm vụ: mã, cột “Nhiệm vụ / Địa điểm” (tên nhiệm vụ, kèm tên địa điểm ở dòng phụ bên dưới, nhiệm vụ Tự do không có), thành phố, loại (Một điểm / Tự do trong thành phố), độ khó (Dễ +1 / Vừa +2 / Khó +3), nguồn (Admin / Đề xuất của {tên}), tài trợ (ở MVP chưa có), trạng thái (Nháp, Sẵn sàng, Đã lên lịch, Đã phát hành, Lưu trữ), số lần đã phát hành (BR-06, BR-07).
2. Bộ lọc theo thành phố, loại, độ khó, nguồn, tài trợ (ở MVP chưa có), trạng thái; ô tìm theo tên, mã hoặc tên địa điểm.
3. Bấm “Tạo nhiệm vụ” hoặc một dòng: mở ADM-04.

### Luồng thay thế – A1. Nhân bản

1. Bấm “Nhân bản” trên dòng nhiệm vụ, chọn thành phố đích trong danh sách mọi thành phố, kể cả thành phố hiện tại: tạo bản Nháp mới ở thành phố đó với cùng nội dung. Sang thành phố khác thì địa điểm (nhiệm vụ Một điểm) để trống, bắt buộc chọn lại ở ADM-04; cùng thành phố thì giữ địa điểm (quyết định 10/12/2026). Ở MVP không có thông tin tài trợ để chép.

### Luồng thay thế – A2. Xóa

1. Bấm “Xóa” trên dòng nhiệm vụ chưa từng xếp lịch (MSG-A03-01): nhiệm vụ biến mất khỏi kho, không khôi phục được (không còn “Lưu trữ”).

### Luồng ngoại lệ – E1. Xóa nhiệm vụ đã xếp lịch

1. MSG-A03-02: phải gỡ khỏi ADM-05 trước.

### Luồng ngoại lệ – E2. Mất mạng / máy chủ lỗi

1. MSG-A03-03 / MSG-A03-04.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi nhiệm vụ thuộc đúng 1 thành phố; dùng ở thành phố khác, hoặc muốn lặp lại nhiệm vụ trong cùng thành phố, phải nhân bản (A1), bản mới có mã mới là một nhiệm vụ khác. |
| BR-02 | Chỉ nhiệm vụ “Sẵn sàng” mới xếp được ở ADM-05. |
| BR-03 | Chỉ xóa được nhiệm vụ chưa từng xếp lịch. Đã xếp vào tuần nào (kể cả tuần đã qua, mùa Nháp) thì không xóa được, vì tem và lịch sử của người chơi trỏ vào nhiệm vụ (QĐ-52). Muốn xóa thì gỡ khỏi ô lịch trước (chỉ gỡ được khi tuần chưa phát hành). |
| BR-04 | (đã bỏ) Nhiệm vụ tạo từ đề xuất có nguồn “Đề xuất” ở Web admin, không ghi người đề xuất; với người chơi là nhiệm vụ thường (19/12/2026). |
| BR-05 | Phạm vi MVP (QĐ-65): không tạo nhiệm vụ loại “Bí mật”; bộ lọc này ẩn. |
| BR-06 | Mã nhiệm vụ do máy chủ cấp, dạng `NV-0001`. |
| BR-07 | “Đã lên lịch”: còn nằm ở ít nhất một tuần chưa tới, kể cả khi đã từng phát hành. “Đã phát hành”: không còn tuần nào chưa tới và đã chạy ít nhất một tuần (tính cả tuần hiện tại). Một nhiệm vụ chỉ xếp lịch một lần (ADM-05 BR-04) nên không có cột “Lần phát hành”. |

## 5. Thiết kế màn hình (wireframe)

> Bản dựng thực tế: không có cột và bộ lọc “Tài trợ” (ở MVP); không có ô tích chọn, các nút Sửa, Nhân bản, Xóa, Xem nhật ký (ADM-25) nằm trên từng dòng. Wireframe dưới đây là bản gốc để tham khảo.

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-03 – Danh sách nhiệm vụ](images/ADM-03.jpg)

_Danh sách nhiệm vụ_

### 5.1 Trạng thái: Danh sách nhiệm vụ (`a03-list`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it on">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Nhiệm vụ / <b>Kho nhiệm vụ</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Kho nhiệm vụ</h1><div class="sp"></div><span class="bt g">Nhân bản</span><span class="bt g">Lưu trữ</span><span class="bt p">+ Tạo nhiệm vụ</span></div><div class="fl"><span class="inp ph" style="width:260px">🔍 Tìm theo tên hoặc mã</span><span class="sel">Thành phố: Hà Nội</span><span class="sel">Loại: Tất cả</span><span class="sel">Độ khó: Tất cả</span><span class="sel">Nguồn: Tất cả</span><span class="sel">Tài trợ: Tất cả</span><span class="sel">Trạng thái: Tất cả</span></div><table class="t"><thead><tr><th></th><th>Mã</th><th>Tên</th><th>Thành phố</th><th>Loại</th><th>Độ khó</th><th>Nguồn</th><th>Tài trợ</th><th>Trạng thái</th></tr></thead><tbody><tr><td>☐</td><td>NV-0142</td><td>Thử món mới ở chè Nhà Mây</td><td>Hà Nội</td><td>Một điểm</td><td><span class="pl yl">Vừa +2</span></td><td>Admin</td><td>Chè Nhà Mây</td><td><span class="pl gr">Đã phát hành</span></td></tr><tr class="hl"><td>☑</td><td>NV-0141</td><td>Chụp ảnh nhóm ở cầu Long Biên</td><td>Hà Nội</td><td>Một điểm</td><td><span class="pl gr">Dễ +1</span></td><td>Đề xuất</td><td>—</td><td><span class="pl bl">Sẵn sàng</span></td></tr><tr><td>☐</td><td>NV-0139</td><td>Đạp xe quanh Hồ Tây</td><td>Hà Nội</td><td>Tự do</td><td><span class="pl rd">Khó +3</span></td><td>Admin</td><td>—</td><td><span class="pl yl">Đã lên lịch</span></td></tr><tr><td>☐</td><td>NV-0137</td><td>Ăn bún chả ở phố cổ</td><td>Hà Nội</td><td>Một điểm</td><td><span class="pl gr">Dễ +1</span></td><td>Admin</td><td>—</td><td><span class="pl gy">Nháp</span></td></tr><tr><td>☐</td><td>NV-0130</td><td>Xem múa rối nước</td><td>Hà Nội</td><td>Một điểm</td><td><span class="pl yl">Vừa +2</span></td><td>Admin</td><td>—</td><td><span class="pl gy">Lưu trữ</span></td></tr><tr><td>☐</td><td>NV-0128</td><td>Leo núi Hàm Lợn</td><td>Hà Nội</td><td>Một điểm</td><td><span class="pl rd">Khó +3</span></td><td>Đề xuất</td><td>—</td><td><span class="pl bl">Sẵn sàng</span></td></tr></tbody></table><div class="pg">Hiển thị 1–20 trên 142<b>‹</b><b class="on">1</b><b>2</b><b>3</b><b>›</b></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Bảng nhiệm vụ | Bảng | Có | Không |  |  |
| 2 | Bộ lọc, ô tìm | Bộ lọc | Có | Có |  |  |
| 3 | Nút “Tạo nhiệm vụ”, “Nhân bản”, “Xóa” | Nút | Có | Không |  | “Tạo nhiệm vụ” ở đầu trang; “Nhân bản”, “Xóa” trên từng dòng (“Xóa” chỉ hiện ở nhiệm vụ Nháp / Sẵn sàng). |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Tạo nhiệm vụ” / một dòng | Bất kỳ | Mở ADM-04. |
| AC-02 | Bấm “Nhân bản” | Trên dòng nhiệm vụ | A1. |
| AC-03 | Bấm “Xóa” | Nhiệm vụ chưa từng xếp lịch | A2. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Xóa | Nhiệm vụ không nằm ở ô lịch nào. | MSG-A03-02 | Lỗi | Toast |  | Nhiệm vụ đã xếp vào lịch (tuần {x}), không xóa được. |  |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A03-01 | Xác nhận | Popup | Xóa nhiệm vụ? | Nhiệm vụ sẽ bị xóa khỏi kho, không khôi phục được. | Hủy, Xóa |
| MSG-A03-02 | Lỗi | Toast |  | Nhiệm vụ đã xếp vào lịch (tuần {x}), không xóa được. |  |
| MSG-A03-03 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A03-04 | Lỗi | Banner đầu trang | Hệ thống đang bận | Máy chủ chưa phản hồi. Bạn thử lại sau ít phút. | Thử lại |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Nhiệm vụ Một điểm ở Hà Nội | Nhân bản sang Đà Nẵng | Có bản Nháp mới ở Đà Nẵng, mã mới, địa điểm trống; bản gốc không đổi |
| AT-01b | Nhiệm vụ Một điểm ở Hà Nội | Nhân bản, chọn Hà Nội | Có bản Nháp mới ở Hà Nội, mã mới, giữ địa điểm; bản gốc không đổi |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Nhiệm vụ, nguồn, trạng thái, lịch sử phát hành. |

## 12. Yêu cầu phi chức năng riêng

- Danh sách 1.000 nhiệm vụ lọc, tìm ≤ 1 giây.

## 13. Màn hình liên quan

- ADM-07 – Duyệt đề xuất (file `ADM-07.md`)
- ADM-04 – Tạo / sửa nhiệm vụ (file `ADM-04.md`)
- ADM-05 – Lịch nhiệm vụ (file `ADM-05.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)

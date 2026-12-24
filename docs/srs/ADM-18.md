# ADM-18 – Danh mục

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cấu hình
- **Màn hình làm gì:** Quản lý dữ liệu nền.
- **Thành phần chính:** Thành phố (Hà Nội, TP.HCM, Đà Nẵng): tên và vùng địa lý dùng để xác định thành phố khi check-in.
- **Ghi chú từ danh sách màn hình:** Không còn danh mục trường và khu vực: trường, lớp hay CLB chỉ là một nhóm thường, phân biệt bằng tên nhóm.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-05, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-18 |
| Tên màn hình | Danh mục |
| Phân hệ | Web admin – Cấu hình |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Nội dung (chỉ xem) |
| Màn hình trước | Menu Cấu hình |
| Màn hình tiếp theo | — |
| Màn hình liên quan | APP-05, APP-07, APP-08, APP-17 (vùng check-in Tự do), ADM-04 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-18 quản lý dữ liệu nền: danh sách thành phố và vùng địa lý của từng thành phố dùng để xác định thành phố đang ở (APP-07) và check-in nhiệm vụ “Tự do trong thành phố” (BR-02 của APP-17). Không còn danh mục trường hay câu lạc bộ (QĐ-01).

**Sự kiện kích hoạt**

- Mở menu Cấu hình → Danh mục.

## 3. Luồng xử lý

### Luồng chính

1. Bảng thành phố: tỉnh / thành, mã, số nhiệm vụ (trong kho, chưa xóa), số nhóm (đang hoạt động). MVP: Hà Nội, TP.HCM, Đà Nẵng. Thành phố tạo trước hiện trước, cả ở web và app.
2. Bấm một thành phố: bản đồ hiện ranh giới tỉnh (chỉ xem). Nút “Sửa” mở ngăn bên phải để đổi tỉnh.
3. Đổi tỉnh: xác nhận MSG-A18-01. Lưu xong hiện MSG-A18-09, ghi nhật ký CITY_CREATE / CITY_UPDATE / CITY_BOUNDARY_UPDATE / CITY_DELETE.

### Luồng thay thế – A1. Thêm thành phố

1. Nhập mã và chọn tỉnh / thành (bắt buộc). Tên lấy theo tỉnh (BR-05). Thêm xong là thành phố hiện trong app; chưa có nhiệm vụ thì APP-07 báo MSG-07-05.

### Luồng ngoại lệ – E1. Vùng không hợp lệ

1. Chọn tỉnh đã thuộc thành phố khác: MSG-A18-02. Mã sai hoặc trùng: MSG-A18-05.

### Luồng ngoại lệ – E2. Mất mạng

1. MSG-A18-03.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | “Thành phố” trong game là cả tỉnh / thành sau sáp nhập 2025 (34 đơn vị), ranh giới nạp sẵn. Mỗi tỉnh thuộc tối đa 1 thành phố. |
| BR-02 | Không có trạng thái Tạm ẩn. Chỉ xóa được thành phố chưa có nhiệm vụ, nhóm (kể cả đã xóa / giải tán) và chưa là thành phố chính của người chơi; xóa mềm (MSG-A18-07, A18-08, A18-10). |
| BR-03 | Đổi vùng áp dụng cho lượt check-in sau thời điểm lưu, không ảnh hưởng lượt đã hoàn thành; ghi nhật ký quản trị. |
| BR-04 | Mã thành phố: 2–10 chữ in hoa không dấu hoặc số, không trùng (kể cả thành phố đã xóa), không đổi được sau khi thêm. |
| BR-05 | Tên thành phố lấy theo tỉnh / thành đã chọn (vd “Hải Phòng”), admin không nhập. Đổi tỉnh thì tên đổi theo; thành phố có sẵn giữ tên đang có (vd “TP.HCM”) đến khi đổi tỉnh. |

> Bản dựng thực tế: không có công cụ vẽ vùng và tải GeoJSON; bản đồ chỉ để xem ranh giới tỉnh, bảng có thêm cột “Tỉnh / thành”. Wireframe bên dưới là bản gốc để tham khảo.

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-18 – Danh mục thành phố](images/ADM-18.jpg)

_Danh mục thành phố_

### 5.1 Trạng thái: Thành phố và vùng địa lý (`a18-city`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it on">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cấu hình / <b>Danh mục</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Danh mục thành phố</h1><div class="sp"></div><span class="bt s">+ Thêm thành phố</span><span class="bt p">Lưu</span></div><div style="display:grid;grid-template-columns:1fr 1.1fr;gap:14px"><table class="t"><thead><tr><th>Tên</th><th>Mã</th><th>Thứ tự</th><th>Trạng thái</th><th>Nhiệm vụ</th><th>Nhóm</th></tr></thead><tbody><tr class="hl"><td>Hà Nội</td><td>HN</td><td>1</td><td><span class="pl gr">Đang hoạt động</span></td><td>142</td><td>1.204</td></tr><tr><td>TP.HCM</td><td>HCM</td><td>2</td><td><span class="pl gr">Đang hoạt động</span></td><td>128</td><td>1.530</td></tr><tr><td>Đà Nẵng</td><td>ĐN</td><td>3</td><td><span class="pl gr">Đang hoạt động</span></td><td>64</td><td>412</td></tr></tbody></table><div class="card"><h3>Vùng địa lý – Hà Nội</h3><div style="display:flex;flex-direction:column;gap:10px"><div class="map" style="height:270px"><svg viewBox="0 0 400 270" preserveAspectRatio="none"><path d="M0 94.5 L400 75.60000000000001" stroke="#fff" stroke-width="10"/><path d="M120 0 L160 270" stroke="#fff" stroke-width="8"/><path d="M0 202.5 C120 162 260 243 400 189" stroke="#BFE0F5" stroke-width="14" fill="none"/><polygon points="70,40.5 300,27 350,148.5 250,243 90,216 40,121.5" fill="rgba(255,90,71,.12)" stroke="#FF5A47" stroke-width="2.5" stroke-dasharray="6 4"/><circle cx="70" cy="40.5" r="5" fill="#fff" stroke="#FF5A47" stroke-width="2.5"/><circle cx="300" cy="27" r="5" fill="#fff" stroke="#FF5A47" stroke-width="2.5"/><circle cx="350" cy="148.5" r="5" fill="#fff" stroke="#FF5A47" stroke-width="2.5"/><circle cx="250" cy="243" r="5" fill="#fff" stroke="#FF5A47" stroke-width="2.5"/><circle cx="90" cy="216" r="5" fill="#fff" stroke="#FF5A47" stroke-width="2.5"/><circle cx="40" cy="121.5" r="5" fill="#fff" stroke="#FF5A47" stroke-width="2.5"/></svg></div><div class="fl"><span class="bt g">Vẽ lại đa giác</span><span class="bt g">Tải GeoJSON (≤ 5 MB)</span><span class="mu">6 điểm · dùng cho nhiệm vụ Tự do trong thành phố</span></div></div></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Bảng thành phố | Bảng | Có | Không |  |  |
| 2 | Bản đồ ranh giới | Bản đồ chỉ xem | Khi chọn thành phố | Không |  | Màn dưới 1600 px thì bảng ở trên, bản đồ ở dưới. |
| 3 | Tỉnh / thành | Ô chọn | Khi thêm / sửa | Có | Trống | Bắt buộc. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Lưu” | Hợp lệ | Lưu, hiện MSG-A18-09; đổi tỉnh thì xác nhận MSG-A18-01 trước. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Tỉnh / thành | Đã chọn, chưa thuộc thành phố khác. | MSG-A18-02 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A18-01 | Xác nhận | Popup | Lưu vùng {thành phố}? | Vùng mới áp dụng cho các lượt check-in kể từ bây giờ. | Hủy, Lưu |
| MSG-A18-02 | Lỗi | Dòng lỗi |  | Vùng không hợp lệ hoặc chồng lên {thành phố khác}. |  |
| MSG-A18-03 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A18-05 | Lỗi | Dòng lỗi |  | Mã thành phố 2–10 ký tự, chỉ gồm chữ in hoa không dấu và số, không trùng. |  |
| MSG-A18-07 | Xác nhận | Popup | Xóa {thành phố}? | Thành phố chưa có nhóm hay nhiệm vụ nào. Không hoàn tác được. | Hủy, Xóa |
| MSG-A18-08 | Lỗi | Toast |  | {thành phố} đã có nhóm, nhiệm vụ hoặc người chơi nên không xóa được. |  |
| MSG-A18-09 | Thành công | Toast |  | Đã lưu {thành phố}. |  |
| MSG-A18-10 | Thành công | Toast |  | Đã xóa {thành phố}. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Hà Nội có 40 nhóm | Xem thao tác trên dòng Hà Nội | Không có nút Xóa |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Thành phố, vùng địa lý, nhật ký quản trị. |

## 12. Màn hình liên quan

- APP-05 – Tạo hồ sơ (file `APP-05.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-08 – Chọn thành phố (file `APP-08.md`)
- APP-17 – Check-in vị trí (file `APP-17.md`)
- ADM-04 – Tạo / sửa nhiệm vụ (file `ADM-04.md`)

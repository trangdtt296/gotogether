# ADM-12 – Sự kiện chung kết

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Tài trợ, Premium và vé
- **Màn hình làm gì:** Tạo sự kiện cuối mùa cho từng thành phố.
- **Thành phần chính:** Thành phố, ngày giờ, địa điểm, nội dung, loại vé, giá vé, số lượng vé, giờ mở bán công khai, số giờ mở bán sớm cho Premium (mặc định 48), mức giảm cho Premium % (mặc định 20); dời lịch, hủy sự kiện, tạo sự kiện thay thế.
- **Ghi chú từ danh sách màn hình:** Mỗi tài khoản mua tối đa 01 vé cho sự kiện của 1 mùa tại 1 thành phố; không có vé mời. Giá vé, số giờ mua sớm và mức giảm bị khóa kể từ khi mở bán sớm (QĐ-41). Tối đa 1 sự kiện chính + 1 sự kiện thay thế (QĐ-61). Mọi thay đổi ghi nhật ký quản trị.
- **Phiên bản SRS:** 1.2 · Phát triển sau (QĐ-65) – Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

> ⚠️ **PHÁT TRIỂN SAU (QĐ-65).** Tạm hoãn sang giai đoạn sau theo QĐ-65 (chức năng liên quan đến tiền). Đặc tả bên dưới được giữ nguyên để phát triển sau, không xóa. Ở MVP: không bán vé chung kết trong app, chưa làm ADM-12.
> Không code chức năng thu tiền / hoàn tiền của màn hình này ở MVP. Chỉ làm phần ghi trong câu “Ở MVP” (nếu có) và để chỗ nối sẵn.

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, V-01, V-02, V-03.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-02.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-12 |
| Tên màn hình | Sự kiện chung kết |
| Phân hệ | Web admin – Premium và vé |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị |
| Màn hình trước | Menu Premium và vé |
| Màn hình tiếp theo | ADM-13, ADM-14 |
| Màn hình liên quan | APP-35, APP-36, APP-38, ADM-19 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-12 cấu hình sự kiện chung kết theo thành phố và mùa: giá vé, số vé, lịch mở bán, ưu đãi Premium; dời lịch, hủy sự kiện, tạo sự kiện thay thế (QĐ-41, QĐ-61).

**Điều kiện trước**

- Mùa có ở ADM-19.

**Sự kiện kích hoạt**

- Bấm “Tạo sự kiện” hoặc mở một sự kiện.

**Kết quả sau khi hoàn thành**

- Sự kiện hiện ở APP-36 theo trạng thái; thay đổi nhạy cảm ghi nhật ký (NFR-08 mục 7).

## 3. Luồng xử lý

### Luồng chính

1. Danh sách sự kiện theo mùa, thành phố; trạng thái: Nháp, Đã công bố, Mở bán sớm, Mở bán công khai, Hết vé, Đã diễn ra, Đã dời lịch, Đã hủy.
2. Tạo: thành phố, mùa, tên, ngày giờ, địa điểm, nội dung, giá vé (mặc định 99.000đ), số lượng vé, giờ mở bán công khai, số giờ mở bán sớm cho Premium (mặc định 48), mức giảm cho Premium (mặc định 20%).
3. Bấm “Công bố”: hiện ở APP-36; trạng thái tự chuyển theo lịch mở bán.

### Luồng thay thế – A1. Dời lịch

1. Nhập thời gian / địa điểm mới, lý do; xác nhận MSG-A12-02. Vé cũ giữ hiệu lực; thông báo luôn gửi kèm email.

### Luồng thay thế – A2. Hủy sự kiện

1. Nhập lý do; xác nhận MSG-A12-03 (gõ lại tên sự kiện). Mọi vé chuyển “Sự kiện đã hủy”; đơn đã thanh toán chuyển “Chờ hoàn tiền” ở ADM-13 (hoàn 100% số đã trả); trả suất mua và gắn cờ bảo lưu đúng % giảm đã hưởng (BR-05 của APP-38); thông báo luôn gửi kèm email.

### Luồng thay thế – A3. Tạo sự kiện thay thế

1. Chỉ ở sự kiện Đã hủy, tối đa 1 sự kiện thay thế / thành phố / mùa; 24 giờ mở bán ưu tiên đầu tiên cho tài khoản có vé bị hủy (BR-10 của APP-36).

### Luồng ngoại lệ – E1. Sửa giá sau khi mở bán sớm

1. Ô giá, giờ mua sớm, % giảm chỉ đọc (MSG-A12-01).

### Luồng ngoại lệ – E2. Vượt giới hạn sự kiện

1. MSG-A12-04.

### Luồng ngoại lệ – E3. Mất mạng

1. MSG-A12-05.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi thành phố tối đa 1 sự kiện chính thức đang hiệu lực mỗi mùa, cộng tối đa 1 sự kiện thay thế khi sự kiện chính bị hủy (QĐ-61). |
| BR-02 | Giá vé, số giờ mua sớm, mức giảm là tham số từng sự kiện; app đọc từ máy chủ (QĐ-41). |
| BR-03 | Khóa giá vé, giờ mua sớm, % giảm kể từ khi mở bán sớm; số vé chỉ được tăng, không giảm dưới số đã bán. |
| BR-04 | Sự kiện diễn ra sau khi mùa kết thúc (QĐ-56; khoảng nghỉ giữa 2 mùa đã bỏ theo QĐ-75). |
| BR-05 | Bắt buộc ghi nhật ký quản trị: tạo / sửa giá, giờ mua sớm, % giảm; dời lịch; hủy (NFR-08 mục 7). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Sự kiện chung kết (phát triển sau) (`a12-event`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch phát hành tuần</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it on">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Tài trợ / <b>Sự kiện chung kết</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Sự kiện chung kết</h1><div class="sp"></div><span class="bt p">+ Tạo sự kiện</span></div><div class="nt wr">⚠ Phát triển sau (QĐ-65): bán vé chưa làm ở MVP.</div><table class="t"><thead><tr><th>Sự kiện</th><th>Thành phố</th><th>Ngày giờ</th><th>Địa điểm</th><th>Giá vé</th><th>Đã bán</th><th>Trạng thái</th></tr></thead><tbody><tr><td>Chung kết mùa Đông 2026</td><td>Hà Nội</td><td>14/03/2027 18:00</td><td>Phố đi bộ Hồ Gươm</td><td>{gia_ve}</td><td>—</td><td><span class="pl gy">Nháp</span></td></tr><tr><td>Chung kết mùa Đông 2026</td><td>TP.HCM</td><td>14/03/2027 18:00</td><td>Phố đi bộ Nguyễn Huệ</td><td>{gia_ve}</td><td>—</td><td><span class="pl gy">Nháp</span></td></tr></tbody></table><div class="card"><h3>Vé và giá</h3><div class="g4"><div class="fd"><label>Giá vé</label><span class="inp">{gia_ve}</span></div><div class="fd"><label>Số vé</label><span class="inp">500</span></div><div class="fd"><label>Giờ mua sớm cho Premium</label><span class="inp">{gio_mua_som}</span></div><div class="fd"><label>Giảm cho Premium</label><span class="inp">{muc_giam}</span></div></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Danh sách sự kiện | Bảng | Có | Không |  |  |
| 2 | Thông tin sự kiện | Biểu mẫu | Có | Có |  | Tên (≤ 80 ký tự), ngày giờ, địa điểm, nội dung (≤ 1.000 ký tự), ảnh bìa. |
| 3 | Vé và giá | Biểu mẫu | Có | Có tới khi mở bán sớm | 99.000đ; 48 giờ; 20% | Giá 1.000–10.000.000đ; số vé 1–100.000; giờ mua sớm 0–168; giảm 0–50%. |
| 4 | Nút thao tác | Nút | Theo trạng thái | Không |  | Công bố, Dời lịch, Hủy sự kiện, Tạo sự kiện thay thế. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Công bố” | Nháp, đủ thông tin | Hiện ở APP-36. |
| AC-02 | Bấm “Dời lịch” | Chưa diễn ra | A1. |
| AC-03 | Bấm “Hủy sự kiện” | Chưa diễn ra | A2. |
| AC-04 | Bấm “Tạo sự kiện thay thế” | Sự kiện chính đã hủy | A3. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Thời gian | Mở bán sớm < mở bán công khai < giờ diễn ra. | MSG-A12-01 |
| V-02 | Tham số trong khoảng | Mục 3. | MSG-A12-01 |
| V-03 | Giới hạn sự kiện | BR-01. | MSG-A12-04 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A12-01 | Lỗi | Dòng lỗi |  | {Chi tiết lỗi}. Giá và ưu đãi bị khóa sau khi mở bán sớm. |  |
| MSG-A12-02 | Xác nhận | Popup | Dời lịch sự kiện? | Vé cũ giữ nguyên hiệu lực. {n} người có vé sẽ nhận thông báo và email. | Hủy, Dời lịch |
| MSG-A12-03 | Xác nhận | Popup | Hủy sự kiện? | {n} vé sẽ chuyển sang chờ hoàn tiền. Gõ tên sự kiện để xác nhận. | Không, Hủy sự kiện |
| MSG-A12-04 | Lỗi | Popup | Đã có sự kiện | Thành phố này đã có sự kiện hiệu lực trong mùa. | Đã hiểu |
| MSG-A12-05 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Sự kiện đã vào giai đoạn mở bán sớm | Mở biểu mẫu Vé và giá | Giá, giờ mua sớm, % giảm chỉ đọc |
| AT-02 | Sự kiện có 120 vé đã bán | Hủy sự kiện | 120 đơn chuyển Chờ hoàn tiền ở ADM-13; vé mua giá ưu đãi được gắn cờ bảo lưu; nhật ký ghi lý do |
| AT-03 | Thành phố đã có 1 sự kiện thay thế trong mùa | Tạo sự kiện thay thế thứ 2 | Hiện MSG-A12-04 |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Sự kiện, tham số giá, trạng thái, cờ sự kiện thay thế, nhật ký quản trị. |

## 12. Màn hình liên quan

- ADM-13 – Đơn hàng (file `ADM-13.md`)
- ADM-14 – Soát vé (file `ADM-14.md`)
- APP-35 – Thanh toán vé (giả lập) (file `APP-35.md`)
- APP-36 – Chung kết mùa (file `APP-36.md`)
- APP-38 – Vé của tôi (file `APP-38.md`)
- ADM-19 – Mùa chơi (file `ADM-19.md`)

# ADM-05 – Lịch nhiệm vụ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Nhiệm vụ
- **Màn hình làm gì:** Xếp nhiệm vụ cho từng tuần và từng thành phố.
- **Thành phần chính:** Lưới tuần × thành phố, mỗi ô tuần có 3 chỗ dễ/vừa/khó và 1 chỗ nhiệm vụ bí mật, kéo thả từ kho, cảnh báo chỗ còn trống.
- **Ghi chú từ danh sách màn hình:** 3 nhiệm vụ/tuần/thành phố. Tự phát hành lúc 00:00:00 ngày đầu tuần; hạn chót 23:59:59 ngày cuối tuần (QĐ-75).
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, V-01, V-02, V-03, V-04, V-05.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-05.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-05 |
| Tên màn hình | Lịch nhiệm vụ |
| Phân hệ | Web admin – Nhiệm vụ |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Nội dung |
| Màn hình trước | Menu Nhiệm vụ, ADM-03 |
| Màn hình tiếp theo | ADM-04 (bấm ô đã xếp) |
| Màn hình liên quan | APP-07, APP-09, ADM-19, ADM-08, ADM-09 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-05 xếp nhiệm vụ cho từng tuần và từng thành phố: chọn thành phố rồi chọn mùa của thành phố đó (QĐ-77), lưới các tuần của mùa (QĐ-74), mỗi ô tuần có 3 chỗ thường Dễ / Vừa / Khó và 1 chỗ Bí mật. Ở MVP chỗ Bí mật bị khóa (QĐ-65). Nhiệm vụ đã xếp tự phát hành 00:00:00 ngày đầu tuần chơi và đóng 23:59:59 ngày cuối tuần chơi, giờ Việt Nam (QĐ-75).

**Điều kiện trước**

- Có mùa ở ADM-19; kho ADM-03 có nhiệm vụ Sẵn sàng.

**Sự kiện kích hoạt**

- Mở menu Nhiệm vụ → Lịch nhiệm vụ.

**Kết quả sau khi hoàn thành**

- Lịch được lưu; đúng giờ phát hành, nhiệm vụ hiện ở APP-07.

## 3. Luồng xử lý

### Luồng chính

1. Hiển thị lưới các tuần của mùa × thành phố đang hoạt động; chỗ trống viền nét đứt; chỗ Bí mật hiện ổ khóa “Phát triển sau”.
2. Danh sách nhiệm vụ Sẵn sàng của thành phố đang chọn ở bên phải, có bộ lọc.
3. Kéo nhiệm vụ vào chỗ đúng độ khó; hệ thống kiểm tra V-01 tới V-05 khi thả.
4. Bấm “Lưu lịch”: lưu, ghi nhật ký quản trị, cập nhật trạng thái đề xuất gốc.

### Luồng thay thế – A1. Đổi / gỡ ở tuần chưa phát hành

1. Kéo đè hoặc bấm “×”.

### Luồng thay thế – A3. Bù nhiệm vụ cho tuần đang chạy (QĐ-78)

1. Kéo nhiệm vụ vào ô còn trống của tuần đang chạy, bấm “Lưu lịch”: xác nhận MSG-A05-08; lưu xong nhiệm vụ hiện ngay trên app, hạn làm vẫn là cuối tuần đó.

### Luồng thay thế – A2. Sao chép tuần (đã bỏ)

1. (đã bỏ, quyết định 10/12/2026) Một nhiệm vụ chỉ xếp một lần (BR-04). Muốn lặp lại nhiệm vụ thì nhân bản ở ADM-03 (A1, chọn được cả thành phố hiện tại) rồi kéo bản mới vào tuần.

### Luồng ngoại lệ – E1. Thả sai chỗ / vi phạm quy tắc

1. Từ chối thả, MSG-A05-01 tới MSG-A05-04.

### Luồng ngoại lệ – E2. Thiếu nhiệm vụ

1. Còn 60 giờ trở xuống là tới giờ bắt đầu tuần (tuần bắt đầu Thứ Hai thì là 12:00 Thứ Sáu trước đó) mà còn chỗ thường trống: ô có viền cảnh báo và đầu màn hiện banner MSG-A05-05. Email cho vai trò Nội dung: phát triển sau, vì máy chủ không có tác vụ tự chạy (QĐ-82).

### Luồng ngoại lệ – E3. Mất mạng

1. MSG-A05-06, giữ thay đổi chưa lưu.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi tuần mỗi thành phố đúng 3 nhiệm vụ thường: Dễ (+1), Vừa (+2), Khó (+3). |
| BR-02 | (đã bỏ) Không giới hạn nhiệm vụ tài trợ mỗi tuần và không kiểm tra đợt voucher khi xếp lịch; không bắt buộc tuần nào cũng có nhiệm vụ tài trợ (quyết định 04/12/2026). |
| BR-03 | Tuần đã kết thúc: chỉ xem. Tuần đang chạy: chỉ xếp thêm vào ô còn trống, ô đã có nhiệm vụ không đổi, không gỡ. Tuần chưa phát hành: sửa tự do. Mùa Nháp (ADM-19) chưa phát hành nên mọi tuần sửa tự do (QĐ-78). |
| BR-04 | Một nhiệm vụ chỉ xếp một lần trong toàn bộ các mùa (QĐ-52). Nhiệm vụ đã xếp ở mùa khác không hiện trong danh sách Sẵn sàng; muốn lặp lại thì nhân bản ở ADM-03 thành nhiệm vụ mới. |
| BR-05 | Phát hành tự động theo giờ máy chủ: mở 00:00:00 ngày đầu tuần, đóng 23:59:59 ngày cuối tuần (QĐ-75); nhắc nhiệm vụ tuần mới lúc 07:00 ngày đầu tuần do app tự đặt lịch trên máy (BR-03 của APP-39, QĐ-82). |
| BR-06 | Mọi thay đổi lịch ghi nhật ký quản trị (người sửa, thời gian, ô, cũ → mới). |
| BR-07 | Phạm vi MVP (QĐ-65): chỗ “Bí mật” ẩn khỏi lưới (khi làm thì hiện lại cột, đang khóa), không xếp được; đặc tả giữ để phát triển sau (tối đa 1 nhiệm vụ bí mật / tuần / thành phố, BR-01 của APP-10). |
| BR-08 | Lưới có dòng bấm để ẩn / hiện các tuần đã qua (mặc định hiện). Dưới ngày mỗi tuần ghi: “Đã qua · chỉ xem”, hoặc “Đang chạy”, “Đủ 3/3”, “n/3 đã xếp”. Ô đã xếp của tuần đang chạy và tuần sau tô màu theo độ khó. Ô trống của tuần đã qua ghi “Không có nhiệm vụ”. Khi kéo một nhiệm vụ, mọi ô nhận được nổi màu và ghi “Thả vào đây”. Đầu màn có tiến độ “x/y chỗ đã xếp” của mùa, tính cả thay đổi chưa lưu. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-05 – Lịch tuần của mùa đang chạy](images/ADM-05.jpg)

_Lịch tuần của mùa đang chạy_

### 5.1 Trạng thái: Lịch nhiệm vụ (`a05-grid`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it on">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Nhiệm vụ / <b>Lịch nhiệm vụ</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Lịch nhiệm vụ</h1><div class="sp"></div><span class="sel" style="width:220px">Mùa Đông 2026 (đang chạy)</span><span class="sel" style="width:120px">Hà Nội</span><span class="bt p">Lưu lịch</span></div><div style="display:grid;grid-template-columns:1fr 300px;gap:14px"><div class="card"><div class="wk"><div></div><div class="h">Dễ +1</div><div class="h">Vừa +2</div><div class="h">Khó +3</div><div class="w">Tuần 1</div><div class="c d1">Bún chả phố cổ</div><div class="c d2">Chè Nhà Mây</div><div class="c d3">Đạp xe Hồ Tây</div><div class="w">Tuần 2</div><div class="c d1">Cầu Long Biên</div><div class="c d2">Múa rối nước</div><div class="c d3">Leo núi Hàm Lợn</div><div class="w">Tuần 3</div><div class="c d1">Cà phê trứng</div><div class="c drop">Thả vào đây</div><div class="c e">Kéo nhiệm vụ vào</div><div class="w">Tuần 4</div><div class="c e">Kéo nhiệm vụ vào</div><div class="c e">Kéo nhiệm vụ vào</div><div class="c e">Kéo nhiệm vụ vào</div><div class="w">Tuần 5</div><div class="c e">Kéo nhiệm vụ vào</div><div class="c e">Kéo nhiệm vụ vào</div><div class="c e">Kéo nhiệm vụ vào</div></div><div class="mu" style="margin-top:8px">Tuần 6–12 cuộn xuống · Ô nhiệm vụ bí mật: 🔒 Phát triển sau (QĐ-65)</div></div><div class="card"><h3>Nhiệm vụ Sẵn sàng</h3><div style="display:flex;flex-direction:column;gap:8px"><span class="inp ph">🔍 Tìm</span><div class="card" style="padding:10px;display:flex;justify-content:space-between;align-items:center;cursor:grab"><span style="font-weight:600">⠿ Thử món ốc Hồ Tây</span><span class="pl yl">Vừa +2</span></div><div class="card" style="padding:10px;display:flex;justify-content:space-between;align-items:center;cursor:grab"><span style="font-weight:600">⠿ Ngắm hoàng hôn Hồ Tây</span><span class="pl gr">Dễ +1</span></div><div class="card" style="padding:10px;display:flex;justify-content:space-between;align-items:center;cursor:grab"><span style="font-weight:600">⠿ Chèo SUP Hồ Tây</span><span class="pl rd">Khó +3</span></div><div class="card" style="padding:10px;display:flex;justify-content:space-between;align-items:center;cursor:grab"><span style="font-weight:600">⠿ Đi chợ đêm Đồng Xuân</span><span class="pl yl">Vừa +2</span></div></div></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Chọn mùa | Danh sách chọn | Có | Có | Mùa đang chạy | Không liệt kê mùa đã kết thúc. Chưa chọn thì ô ghi “Chọn thành phố”, “Chọn mùa”; danh sách rỗng thì mở ra ghi rõ lý do (vd “Chưa có thành phố nào”). |
| 2 | Lưới tuần × thành phố | Lưới kéo thả | Khi có thành phố và mùa | Có |  | Chưa có thành phố, hoặc thành phố chưa có mùa để xếp: thay lưới và danh sách Sẵn sàng bằng thông báo, kèm nút mở Danh mục thành phố (ADM-18) / Mùa chơi (ADM-19) nếu vai trò có quyền; không có quyền thì nhắc nhờ Quản trị viên. |
| 3 | Danh sách nhiệm vụ Sẵn sàng | Bảng có lọc | Có | Không |  | Tiêu đề "Nhiệm vụ Sẵn sàng" kèm số lượng, không lặp tên thành phố (đã có ở ô Thành phố đầu trang). Lọc theo tên hoặc mã, độ khó, trạng thái Tất cả / Đã xếp / Chưa xếp (mặc định Tất cả, tính theo lịch đang sửa); số lượng theo kết quả đã lọc. Nhiệm vụ đã xếp ghi “Đã xếp ở tuần x”. |
| 4 | Nút “Lưu lịch” | Nút chính | Có | Không |  | Khóa khi không có thay đổi. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Kéo nhiệm vụ vào chỗ trống | Tuần chưa khóa (kể cả tuần đang chạy) | Kiểm tra V-01 tới V-05. |
| AC-05 | Bấm dấu “+” ở ô trống | Tuần chưa khóa | Mở popup chọn nhiệm vụ đúng độ khó chưa xếp, có ô tìm; chọn thì đặt vào ô (cách khác của kéo thả). |
| AC-02 | Bấm “×” | Tuần chưa phát hành, hoặc ô chưa lưu | Gỡ. |
| AC-03 | Bấm “Lưu lịch” | Có thay đổi | Lưu, ghi nhật ký. |
| AC-04 | Bấm vào nhiệm vụ (bất kỳ chỗ nào trên thẻ) ở ô đã xếp hoặc ở danh sách Sẵn sàng bên phải; nút “×” chỉ gỡ | Bất kỳ | Mở popup xem chi tiết nhiệm vụ (chỉ xem) ngay tại màn này, không rời trang nên không mất thay đổi chưa lưu. Popup chỉ xem, chỉ có nút “Đóng”; muốn sửa nhiệm vụ thì vào Kho nhiệm vụ (ADM-03 / ADM-04). Điểm +1 / +2 / +3 hiện nổi bật ở đầu cột Dễ / Vừa / Khó và trong từng ô. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Đúng độ khó, đúng thành phố |  | MSG-A05-01 |
| V-02 | Chỗ Bí mật | Khóa ở MVP. | MSG-A05-07 |
| MSG-A05-08 | Xác nhận | Popup | Thêm vào tuần đang chạy? | Nhiệm vụ sẽ hiện ngay trên app và không đổi được nữa. | Hủy, Lưu lịch |
| V-03 | (đã bỏ) |  |  |
| V-04 | Không trùng trong mùa, không dùng lại nhiệm vụ của mùa khác | BR-04. | MSG-A05-02, MSG-A05-03 |
| V-05 | Tuần chưa kết thúc; tuần đang chạy chỉ ô trống | BR-03. | MSG-A05-04 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A05-01 | Lỗi | Toast |  | Nhiệm vụ không đúng độ khó hoặc thành phố của ô. |  |
| MSG-A05-02 | Lỗi | Toast |  | Nhiệm vụ đã được xếp ở mùa khác, không dùng lại. Muốn lặp lại thì nhân bản nhiệm vụ. |  |
| MSG-A05-03 | Lỗi | Toast |  | Nhiệm vụ đã được xếp ở tuần {x} của mùa này. |  |
| MSG-A05-04 | Lỗi | Toast |  | Tuần đã phát hành, không đổi được lịch. |  |
| MSG-A05-05 | Cảnh báo | Viền ô + banner đầu màn |  | Tuần {x} ở {thành phố} còn thiếu nhiệm vụ {độ khó}. |  |
| MSG-A05-06 | Lỗi | Toast | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A05-07 | Thông báo | Toast |  | Nhiệm vụ bí mật sẽ có ở giai đoạn sau. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | (đã bỏ) |  |  |
| AT-02 | 23:59:59 ngày cuối tuần 4 | Đồng hồ máy chủ sang 00:00:00 ngày đầu tuần 5 | 3 nhiệm vụ tuần 5 hiện ở APP-07, ô tuần 5 bị khóa ở ADM-05 |
| AT-03 | Nhiệm vụ X đã phát hành tuần 2 ở Hà Nội | Xếp X vào tuần 7 Hà Nội | Web: X ghi đã xếp tuần 2, không kéo được từ danh sách. Máy chủ: yêu cầu lưu bị từ chối, trả MSG-A05-03 |
| AT-04 | Nhiệm vụ Y đã xếp ở mùa trước | Mở danh sách Sẵn sàng của mùa này; hoặc gọi API lưu Y vào mùa này | Y không hiện trong danh sách; API từ chối với MSG-A05-02 |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Lịch tuần, nhật ký quản trị. |

## 12. Yêu cầu phi chức năng riêng

- Lưới 12 tuần × 3 thành phố tải ≤ 2 giây.

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| schedule_save | Lưu lịch | Số ô thay đổi |

## 14. Màn hình liên quan

- ADM-03 – Kho nhiệm vụ (file `ADM-03.md`)
- ADM-04 – Tạo / sửa nhiệm vụ (file `ADM-04.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)
- ADM-19 – Mùa chơi (file `ADM-19.md`)
- ADM-08 – Nhà tài trợ (file `ADM-08.md`)
- ADM-09 – Voucher (file `ADM-09.md`)

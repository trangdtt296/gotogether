# ADM-06 – Hàng chờ đề xuất

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Nhiệm vụ
- **Màn hình làm gì:** Xem các đề xuất người chơi gửi.
- **Thành phần chính:** Bảng đề xuất, lọc theo trạng thái và thành phố, số đề xuất đang chờ.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-06 |
| Tên màn hình | Hàng chờ đề xuất |
| Phân hệ | Web admin – Nhiệm vụ |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Nội dung |
| Màn hình trước | Menu Nhiệm vụ |
| Màn hình tiếp theo | ADM-07 Duyệt đề xuất |
| Màn hình liên quan | APP-29, APP-31, APP-44 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-06 liệt kê đề xuất nhiệm vụ của người chơi theo bảng trạng thái dùng chung 4 trạng thái: Đã gửi, Cần bổ sung, Đã duyệt, Từ chối (QĐ-58).

**Sự kiện kích hoạt**

- Mở menu Nhiệm vụ → Hàng chờ đề xuất.

## 3. Luồng xử lý

### Luồng chính

1. Bảng đề xuất: tên, thành phố, người gửi, thời điểm gửi / gửi lại, trạng thái, số lần gửi lại. Không tự kiểm tra, không cảnh báo tên trùng (quyết định 19/12/2026).
2. Mặc định lọc trạng thái “Đã gửi”, cũ nhất trên cùng.
3. Bấm một dòng: mở ADM-07.

### Luồng thay thế – A1. Lọc

1. Lọc theo trạng thái, thành phố, khoảng thời gian (một ô “Ngày gửi”, chọn ngày đầu và ngày cuối trên cùng lịch đôi); tìm theo tên hoặc người gửi.

### Luồng ngoại lệ – E1. Mất mạng / máy chủ lỗi

1. MSG-A06-01 / MSG-A06-02.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Đúng 4 trạng thái của QĐ-58; không có trạng thái “Đang xem xét”. |
| BR-02 | Đề xuất đã rút (người chơi bấm Rút ở APP-44) không hiện trong hàng chờ nhưng vẫn đếm vào giới hạn tuần của người gửi. |
| BR-03 | Một đề xuất chỉ do 1 người xử lý tại một thời điểm: đang mở ở ADM-07 thì dòng hiện “Đang được {tên} xem”. Người mở sau chỉ xem, không ra quyết định được. ADM-07 báo còn mở mỗi 30 giây; quá 2 phút không báo thì gỡ đánh dấu. |

**Số chờ duyệt ở menu:** mục “Đề xuất nhiệm vụ” hiện số đề xuất “Đã gửi” (ví dụ (3)), bằng 0 thì ẩn. Cập nhật khi chuyển trang, quay lại tab hoặc sau khi ra quyết định; không tự hỏi máy chủ định kỳ để phiên vẫn hết hạn khi không thao tác (ADM-01 BR-05).

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-06 – Hàng chờ đề xuất](images/ADM-06.jpg)

_Hàng chờ đề xuất_

### 5.1 Trạng thái: Hàng chờ đề xuất (`a06-list`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it on">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Nhiệm vụ / <b>Đề xuất nhiệm vụ</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Hàng chờ đề xuất</h1><div class="sp"></div></div><div class="fl"><span class="sel">Trạng thái: Đã gửi</span><span class="sel">Thành phố: Tất cả</span><span class="inp ph" style="width:260px">🔍 Tìm theo tên đề xuất</span></div><table class="t"><thead><tr><th>Tên đề xuất</th><th>Thành phố</th><th>Người gửi</th><th>Gửi lúc</th><th>Trạng thái</th><th>Lần gửi lại</th></tr></thead><tbody><tr><td>Ăn kem Tràng Tiền</td><td>Hà Nội</td><td>minh.anh</td><td>25/11/2026 09:12</td><td><span class="pl bl">Đã gửi</span></td><td>0</td></tr><tr><td>Chụp ảnh phố đường tàu</td><td>Hà Nội</td><td>quang.h</td><td>26/11/2026 14:40</td><td><span class="pl bl">Đã gửi</span></td><td>1</td></tr><tr><td>Ngắm bình minh ở cầu Rồng</td><td>Đà Nẵng</td><td>thu.ng</td><td>27/11/2026 08:05</td><td><span class="pl bl">Đã gửi</span></td><td>0</td></tr><tr><td>Ăn cơm tấm Sài Gòn</td><td>TP.HCM</td><td>bao.le</td><td>28/11/2026 19:22</td><td><span class="pl bl">Đã gửi</span></td><td>0</td></tr><tr><td>Đi bộ phố đi bộ Nguyễn Huệ</td><td>TP.HCM</td><td>an.pham</td><td>29/11/2026 21:01</td><td><span class="pl bl">Đã gửi</span></td><td>2</td></tr></tbody></table><div class="pg">5 đề xuất đang chờ · cũ nhất trên cùng<b>‹</b><b class="on">1</b><b>2</b><b>3</b><b>›</b></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Bảng đề xuất | Bảng | Có | Không |  | “Gửi lúc” là lần gửi hoặc gửi lại gần nhất (giờ Việt Nam), dùng cho cả lọc theo ngày. Người gửi là tên hiển thị. Luôn xếp cũ nhất trên cùng, không đổi thứ tự được. |
| 2 | Bộ lọc | Bộ lọc | Có | Có | Đã gửi |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm dòng | Bất kỳ | Mở ADM-07. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A06-01 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A06-02 | Lỗi | Banner đầu trang | Hệ thống đang bận | Máy chủ chưa phản hồi. Bạn thử lại sau ít phút. | Thử lại |

## 9. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Người chơi vừa gửi lại đề xuất “Cần bổ sung” | Mở ADM-06 | Đề xuất hiện ở trạng thái Đã gửi, số lần gửi lại tăng 1 |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Đề xuất và lịch sử trạng thái. |

## 11. Màn hình liên quan

- ADM-07 – Duyệt đề xuất (file `ADM-07.md`)
- APP-29 – Gửi đề xuất nhiệm vụ (file `APP-29.md`)
- APP-31 – Đề xuất của tôi (file `APP-31.md`)
- APP-44 – Chi tiết đề xuất (file `APP-44.md`)

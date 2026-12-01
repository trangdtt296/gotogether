# ADM-09 – Voucher

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Tài trợ, Premium và vé
- **Màn hình làm gì:** Tạo voucher và quét mã tại quán.
- **Thành phần chính:** Tạo đợt voucher gắn với nhiệm vụ (giá trị, số lượng, hạn dùng); trang quét mã QR cho nhân viên quán, kèm ô nhập mã chữ số khi máy quét lỗi; trạng thái voucher gồm “Thu hồi do nhóm giải tán”.
- **Ghi chú từ danh sách màn hình:** Lần quét đầu tiên được ghi nhận; quét lại báo đã dùng kèm thời điểm lần đầu. Tài khoản “Nhân viên quán” chỉ quét được voucher của đúng nhà tài trợ đó (QĐ-63).
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, V-01, V-02, V-03, V-04, V-05, V-06.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-09 |
| Tên màn hình | Voucher |
| Phân hệ | Web admin – Tài trợ |
| Nền tảng | Web Desktop / Responsive (dùng được trên trình duyệt điện thoại, rộng từ 360 px); trang Quét voucher tối ưu cho điện thoại |
| Vai trò được phép truy cập | Quản trị, Tài trợ (đợt voucher); Nhân viên quán (chỉ trang Quét voucher, QĐ-63) |
| Màn hình trước | Menu Tài trợ, ADM-08 |
| Màn hình tiếp theo | ADM-10 |
| Màn hình liên quan | APP-20, APP-32, APP-33, ADM-23 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-09 có 2 phần: (1) Đợt voucher gắn với nhiệm vụ tài trợ, theo dõi đã phát, đã dùng, hết hạn, thu hồi; (2) trang Quét voucher cho nhân viên quán: quét QR hoặc nhập mã dự phòng trên APP-33 để xác nhận voucher đã dùng.

**Điều kiện trước**

- Nhà tài trợ có ở ADM-08; tài khoản Nhân viên quán được gắn với nhà tài trợ ở ADM-23.

**Sự kiện kích hoạt**

- Bấm “Tạo đợt voucher”; nhân viên quán mở trang Quét voucher.

**Kết quả sau khi hoàn thành**

- Đợt được tạo, hoặc voucher chuyển “Đã dùng”.

## 3. Luồng xử lý

### Luồng chính

1. Tạo đợt: chọn nhà tài trợ, nhiệm vụ tài trợ, ưu đãi, giá trị, số lượng, hạn dùng, điều kiện; bấm “Tạo đợt”.
2. Mỗi lần một nhóm hoàn thành nhiệm vụ tài trợ, máy chủ phát 1 voucher cho nhóm (BR-01 của APP-32) tới khi hết số lượng.
3. Quét: nhân viên quét QR bằng camera hoặc nhập mã chữ số 8 ký tự; hệ thống trả kết quả Hợp lệ / Đã dùng / Hết hạn / Không thuộc quán này / Thu hồi.
4. Hợp lệ: bấm “Xác nhận đã dùng”; voucher chuyển Đã dùng trong ví của mọi người có quyền (BR-02 của APP-32).

### Luồng thay thế – A1. Dừng phát đợt

1. Không phát thêm; voucher đã phát dùng tiếp tới hạn.

### Luồng thay thế – A2. Nhóm giải tán

1. Voucher chưa dùng của nhóm tự chuyển “Thu hồi do nhóm giải tán” (QĐ-55).

### Luồng ngoại lệ – E1. Đã dùng

1. MSG-A09-02 kèm thời điểm, quán lần đầu.

### Luồng ngoại lệ – E2. Sai nhà tài trợ

1. MSG-A09-03.

### Luồng ngoại lệ – E3. Mất mạng tại quầy

1. MSG-A09-05; không xác nhận ngoại tuyến.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi đợt gắn đúng 1 nhiệm vụ tài trợ và 1 nhà tài trợ. |
| BR-02 | Trạng thái voucher: Chưa dùng → Đã dùng; Chưa dùng → Hết hạn; Chưa dùng → Thu hồi do nhóm giải tán (QĐ-55); Chưa dùng → Thu hồi (lượt hoàn thành bị hủy ở ADM-15). |
| BR-03 | Lần quét hợp lệ đầu tiên được ghi nhận; quét lại báo Đã dùng kèm thời điểm lần đầu. |
| BR-04 | Nhân viên quán chỉ thấy trang Quét voucher, chỉ xác nhận voucher của đúng nhà tài trợ gắn với tài khoản; chỉ thấy ưu đãi, tên nhóm, hạn dùng (QĐ-63). |
| BR-05 | Mọi lần quét và xác nhận ghi nhật ký (tài khoản, thời gian, mã, kết quả). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Đợt voucher (`a09-list`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch phát hành tuần</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it on">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Tài trợ / <b>Voucher</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Đợt voucher</h1><div class="sp"></div><span class="bt s">Trang quét voucher</span><span class="bt p">+ Tạo đợt voucher</span></div><div class="fl"><span class="sel" style="width:200px">Nhà tài trợ: Tất cả</span><span class="sel">Trạng thái: Đang phát</span></div><table class="t"><thead><tr><th>Nhà tài trợ</th><th>Nhiệm vụ</th><th>Ưu đãi</th><th>Số lượng</th><th>Đã phát</th><th>Đã dùng</th><th>Thu hồi</th><th>Hạn dùng</th><th>Trạng thái</th></tr></thead><tbody><tr><td>Chè Nhà Mây</td><td>NV-0142 Thử món mới…</td><td>Giảm 20% hóa đơn</td><td>200</td><td>142</td><td>96</td><td>2</td><td>31/01/2027</td><td><span class="pl gr">Đang phát</span></td></tr><tr><td>Cà phê Phố Cũ</td><td>NV-0151 Cà phê trứng</td><td>Tặng 1 bánh flan</td><td>100</td><td>58</td><td>31</td><td>0</td><td>15/02/2027</td><td><span class="pl gr">Đang phát</span></td></tr><tr><td>Mì Quảng Bà Mua</td><td>NV-0102 Mì Quảng</td><td>Giảm 15.000đ</td><td>150</td><td>150</td><td>124</td><td>1</td><td>30/11/2026</td><td><span class="pl gy">Hết hạn</span></td></tr></tbody></table></div></div></div>
```

### 5.2 Trạng thái: Trang quét voucher (Nhân viên quán, trên điện thoại) (`a09-scan`)

```html
<div class="aw mob"><div class="mh">GoTogether · Quét voucher<span style="margin-left:auto;font-weight:500;font-size:12px">Chè Nhà Mây</span></div><div style="padding:16px;display:flex;flex-direction:column;gap:12px"><div style="height:250px;border-radius:14px;background:#111;position:relative;display:grid;place-items:center"><div style="width:170px;height:170px;border:3px solid #fff;border-radius:16px"></div><span style="position:absolute;bottom:10px;color:#fff;font-size:12px">Đưa mã QR vào khung</span></div><div class="fd"><label>Hoặc nhập mã 8 ký tự</label><span class="inp">GT7K2M9Q</span></div><div class="nt ok" style="flex-direction:column;gap:4px"><b style="font-size:15px">✓ Voucher hợp lệ</b><span>Giảm 20% hóa đơn · Nhóm “Đi Đâu Đó” · hạn 31/01/2027</span></div><span class="bt p" style="justify-content:center;height:46px">Xác nhận đã dùng</span></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Bảng đợt voucher | Bảng | Quản trị, Tài trợ | Không |  | Nhà tài trợ, nhiệm vụ, ưu đãi, số lượng, đã phát, đã dùng, thu hồi, hạn. |
| 2 | Biểu mẫu tạo đợt | Biểu mẫu | Khi tạo | Có |  | Ưu đãi (≤ 60 ký tự), giá trị, số lượng (1–10.000), hạn dùng, điều kiện (≤ 300 ký tự). |
| 3 | Trang Quét | Camera + ô nhập mã | Có | Có | Camera bật sẵn | Ô mã 8 ký tự. |
| 4 | Thẻ kết quả | Thẻ màu | Sau khi quét | Không |  | Nút “Xác nhận đã dùng” khi hợp lệ. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Tạo đợt” | Hợp lệ | Tạo đợt. |
| AC-02 | Quét / nhập mã | Trang Quét | Hiện kết quả. |
| AC-03 | Bấm “Xác nhận đã dùng” | Kết quả Hợp lệ | Đánh dấu Đã dùng. |
| AC-04 | Bấm “Dừng phát” | Đợt đang phát | A1. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Nhiệm vụ tài trợ đúng nhà tài trợ |  | MSG-A09-01 |
| V-02 | Hạn dùng sau ngày kết thúc tuần phát hành |  | MSG-A09-01 |
| V-03 | Số lượng 1–10.000 |  | MSG-A09-01 |
| V-04 | Mã tồn tại, còn hạn |  | MSG-A09-04 |
| V-05 | Chưa dùng, chưa thu hồi |  | MSG-A09-02 |
| V-06 | Đúng nhà tài trợ của tài khoản quét | BR-04. | MSG-A09-03 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A09-01 | Lỗi | Dòng lỗi |  | Thông tin đợt voucher chưa hợp lệ: {chi tiết}. |  |
| MSG-A09-02 | Lỗi | Thẻ cam | Đã dùng | Voucher đã dùng lúc {giờ} {ngày} tại {quán}. |  |
| MSG-A09-03 | Lỗi | Thẻ đỏ | Không thuộc quán này | Voucher này của nhà tài trợ khác. |  |
| MSG-A09-04 | Lỗi | Thẻ đỏ | Không hợp lệ | Mã không tồn tại hoặc đã hết hạn. |  |
| MSG-A09-05 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Voucher V của nhóm đã dùng lúc 10:00 | Nhân viên quán quét V lúc 10:30 | Thẻ cam MSG-A09-02 kèm 10:00, không có nút xác nhận |
| AT-02 | Tài khoản Nhân viên quán gắn quán A | Quét voucher của quán B | Thẻ đỏ MSG-A09-03 |
| AT-03 | Nhóm có voucher chưa dùng | Trưởng nhóm giải tán nhóm ở APP-16 | Voucher chuyển “Thu hồi do nhóm giải tán”; quét báo Thu hồi |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Đợt voucher, voucher (mã, nhóm, người có quyền, trạng thái, thời điểm dùng, quán), nhật ký quét. |

## 12. Yêu cầu phi chức năng riêng

- Kết quả quét ≤ 2 giây trên mạng 4G.

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| voucher_scan | Quét voucher | Kết quả |

## 14. Màn hình liên quan

- ADM-08 – Nhà tài trợ (file `ADM-08.md`)
- ADM-10 – Báo cáo nhà tài trợ (file `ADM-10.md`)
- APP-20 – Hoàn thành nhiệm vụ (file `APP-20.md`)
- APP-32 – Ví voucher (file `APP-32.md`)
- APP-33 – Chi tiết voucher (file `APP-33.md`)
- ADM-23 – Tài khoản quản trị (file `ADM-23.md`)

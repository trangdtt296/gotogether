# ADM-17 – Nhóm

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cộng đồng và kiểm duyệt
- **Màn hình làm gì:** Tra cứu nhóm.
- **Thành phần chính:** Thành viên, tem, điểm mùa, trạng thái Premium.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, V-01, V-02.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-17 |
| Tên màn hình | Nhóm |
| Phân hệ | Web admin – Cộng đồng và kiểm duyệt |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Kiểm duyệt |
| Màn hình trước | Menu Cộng đồng, ADM-16 |
| Màn hình tiếp theo | ADM-16 (bấm thành viên) |
| Màn hình liên quan | APP-15, APP-16, APP-27 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-17 tra cứu nhóm: thông tin, thành viên, trưởng nhóm, điểm mùa, hạng, lượt hoàn thành, tem, voucher; đổi tên hoặc ẩn ảnh nhóm vi phạm.

**Sự kiện kích hoạt**

- Mở menu Cộng đồng → Nhóm.

## 3. Luồng xử lý

### Luồng chính

1. Vào màn thấy danh sách mọi nhóm (nhóm hoạt động trước, mới tạo trước). Tìm theo một phần tên nhóm hoặc đủ mã nhóm 6 ký tự, lọc theo thành phố. Chỉ một nhóm khớp từ khóa thì mở luôn chi tiết; không có thì MSG-A17-04.
2. Chi tiết: ảnh, tên, thành phố, ngày tạo, trạng thái (Hoạt động / Đã giải tán), thành viên (1–10, đánh dấu trưởng nhóm), yêu cầu chờ duyệt, điểm và hạng mùa hiện tại, hạng ở các mùa đã chốt, số lượt hoàn thành, số tem đã trao, lịch sử lượt hoàn thành kèm ảnh kép của từng lượt (AC-02, BR-06). Voucher phát triển sau (quyết định ngày 04/12/2026).

### Luồng thay thế – A1. Xử lý tên / ảnh nhóm vi phạm

1. Bấm “Đặt lại tên” (tên mới do admin nhập) hoặc “Ẩn ảnh nhóm” (dùng avatar mặc định), nhập lý do (V-02) trong hộp thoại rồi xác nhận.
2. Tên hoặc ảnh đổi ngay trên app. Trưởng nhóm nhận MSG-39-13 (đổi tên) hoặc MSG-39-14 (ẩn ảnh). Ghi nhật ký quản trị kèm lý do; đổi tên ghi cả tên cũ và tên mới.
3. Trưởng nhóm vẫn đổi được tên, ảnh khác ở APP-16 (BR-05).

### Luồng ngoại lệ – E1. Mất mạng

1. MSG-A17-01 bằng toast. Đang nhập trong hộp thoại thì hộp thoại vẫn mở, giữ nội dung đã nhập.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Nhóm có 1–10 thành viên, cần tối thiểu 2 để làm nhiệm vụ (QĐ-20 sửa đổi). |
| BR-02 | Nhóm đã giải tán chỉ xem; vẫn hiện ở bảng xếp hạng đã chốt (QĐ-59). Nhóm giải tán trước lúc mùa kết thúc thì không có hạng ở mùa đó (APP-27 BR-10). |
| BR-03 | Admin không thêm / xóa thành viên thay trưởng nhóm; chỉ xử lý nội dung vi phạm. |
| BR-04 | Phạm vi MVP (QĐ-65): không có cột Premium hay nhiệm vụ bí mật. |
| BR-05 | (Người dùng chốt 24/12/2026) Thông báo cho trưởng nhóm luôn gửi, không tắt được (BR-05 của APP-39). Lý do chỉ đội vận hành thấy. Sau khi bị xử lý, trưởng nhóm được tự đổi tên, đổi ảnh ngay; tái phạm thì admin xử lý tiếp hoặc khóa tài khoản (ADM-16). |
| BR-06 | (Người dùng chốt 28/12/2026: admin phải xem được ảnh của nhóm đã hoàn thành nhiệm vụ) Người có quyền ADM-17 xem được ảnh kép của mọi lượt, kể cả lượt bị hủy và nhóm đã giải tán; chỉ xem, không cần có báo cáo. Ảnh đã ẩn ở ADM-15 (vi phạm hoặc yêu cầu gỡ ảnh có mặt mình) ghi “Đã ẩn”, không mở được ở đây. Cần ẩn ảnh, hủy lượt thì xử lý ở ADM-15. Ảnh chỉ phát qua API có quyền, không lưu đệm. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Chi tiết nhóm (`a17-group`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it on">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cộng đồng / <b>Nhóm</b></div><div class="us"><span class="pl gy">Kiểm duyệt</span><span>kiemduyet.01@gotogether.vn</span><div class="av">LH</div></div></div><div class="ct"><div class="hd"><h1>Nhóm</h1><div class="sp"></div><span class="inp ph" style="width:260px">🔍 Tên nhóm hoặc mã 6 ký tự</span><span class="sel">Hà Nội</span></div><div style="display:grid;grid-template-columns:330px 1fr;gap:14px"><div class="card"><div class="pho" style="height:120px;margin-bottom:12px">Ảnh nhóm</div><div style="font:900 18px Nunito,sans-serif">Đi Đâu Đó</div><div class="mu" style="margin-bottom:10px">Mã K7Q2MX · Hà Nội · tạo 12/09/2026</div><dl class="dl" style="grid-template-columns:110px 1fr"><dt>Trạng thái</dt><dd><span class="pl gr">Hoạt động</span></dd><dt>Thành viên</dt><dd>4 / 10</dd><dt>Điểm mùa</dt><dd>18 · hạng 7 Hà Nội</dd><dt>Chờ duyệt</dt><dd>1 yêu cầu</dd></dl><div class="fl" style="margin-top:12px"><span class="bt g">Đặt lại tên</span><span class="bt d">Ẩn ảnh nhóm</span></div></div><div style="display:flex;flex-direction:column;gap:10px"><div class="tabs"><span class="on">Thành viên</span><span class="">Lượt hoàn thành</span><span class="">Voucher</span></div><table class="t"><thead><tr><th>Thành viên</th><th>Vai trò</th><th>Vào nhóm</th><th>Lượt tham gia</th></tr></thead><tbody><tr><td>Minh Anh (@minh.anh)</td><td><span class="pl yl">Trưởng nhóm</span></td><td>12/09/2026</td><td>9</td></tr><tr><td>Quang Huy (@quang.h)</td><td>Thành viên</td><td>13/09/2026</td><td>8</td></tr><tr><td>Thu Nguyễn (@thu.ng)</td><td>Thành viên</td><td>20/09/2026</td><td>6</td></tr><tr><td>Bảo Lê (@bao.le)</td><td>Thành viên</td><td>02/10/2026</td><td>5</td></tr></tbody></table></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Ô tìm, bộ lọc, danh sách | Ô nhập, ô chọn, nút “Tìm kiếm”, bảng | Có | Có | Trống, “Tất cả” thành phố | Bảng: tên và mã nhóm, thành phố, trưởng nhóm, số thành viên, ngày tạo, trạng thái. Từ khóa, thành phố và nhóm đang mở nằm trên địa chỉ trang. |
| 2 | Chi tiết nhóm | Khối chỉ đọc + tab | Khi mở một nhóm | Không | Tab Thành viên | Tab Thành viên (bấm tên mở ADM-16) và Lượt hoàn thành. Nhóm đã giải tán hiện thành viên lúc giải tán. Mỗi lượt hoàn thành có nút “Xem ảnh”; ảnh đã ẩn thì ghi “Đã ẩn” (BR-06). |
| 3 | Nút Đặt lại tên, Ẩn ảnh nhóm | Nút | Khi nhóm hoạt động; Ẩn ảnh chỉ khi nhóm đang có ảnh | Không |  | Mở hộp thoại nhập tên mới, lý do. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Đặt lại tên” / “Ẩn ảnh nhóm” | Nhóm hoạt động | A1. |
| AC-02 | Bấm “Xem ảnh” ở một lượt hoàn thành | Ảnh chưa bị ẩn | Phóng to ảnh kép vừa khít màn hình, chỉ có ảnh, không cuộn. Đóng bằng nút X nằm trên ảnh, giữa cạnh dưới, phím Esc hoặc bấm ra ngoài ảnh. Tải ảnh lỗi thì báo ngay tại chỗ. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Tên mới | Theo quy tắc tên nhóm của APP-12. | MSG-A17-02 |
| V-02 | Lý do | 10–300 ký tự. | MSG-A17-03 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A17-01 | Lỗi | Toast | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A17-02 | Lỗi | Dòng lỗi |  | Tên nhóm chưa hợp lệ theo quy tắc APP-12. |  |
| MSG-A17-03 | Lỗi | Dòng lỗi |  | Bạn nhập lý do (10–300 ký tự). |  |
| MSG-A17-04 | Thông báo | Khung |  | Không tìm thấy nhóm phù hợp. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Mùa 1 đã chốt và có hạng của nhóm, sau đó nhóm giải tán | Mở chi tiết nhóm | Trạng thái Đã giải tán, vẫn thấy hạng ở bảng đã chốt, không có nút sửa |
| AT-02 | Nhóm hoạt động có tên phản cảm | Đặt lại tên, nhập lý do | Tên đổi ngay; chỉ trưởng nhóm nhận MSG-39-13 dù đã tắt công tắc; nhật ký có tên cũ, tên mới, lý do |
| AT-03 | Nhóm hoạt động có ảnh phản cảm | Ẩn ảnh nhóm, nhập lý do | App dùng ảnh mặc định; chỉ trưởng nhóm nhận MSG-39-14; nút Ẩn ảnh nhóm không còn |
| AT-04 | Nhóm có một lượt còn ảnh và một lượt ảnh đã ẩn | Mở tab Lượt hoàn thành, bấm “Xem ảnh” | Thấy ảnh kép của lượt đầu; lượt sau ghi “Đã ẩn”, không mở được; vai trò không có quyền ADM-17 không tải được ảnh (BR-06) |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Nhóm, thành viên, yêu cầu chờ duyệt, điểm, bảng đã chốt, lượt hoàn thành, tem. |

## 12. Màn hình liên quan

- ADM-16 – Người dùng (file `ADM-16.md`)
- APP-15 – Chi tiết nhóm (file `APP-15.md`)
- APP-16 – Quản lý nhóm (file `APP-16.md`)
- APP-27 – Bảng xếp hạng (file `APP-27.md`)

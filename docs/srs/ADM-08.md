# ADM-08 – Nhà tài trợ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Tài trợ, Premium và vé
- **Màn hình làm gì:** Quản lý danh sách nhà tài trợ.
- **Thành phần chính:** Bảng nhà tài trợ; tạo/sửa tên, thành phố, người liên hệ, thời hạn hợp tác.
- **Ghi chú từ danh sách màn hình:** MVP: 10 nhà tài trợ cho cả 3 thành phố.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, V-01, V-02.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-08 |
| Tên màn hình | Nhà tài trợ |
| Phân hệ | Web admin – Tài trợ |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Tài trợ |
| Màn hình trước | Menu Tài trợ |
| Màn hình tiếp theo | ADM-09 Voucher, ADM-10 Báo cáo nhà tài trợ |
| Màn hình liên quan | ADM-04 (gắn nhiệm vụ tài trợ), ADM-23 (tài khoản Nhân viên quán) |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-08 quản lý danh sách nhà tài trợ (MVP dự kiến khoảng 10 quán, đơn vị): thông tin liên hệ, thành phố, hợp đồng, trạng thái.

**Sự kiện kích hoạt**

- Mở menu Tài trợ → Nhà tài trợ.

## 3. Luồng xử lý

### Luồng chính

1. Bảng nhà tài trợ: tên, thành phố, địa chỉ, người liên hệ, email (mọi định dạng hợp lệ), số điện thoại liên hệ của quán, thời hạn hợp đồng, trạng thái (Đang hợp tác / Tạm dừng / Kết thúc), số đợt voucher.
2. Bấm “Thêm nhà tài trợ” hoặc một dòng: biểu mẫu tạo / sửa.

### Luồng thay thế – A1. Tạm dừng / kết thúc

1. Đổi trạng thái: không gắn được vào nhiệm vụ mới; đợt voucher đang phát vẫn chạy tới hạn trừ khi dừng phát ở ADM-09.

### Luồng ngoại lệ – E1. Dữ liệu chưa hợp lệ

1. MSG-A08-01.

### Luồng ngoại lệ – E2. Mất mạng

1. MSG-A08-02.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi nhà tài trợ thuộc 1 hoặc nhiều thành phố; nhiệm vụ tài trợ chỉ gắn nhà tài trợ cùng thành phố. |
| BR-02 | Không xóa nhà tài trợ đã có đợt voucher; chỉ đổi trạng thái Kết thúc. |
| BR-03 | Thông tin liên hệ của nhà tài trợ chỉ vai trò Quản trị và Tài trợ xem. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Danh sách nhà tài trợ (`a08-list`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch phát hành tuần</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it on">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Tài trợ / <b>Nhà tài trợ</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Nhà tài trợ</h1><div class="sp"></div><span class="bt p">+ Thêm nhà tài trợ</span></div><div class="fl"><span class="inp ph" style="width:240px">🔍 Tìm theo tên</span><span class="sel">Thành phố: Tất cả</span><span class="sel">Trạng thái: Đang hợp tác</span></div><table class="t"><thead><tr><th>Tên</th><th>Thành phố</th><th>Người liên hệ</th><th>Email</th><th>Điện thoại quán</th><th>Hợp đồng</th><th>Trạng thái</th><th>Đợt voucher</th></tr></thead><tbody><tr><td>Chè Nhà Mây</td><td>Hà Nội</td><td>Nguyễn Hà</td><td>ha@nhamay.vn</td><td>024 3826 xxxx</td><td>11/2026 – 01/2027</td><td><span class="pl gr">Đang hợp tác</span></td><td>2</td></tr><tr><td>Cà phê Phố Cũ</td><td>Hà Nội</td><td>Trần Minh</td><td>minh.tran@gmail.com</td><td>024 3828 xxxx</td><td>11/2026 – 02/2027</td><td><span class="pl gr">Đang hợp tác</span></td><td>1</td></tr><tr><td>Bánh mì Cô Ba</td><td>TP.HCM</td><td>Lê Ba</td><td>coba@outlook.com</td><td>028 3822 xxxx</td><td>12/2026 – 02/2027</td><td><span class="pl yl">Tạm dừng</span></td><td>0</td></tr><tr><td>Mì Quảng Bà Mua</td><td>Đà Nẵng</td><td>Phạm Mua</td><td>bamua@yahoo.com</td><td>0236 382 xxxx</td><td>09/2026 – 11/2026</td><td><span class="pl gy">Kết thúc</span></td><td>3</td></tr></tbody></table></div></div></div>
```

### 5.2 Trạng thái: Thêm / sửa nhà tài trợ (`a08-form`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch phát hành tuần</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it on">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Tài trợ / <b>Nhà tài trợ</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Nhà tài trợ</h1><div class="sp"></div><span class="bt p">+ Thêm nhà tài trợ</span></div><table class="t"><thead><tr><th>Tên</th><th>Thành phố</th><th>Trạng thái</th></tr></thead><tbody><tr><td>Chè Nhà Mây</td><td>Hà Nội</td><td><span class="pl gr">Đang hợp tác</span></td></tr><tr><td>Cà phê Phố Cũ</td><td>Hà Nội</td><td><span class="pl gr">Đang hợp tác</span></td></tr></tbody></table></div></div><div class="dw"><h2>Thêm nhà tài trợ</h2><div class="fd"><label>Tên</label><span class="inp">Kem Tràng Tiền</span><span class="hn">Tối đa 80 ký tự</span></div><div class="g2"><div class="fd"><label>Thành phố</label><span class="sel">Hà Nội</span></div><div class="fd"><label>Trạng thái</label><span class="sel">Đang hợp tác</span></div></div><div class="fd"><label>Địa chỉ</label><span class="inp">35 Tràng Tiền, Hoàn Kiếm</span></div><div class="g2"><div class="fd"><label>Người liên hệ</label><span class="inp">Vũ Lan</span></div><div class="fd"><label>Điện thoại quán</label><span class="inp">024 3825 xxxx</span></div></div><div class="fd"><label>Email</label><span class="inp">lan.vu@kemtrangtien.vn</span><span class="hn">Mọi định dạng email hợp lệ (QĐ-43)</span></div><div class="g2"><div class="fd"><label>Bắt đầu hợp đồng</label><span class="inp">01/12/2026</span></div><div class="fd"><label>Kết thúc hợp đồng</label><span class="inp">31/03/2027</span></div></div><div class="fd"><label>Logo</label><div class="dz">Tải logo PNG / SVG</div></div><div class="fl" style="justify-content:flex-end;margin-top:auto"><span class="bt g">Hủy</span><span class="bt p">Lưu</span></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Bảng nhà tài trợ | Bảng | Có | Không |  |  |
| 2 | Biểu mẫu | Biểu mẫu | Khi tạo / sửa | Có |  | Tên (≤ 80 ký tự), thành phố, địa chỉ, người liên hệ, email, số điện thoại quán, logo, hợp đồng (ngày bắt đầu, kết thúc), ghi chú. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Lưu” | Hợp lệ | Lưu nhà tài trợ. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Tên, thành phố, email | Bắt buộc; email đúng định dạng. | MSG-A08-01 |
| V-02 | Ngày hợp đồng | Ngày kết thúc sau ngày bắt đầu. | MSG-A08-01 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A08-01 | Lỗi | Dòng lỗi |  | {Chi tiết lỗi}. |  |
| MSG-A08-02 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Nhà tài trợ đã có 2 đợt voucher | Bấm Xóa | Không có nút Xóa; chỉ đổi được trạng thái Kết thúc |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Nhà tài trợ, hợp đồng, trạng thái. |

## 12. Màn hình liên quan

- ADM-09 – Voucher (file `ADM-09.md`)
- ADM-10 – Báo cáo nhà tài trợ (file `ADM-10.md`)
- ADM-04 – Tạo / sửa nhiệm vụ (file `ADM-04.md`)
- ADM-23 – Tài khoản quản trị (file `ADM-23.md`)

# ADM-13 – Đơn hàng

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Tài trợ, Premium và vé
- **Màn hình làm gì:** Xem đơn vé và giao dịch Premium, xác nhận hoàn tiền vé.
- **Thành phần chính:** Bảng đơn: người mua, sản phẩm, số tiền, nguồn giảm giá, trạng thái; giao dịch Premium từ cửa hàng (6 trạng thái); nút Xác nhận đã hoàn tiền cho vé của sự kiện bị hủy.
- **Ghi chú từ danh sách màn hình:** Đơn vé giả lập trong bản demo; cổng thanh toán và đối soát áp dụng khi vận hành thật (QĐ-60).
- **Phiên bản SRS:** 1.2 · Phát triển sau (QĐ-65) – Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

> ⚠️ **PHÁT TRIỂN SAU (QĐ-65).** Tạm hoãn sang giai đoạn sau theo QĐ-65 (chức năng liên quan đến tiền). Đặc tả bên dưới được giữ nguyên để phát triển sau, không xóa. Ở MVP: không có đơn Premium hay đơn vé, chưa làm ADM-13.
> Không code chức năng thu tiền / hoàn tiền của màn hình này ở MVP. Chỉ làm phần ghi trong câu “Ở MVP” (nếu có) và để chỗ nối sẵn.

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
| Mã màn hình | ADM-13 |
| Tên màn hình | Đơn hàng |
| Phân hệ | Web admin – Premium và vé |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị |
| Màn hình trước | Menu Premium và vé, ADM-12 |
| Màn hình tiếp theo | ADM-16 (bấm tên người mua) |
| Màn hình liên quan | APP-34, APP-35, APP-38, ADM-11 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-13 tra cứu đơn vé và giao dịch Premium, và là nơi đội vận hành xác nhận đã hoàn tiền cho vé của sự kiện bị hủy. Đơn vé gắn nhãn “Giả lập (demo)” hoặc “Vận hành thật” theo QĐ-60.

**Sự kiện kích hoạt**

- Mở menu Premium và vé → Đơn hàng.

## 3. Luồng xử lý

### Luồng chính

1. Tab “Đơn vé”: mã đơn, nhãn Giả lập / Vận hành thật, người mua, sự kiện, giá vé, mức giảm và nguồn giảm (Premium / cờ bảo lưu), số tiền, phương thức, thời điểm, trạng thái (Giữ chỗ, Đã thanh toán, Hết giữ chỗ, Thất bại, Chờ hoàn tiền, Đã hoàn tiền).
2. Tab “Giao dịch Premium” (chỉ xem): mã giao dịch gốc, nền tảng, gói, trạng thái theo 6 trạng thái (BR-07 của APP-34), ngày hết hạn, lịch sử thông báo cửa hàng.
3. Lọc theo thời gian, sự kiện, trạng thái; tìm theo mã đơn, email (mọi định dạng).

### Luồng thay thế – A1. Xác nhận hoàn tiền

1. Lọc “Chờ hoàn tiền”, chọn đơn, bấm “Xác nhận đã hoàn tiền”, nhập mã giao dịch hoàn của cổng (vận hành thật) hoặc ghi chú (giả lập); xác nhận MSG-A13-01.
2. Đơn chuyển “Đã hoàn tiền”; người mua nhận thông báo luôn gửi “Đã hoàn tiền vé” kèm email; ghi nhật ký quản trị.

### Luồng ngoại lệ – E1. Mất mạng

1. MSG-A13-02.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Số tiền hoàn luôn bằng số tiền đã thanh toán của đơn (BR-05 của APP-38). |
| BR-02 | Giao dịch Premium chỉ đọc; hoàn tiền Premium do Apple / Google xử lý (QĐ-54). |
| BR-03 | Đơn giả lập không có giao dịch tiền thật. (Áp dụng khi vận hành thật) Đối soát tự động hằng ngày với cổng thanh toán, đơn lệch gắn cờ đỏ (QĐ-60). |
| BR-04 | Xác nhận hoàn tiền bắt buộc ghi nhật ký quản trị (NFR-08 mục 7). |
| BR-05 | Đơn của tài khoản đã xóa hiện “Deleted_User_#xxxx” sau khi ẩn danh hóa; đơn chờ hoàn tiền giữ liên kết tới khi hoàn xong (BR-08 của APP-38). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Đơn hàng (phát triển sau) (`a13-orders`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch phát hành tuần</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it on">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Tài trợ / <b>Đơn hàng</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Đơn hàng</h1><div class="sp"></div></div><div class="nt wr">⚠ Phát triển sau (QĐ-65).</div><div class="tabs"><span class="on">Đơn vé</span><span class="">Giao dịch Premium</span></div><div class="fl"><span class="inp ph" style="width:240px">🔍 Mã đơn, email</span><span class="sel">Trạng thái: Chờ hoàn tiền</span></div><table class="t"><thead><tr><th>Mã đơn</th><th>Người mua</th><th>Sự kiện</th><th>Số tiền</th><th>Thời điểm</th><th>Trạng thái</th><th></th></tr></thead><tbody><tr><td>DV-000231</td><td>an.pham@gmail.com</td><td>Chung kết HN</td><td>{gia_sau_giam}</td><td>02/03/2027 10:12</td><td><span class="pl yl">Chờ hoàn tiền</span></td><td><span class="bt s">Xác nhận đã hoàn tiền</span></td></tr><tr><td>DV-000230</td><td>bao.le@outlook.com</td><td>Chung kết HN</td><td>{gia_ve}</td><td>02/03/2027 09:55</td><td><span class="pl gr">Đã thanh toán</span></td><td></td></tr></tbody></table></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Tab Đơn vé / Giao dịch Premium | Thanh tab | Có | Có | Đơn vé |  |
| 2 | Bộ lọc, ô tìm | Bộ lọc | Có | Có |  |  |
| 3 | Bảng đơn | Bảng | Có | Không |  |  |
| 4 | Nút “Xác nhận đã hoàn tiền” | Nút chính | Khi chọn đơn Chờ hoàn tiền | Không |  |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Xác nhận đã hoàn tiền” | Đơn Chờ hoàn tiền | A1. |
| AC-02 | Bấm “Xuất CSV” | Bất kỳ | Tải danh sách đang lọc. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Đơn ở trạng thái Chờ hoàn tiền |  | Nút khóa |
| V-02 | Mã giao dịch hoàn | Bắt buộc với đơn Vận hành thật. | MSG-A13-03 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A13-01 | Xác nhận | Popup | Xác nhận đã hoàn tiền? | {n} đơn, tổng {số tiền}. Người mua sẽ nhận thông báo và email. | Hủy, Xác nhận |
| MSG-A13-02 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A13-03 | Lỗi | Dòng lỗi |  | Nhập mã giao dịch hoàn của cổng thanh toán. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Đơn vé 79.200đ ở trạng thái Chờ hoàn tiền | Xác nhận đã hoàn tiền | Đơn chuyển Đã hoàn tiền, số tiền hoàn 79.200đ, người mua nhận thông báo và email, nhật ký ghi người xác nhận |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Đơn vé, giao dịch Premium, nhật ký quản trị. |

## 12. Màn hình liên quan

- ADM-12 – Sự kiện chung kết (file `ADM-12.md`)
- ADM-16 – Người dùng (file `ADM-16.md`)
- APP-34 – Giới thiệu Premium (file `APP-34.md`)
- APP-35 – Thanh toán vé (giả lập) (file `APP-35.md`)
- APP-38 – Vé của tôi (file `APP-38.md`)
- ADM-11 – Gói Premium (phát triển sau, QĐ-65) (file `ADM-11.md`)

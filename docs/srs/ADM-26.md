# ADM-26 – Điều khoản và chính sách

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 02/12/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cấu hình
- **Màn hình làm gì:** Quản lý phiên bản Điều khoản, Chính sách quyền riêng tư và Chính sách dữ liệu nhạy cảm.
- **Thành phần chính:** Danh sách phiên bản, tạo phiên bản mới (nội dung, tóm tắt thay đổi, ngày hiệu lực, hỏi đồng ý lại), xem trước.
- **Ghi chú từ danh sách màn hình:** Phiên bản hỏi đồng ý lại thì app hiện bảng đồng ý (QĐ-45, QĐ-67).
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 (màn hình mới, QĐ-67); CR-01 (QĐ-71): app kiểm tra điều khoản ở APP-07 · cập nhật 02/12/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, V-01, V-02.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-26 |
| Tên màn hình | Điều khoản và chính sách |
| Phân hệ | Web admin – Cấu hình |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị |
| Màn hình trước | Menu Cấu hình |
| Màn hình tiếp theo | — |
| Màn hình liên quan | APP-07 (A8, BR-14: kiểm tra điều khoản khi vào app, QĐ-71), APP-03 (A10, BR-10), APP-49 (BR-09), ADM-24 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-26 quản lý phiên bản của 2 văn bản người dùng phải đồng ý (QĐ-45): (1) Điều khoản sử dụng và Chính sách quyền riêng tư; (2) Chính sách dữ liệu nhạy cảm (vị trí GPS, ảnh khuôn mặt). Đăng phiên bản mới thì app hỏi người dùng đồng ý lại bằng bảng đồng ý MSG-03-13.

**Sự kiện kích hoạt**

- Mở menu Cấu hình → Điều khoản và chính sách.

**Kết quả sau khi hoàn thành**

- Phiên bản mới có hiệu lực từ thời điểm đã đặt; người dùng chưa đồng ý phiên bản mới được hỏi khi mở app.

## 3. Luồng xử lý

### Luồng chính

1. Mỗi văn bản có danh sách phiên bản: số phiên bản, ngày hiệu lực, trạng thái (Bản nháp / Đã lên lịch / Đang hiệu lực / Hết hiệu lực), số người đã đồng ý (số bản ghi đồng ý của phiên bản, gồm bản ghi đã ẩn danh).
2. Bấm “Tạo phiên bản mới”: nhập nội dung đầy đủ (trình soạn thảo có định dạng), tóm tắt thay đổi (≤ 300 ký tự, hiện trong bảng đồng ý), ngày giờ hiệu lực, chọn có hỏi đồng ý lại hay không.
3. Bấm “Đăng”: xác nhận MSG-A26-01. Tới giờ hiệu lực, trang điều khoản trong app (liên kết ở APP-49, APP-42) hiện bản mới; nếu hỏi đồng ý lại thì APP-07 (hoặc màn hình đích của link, A8 của APP-07) / APP-03 hiện bảng đồng ý theo A10 của APP-03; APP-01 không gọi máy chủ nên không kiểm tra điều khoản (QĐ-71).

### Luồng thay thế – A1. Sửa lỗi chính tả

1. Sửa nhỏ không đổi ý nghĩa: tạo phiên bản phụ (ví dụ 2.1), bỏ chọn “Hỏi đồng ý lại”; người dùng không bị hỏi lại.

### Luồng thay thế – A2. Xem ai đã đồng ý

1. Tra cứu theo tài khoản ở ADM-16: phiên bản đã đồng ý, thời điểm, kênh (email / Google / Apple).

### Luồng ngoại lệ – E1. Thiếu nội dung hoặc tóm tắt

1. MSG-A26-02.

### Luồng ngoại lệ – E2. Ngày hiệu lực ở quá khứ

1. MSG-A26-03.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi văn bản luôn có đúng 1 phiên bản đang hiệu lực; phiên bản đã đăng không sửa được, chỉ tạo phiên bản mới. Số phiên bản do máy chủ cấp; thời điểm hiệu lực phải sau phiên bản mới nhất. Chỉ hủy được phiên bản mới nhất khi chưa tới giờ hiệu lực. {n} ở MSG-A26-01 là số tài khoản đang hoạt động. |
| BR-02 | Phiên bản hỏi đồng ý lại: người dùng đăng nhập không dùng tiếp app được tới khi đồng ý, hoặc đăng xuất (BR-10 của APP-03). |
| BR-03 | Đăng ký mới (APP-49, APP-03 A10) luôn dùng phiên bản đang hiệu lực; ô tích không chọn sẵn (QĐ-45). |
| BR-04 | Đăng phiên bản ghi nhật ký quản trị (ADM-25). Bản ghi đồng ý lưu theo NFR-06. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-26 – Điều khoản và chính sách](images/ADM-26.jpg)

_Điều khoản và chính sách_

### 5.1 Trạng thái: Điều khoản và chính sách (`a26-terms`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it on">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cấu hình / <b>Điều khoản</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Điều khoản và chính sách</h1><div class="sp"></div></div><div class="tabs"><span class="on">Điều khoản và Chính sách quyền riêng tư</span><span class="">Chính sách dữ liệu nhạy cảm</span></div><div style="display:grid;grid-template-columns:1fr 1.1fr;gap:14px"><table class="t"><thead><tr><th>Phiên bản</th><th>Hiệu lực</th><th>Hỏi đồng ý lại</th><th>Trạng thái</th></tr></thead><tbody><tr><td>1.2</td><td>15/12/2026 00:00</td><td>Có</td><td><span class="pl bl">Đã lên lịch</span></td></tr><tr><td>1.1</td><td>01/11/2026 00:00</td><td>Không</td><td><span class="pl gr">Đang hiệu lực</span></td></tr><tr><td>1.0</td><td>01/09/2026 00:00</td><td>—</td><td><span class="pl gy">Hết hiệu lực</span></td></tr></tbody></table><div class="card"><h3>Phiên bản mới</h3><div style="display:flex;flex-direction:column;gap:10px"><div class="fd"><label>Nội dung</label><span class="inp ta">Điều 5. Dữ liệu vị trí chỉ được dùng khi check-in…</span></div><div class="fd"><label>Tóm tắt thay đổi</label><span class="inp">Làm rõ thời hạn lưu ảnh kép và dữ liệu vị trí.</span><span class="hn">≤ 300 ký tự</span></div><div class="g2"><div class="fd"><label>Hiệu lực từ</label><span class="inp">15/12/2026 00:00</span></div><div class="fd"><label>&nbsp;</label><span class="ck"><i class="on">✓</i>Bắt người dùng đồng ý lại</span></div></div><div class="fl" style="justify-content:flex-end"><span class="bt g">Xem trước</span><span class="bt p">Đăng phiên bản</span></div></div></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Chọn văn bản | Thanh tab | Có | Có | Điều khoản và Chính sách quyền riêng tư |  |
| 2 | Danh sách phiên bản | Bảng | Có | Không |  |  |
| 3 | Biểu mẫu phiên bản mới | Biểu mẫu | Khi tạo | Có |  | Nội dung, tóm tắt thay đổi (≤ 300 ký tự), ngày giờ hiệu lực, ô “Hỏi người dùng đồng ý lại khi mở app”. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Đăng” | Hợp lệ | MSG-A26-01, lên lịch hiệu lực. |
| AC-02 | (đã bỏ) Xem trước |  | Bỏ theo quyết định 08/12/2026. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Nội dung, tóm tắt | Có nội dung; tóm tắt 10–300 ký tự khi hỏi đồng ý lại, còn lại tùy chọn (tối đa 300). | MSG-A26-02 |
| V-02 | Ngày hiệu lực | Không ở quá khứ. | MSG-A26-03 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A26-01 | Xác nhận | Popup | Đăng phiên bản {x}? | Có hiệu lực lúc {thời điểm}. {Nếu hỏi đồng ý lại: Khoảng {n} người dùng sẽ được hỏi đồng ý lại khi mở app.} | Hủy, Đăng |
| MSG-A26-02 | Lỗi | Dòng lỗi |  | Bạn nhập nội dung và tóm tắt thay đổi (10–300 ký tự). |  |
| MSG-A26-03 | Lỗi | Dòng lỗi |  | Thời điểm hiệu lực phải ở tương lai. |  |
| MSG-A26-04 | Lỗi | Dòng lỗi |  | Thời điểm hiệu lực phải sau thời điểm hiệu lực của phiên bản {x} ({thời điểm}). |  |
| MSG-A26-05 | Thành công | Toast |  | Đã đăng phiên bản {x}, có hiệu lực lúc {thời điểm}. |  |
| MSG-A26-06 | Xác nhận | Popup | Hủy lịch phiên bản {x}? | Phiên bản này sẽ không có hiệu lực lúc {thời điểm}. Nội dung được giữ lại thành bản nháp để sửa và đăng lại. Văn bản tiếp tục dùng phiên bản đang hiệu lực. | Không, Hủy lịch |
| MSG-A26-07 | Lỗi | Toast |  | Chỉ hủy được phiên bản mới nhất khi chưa tới giờ hiệu lực. |  |
| MSG-A26-08 | Thành công | Toast |  | Đã hủy lịch phiên bản {x}. Nội dung đã chuyển về bản nháp. |  |
| MSG-A26-09 | Thành công | Toast |  | Đã lưu bản nháp. |  |
| MSG-A26-10 | Xác nhận | Popup | Xóa bản nháp? | Nội dung bản nháp sẽ bị xóa và không khôi phục được. | Không, Xóa |
| MSG-A26-11 | Thành công | Toast |  | Đã xóa bản nháp. |  |
| MSG-A26-12 | Xác nhận | Popup | Bỏ thay đổi? | Các thay đổi chưa lưu sẽ mất. | Ở lại, Bỏ |


## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Đăng phiên bản 3.0 có hỏi đồng ý lại, hiệu lực 01/12 00:00 | Người dùng mở app lúc 01/12 08:00 | Hiện bảng đồng ý MSG-03-13 với tóm tắt thay đổi; chưa đồng ý thì chỉ có thể đăng xuất |
| AT-02 | Đăng phiên bản 3.1 không hỏi đồng ý lại | Người dùng mở app | Không bị hỏi; trang điều khoản hiện bản 3.1 |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Văn bản, phiên bản, bản ghi đồng ý, nhật ký quản trị. |

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| terms_publish | Đăng phiên bản | Văn bản, có hỏi đồng ý lại |

## 13. Màn hình liên quan

- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-49 – Đăng ký – Bước 1: Xác thực email (file `APP-49.md`)
- ADM-24 – Yêu cầu xóa tài khoản và dữ liệu (file `ADM-24.md`)
- APP-42 – Cài đặt (file `APP-42.md`)
- APP-01 – Màn hình chờ (file `APP-01.md`)

## Ghi chú triển khai (KAN-34, chờ BA xác nhận)

- Số phiên bản do máy chủ cấp: hỏi đồng ý lại thì tăng số chính (vd 2.1 → 3.0), không thì tăng số phụ (2.1 → 2.2). Phiên bản đầu tiên là 1.0.
- Trang công khai (đổi QĐ-73): `/terms` (Điều khoản và Chính sách quyền riêng tư), `/sensitive-data-policy` (Chính sách dữ liệu nhạy cảm) trên web, không cần đăng nhập, hiện phiên bản đang hiệu lực với dòng "Cập nhật ngày dd/mm/yyyy" (ngày hiệu lực), không hiện số phiên bản. App (APP-49, APP-03, APP-42) mở các trang này bằng trình duyệt trong app. Số phiên bản chỉ dùng trên Web admin.
- Trạng thái: Bản nháp / Đã lên lịch / Đang hiệu lực / Hết hiệu lực.
- Bản nháp: lưu dở được nhiều bản nháp cho mỗi văn bản (chưa kiểm tra V-01, V-02, chỉ chặn tóm tắt quá 300 ký tự), chưa có số phiên bản (cấp khi đăng). Lưu xong hiện MSG-A26-09. Đăng từ bản nháp thì bản nháp mất. Xóa bản nháp: xác nhận MSG-A26-10, xong MSG-A26-11. Rời trang soạn (đường dẫn, menu trái) khi còn thay đổi chưa lưu: MSG-A26-12.
- Hủy lịch (thêm khi code KAN-34): chỉ phiên bản mới nhất còn "Đã lên lịch"; xác nhận MSG-A26-06, xóa phiên bản, nội dung chuyển thành bản nháp, ghi nhật ký quản trị; không hủy được thì MSG-A26-07; xong thì MSG-A26-08 (toast có nút "Sửa bản nháp").
- Thời điểm hiệu lực phải ở tương lai (MSG-A26-03) và sau thời điểm hiệu lực của phiên bản mới nhất (MSG-A26-04).
- Nội dung soạn bằng trình soạn thảo có định dạng (luồng chính bước 2): đoạn văn, tiêu đề mục, tiêu đề nhỏ, đậm, nghiêng, gạch chân, gạch ngang, danh sách, trích dẫn, đường kẻ, liên kết. Lưu HTML, máy chủ lọc chỉ giữ các thẻ này (liên kết chỉ http / https / mailto). Phiên bản đăng trước đó là văn bản thường, vẫn hiện đúng; mở để soạn bản mới thì tự chuyển thành đoạn văn.
- Tóm tắt bắt buộc 10–300 ký tự khi hỏi đồng ý lại, còn lại tùy chọn (≤ 300).
- Giao diện so với wireframe:
  - Danh sách: bỏ cột biểu mẫu bên phải; trên bảng có dải trạng thái (đang hiệu lực + link trang công khai, sắp hiệu lực, số bản nháp); 1 bảng rộng hết trang gồm bản nháp (lên đầu) và phiên bản, thêm cột "Tóm tắt thay đổi", "Đã đồng ý", "Cập nhật" và cột "Thao tác" cuối bảng theo trạng thái: Bản nháp (Sửa, Xóa) · Đã lên lịch (Xem; Hủy lịch chỉ ở bản mới nhất) · Đang hiệu lực (Xem, Trang công khai) · Hết hiệu lực (Xem). Bấm dòng phiên bản mở ngăn kéo xem nội dung (chỉ đọc), bấm dòng bản nháp mở trang soạn.
  - Soạn thảo: trang riêng `/legal/{văn bản}/new` và `/legal/{văn bản}/drafts/{id}` thay hộp thoại. Quay lại danh sách bằng đường dẫn đầu trang (Cấu hình / Điều khoản). Thanh nút dính trên cùng (trạng thái lưu, Lưu nháp, Đăng phiên bản; Ctrl+S lưu nháp); trình soạn thảo chiếm phần lớn trang; cột phải "Phát hành": số phiên bản sẽ đăng, hiệu lực từ, ô hỏi đồng ý lại, tóm tắt thay đổi có bộ đếm ký tự.

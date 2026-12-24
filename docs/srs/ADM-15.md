# ADM-15 – Báo cáo vi phạm

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cộng đồng và kiểm duyệt
- **Màn hình làm gì:** Xử lý báo cáo của người chơi và ảnh nghi ngờ do máy chủ đánh dấu.
- **Thành phần chính:** Hàng chờ báo cáo (ảnh kép gian lận đến từ báo cáo “Khác” ở APP-43), tab “Ảnh nghi ngờ” do máy chủ tự đánh dấu là phát triển sau (QĐ-68), xem ảnh và lý do, nút Ẩn ảnh, Hủy lượt hoàn thành, Khóa tài khoản, Không xử lý vi phạm; yêu cầu gỡ ảnh có mặt mình từ người dùng (NFR-06).
- **Ghi chú từ danh sách màn hình:** Rủi ro gian lận ảnh kép được chấp nhận cho MVP và xử lý hậu kiểm ở đây (QĐ-49, QĐ-68).
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-02, BR-06, BR-07.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-15 |
| Tên màn hình | Báo cáo vi phạm và kiểm duyệt |
| Phân hệ | Web admin – Cộng đồng và kiểm duyệt |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Kiểm duyệt |
| Màn hình trước | Menu Cộng đồng |
| Màn hình tiếp theo | ADM-16, ADM-17 |
| Màn hình liên quan | APP-43, APP-19 (BR-09), APP-23, APP-24, ADM-24, NFR-06 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-15 xử lý 3 hàng chờ: (1) báo cáo người dùng gửi ở APP-43; (2) “Ảnh nghi ngờ” do máy chủ hậu kiểm đánh dấu (đếm lại dưới 2 khuôn mặt, hoặc ảnh chụp lại màn hình / ảnh in, QĐ-49) – phát triển sau theo QĐ-68, ở MVP tab này ẩn và ảnh kép gian lận đến qua báo cáo của người chơi ở hàng chờ (1); (3) yêu cầu gỡ ảnh có mặt mình (NFR-06, từ APP-43 hoặc ADM-24). Đây cũng là nơi trả lời người báo cáo.

**Sự kiện kích hoạt**

- Mở menu Cộng đồng → Báo cáo vi phạm.

**Kết quả sau khi hoàn thành**

- Mục được xử lý, người liên quan nhận thông báo luôn gửi (APP-39).

## 3. Luồng xử lý

### Luồng chính

1. 3 tab: Báo cáo người dùng, Ảnh nghi ngờ (ẩn ở MVP, QĐ-68), Yêu cầu gỡ ảnh; mỗi tab có số mục chờ. Báo cáo từ APP-43 không ghi sẵn lượt hoàn thành, admin tự chọn lượt (A5); chọn rồi thì hiện ảnh kép kèm số khuôn mặt app đã đếm. Danh sách mặc định lọc “Chờ xử lý” (Mới và Đang xử lý), mục trễ hạn ghi “Quá hạn”. Danh mục “Sự cố an toàn tại địa điểm” luôn ở đầu (BR-04 của APP-43).
2. Mở một mục: xem nội dung, ảnh đính kèm hoặc ảnh kép, nhóm, nhiệm vụ, lịch sử vi phạm của nhóm và người gửi ảnh. Mở mục là nhận xử lý mục đó (BR-07).
3. Chọn hành động: Ẩn ảnh; Hủy lượt hoàn thành; Khóa tài khoản; Không xử lý vi phạm. Nhập ghi chú nội bộ và (với báo cáo APP-43) nội dung trả lời người báo cáo.
4. Bấm “Xác nhận”: thực hiện, đổi trạng thái mục (có trả lời thì “Đã phản hồi”, không trả lời thì “Đã đóng”), ghi nhật ký.

### Luồng thay thế – A1. Hủy lượt hoàn thành

1. Xác nhận MSG-A15-01: trừ điểm của nhóm ở mùa của lượt đó, gỡ tem của mọi thành viên nhận tem lượt đó (BR-08 của APP-22); thành viên nhận thông báo “Lượt hoàn thành bị hủy” (MSG-39-12). Huy hiệu đã trao không thu hồi. Nhóm được làm lại nhiệm vụ nếu tuần chơi còn mở.
2. Mùa đã chốt thì không hủy được (BR-06).
3. Thu hồi voucher chưa dùng của lượt đó (ADM-09): phát triển sau, làm cùng voucher (quyết định ngày 04/12/2026).

### Luồng thay thế – A2. Ẩn ảnh

1. Ảnh kép bị ẩn khỏi Album, Chi tiết tem của mọi thành viên; tem và điểm vẫn giữ, kể cả mùa đã chốt. Yêu cầu gỡ ảnh có mặt mình xử lý trong tối đa 7 ngày làm việc (NFR-06).

### Luồng thay thế – A3. Khóa tài khoản

1. Khóa ngay tại ADM-15: người bị khóa là người gửi ảnh của lượt đang gắn với báo cáo. Ghi chú nội bộ là lý do khóa, 10–300 ký tự (MSG-A16-05). Xác nhận MSG-A16-01, hệ thống khóa tài khoản (BR-01 của ADM-16) và đóng báo cáo cùng lúc.
2. Chưa gắn lượt, hoặc người gửi ảnh không ở trạng thái Đang hoạt động thì lựa chọn này bị mờ. Muốn khóa người khác thì vào ADM-16.

### Luồng thay thế – A4. Trả lời người báo cáo

1. Nội dung trả lời (10–1.000 ký tự) gửi tới người báo cáo qua thông báo luôn gửi MSG-43-10; báo cáo chuyển “Đã phản hồi” (BR-08 của APP-43).
2. Yêu cầu gỡ ảnh gửi từ trang công khai (ADM-24): người gửi có thể không có tài khoản, nội dung trả lời gửi qua email liên hệ. Mục hiện “Gửi từ trang web” và email này.

### Luồng thay thế – A5. Chọn lượt hoàn thành bị báo cáo

1. Bấm “Chọn lượt”, tìm theo tên nhóm hoặc mã nhóm, chọn đúng lượt để gắn vào báo cáo. Gắn rồi vẫn đổi hoặc bỏ được khi mục còn chờ xử lý.
2. Chưa gắn lượt thì không chọn được Ẩn ảnh và Hủy lượt hoàn thành.

### Luồng thay thế – A6. Chuyển sang Yêu cầu gỡ ảnh

1. Báo cáo thực chất là yêu cầu gỡ ảnh có mặt mình: bấm “Chuyển sang Yêu cầu gỡ ảnh”. Mục sang tab Yêu cầu gỡ ảnh, hạn xử lý là 7 ngày làm việc tính từ lúc gửi.
2. Người gửi vẫn thấy báo cáo này ở APP-43 và nhận trả lời như thường. Báo cáo “Sự cố an toàn” không chuyển được.

### Luồng ngoại lệ – E1. Người khác đang xử lý

1. MSG-A15-02. Đóng thông báo thì vẫn xem được, không thao tác được (BR-07).

### Luồng ngoại lệ – E2. Mất mạng

1. MSG-A15-03.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Trạng thái mục: Mới → Đang xử lý → Đã phản hồi / Đã đóng. |
| BR-02 | Ảnh kép bị báo cáo (MVP) hoặc bị máy chủ gắn cờ nghi ngờ (phát triển sau, QĐ-68) không chặn lượt hoàn thành lúc nộp; chỉ admin hủy sau khi xem (QĐ-49). |
| BR-03 | Hủy lượt hoàn thành, ẩn ảnh, khóa tài khoản là thao tác nhạy cảm, bắt buộc ghi nhật ký quản trị (NFR-08). |
| BR-04 | Ưu tiên xử lý: Sự cố an toàn trong 24 giờ; các mục khác trong 3 ngày làm việc; yêu cầu gỡ ảnh trong 7 ngày làm việc. |
| BR-05 | Admin chỉ thấy số đếm khuôn mặt và ảnh, không có dữ liệu sinh trắc học (NFR-06). |
| BR-06 | Mùa đã chốt (ADM-19) thì không hủy được lượt hoàn thành của mùa đó: tem, điểm, thứ hạng đều giữ nguyên. Lựa chọn Hủy lượt hoàn thành bị khóa, ghi MSG-A15-05; máy chủ cũng từ chối. Ẩn ảnh, trả lời, ghi chú vẫn dùng được. |
| BR-07 | Mỗi lúc một người xử lý: admin mở mục trước thì giữ mục, trạng thái thành Đang xử lý. Người mở sau chỉ xem. Mục được nhả khi người giữ rời đi, hoặc sau 2 phút mất kết nối; nhả rồi thì trạng thái vẫn là Đang xử lý. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Hàng chờ báo cáo và chi tiết (`a15-queue`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it on">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cộng đồng / <b>Báo cáo vi phạm</b></div><div class="us"><span class="pl gy">Kiểm duyệt</span><span>kiemduyet.01@gotogether.vn</span><div class="av">LH</div></div></div><div class="ct"><div class="hd"><h1>Báo cáo vi phạm</h1><div class="sp"></div></div><div class="tabs"><span class="on">Báo cáo người dùng<em>7</em></span><span class=" dis">Ảnh nghi ngờ (phát triển sau, QĐ-68)</span><span class="">Yêu cầu gỡ ảnh<em>2</em></span></div><div style="display:grid;grid-template-columns:1fr 1.15fr;gap:14px;min-height:0"><table class="t"><thead><tr><th>Danh mục</th><th>Người gửi</th><th>Gửi lúc</th><th>Trạng thái</th></tr></thead><tbody><tr><td><span class="pl rd">Sự cố an toàn</span></td><td>thu.ng</td><td>30/11 20:41</td><td><span class="pl bl">Mới</span></td></tr><tr class="hl"><td>Khác – ảnh kép</td><td>quang.h</td><td>30/11 19:02</td><td><span class="pl yl">Đang xử lý</span></td></tr><tr><td>Lỗi GPS nhiệm vụ</td><td>an.pham</td><td>30/11 15:30</td><td><span class="pl bl">Mới</span></td></tr><tr><td>Lỗi kỹ thuật</td><td>bao.le</td><td>29/11 22:10</td><td><span class="pl bl">Mới</span></td></tr><tr><td>Khác – tên nhóm</td><td>minh.anh</td><td>29/11 18:44</td><td><span class="pl bl">Mới</span></td></tr></tbody></table><div class="card"><h3>Khác – ảnh kép · quang.h</h3><div style="display:flex;flex-direction:column;gap:10px"><div class="mu">“Nhóm này chụp ảnh in, không đi thật.”</div><div class="g2"><div class="pho" style="height:110px">Ảnh camera sau</div><div class="pho" style="height:110px">Ảnh camera trước</div></div><dl class="dl"><dt>Lượt hoàn thành</dt><dd>NV-0139 Đạp xe Hồ Tây · nhóm “Gió Mùa” (4 người)</dd><dt>Số khuôn mặt app đếm</dt><dd>3</dd></dl><div class="fd"><label>Hành động</label><div class="fl"><span class="ck"><i class="r "></i>Ẩn ảnh</span><span class="ck"><i class="r on"></i>Hủy lượt hoàn thành</span><span class="ck"><i class="r "></i>Khóa tài khoản</span><span class="ck"><i class="r "></i>Bỏ qua</span></div></div><div class="fd"><label>Trả lời người báo cáo</label><span class="inp ta">Cảm ơn bạn, đội vận hành đã hủy lượt hoàn thành này.</span><span class="hn">10–1.000 ký tự</span></div><div class="fl" style="justify-content:flex-end"><span class="bt g">Lưu ghi chú</span><span class="bt p">Xác nhận xử lý</span></div></div></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 3 tab hàng chờ | Thanh tab + bảng | Có | Không | Báo cáo người dùng | Bộ lọc trạng thái nằm trên cả hai khung. Hàng chờ trống thì bảng rộng hết trang, ẩn khung chi tiết và phân trang. |
| 2 | Chi tiết mục | Khối chỉ đọc | Khi hàng chờ có mục | Không |  | Chưa mở mục nào thì hiện khung nhắc chọn, cao bằng danh sách. |
| 3 | Hành động | Chọn 1 | Có | Có |  | Ẩn ảnh / Hủy lượt hoàn thành / Khóa tài khoản / Không xử lý vi phạm. |
| 4 | Ghi chú nội bộ | Ô nhập | Có | Có |  | ≤ 500 ký tự. Có nút “Lưu ghi chú” để lưu khi chưa xử lý xong. |
| 5 | Trả lời người báo cáo | Ô nhập | Khi người gửi còn tài khoản, hoặc gửi từ ADM-24 | Có |  | 10–1.000 ký tự. Bắt buộc với yêu cầu gỡ ảnh. |
| 6 | Chọn lượt / Đổi lượt / Bỏ gắn | Nút | Khi mục còn chờ xử lý | Có |  | A5. |
| 7 | Chuyển sang Yêu cầu gỡ ảnh | Nút | Ở tab Báo cáo người dùng, trừ Sự cố an toàn | Có |  | A6. |
| 8 | Lọc trạng thái | Ô chọn | Có | Có | Chờ xử lý | Chờ xử lý / Mới / Đang xử lý / Đã phản hồi / Đã đóng / Tất cả. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Xác nhận xử lý” | Đã chọn hành động | Thực hiện theo A1 tới A4. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Trả lời | 10–1.000 ký tự nếu có nhập; yêu cầu gỡ ảnh của người còn tài khoản hoặc gửi từ ADM-24 thì bắt buộc nhập (NFR-06). | MSG-A15-04 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A15-01 | Xác nhận | Popup | Hủy lượt hoàn thành? | Nhóm {tên nhóm} bị trừ {x} điểm, {n} thành viên mất tem nhiệm vụ này. | Không, Hủy lượt |
| MSG-A15-02 | Lỗi | Popup | Đang được xử lý | {Tên} đang xử lý mục này. | Đã hiểu |
| MSG-A15-03 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A15-04 | Lỗi | Dòng lỗi |  | Nội dung trả lời 10–1.000 ký tự. |  |
| MSG-A15-05 | Lỗi | Dòng chữ dưới lựa chọn Hủy lượt hoàn thành |  | Mùa đã chốt, không hủy được lượt này. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Báo cáo ảnh kép gian lận (APP-43) của lượt nhiệm vụ Khó (+3), nhóm 4 người, mùa chưa chốt | Chọn Hủy lượt hoàn thành, xác nhận | Nhóm bị trừ 3 điểm ở mùa của lượt đó, 4 thành viên mất tem, 4 người nhận thông báo, nhật ký ghi người thao tác |
| AT-02 | Báo cáo APP-43 đang chờ | Nhập trả lời, xác nhận | Người báo cáo nhận MSG-43-10, báo cáo hiện “Đã phản hồi” ở APP-43 |
| AT-03 | Báo cáo gắn với lượt của mùa đã chốt | Mở mục; hoặc gọi thẳng API hủy lượt | Hủy lượt hoàn thành bị khóa, ghi MSG-A15-05; máy chủ từ chối, tem, điểm, thứ hạng không đổi; Ẩn ảnh vẫn dùng được (BR-06) |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Báo cáo APP-43, số khuôn mặt app đếm được của từng lượt (cờ nghi ngờ tự động là phát triển sau, QĐ-68), yêu cầu gỡ ảnh, lượt hoàn thành, nhật ký quản trị. |

## 12. Yêu cầu phi chức năng riêng

- Hàng chờ tải ≤ 2 giây với 500 mục.

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| moderation_action | Xử lý mục | Loại mục, hành động |

## 14. Màn hình liên quan

- ADM-16 – Người dùng (file `ADM-16.md`)
- ADM-17 – Nhóm (file `ADM-17.md`)
- APP-43 – Báo cáo sự cố và Hỗ trợ (file `APP-43.md`)
- APP-19 – Xem lại ảnh và gửi (file `APP-19.md`)
- APP-23 – Chi tiết tem (file `APP-23.md`)
- APP-24 – Album ảnh nhóm (file `APP-24.md`)
- ADM-24 – Yêu cầu xóa tài khoản và dữ liệu (file `ADM-24.md`)

# ADM-21 – Thông báo

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cấu hình
- **Màn hình làm gì:** Quản lý thông báo đẩy.
- **Thành phần chính:** Gửi thông báo thủ công theo thành phố hoặc nhóm người dùng, lịch sử gửi. (Lịch tự động và hẹn giờ đã bỏ, QĐ-82.)
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, V-01, V-02, V-03.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-21 |
| Tên màn hình | Thông báo đẩy |
| Phân hệ | Web admin – Cấu hình |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Nội dung |
| Màn hình trước | Menu Cấu hình |
| Màn hình tiếp theo | — |
| Màn hình liên quan | APP-39, APP-42 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-21 gửi thông báo đẩy thủ công theo thành phố hoặc nhóm người dùng và xem lịch sử gửi. Nhắc nhiệm vụ tuần mới và nhắc hạn cuối tuần do app tự đặt lịch trên máy (BR-03 của APP-39), không quản lý ở đây (QĐ-82).

**Sự kiện kích hoạt**

- Mở menu Cấu hình → Thông báo. Đây là màn quản lý thông báo đẩy gửi cho người chơi, không phải hộp thông báo của admin.

## 3. Luồng xử lý

### Luồng chính

1. (đã bỏ) Tab Lịch tự động: app tự nhắc (QĐ-82).
2. Biểu mẫu gửi thủ công: chọn đối tượng (tất cả / thành phố / người có nhóm / người chưa có nhóm), loại thông báo (gắn với 1 trong 3 công tắc đang hiện ở APP-42, BR-05), tiêu đề (≤ 50 ký tự), nội dung (≤ 150 ký tự), màn hình đích (APP-07, APP-11, APP-22, APP-26, APP-27 hoặc APP-31). Gửi ngay khi bấm, không hẹn giờ (BR-06).
3. Bấm “Gửi”: xác nhận MSG-A21-01, rồi gửi. Popup cho xem lại thông báo, đối tượng, màn hình đích và hai con số dự kiến: số người thấy trên điện thoại (nhận đẩy, đã trừ người tắt loại này và người đã đủ lượt) và số người có thông báo trong APP-39; thêm số người đã đủ lượt nên chỉ thấy trong app (BR-03) khi có.
4. Lịch sử gửi, mới nhất trước, có phân trang: thời điểm, người gửi, tiêu đề và nội dung, đối tượng, loại, số người nhận (kèm số người nhận đẩy), số người mở (kèm tỷ lệ), BR-08.

### Luồng thay thế – A1. (đã bỏ) Hủy lịch hẹn

1. Không còn hẹn giờ (QĐ-82).

### Luồng ngoại lệ – E1. Dữ liệu chưa hợp lệ

1. MSG-A21-02.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Thông báo thủ công tôn trọng công tắc ở APP-42: người tắt loại đó không nhận đẩy, chỉ thấy trong APP-39 (BR-04 của APP-39). |
| BR-02 | Không gửi thông báo thủ công từ 22:00 tới 07:00. |
| BR-03 | Tối đa 2 thông báo thủ công đẩy lên điện thoại mỗi người mỗi tuần, chống làm phiền. “Tuần” là 7 ngày gần nhất tính tới lúc gửi, vì mỗi thành phố có tuần chơi riêng (QĐ-75). Người đã đủ lượt không nhận đẩy ở lần gửi đó nhưng vẫn thấy thông báo trong APP-39; popup xác nhận báo số người này. Chỉ tính những lần đẩy thành công; thông báo chỉ có trong APP-39 không tính lượt. Giới hạn chỉnh ở ADM-22 (“Số thông báo thủ công tối đa mỗi người nhận trong 7 ngày”). |
| BR-04 | Không dùng ADM-21 để gửi thông báo thuộc nhóm luôn gửi (BR-05 của APP-39); nhóm đó do hệ thống tự gửi. |
| BR-05 | Phạm vi MVP (QĐ-65): không có loại thông báo Premium, vé, chung kết. |
| BR-06 | Không hẹn giờ gửi (QĐ-82): máy chủ không có tác vụ tự chạy theo giờ; admin muốn gửi lúc nào thì bấm “Gửi” lúc đó. |
| BR-07 | Người nhận là tài khoản đang hoạt động (không bị khóa, không chờ xóa) và đã xong hồ sơ. “Thành phố” gồm người chọn đó là thành phố chính và người đang có nhóm ở đó. “Người có nhóm” là đang ở ít nhất một nhóm ở bất kỳ thành phố nào. |
| BR-08 | “Người nhận” là số người có thông báo trong APP-39; “nhận đẩy” là số người có ít nhất một máy được gửi thành công. “Người mở” là số người bấm vào thông báo (từ thông báo đẩy hoặc APP-39), mỗi người tính một lần, “Đọc hết” không tính. Máy chủ dừng khi đang gửi đẩy thì lịch sử ghi “Gửi đẩy dở”; thông báo vẫn có đủ trong APP-39 và không tự gửi lại. Mỗi lần gửi ghi nhật ký quản trị (ADM-25). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp ngày 24/12/2026, dữ liệu mẫu. Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy.

![ADM-21 Thông báo đẩy](images/ADM-21.jpg)

### 5.1 Trạng thái: Gửi thông báo thủ công (`a21-push`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it on">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cấu hình / <b>Thông báo</b></div><div class="us"><span class="pl gy">Nội dung</span><span>noidung.01@gotogether.vn</span><div class="av">PN</div></div></div><div class="ct"><div class="hd"><h1>Thông báo đẩy</h1><div class="sp"></div></div><div class="tabs"><span class="">Lịch tự động</span><span class="on">Gửi thủ công</span></div><div style="display:grid;grid-template-columns:1fr 1fr;gap:14px"><div class="card"><h3>Soạn thông báo</h3><div style="display:flex;flex-direction:column;gap:10px"><div class="g2"><div class="fd"><label>Đối tượng</label><span class="sel">Thành phố: Hà Nội</span></div><div class="fd"><label>Loại thông báo</label><span class="sel">Nhiệm vụ mới mỗi tuần</span></div></div><div class="fd"><label>Tiêu đề</label><span class="inp">Tuần này đi đâu?</span><span class="hn">≤ 50 ký tự · 16/50</span></div><div class="fd"><label>Nội dung</label><span class="inp ta">3 nhiệm vụ mới ở Hà Nội đã mở. Rủ nhóm đi ngay!</span><span class="hn">≤ 150 ký tự</span></div><div class="g2"><div class="fd"><label>Màn hình đích</label><span class="sel">APP-07 Trang chủ</span></div><div class="fd"><label>Thời điểm gửi</label><span class="sel">Hẹn giờ: 07/12 08:00</span></div></div><div class="fl" style="justify-content:flex-end"><span class="bt s">Gửi ngay</span><span class="bt p">Hẹn gửi</span></div></div></div><div class="card"><h3>Lịch sử gửi</h3><table class="t"><thead><tr><th>Thời điểm</th><th>Tiêu đề</th><th>Người nhận</th><th>Đã mở</th></tr></thead><tbody><tr><td>30/11 08:00</td><td>Tuần cuối mùa rồi!</td><td>4.120</td><td>38%</td></tr><tr><td>23/11 08:00</td><td>Nhiệm vụ mới tuần 11</td><td>4.050</td><td>41%</td></tr><tr><td>20/11 19:00</td><td>Chè Nhà Mây giảm 20%</td><td>1.204</td><td>27%</td></tr></tbody></table></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | (đã bỏ) Tab Lịch tự động / Gửi thủ công | | | | | QĐ-82: chỉ còn gửi thủ công, không chia tab. |
| 2 | Biểu mẫu gửi thủ công | Biểu mẫu | Có | Có | Tất cả người chơi; Nhiệm vụ mới và nhắc hạn; Trang chủ | Đối tượng (chọn thành phố khi gửi theo thành phố), loại, tiêu đề, nội dung, màn hình đích, kèm bản xem trước trên điện thoại. |
| 3 | Lịch sử gửi | Bảng | Có | Không |  | Luồng chính 4, BR-08. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Gửi” | Hợp lệ | MSG-A21-01, bấm “Gửi cho {n} người” trong popup thì gửi ngay, ghi lịch sử gửi, hiện MSG-A21-04. Không có ai để gửi thì nút gửi trong popup bị khóa, kèm lý do. Không máy nào nhận đẩy thì popup cảnh báo, vẫn gửi được. Bấm lại khi mạng chập chờn không gửi trùng. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Tiêu đề, nội dung | 1–50 / 1–150 ký tự. | MSG-A21-02 |
| V-02 | Thời điểm bấm gửi (giờ Việt Nam, máy chủ kiểm tra) | Ngoài 22:00–07:00. | MSG-A21-03 |
| V-03 | Thành phố | Bắt buộc khi đối tượng là thành phố. | Dòng lỗi “Chọn thành phố.” |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A21-01 | Xác nhận | Popup | Gửi thông báo này? | Gửi rồi không thu hồi được. | Hủy, Gửi cho {n} người |
| MSG-A21-02 | Lỗi | Dòng lỗi |  | Tiêu đề tối đa 50 ký tự, nội dung tối đa 150 ký tự. |  |
| MSG-A21-03 | Lỗi | Dòng lỗi |  | Không gửi thông báo từ 22:00 tới 07:00. |  |
| MSG-A21-04 | Thành công | Toast |  | Đã gửi thông báo tới {n} người. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Người dùng A tắt công tắc “Hoạt động của nhóm” | Gửi thủ công loại Hoạt động của nhóm | A không nhận đẩy nhưng thấy thông báo trong APP-39 |
| AT-02 | Lúc 23:00 | Bấm “Gửi” | Hiện MSG-A21-03, không gửi (BR-02, V-02) |
| AT-03 | Người dùng A đã được đẩy 2 thông báo thủ công trong 7 ngày | Gửi thông báo thứ ba | A không nhận đẩy nhưng thấy thông báo trong APP-39, popup báo 1 người chỉ thấy trong app; người khác vẫn nhận đẩy (BR-03) |
| AT-04 | Đã gửi tới A và B | A bấm “Đọc hết”, B bấm mở thông báo | Lịch sử gửi ghi 1 người mở (BR-08) |
| AT-05 | Có 3 người trong đối tượng, chưa máy nào đăng ký nhận đẩy | Bấm “Gửi” | Popup hiện 0 người thấy trên điện thoại, 3 người có trong app, cảnh báo chưa có điện thoại nào nhận được; vẫn bấm gửi được |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Lịch sử gửi. |

## 12. Màn hình liên quan

- APP-39 – Thông báo (file `APP-39.md`)
- APP-42 – Cài đặt (file `APP-42.md`)

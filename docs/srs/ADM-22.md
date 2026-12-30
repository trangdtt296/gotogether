# ADM-22 – Tham số hệ thống

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 01/12/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cấu hình
- **Màn hình làm gì:** Chỉnh quy tắc mà không cần sửa code.
- **Thành phần chính:** Bán kính check-in, thời gian chụp, điểm theo độ khó, số thành viên của nhóm, tham số xác thực và chống dò.
- **Ghi chú từ danh sách màn hình:** Mặc định: 100 m, 2 phút (+10 giây gia hạn), 1/2/3 điểm, nhóm 1–10 người (tối thiểu 2 để làm nhiệm vụ), tối thiểu 2 khuôn mặt, OTP 5 phút / 5 lần sai / 5 lần gửi mỗi 60 phút, khóa 15 phút sau 5 lần sai, 10 lần thất bại / 15 phút / thiết bị, 50 lần / 15 phút / IP, 5 lần kiểm tra tên / phút, 1 email cảnh báo / giờ, 3 đề xuất / tuần (QĐ-47).
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 01/12/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-06, BR-07, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-22 |
| Tên màn hình | Tham số hệ thống |
| Phân hệ | Web admin – Cấu hình |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị |
| Màn hình trước | Menu Cấu hình |
| Màn hình tiếp theo | — |
| Màn hình liên quan | APP-03, APP-04, APP-17, APP-18, APP-29, APP-43, APP-47, APP-52, ADM-01 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-22 chỉnh các con số nghiệp vụ và bảo mật mà không cần sửa code, và là nơi admin chạy “Dọn dữ liệu đến hạn” (QĐ-82). App và thông báo hiển thị con số theo tham số đang áp dụng (QĐ-47, GT-068).

**Sự kiện kích hoạt**

- Mở menu Cấu hình → Tham số hệ thống.

**Kết quả sau khi hoàn thành**

- Tham số mới áp dụng cho lệnh gọi kế tiếp; ghi nhật ký.

## 3. Luồng xử lý

### Luồng chính

1. Bảng tham số theo nhóm (bảng ngay dưới): giá trị hiện tại, mặc định, khoảng cho phép.
2. Sửa giá trị, bấm “Lưu”: kiểm tra khoảng, xác nhận MSG-A22-01, lưu, ghi nhật ký cũ → mới.
3. Khối riêng “Bảo trì và phiên bản app” (APP-47): công tắc Bảo trì kèm giờ kết thúc dự kiến; theo từng nền tảng iOS / Android: phiên bản tối thiểu bắt buộc (MSG-47-03) và phiên bản mới nhất (MSG-47-04), đường dẫn cửa hàng. Bật bảo trì phải xác nhận MSG-A22-03.

4. Khối riêng “Dọn dữ liệu đến hạn” (QĐ-82, NFR-06): hiện số lượng đến hạn của từng loại theo BR-06 (tính lúc mở khối) và thời điểm dọn gần nhất. Bấm “Dọn dữ liệu”, xác nhận MSG-A22-09: máy chủ dọn, hiện MSG-A22-10 với số đã dọn của từng loại, ghi nhật ký quản trị. Không có gì đến hạn thì nút bị mờ, hiện “Không có dữ liệu đến hạn”.

### Luồng thay thế – A1. Về mặc định

1. Bấm “Về mặc định” ở một dòng rồi lưu.

### Luồng ngoại lệ – E1. Ngoài khoảng

1. MSG-A22-02.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Chỉ Quản trị sửa; mọi thay đổi ghi nhật ký quản trị (NFR-08). |
| BR-02 | Không áp dụng ngược cho lượt đang diễn ra. |
| BR-03 | Email: mọi nơi nhận email chấp nhận mọi định dạng hợp lệ (QĐ-43); không có tham số giới hạn tên miền email. |
| BR-04 | Phiên bản tối thiểu không được lớn hơn phiên bản mới nhất của cùng nền tảng; so sánh theo BR-07 của APP-47. |
| BR-05 | Số khuôn mặt tối thiểu trong ảnh ≤ số thành viên tối thiểu để làm nhiệm vụ ≤ số thành viên tối đa. |
| BR-06 | “Dọn dữ liệu đến hạn” làm cùng lúc (QĐ-82): (1) xóa vĩnh viễn và ẩn danh hóa tài khoản đã chờ xóa đủ 30 ngày (BR-03 của APP-42); (2) xóa tọa độ check-in, nhật ký đăng nhập có IP / thiết bị, nhật ký gửi mã OTP cũ hơn {thời hạn lưu} ngày (NFR-06); (3) xóa phiên xác thực email đã hết hạn (BR-10 của APP-49); (4) xóa thông báo cũ hơn 90 ngày (BR-02 của APP-39). Bấm lại nhiều lần vẫn an toàn: không còn gì đến hạn thì không làm gì. Hai admin bấm cùng lúc thì chỉ một lần chạy. |
| BR-07 | Quy trình vận hành: Quản trị chạy “Dọn dữ liệu đến hạn” ít nhất 1 lần mỗi tuần; ô “Việc cần làm” ở ADM-02 nhắc khi có dữ liệu đến hạn. Nhật ký chỉ ghi số lượng từng loại, không ghi thông tin cá nhân. |
| BR-08 | Các tham số liên quan phải khớp nhau: (1) lần sai bắt đầu báo số lần còn lại nhỏ hơn số lần sai tối đa; (2) ngưỡng đăng nhập thất bại: thiết bị không xác thực được ≤ thiết bị ≤ IP; (3) giới hạn gửi OTP: mỗi thiết bị ≤ mỗi IP; (4) điểm Dễ ≤ Vừa ≤ Khó; (5) số khuôn mặt tối thiểu ≤ số thành viên tối thiểu để làm nhiệm vụ ≤ số thành viên tối đa (BR-05). Chỉ chặn khi một trong hai tham số của cặp vừa được sửa; dữ liệu cũ đang lệch vẫn lưu được tham số khác. |

### Bảng tham số và giá trị mặc định (QĐ-47)

| Nhóm | Tham số | Mặc định (khoảng cho phép) |
| --- | --- | --- |
| Xác thực | Số lần sai mật khẩu tối đa / thời gian khóa tạm (app và admin) | 5 lần / 15 phút (3–10 lần / 5–60 phút) |
| Xác thực | Từ lần sai mật khẩu thứ mấy thì báo số lần thử còn lại (MSG-03-05, APP-03 E2) | 3 (1–10) |
| Xác thực | Ngưỡng đăng nhập thất bại theo IP | 50 lần / 15 phút (5–200 lần) |
| Xác thực | Ngưỡng đăng nhập thất bại theo thiết bị | 10 lần / 15 phút (5–50 lần) |
| Xác thực | Ngưỡng cho thiết bị không hỗ trợ xác thực ứng dụng (chỉ thiết bị đó) | 5 lần / 15 phút |
| Xác thực | Số lần kiểm tra tên đăng nhập mỗi phút mỗi thiết bị | 5 (3–20) |
| Xác thực | Email cảnh báo khóa tạm tối đa mỗi giờ | 1 (1–3) |
| Xác thực | OTP: thời hạn / số lần sai / chờ gửi lại / giới hạn gửi | 5 phút / 5 lần / 60 giây / 5 lần mỗi email mỗi 60 phút |
| Xác thực | OTP: giới hạn gửi mỗi IP / mỗi thiết bị trong cùng cửa sổ (BR-03 của APP-04, QĐ-73) | 20 lần (5–100) / 10 lần (3–50) |
| Xác thực | Phiên đặt lại mật khẩu / phiên đăng ký / phiên đăng nhập không hoạt động | 10 phút / 30 phút / 90 ngày |
| Xác thực | Danh sách tên đăng nhập dành riêng; danh sách từ cấm | admin, gotogether, hotro, support… |
| Nhiệm vụ | Bán kính check-in mặc định ({ban_kinh}) | 100 m (30–500 m) |
| Nhiệm vụ | Thời gian chụp và gửi / gia hạn nhận ảnh | 2 phút / 10 giây |
| Nhiệm vụ | Số khuôn mặt tối thiểu trong ảnh kép | 2 |
| Nhiệm vụ | Điểm theo độ khó | Dễ 1, Vừa 2, Khó 3 |
| Nhóm | Số thành viên tối đa / tối thiểu để làm nhiệm vụ | 10 / 2 |
| Nhóm | Số lần đổi nhóm mỗi tuần mỗi thành phố | 1 |
| Nhóm | Nhập sai mã nhóm: số lần / số phút tính và khóa (BR-07 của APP-14) | 10 lần / 10 phút |
| Nhóm | Số ngày yêu cầu tham gia hết hạn (BR-10 của APP-16) | 14 ngày |
| Cộng đồng | Đề xuất mỗi tuần / báo cáo APP-43 mỗi 24 giờ | 3 / 5 |
| Hệ thống | Số tuần mặc định của mùa, điền sẵn ở ADM-19 (QĐ-74) | 12 tuần (4–52) |
| Hệ thống | Thời hạn lưu tọa độ check-in, nhật ký đăng nhập, nhật ký gửi OTP ({thời hạn lưu}, NFR-06, BR-06) | 90 ngày (30–365) |
| Hệ thống | Lịch gọi cấu hình (APP-47 BR-08): luôn gọi khi khởi động; gọi lại khi app quay lại màn hình trước mặt sau quá số phút / định kỳ khi app đang mở (bảo trì và phiên bản ở khối riêng) | 5 phút (1–60) / 30 phút (5–120) |

> Bản dựng thực tế: chia tab theo nhóm tham số, có tab “Danh sách từ” (mỗi dòng một từ, lưu chữ thường) và “Bảo trì và phiên bản app”; một nút “Lưu” cho mọi tab, popup MSG-A22-01 liệt kê từng thay đổi (bật bảo trì thì xác nhận thêm MSG-A22-03).

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-22 – Tham số hệ thống](images/ADM-22.jpg)

_Tham số hệ thống_

### 5.1 Trạng thái: Tham số hệ thống (`a22-params`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it on">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cấu hình / <b>Tham số hệ thống</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Tham số hệ thống</h1><div class="sp"></div><span class="bt p">Lưu</span></div><div style="display:grid;grid-template-columns:1.75fr 1fr;gap:14px"><table class="t"><thead><tr><th>Nhóm</th><th>Tham số</th><th>Giá trị</th><th>Mặc định</th><th>Cho phép</th></tr></thead><tbody><tr class="hl"><td>Nhiệm vụ</td><td>Bán kính check-in mặc định</td><td><span class="inp" style="width:84px">100 m</span></td><td>100 m</td><td>30–500 m</td></tr><tr><td>Nhiệm vụ</td><td>Thời gian chụp và gửi ảnh</td><td><span class="inp" style="width:84px">2 phút</span></td><td>2 phút</td><td>1–5 phút</td></tr><tr><td>Đăng nhập</td><td>Số lần sai tối đa / 15 phút / IP</td><td><span class="inp" style="width:84px">10</span></td><td>10</td><td>3–50</td></tr><tr><td>Đăng nhập</td><td>Kiểm tra tên đăng nhập / phút</td><td><span class="inp" style="width:84px">5</span></td><td>5</td><td>1–30</td></tr><tr><td>OTP</td><td>Hạn mã OTP</td><td><span class="inp" style="width:84px">10 phút</span></td><td>10 phút</td><td>3–30 phút</td></tr><tr><td>Nhóm</td><td>Đổi nhóm tối đa / tuần</td><td><span class="inp" style="width:84px">1</span></td><td>1</td><td>0–3</td></tr></tbody></table><div class="card"><h3>Bảo trì và phiên bản app (APP-47)</h3><div style="display:flex;flex-direction:column;gap:10px"><div class="fl"><span class="tg"></span><b>Chế độ bảo trì</b><span class="mu">Đang tắt</span></div><div class="fd"><label>Giờ kết thúc dự kiến</label><span class="inp ph">—</span></div><div class="g2"><div class="fd"><label>iOS – bản tối thiểu</label><span class="inp">1.0.0</span></div><div class="fd"><label>iOS – bản mới nhất</label><span class="inp">1.2.0</span></div><div class="fd"><label>Android – bản tối thiểu</label><span class="inp">1.0.0</span></div><div class="fd"><label>Android – bản mới nhất</label><span class="inp">1.2.1</span></div></div></div></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Bảng tham số | Bảng sửa trực tiếp | Có | Có | Giá trị hiện tại |  |
| 2 | Nút “Lưu” | Nút chính | Có | Không |  |  |
| 3 | Khối “Dọn dữ liệu đến hạn” | Thẻ: 4 dòng số lượng, thời điểm dọn gần nhất, nút “Dọn dữ liệu” | Có | Không |  | Số lượng theo BR-06; nút mờ khi không có gì đến hạn. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Lưu” | Thay đổi hợp lệ | MSG-A22-01, lưu, ghi nhật ký. |
| AC-02 | Bấm “Dọn dữ liệu” | Có dữ liệu đến hạn | MSG-A22-09; bấm “Dọn dữ liệu” trong popup: dọn theo BR-06, hiện MSG-A22-10, tải lại số lượng, ghi nhật ký quản trị (BR-07). |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Trong khoảng cho phép |  | MSG-A22-02 |
| V-02 | Phiên bản app | Dạng chính.phụ.vá | MSG-A22-05 |
| V-03 | Đường dẫn cửa hàng | Trống hoặc bắt đầu bằng http:// / https:// | MSG-A22-06 |
| V-04 | Phiên bản tối thiểu (BR-04) | Không lớn hơn phiên bản mới nhất | MSG-A22-07 |
| V-05 | Số thành viên (BR-05) | Khuôn mặt tối thiểu ≤ thành viên tối thiểu ≤ thành viên tối đa | MSG-A22-08 |
| V-06 | Tham số khớp nhau (BR-08) | Đúng các cặp ở BR-08 | Ngưỡng báo số lần còn lại: MSG-A22-11; các cặp khác: MSG-A22-08 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A22-01 | Xác nhận | Popup | Lưu tham số? | {tham số}: {cũ} → {mới}. Áp dụng ngay cho mọi người dùng. | Hủy, Lưu |
| MSG-A22-02 | Lỗi | Dòng lỗi |  | Giá trị phải trong khoảng {min}–{max}. |  |
| MSG-A22-03 | Xác nhận | Popup | Bật chế độ bảo trì? | Mọi người dùng app sẽ thấy màn hình bảo trì và không dùng được app tới khi tắt. | Hủy, Bật bảo trì |
| MSG-A22-04 | Thông báo | Toast |  | Đã lưu tham số. |  |
| MSG-A22-05 | Lỗi | Toast |  | Phiên bản phải có dạng chính.phụ.vá, ví dụ 1.2.0. |  |
| MSG-A22-06 | Lỗi | Toast |  | Đường dẫn cửa hàng phải bắt đầu bằng http:// hoặc https://. |  |
| MSG-A22-07 | Lỗi | Toast |  | {nền tảng}: phiên bản tối thiểu không được lớn hơn phiên bản mới nhất. |  |
| MSG-A22-09 | Xác nhận | Popup | Dọn dữ liệu đến hạn? | Xóa vĩnh viễn {a} tài khoản đã quá 30 ngày chờ xóa và dữ liệu quá thời hạn lưu: {b} nhật ký đăng nhập, mã OTP, phiên xác thực; {c} tọa độ check-in; {d} thông báo. Không hoàn tác được. | Hủy, Dọn dữ liệu |
| MSG-A22-10 | Thông báo | Toast |  | Đã dọn: {a} tài khoản, {b} nhật ký, {c} tọa độ, {d} thông báo. |  |
| MSG-A22-11 | Lỗi | Dòng lỗi; máy chủ từ chối thì Toast |  | {tham số}: phải nhỏ hơn “{giới hạn}” ({max}). |  |
| MSG-A22-08 | Lỗi | Dòng lỗi; máy chủ từ chối thì Toast |  | {tham số}: không được lớn hơn “{giới hạn}” ({max}). |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Số lần sai tối đa đang là 5, báo số lần còn lại từ lần 3 | Đổi số lần sai tối đa thành 3, báo từ lần 2 và lưu | APP-03 khóa tạm sau 3 lần sai; MSG-03-04 hiện “3 lần”; nhật ký ghi 5 → 3 |
| AT-02 | Bán kính mặc định 100 m | Nhập 600 | Hiện MSG-A22-02 (30–500) |
| AT-03 | Tài khoản A yêu cầu xóa 31 ngày trước, B yêu cầu xóa 10 ngày trước, B đã đăng nhập lại khôi phục; thời hạn lưu 90 ngày, có lượt check-in 91 ngày và 89 ngày trước | Bấm “Dọn dữ liệu”, xác nhận | A bị xóa vĩnh viễn, ẩn danh hóa (BR-03 của APP-42); B giữ nguyên; tọa độ lượt 91 ngày bị xóa, lượt 89 ngày giữ; hiện MSG-A22-10; nhật ký chỉ ghi số lượng (BR-06, BR-07) |
| AT-04 | Không có dữ liệu đến hạn | Mở khối “Dọn dữ liệu đến hạn” | Nút “Dọn dữ liệu” mờ, hiện “Không có dữ liệu đến hạn”; gọi thẳng API dọn thì máy chủ không xóa gì (BR-06) |
| AT-05 | Số lần sai tối đa đang là 5 | Đổi thành 3, báo số lần còn lại từ lần 9 | Hiện MSG-A22-11 ở dòng lỗi, nút “Lưu” mờ; gọi thẳng API thì máy chủ từ chối, không lưu gì (BR-08) |
| AT-06 | Điểm Dễ 1, Vừa 2, Khó 3 | Đổi điểm Dễ thành 4 | Hiện MSG-A22-08, không lưu được (BR-08) |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Bảng tham số, nhật ký quản trị. |

## 12. Màn hình liên quan

- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-04 – Nhập mã OTP (file `APP-04.md`)
- APP-17 – Check-in vị trí (file `APP-17.md`)
- APP-18 – Chụp ảnh kép (file `APP-18.md`)
- APP-29 – Gửi đề xuất nhiệm vụ (file `APP-29.md`)
- APP-43 – Báo cáo sự cố và Hỗ trợ (file `APP-43.md`)
- APP-47 – Trạng thái hệ thống (file `APP-47.md`)
- APP-52 – Đăng ký – Bước 2: Tạo tên đăng nhập và mật khẩu (file `APP-52.md`)
- ADM-01 – Đăng nhập (file `ADM-01.md`)

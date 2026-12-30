# ADM-16 – Người dùng

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cộng đồng và kiểm duyệt
- **Màn hình làm gì:** Tra cứu và quản lý người dùng.
- **Thành phần chính:** Ô tìm kiếm, hồ sơ, nhóm, lịch sử nhiệm vụ, nút Khóa / Mở khóa.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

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
| Mã màn hình | ADM-16 |
| Tên màn hình | Người dùng |
| Phân hệ | Web admin – Cộng đồng và kiểm duyệt |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Kiểm duyệt |
| Màn hình trước | Menu Cộng đồng, ADM-15, ADM-17 |
| Màn hình tiếp theo | ADM-17 (bấm nhóm) |
| Màn hình liên quan | APP-03 (khóa tài khoản), APP-41 (sửa ngày sinh), APP-42 (xóa tài khoản) |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-16 tra cứu người dùng app: hồ sơ, cách đăng nhập, nhóm, lịch sử nhiệm vụ, báo cáo liên quan; khóa / mở khóa tài khoản; sửa ngày sinh theo yêu cầu đã xác minh (BR-04 của APP-41).

**Sự kiện kích hoạt**

- Mở menu Cộng đồng → Người dùng.

## 3. Luồng xử lý

### Luồng chính

1. Vào màn thấy ngay danh sách người dùng, có phân trang, người mới tham gia đứng đầu (chốt 28/12/2026). Ô tìm theo tên đăng nhập, email (mọi định dạng email, so khớp theo email chuẩn hóa, QĐ-43, QĐ-44), tên hiển thị hoặc mã tài khoản (GT-000123). Email phải nhập đủ. Chỉ một người khớp thì mở thẳng hồ sơ.
2. Hồ sơ: ảnh, tên hiển thị, tên đăng nhập, email, cách đăng nhập (mật khẩu / Google / Apple), thành phố chính, ngày sinh (BR-03), giới tính, ngày tham gia, trạng thái (Đang hoạt động / Bị khóa / Chờ xóa kèm ngày xóa vĩnh viễn).
3. Các tab: Nhóm (theo thành phố), Lịch sử nhiệm vụ, Tem, Đề xuất, Báo cáo đã gửi, Vi phạm, Đồng ý điều khoản (phiên bản, thời điểm).
4. Tab chung “Yêu cầu bản sao dữ liệu” (cạnh tab “Danh sách người dùng”, có số yêu cầu đang chờ), đầu tab có dòng giải thích “Người chơi xin bản sao dữ liệu cá nhân của họ từ trang web. Bấm Tạo tệp và gửi để gửi link tải tới email của tài khoản trước hạn xử lý.”: các yêu cầu bản sao dữ liệu từ ADM-24 (A2), hạn gần nhất ở đầu, quá hạn thì ghi rõ. Bấm “Tạo tệp và gửi”, xác nhận MSG-A16-06: gửi link tải tới email của tài khoản, hiện MSG-A16-08, ghi nhật ký. Quản trị và Kiểm duyệt đều gửi được, nhưng không xem được nội dung tệp (chốt 24/12/2026).
5. Bấm “Khóa tài khoản”: nhập lý do, xác nhận MSG-A16-01.

### Luồng thay thế – A1. Mở khóa

1. Bấm “Mở khóa”, nhập lý do; người dùng đăng nhập lại được.

### Luồng thay thế – A2. Sửa ngày sinh

1. Chỉ khi có yêu cầu APP-43 đã xác minh: chọn báo cáo trong danh sách báo cáo người đó đã gửi (đây là mã yêu cầu) rồi nhập ngày sinh mới. Người chưa gửi báo cáo nào thì không sửa được. Máy chủ kiểm tra tuổi (BR-11 của APP-05): dưới 16 thì không lưu, cảnh báo MSG-A16-02.

### Luồng ngoại lệ – E1. Không tìm thấy

1. MSG-A16-03.

### Luồng ngoại lệ – E2. Mất mạng

1. MSG-A16-04.

### Luồng ngoại lệ – E3. Không gửi được email bản sao dữ liệu

1. MSG-A16-07, yêu cầu vẫn chờ. Người khác vừa gửi yêu cầu này thì báo không còn chờ gửi.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Khóa tài khoản: hủy mọi phiên, người dùng thấy MSG-01-05 khi mở app; trưởng nhóm bị khóa thì quyền trưởng nhóm tự chuyển cho thành viên đang hoạt động vào nhóm sớm nhất (BR-08 của APP-16). Người bị khóa vẫn ở trong nhóm; tem, điểm, xếp hạng giữ nguyên. Không còn ai đang hoạt động thì giữ quyền. Mở khóa không lấy lại quyền; nếu lúc đó trưởng nhóm vẫn đang bị khóa thì người vừa được mở khóa nhận quyền. |
| BR-02 | Khóa, mở khóa, sửa ngày sinh, gửi bản sao dữ liệu bắt buộc ghi nhật ký quản trị (NFR-08). |
| BR-03 | Không hiện mật khẩu, mã OTP; Quản trị thấy đủ ngày sinh, Kiểm duyệt chỉ thấy năm (NFR-06). |
| BR-04 | Tài khoản chờ xóa chỉ xem, có ghi ngày xóa vĩnh viễn; tài khoản đã xóa vĩnh viễn không tra cứu được. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Tra cứu người dùng (`a16-user`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it on">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cộng đồng / <b>Người dùng</b></div><div class="us"><span class="pl gy">Kiểm duyệt</span><span>kiemduyet.01@gotogether.vn</span><div class="av">LH</div></div></div><div class="ct"><div class="hd"><h1>Người dùng</h1><div class="sp"></div><span class="inp ph" style="width:380px">🔍 Tên đăng nhập, email, tên hiển thị, mã tài khoản</span></div><div style="display:grid;grid-template-columns:330px 1fr;gap:14px"><div class="card"><div style="display:flex;gap:12px;align-items:center;margin-bottom:12px"><div style="width:56px;height:56px;border-radius:50%;background:#FFC83A;display:grid;place-items:center;font:900 20px Nunito,sans-serif;box-shadow:0 0 0 3px #FFC83A,0 0 0 6px #FFF1CC">MA</div><div><div style="font:900 17px Nunito,sans-serif">Minh Anh</div><div class="mu">@minh.anh · U-10482</div></div></div><dl class="dl" style="grid-template-columns:110px 1fr"><dt>Email</dt><dd>minhanh.98@gmail.com</dd><dt>Đăng nhập</dt><dd>Mật khẩu, Google</dd><dt>Thành phố</dt><dd>Hà Nội</dd><dt>Năm sinh</dt><dd>2001</dd><dt>Giới tính</dt><dd>Nữ</dd><dt>Tham gia</dt><dd>12/09/2026</dd><dt>Trạng thái</dt><dd><span class="pl gr">Đang hoạt động</span></dd></dl><div class="fl" style="margin-top:12px"><span class="bt d">Khóa tài khoản</span><span class="bt g">Sửa ngày sinh</span></div></div><div style="display:flex;flex-direction:column;gap:10px"><div class="tabs"><span class="">Nhóm</span><span class="on">Nhiệm vụ</span><span class="">Tem</span><span class="">Đề xuất</span><span class="">Báo cáo</span><span class="">Vi phạm</span><span class="">Điều khoản</span><span class="">Dữ liệu</span></div><table class="t"><thead><tr><th>Thời điểm</th><th>Nhiệm vụ</th><th>Nhóm</th><th>Điểm</th><th>Trạng thái</th></tr></thead><tbody><tr><td>29/11/2026 16:20</td><td>NV-0142 Thử món mới ở quán chè…</td><td>Đi Đâu Đó</td><td>+2</td><td><span class="pl gr">Hoàn thành</span></td></tr><tr><td>22/11/2026 10:05</td><td>NV-0141 Chụp ảnh cầu Long Biên</td><td>Đi Đâu Đó</td><td>+1</td><td><span class="pl gr">Hoàn thành</span></td></tr><tr><td>15/11/2026 09:40</td><td>NV-0139 Đạp xe Hồ Tây</td><td>Đi Đâu Đó</td><td>+3</td><td><span class="pl rd">Bị hủy</span></td></tr></tbody></table></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Ô tìm, bảng kết quả | Ô nhập, nút “Tìm kiếm”, bảng | Có (bảng ẩn khi đang mở một người) | Có | Trống: hiện mọi người dùng | Bảng: tên, mã, email, thành phố, ngày tham gia, trạng thái. Từ khóa và người đang mở nằm trên địa chỉ trang. |
| 2 | Hồ sơ | Khối chỉ đọc | Khi mở một người | Không |  | Bị khóa: hiện lý do và thời điểm khóa. Chờ xóa: hiện ngày xóa vĩnh viễn. |
| 3 | Các tab lịch sử | Tab + bảng | Khi mở một người | Không | Nhóm | Nhóm, Nhiệm vụ, Tem, Đề xuất, Báo cáo, Vi phạm, Điều khoản. Bấm đề xuất mở ADM-07, bấm báo cáo mở ADM-15 (theo quyền). Bấm nhóm mở ADM-17. |
| 4 | Nút Khóa / Mở khóa, Sửa ngày sinh | Nút | Có (Sửa ngày sinh chỉ Quản trị) | Không |  |  |
| 5 | Tab “Yêu cầu bản sao dữ liệu” | Bảng, lọc Chờ gửi / Tất cả | Có | Không | Chờ gửi | Người yêu cầu, email nhận link, lúc yêu cầu, hạn xử lý, trạng thái (Chờ gửi / Đã gửi link / Link hết hạn), người gửi. Bấm dòng mở hồ sơ. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Khóa tài khoản” | Đang hoạt động | MSG-A16-01, khóa. |
| AC-02 | Bấm “Mở khóa” | Bị khóa | A1. |
| AC-03 | Bấm “Sửa ngày sinh” | Quản trị, tài khoản không chờ xóa, có báo cáo APP-43 | A2. |
| AC-04 | Bấm “Tạo tệp và gửi” | Yêu cầu đang chờ | MSG-A16-06, gửi link tải (luồng chính 4). |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Lý do khóa / mở khóa | 10–300 ký tự. | MSG-A16-05 |
| V-02 | Ngày sinh mới | Từ đủ 16 tuổi. | MSG-A16-02 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A16-01 | Xác nhận | Popup | Khóa tài khoản {tên đăng nhập}? | Người dùng bị đăng xuất ngay và không đăng nhập được tới khi mở khóa. | Hủy, Khóa |
| MSG-A16-02 | Lỗi | Dòng lỗi |  | Ngày sinh này dưới 16 tuổi, không lưu được. |  |
| MSG-A16-03 | Thông báo | Khung |  | Không tìm thấy người dùng phù hợp. |  |
| MSG-A16-04 | Lỗi | Toast | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A16-05 | Lỗi | Dòng lỗi |  | Bạn nhập lý do (10–300 ký tự). |  |
| MSG-A16-06 | Xác nhận | Popup | Gửi bản sao dữ liệu cho {tên đăng nhập}? | Link tải được gửi tới email của tài khoản. Bạn không xem được nội dung tệp. | Hủy, Tạo tệp và gửi |
| MSG-A16-07 | Lỗi | Toast | Chưa gửi được email | Yêu cầu vẫn đang chờ. Bạn thử lại sau ít phút nhé. | Thử lại |
| MSG-A16-08 | Thông báo | Toast |  | Đã gửi link tải tới email của người dùng. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Tài khoản đăng ký bằng email minh.anh+go@googlemail.com | Tìm “minhanh@gmail.com” | Tìm thấy tài khoản (so khớp email chuẩn hóa) |
| AT-02 | Người dùng đang đăng nhập trên 2 máy | Admin khóa tài khoản | Cả 2 máy bị đăng xuất, lần mở app tiếp theo hiện MSG-01-05 |
| AT-03 | Có yêu cầu bản sao dữ liệu đang chờ | Bấm “Tạo tệp và gửi”, xác nhận | Người dùng nhận email có link tải, yêu cầu rời danh sách chờ, có nhật ký |
| AT-04 | Dịch vụ email lỗi | Bấm “Tạo tệp và gửi”, xác nhận | Hiện MSG-A16-07, yêu cầu vẫn chờ |
| AT-05 | Có nhiều người dùng, gồm cả người chưa điền hồ sơ và tài khoản đã xóa vĩnh viễn | Mở màn Người dùng, chưa nhập từ khóa | Hiện danh sách có phân trang, người mới tham gia đứng đầu, không có tài khoản đã xóa vĩnh viễn |
| AT-06 | Có người dùng tên “Thuỳ Trang” | Tìm “thuy trang” hoặc “THUY TRANG” | Tìm thấy (gõ không dấu ra cả tên có dấu, không phân biệt hoa thường) |
| AT-07 | Có “Thuỳ Trang”, “Thùy Dung”, “Thuy Trang”, “Thuý Trang” | Tìm “thuỳ” hoặc “THÙY” | Chỉ ra “Thuỳ Trang” và “Thùy Dung” (gõ có dấu phải khớp đúng dấu; hai kiểu đặt dấu của cùng một chữ coi là một) |
| AT-08 | Có “Đặng Mỹ”, “Đăng”, “Đăn”, “Dang Mỹ” | Tìm “đăng”, “đă”, “đang”, “đằng” | “đăng”, “đang” ra “Đặng Mỹ” và “Đăng”; “đă” ra thêm “Đăn”; “đằng” không ra ai; không từ khóa nào ra “Dang Mỹ” (chữ chưa gõ dấu thì bỏ qua dấu, chữ đã gõ dấu phải khớp đúng) |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Tài khoản, hồ sơ, nhóm, lịch sử, nhật ký quản trị. |

## 12. Yêu cầu phi chức năng riêng

- Tìm kiếm trả kết quả ≤ 1 giây với 50.000 tài khoản.

## 13. Màn hình liên quan

- ADM-15 – Báo cáo vi phạm (file `ADM-15.md`)
- ADM-17 – Nhóm (file `ADM-17.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)
- APP-41 – Chỉnh sửa hồ sơ (file `APP-41.md`)
- APP-42 – Cài đặt (file `APP-42.md`)
- ADM-24 – Yêu cầu xóa tài khoản và dữ liệu (file `ADM-24.md`)

# ADM-02 – Dashboard

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Tổng quan
- **Màn hình làm gì:** Theo dõi MVP có đạt ngưỡng tiếp tục không và nhắc việc đang chờ xử lý.
- **Thành phần chính:** % nhóm hoàn thành ít nhất 2 nhiệm vụ/tháng (ngưỡng 40%), số nhóm hoạt động mỗi tuần, lượt hoàn thành, tỷ lệ hoàn thành nhiệm vụ, người dùng mới, người chơi theo giới tính và độ tuổi; khối “Việc cần làm” theo vai trò (QĐ-82).
- **Ghi chú từ danh sách màn hình:** Lọc theo thành phố và theo mùa.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01 tới BR-10.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-02 |
| Tên màn hình | Dashboard |
| Phân hệ | Web admin – Tổng quan |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị (đầy đủ); Nội dung, Kiểm duyệt (chỉ xem, không xuất Excel). Vai trò Tài trợ phát triển sau |
| Màn hình trước | ADM-01, menu Tổng quan |
| Màn hình tiếp theo | ADM-03, ADM-16, ADM-17, ADM-27 (bấm vào từng thẻ); ADM-06, ADM-15, ADM-16, ADM-19, ADM-22 (bấm vào từng việc) |
| Màn hình liên quan | ADM-19 Mùa chơi, ADM-18 Danh mục |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-02 trả lời hai câu hỏi: hôm nay cần xử lý việc gì, và MVP có đạt ngưỡng tiếp tục hay không. Chỉ số chính: tỷ lệ nhóm hoạt động hoàn thành từ 2 nhiệm vụ trở lên trong tháng, ngưỡng ≥ 40%. Kèm các chỉ số phụ để theo dõi sức khỏe sản phẩm.

**Điều kiện trước**

- Có ít nhất 1 mùa ở ADM-19.

**Sự kiện kích hoạt**

- Đăng nhập với vai trò Quản trị hoặc chọn menu Tổng quan.

## 3. Luồng xử lý

### Luồng chính

1. Khối “Việc cần làm” ở đầu trang, trước bộ lọc vì không theo bộ lọc (BR-06). Mỗi việc một ô: số lượng, tên việc, lý do, nút mở màn xử lý. Hết việc thì chỉ hiện một dòng “Không có việc nào cần xử lý”.
2. Bộ lọc: Thành phố (Tất cả hoặc một thành phố, theo ADM-18), Mùa chơi (ADM-19, chỉ chọn được khi đã chọn thành phố, BR-07), Tháng.
3. Thẻ chính “Tỷ lệ nhóm chơi đều”: % nhóm hoạt động có ≥ 2 lượt hoàn thành trong tháng, thanh 0–100% có vạch ngưỡng, và số nhóm còn thiếu hoặc vượt so với ngưỡng. Xanh “Đạt ngưỡng” khi ≥ 40%, đỏ “Chưa đạt ngưỡng” khi < 40%; dưới 10 nhóm hoạt động thì chưa kết luận (BR-10). Bên dưới là số của tối đa 4 tháng, bỏ các tháng trống ở đầu.
4. Bốn thẻ phụ: nhóm hoạt động tuần này, kèm số của tuần trước; lượt hoàn thành và người dùng mới (BR-09) trong tháng, kèm số của tháng trước; tỷ lệ hoàn thành nhiệm vụ (BR-08). Bấm thẻ thì mở màn hình liên quan (ADM-17, ADM-27, ADM-16, ADM-03), nếu vai trò vào được màn đó.
5. Hai thẻ dưới cùng: số nhóm hoạt động theo tuần (nhóm có ≥ 1 lượt hoàn thành trong tuần, đánh dấu “Tuần này”); phân bổ độ tuổi (16–18, 19–22, 23–27, 28–35, trên 35) và giới tính.

### Luồng thay thế – A1. Xuất dữ liệu

1. Bấm “Xuất Excel”: tải file .xlsx các chỉ số theo bộ lọc hiện tại.

### Luồng ngoại lệ – E1. Chưa có dữ liệu

1. Mùa chưa bắt đầu hoặc chưa có lượt hoàn thành: thẻ hiện “Chưa có dữ liệu” (MSG-A02-01).

### Luồng ngoại lệ – E2. Mất mạng / máy chủ lỗi

1. MSG-A02-02 / MSG-A02-03 bằng toast. Đang có số liệu cũ thì giữ nguyên; chưa có thì hiện “Chưa tải được dữ liệu” kèm “Thử lại”. “Việc cần làm” không đếm được thì ghi một dòng “Chưa đếm được việc cần làm” kèm “Đếm lại”, không hiện khối cảnh báo.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Nhóm hoạt động trong tháng = nhóm có ≥ 2 người từng là thành viên trong tháng đó và ≥ 1 lượt hoàn thành trong tháng đó; nhóm giải tán sau đó vẫn tính, nên số của tháng cũ không đổi khi nhóm mất người. Tỷ lệ nhóm chơi đều = số nhóm hoạt động có ≥ 2 lượt hoàn thành / tổng số nhóm hoạt động. Ngưỡng: ≥ 40%, chỉnh ở ADM-22. |
| BR-02 | Tháng tính theo tháng dương lịch, giờ Việt Nam; lượt bị hủy ở ADM-15 không tính. |
| BR-03 | Độ tuổi tính từ năm sinh (NFR-06: thống kê chỉ dùng năm sinh); mọi người dùng đều từ đủ 16 tuổi (QĐ-48). Tuổi = năm của tháng đang xem trừ năm sinh; đếm người đã có hồ sơ tính đến hết tháng, theo thành phố chính. Ô có từ 1 tới 4 người chỉ hiện “Dưới 5”, máy chủ không trả số thật. |
| BR-04 | Dashboard chỉ đọc; số liệu tính khi mở dashboard hoặc đổi bộ lọc (không tổng hợp theo giờ, QĐ-82), được dùng lại kết quả đã tính trong tối đa 5 phút; hiện thời điểm tính. |
| BR-05 | Phạm vi MVP (QĐ-65): không có thẻ doanh thu Premium và vé. Thẻ nhiệm vụ tài trợ và voucher phát triển sau (quyết định 04/12/2026). |
| BR-06 | “Việc cần làm” (QĐ-82): đếm lúc mở dashboard, mỗi vai trò chỉ thấy việc ở màn mình vào được. Thứ tự: báo cáo chờ xử lý, yêu cầu gỡ ảnh (ADM-15); yêu cầu bản sao dữ liệu (ADM-16); mùa chờ chốt (BR-07 của ADM-19); tài khoản đã chờ xóa đủ 30 ngày (BR-06 của ADM-22); đề xuất “Đã gửi” (ADM-06); dữ liệu quá thời hạn lưu (BR-06 của ADM-22). Việc bằng 0 thì ẩn. Có việc không đếm được thì ghi “Chưa đếm được hết các việc.” kèm nút “Đếm lại”, không báo là hết việc. |
| BR-07 | Mỗi thành phố có mùa riêng (QĐ-77): xem “Tất cả thành phố” thì khóa ô Mùa và gộp mọi mùa; chọn thành phố thì mặc định mùa đang chạy, không có thì mùa kết thúc gần nhất, và ô Tháng chỉ có các tháng của mùa đó. Tuần là tuần chơi của mùa; xem tất cả thành phố thì tính Thứ Hai – Chủ nhật. |
| BR-08 | Tỷ lệ hoàn thành nhiệm vụ = số lần nhóm hoàn thành / số lần nhóm check-in thành công trong tháng; một nhóm làm lại cùng một nhiệm vụ chỉ tính một lần. |
| BR-09 | Người dùng mới = người hoàn tất hồ sơ trong tháng, theo thành phố chính; không lọc theo mùa. |
| BR-10 | Dưới 10 nhóm hoạt động trong tháng thì thẻ chính ghi “Chưa đủ nhóm để đánh giá”, không tô xanh / đỏ, vì mỗi nhóm làm tỷ lệ đổi từ 10 điểm trở lên. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

![ADM-02](images/ADM-02.jpg)

Khác mockup: “Việc cần làm” là khối nổi bật ở đầu trang; thẻ chính dùng thanh có vạch ngưỡng và số theo tháng luôn hiện thay cho biểu đồ đường; 4 thẻ phụ xếp 2 × 2; độ tuổi và giới tính là bảng có thanh ngang, mỗi giới tính một cột, để không phải phân biệt bằng màu, thêm cột “Khác / không nói”.

### 5.1 Trạng thái: Dashboard (`a02-dash`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it on">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Tổng quan / <b>Dashboard</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Dashboard</h1><div class="sp"></div><span class="sel" style="width:170px">Tất cả thành phố</span><span class="sel" style="width:160px">Mùa Đông 2026</span><span class="sel" style="width:140px">Tháng 12/2026</span><span class="bt s">Xuất Excel</span></div><div style="display:grid;grid-template-columns:1.3fr 1fr;gap:14px"><div class="card"><div style="display:flex;justify-content:space-between"><div><div class="mu" style="font-weight:600">Tỷ lệ nhóm chơi đều (nhóm có ≥ 2 lượt hoàn thành trong tháng)</div><div style="font:900 40px Nunito,sans-serif;color:#0E7A57">46%</div><div class="mu">Ngưỡng tiếp tục 40% · tăng 5 điểm so với tháng trước</div></div><span class="pl gr">Đạt ngưỡng</span></div><svg width="100%" height="90" viewBox="0 0 360 90" preserveAspectRatio="none"><line x1="0" y1="21.947069943289222" x2="360" y2="21.947069943289222" stroke="#FF5A47" stroke-dasharray="4 4"/><polyline points="0,42.362948960302454 120,32.15500945179584 240,20.245746691871446 360,11.73913043478261" fill="none" stroke="#2ED3A0" stroke-width="3"/><circle cx="0" cy="42.362948960302454" r="4" fill="#2ED3A0"/><circle cx="120" cy="32.15500945179584" r="4" fill="#2ED3A0"/><circle cx="240" cy="20.245746691871446" r="4" fill="#2ED3A0"/><circle cx="360" cy="11.73913043478261" r="4" fill="#2ED3A0"/></svg><div class="mu" style="display:flex;justify-content:space-between"><span>T9</span><span>T10</span><span>T11</span><span>T12</span></div></div><div class="g2"><div class="kp"><div class="l">Nhóm hoạt động tuần này</div><div class="v">312</div><div class="s">+8% so với tuần trước</div></div><div class="kp"><div class="l">Hoàn thành nhiệm vụ tài trợ</div><div class="v">38%</div><div class="s">142 / 374 nhóm</div></div><div class="kp"><div class="l">Voucher đã phát / đã dùng</div><div class="v">420 / 251</div><div class="s">Tỷ lệ dùng 60%</div></div><div class="kp"><div class="l">Người dùng mới</div><div class="v">1.208</div><div class="s">Trong tháng</div></div></div></div><div style="display:grid;grid-template-columns:1.3fr 1fr;gap:14px"><div class="card"><h3>Phân bổ độ tuổi và giới tính</h3><div style="display:flex;align-items:flex-end;gap:14px;height:110px;padding-top:6px"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><div style="width:100%;display:flex;gap:3px;align-items:flex-end;height:86px"><div style="flex:1;background:#4CB8FF;border-radius:4px 4px 0 0;height:15%"></div><div style="flex:1;background:#FFC83A;border-radius:4px 4px 0 0;height:12.25%"></div></div><span style="font-size:11.5px;color:#6A7390">16–18</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><div style="width:100%;display:flex;gap:3px;align-items:flex-end;height:86px"><div style="flex:1;background:#4CB8FF;border-radius:4px 4px 0 0;height:52.5%"></div><div style="flex:1;background:#FFC83A;border-radius:4px 4px 0 0;height:47.5%"></div></div><span style="font-size:11.5px;color:#6A7390">19–22</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><div style="width:100%;display:flex;gap:3px;align-items:flex-end;height:86px"><div style="flex:1;background:#4CB8FF;border-radius:4px 4px 0 0;height:45%"></div><div style="flex:1;background:#FFC83A;border-radius:4px 4px 0 0;height:37.5%"></div></div><span style="font-size:11.5px;color:#6A7390">23–27</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><div style="width:100%;display:flex;gap:3px;align-items:flex-end;height:86px"><div style="flex:1;background:#4CB8FF;border-radius:4px 4px 0 0;height:18.75%"></div><div style="flex:1;background:#FFC83A;border-radius:4px 4px 0 0;height:15%"></div></div><span style="font-size:11.5px;color:#6A7390">28–35</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><div style="width:100%;display:flex;gap:3px;align-items:flex-end;height:86px"><div style="flex:1;background:#4CB8FF;border-radius:4px 4px 0 0;height:5%"></div><div style="flex:1;background:#FFC83A;border-radius:4px 4px 0 0;height:3.75%"></div></div><span style="font-size:11.5px;color:#6A7390">Trên 35</span></div></div><div class="mu" style="display:flex;gap:14px;margin-top:6px"><span><b style="color:#4CB8FF">■</b> Nam</span><span><b style="color:#FFC83A">■</b> Nữ</span></div></div><div class="card"><h3>Nhóm hoạt động theo tuần</h3><div style="display:flex;align-items:flex-end;gap:14px;height:110px;padding-top:6px"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><div style="width:100%;display:flex;gap:3px;align-items:flex-end;height:86px"><div style="flex:1;background:#4CB8FF;border-radius:4px 4px 0 0;height:76.92307692307693%"></div></div><span style="font-size:11.5px;color:#6A7390">T1</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><div style="width:100%;display:flex;gap:3px;align-items:flex-end;height:86px"><div style="flex:1;background:#4CB8FF;border-radius:4px 4px 0 0;height:85.8974358974359%"></div></div><span style="font-size:11.5px;color:#6A7390">T2</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><div style="width:100%;display:flex;gap:3px;align-items:flex-end;height:86px"><div style="flex:1;background:#4CB8FF;border-radius:4px 4px 0 0;height:92.94871794871796%"></div></div><span style="font-size:11.5px;color:#6A7390">T3</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><div style="width:100%;display:flex;gap:3px;align-items:flex-end;height:86px"><div style="flex:1;background:#4CB8FF;border-radius:4px 4px 0 0;height:100%"></div></div><span style="font-size:11.5px;color:#6A7390">T4</span></div></div></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Bộ lọc | 3 danh sách chọn | Có | Có | Tất cả thành phố, tháng hiện tại; chọn thành phố thì mùa đang chạy | BR-07 |
| 2 | Thẻ “Tỷ lệ nhóm chơi đều” | Thẻ số, thanh có vạch ngưỡng, bảng theo tháng | Có | Không |  | BR-01, BR-10. |
| 3 | Thẻ phụ | Thẻ số | Có | Không |  | Nhóm hoạt động tuần, lượt hoàn thành, tỷ lệ hoàn thành nhiệm vụ, người dùng mới. Tháng đầu của mùa không có số tháng trước. |
| 4 | Biểu đồ độ tuổi, giới tính | Biểu đồ cột | Có | Không |  |  |
| 5 | Nút “Xuất Excel” | Nút phụ | Chỉ Quản trị | Không |  |  |
| 6 | Khối “Việc cần làm” | Khối cảnh báo, mỗi việc một ô bấm được | Có; hết việc thì còn một dòng | Không |  | BR-06. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Đổi bộ lọc | Bất kỳ | Tải lại số liệu. |
| AC-02 | Bấm thẻ | Bất kỳ | Mở chi tiết. |
| AC-03 | Bấm “Xuất Excel” | Vai trò Quản trị | A1. |
| AC-04 | Bấm một việc ở “Việc cần làm” | Vai trò vào được màn đó | Mở ADM-15 (đúng hàng chờ), tab “Yêu cầu bản sao dữ liệu” ở ADM-16, ADM-19, ADM-06 hoặc khối “Dọn dữ liệu đến hạn” ở ADM-22. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A02-01 | Thông báo | Trong thẻ |  | Chưa có dữ liệu cho bộ lọc này. |  |
| MSG-A02-02 | Lỗi | Toast | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A02-03 | Lỗi | Toast | Hệ thống đang bận | Máy chủ chưa phản hồi. Bạn thử lại sau ít phút. | Thử lại |

## 9. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Tháng 12, Hà Nội có 50 nhóm hoạt động, 21 nhóm có ≥ 2 lượt hoàn thành | Mở dashboard lọc Hà Nội, tháng 12 | Thẻ chính hiện 42,0%, màu xanh “Đạt ngưỡng” |
| AT-02 | Một lượt hoàn thành bị hủy ở ADM-15 | Mở lại dashboard sau 5 phút | Lượt đó không còn được tính (BR-04) |
| AT-03 | Có 1 mùa chờ chốt và 2 tài khoản đã chờ xóa đủ 30 ngày | Quản trị mở dashboard | “Việc cần làm” hiện “1 mùa chờ chốt”, “2 tài khoản quá hạn xóa”, bấm mở đúng màn (BR-06) |
| AT-04 | Có việc ở mọi loại | Nội dung, Kiểm duyệt mở dashboard | Nội dung chỉ thấy đề xuất chờ duyệt; Kiểm duyệt thấy báo cáo, yêu cầu gỡ ảnh, yêu cầu bản sao dữ liệu (BR-06) |
| AT-05 | Không có việc nào | Mở dashboard | Hiện “Không có việc nào cần xử lý”, không hiện khối cảnh báo |
| AT-06 | Tháng đang xem có 9 nhóm hoạt động | Mở dashboard | Thẻ chính ghi “Chưa đủ nhóm để đánh giá” (BR-10) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ (kho thống kê) | Lượt hoàn thành, nhóm, người dùng (năm sinh, giới tính); tính khi mở dashboard (BR-04). |
| Máy chủ | Số mùa chờ chốt, số tài khoản quá hạn xóa, dữ liệu quá thời hạn lưu, báo cáo, yêu cầu gỡ ảnh, yêu cầu bản sao dữ liệu, đề xuất chờ xử lý (BR-06). |

## 11. Yêu cầu phi chức năng riêng

- Tải dashboard ≤ 3 giây với dữ liệu 1 mùa, 3 thành phố.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| dashboard_view | Mở ADM-02 | Bộ lọc |

## 13. Màn hình liên quan

- ADM-01 – Đăng nhập (file `ADM-01.md`)
- ADM-03 – Kho nhiệm vụ (file `ADM-03.md`)
- ADM-16 – Người dùng (file `ADM-16.md`)
- ADM-17 – Nhóm (file `ADM-17.md`)
- ADM-27 – Bảng xếp hạng (file `ADM-27.md`)
- ADM-06 – Đề xuất nhiệm vụ (file `ADM-06.md`)
- ADM-15 – Báo cáo vi phạm (file `ADM-15.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)
- ADM-19 – Mùa chơi (file `ADM-19.md`)
- ADM-18 – Danh mục (file `ADM-18.md`)

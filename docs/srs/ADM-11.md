# ADM-11 – Gói Premium (phát triển sau, QĐ-65)

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Tài trợ, Premium và vé
- **Màn hình làm gì:** Xem gói và quản lý quyền lợi.
- **Thành phần chính:** Giá Gói tháng, Gói 3 tháng (90 ngày), thời gian dùng thử (chỉ xem, lấy từ App Store / Google Play); danh sách quyền lợi (sửa được); tra cứu giao dịch theo mã giao dịch gốc.
- **Ghi chú từ danh sách màn hình:** Giá Premium cài và đổi trên App Store Connect / Google Play Console, không đổi ở admin (QĐ-41, QĐ-54).
- **Phiên bản SRS:** 1.2 · Phát triển sau (QĐ-65) · cập nhật 30/11/2026

> ⚠️ **PHÁT TRIỂN SAU (QĐ-65).** Tạm hoãn sang giai đoạn sau theo QĐ-65 (chức năng liên quan đến tiền). Đặc tả bên dưới được giữ nguyên để phát triển sau, không xóa. Ở MVP: không bán Premium nên chưa làm ADM-11.
> Không code chức năng thu tiền / hoàn tiền của màn hình này ở MVP. Chỉ làm phần ghi trong câu “Ở MVP” (nếu có) và để chỗ nối sẵn.

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-11 |
| Tên màn hình | Gói Premium |
| Phân hệ | Web admin – Premium và vé |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị |
| Màn hình trước | Menu Premium và vé |
| Màn hình tiếp theo | ADM-13 (tra cứu giao dịch) |
| Màn hình liên quan | APP-34, APP-42 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-11 hiển thị tham chiếu giá Premium lấy từ App Store / Google Play (không sửa giá trên web, QĐ-41), cho sửa danh sách chữ mô tả quyền lợi, và tra cứu giao dịch Premium theo mã biên nhận gốc (QĐ-54).

**Sự kiện kích hoạt**

- Mở menu Premium và vé → Gói Premium.

## 3. Luồng xử lý

### Luồng chính

1. Khối giá (chỉ đọc): Gói tháng {gia_thang}, Gói 3 tháng (90 ngày) {gia_3_thang}, dùng thử {ngay_dung_thu} ngày, theo từng nền tảng, kèm thời điểm đồng bộ gần nhất.
2. Danh sách quyền lợi: sửa chữ, sắp xếp, bật / tắt từng dòng; hiển thị ở APP-34.
3. Ô tra cứu theo mã giao dịch gốc (original transaction ID / purchase token): hiện tài khoản, nền tảng, trạng thái theo 6 trạng thái (BR-07 của APP-34), lịch sử thông báo cửa hàng.

### Luồng ngoại lệ – E1. Không đồng bộ được giá

1. Hiện giá gần nhất kèm cảnh báo MSG-A11-01.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Không sửa giá ở đây; đổi giá trên App Store Connect / Google Play Console (QĐ-41). |
| BR-02 | Sửa danh sách quyền lợi ghi nhật ký quản trị. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Gói Premium (phát triển sau) (`a11-premium`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch phát hành tuần</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it on">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Tài trợ / <b>Gói Premium</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Gói Premium</h1><div class="sp"></div></div><div class="nt wr">⚠ Phát triển sau (QĐ-65): chức năng có thu tiền chưa làm ở MVP. Mockup để tham khảo khi mở lại.</div><div class="g2"><div class="card"><h3>Giá (đọc từ App Store / Google Play)</h3><dl class="dl"><dt>Gói tháng</dt><dd>{gia_thang}</dd><dt>Gói 3 tháng</dt><dd>{gia_3_thang}</dd><dt>Dùng thử</dt><dd>{ngay_dung_thu} ngày</dd></dl></div><div class="card"><h3>Quyền lợi hiển thị ở APP-34</h3><div style="display:flex;flex-direction:column;gap:8px"><span class="inp">⠿ Mở nhiệm vụ bí mật mỗi tuần</span><span class="inp">⠿ Viền vàng và huy hiệu trên avatar</span><span class="inp">⠿ Ưu đãi mua vé chung kết sớm</span><span class="bt g">+ Thêm quyền lợi</span></div></div></div><div class="card"><h3>Tra cứu giao dịch</h3><div class="fl"><span class="inp ph" style="width:360px">Mã giao dịch hoặc email người dùng</span><span class="bt s">Tra cứu</span></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Khối giá | Chỉ đọc | Có | Không |  |  |
| 2 | Danh sách quyền lợi | Danh sách sửa được | Có | Có |  | Mỗi dòng ≤ 80 ký tự. |
| 3 | Ô tra cứu giao dịch | Ô nhập | Có | Có |  |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Lưu danh sách quyền lợi | Có thay đổi | Lưu, ghi nhật ký. |
| AC-02 | Tra cứu | Đã nhập mã | Hiện giao dịch. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Dòng quyền lợi | 1–80 ký tự. | MSG-A11-02 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A11-01 | Cảnh báo | Banner |  | Chưa đồng bộ được giá từ cửa hàng. Đang hiện giá lúc {thời điểm}. |  |
| MSG-A11-02 | Lỗi | Dòng lỗi |  | Mỗi dòng quyền lợi 1–80 ký tự. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Quản trị mở ADM-11 | Cố sửa ô giá | Ô giá chỉ đọc, không có thao tác sửa |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Cửa hàng ứng dụng | Giá, dùng thử. |
| Máy chủ | Danh sách quyền lợi, giao dịch Premium. |

## 12. Màn hình liên quan

- ADM-13 – Đơn hàng (file `ADM-13.md`)
- APP-34 – Giới thiệu Premium (file `APP-34.md`)
- APP-42 – Cài đặt (file `APP-42.md`)

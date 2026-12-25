# ADM-07 – Duyệt đề xuất

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Nhiệm vụ
- **Màn hình làm gì:** Ra quyết định cho một đề xuất.
- **Thành phần chính:** Nội dung, bản đồ, checklist (an toàn, hợp pháp, phù hợp mọi lứa tuổi, không quảng cáo trá hình, không trùng nhiệm vụ cũ), sửa nội dung, nút Yêu cầu bổ sung, Duyệt, Từ chối kèm lý do.
- **Ghi chú từ danh sách màn hình:** Duyệt thì nhiệm vụ vào kho và người đề xuất nhận huy hiệu.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, V-01, V-02, V-03.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-07 |
| Tên màn hình | Duyệt đề xuất |
| Phân hệ | Web admin – Nhiệm vụ |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Nội dung |
| Màn hình trước | ADM-06 |
| Màn hình tiếp theo | ADM-06; ADM-04 (sau khi Duyệt) |
| Màn hình liên quan | APP-29, APP-31, APP-44, APP-26 (huy hiệu) |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-07 ra quyết định cho một đề xuất: Duyệt, Cần bổ sung hoặc Từ chối. Duyệt thì đề xuất thành nhiệm vụ trong kho ADM-03 và người gửi tiến gần huy hiệu “Người dẫn đường”.

**Điều kiện trước**

- Đề xuất ở trạng thái Đã gửi.

**Sự kiện kích hoạt**

- Bấm một đề xuất ở ADM-06.

**Kết quả sau khi hoàn thành**

- Trạng thái đề xuất đổi; người gửi nhận thông báo MSG-31-01 (APP-39).

## 3. Luồng xử lý

### Luồng chính

1. Hiển thị nội dung đề xuất, bản đồ địa điểm và tên người gửi.
2. Checklist duyệt: an toàn, hợp pháp, phù hợp mọi lứa tuổi từ 16, không quảng cáo trá hình, kiểm tra được bằng GPS + ảnh kép.
3. Chọn 1 trong 3 quyết định: Duyệt / Cần bổ sung / Từ chối; Cần bổ sung và Từ chối bắt buộc nhập ghi chú (10–300 ký tự).
4. Bấm “Xác nhận”: lưu trạng thái, gửi thông báo cho người gửi, ghi nhật ký.

### Luồng thay thế – A1. Duyệt

1. Đề xuất chuyển “Đã duyệt”; hệ thống tạo nhiệm vụ Nháp trong ADM-03 (nguồn “Đề xuất” chỉ hiện ở Web admin, không ghi người đề xuất) và mở ADM-04 để hoàn thiện.
2. Cộng 1 vào tiến độ huy hiệu “Người dẫn đường” của người gửi; đủ 5 đề xuất Đã duyệt thì trao huy hiệu và gửi MSG-26-01 (BR-03 của APP-31).

### Luồng thay thế – A2. Cần bổ sung

1. Đề xuất chuyển “Cần bổ sung”, ghi chú hiện ở APP-44; người gửi sửa và gửi lại (không tính giới hạn tuần).

### Luồng thay thế – A3. Từ chối

1. Đề xuất chuyển “Từ chối”, khóa; lý do chỉ người gửi thấy (BR-02 của APP-44).

### Luồng ngoại lệ – E1. Thiếu ghi chú

1. MSG-A07-01.

### Luồng ngoại lệ – E2. Người khác vừa xử lý

1. Đề xuất đã đổi trạng thái bởi người khác: MSG-A07-02, tải lại.

### Luồng ngoại lệ – E3. Mất mạng

1. MSG-A07-03.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Đúng 4 trạng thái của QĐ-58. Chỉ đề xuất Đã gửi mới ra quyết định được. |
| BR-02 | Cần bổ sung và Từ chối bắt buộc ghi chú / lý do. |
| BR-03 | Duyệt: tạo nhiệm vụ Nháp trong ADM-03 và cộng tiến độ huy hiệu; đề xuất dừng ở “Đã duyệt”, xếp lịch nhiệm vụ không đổi trạng thái đề xuất. |
| BR-04 | Duyệt không cộng điểm bảng xếp hạng (BR-05 của APP-29). |
| BR-05 | Mọi quyết định ghi nhật ký quản trị. Người khác đang mở đề xuất thì chỉ xem, không ra quyết định được (BR-03 của ADM-06). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-07 – Duyệt đề xuất](images/ADM-07.jpg)

_Duyệt đề xuất_

### 5.1 Trạng thái: Duyệt đề xuất (`a07-review`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it on">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Nhiệm vụ / Đề xuất / <b>Ăn kem Tràng Tiền</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Ăn kem Tràng Tiền</h1><div class="sp"></div><span class="pl bl">Đã gửi</span><span class="pl yl">Có thể trùng: NV-0098 “Kem Tràng Tiền”</span></div><div style="display:grid;grid-template-columns:1.2fr 1fr;gap:14px"><div class="card"><h3>Nội dung đề xuất</h3><dl class="dl"><dt>Người gửi</dt><dd>minh.anh · gửi 25/11/2026 09:12</dd><dt>Thành phố</dt><dd>Hà Nội</dd><dt>Mô tả</dt><dd style="font-weight:400">Cả nhóm ăn kem que Tràng Tiền rồi đi dạo bờ Hồ Gươm, chụp ảnh với tháp Rùa.</dd><dt>Độ khó gợi ý</dt><dd>Dễ +1</dd></dl><div style="margin-top:10px"><div class="map" style="height:170px"><svg viewBox="0 0 400 170" preserveAspectRatio="none"><path d="M0 59.49999999999999 L400 47.6" stroke="#fff" stroke-width="10"/><path d="M120 0 L160 170" stroke="#fff" stroke-width="8"/><path d="M0 127.5 C120 102 260 153 400 118.99999999999999" stroke="#BFE0F5" stroke-width="14" fill="none"/><circle cx="200" cy="85" r="40" fill="rgba(76,184,255,.18)" stroke="#4CB8FF" stroke-width="2" stroke-dasharray="5 4"/><path d="M200 63 c-9 0 -15 7 -15 15 c0 11 15 24 15 24 s15 -13 15 -24 c0 -8 -6 -15 -15 -15z" fill="#FF5A47"/><circle cx="200" cy="78" r="5" fill="#fff"/></svg></div></div></div><div class="card"><h3>Quyết định</h3><div style="display:flex;flex-direction:column;gap:10px"><span class="ck"><i class="on">✓</i>Địa điểm có thật, đang hoạt động</span><span class="ck"><i class="on">✓</i>An toàn, hợp pháp, phù hợp mọi lứa tuổi từ 16</span><span class="ck"><i class=""></i>Không trùng nhiệm vụ đang có</span><span class="ck"><i class="on">✓</i>Nội dung không quảng cáo trá hình</span><div class="fd"><label>Quyết định</label><div class="fl"><span class="ck"><i class="r "></i>Duyệt</span><span class="ck"><i class="r on"></i>Cần bổ sung</span><span class="ck"><i class="r "></i>Từ chối</span></div></div><div class="fd"><label>Ghi chú gửi người đề xuất</label><span class="inp ta">Bạn thêm giúp một điểm khác biệt so với nhiệm vụ “Kem Tràng Tiền” đang có nhé.</span><span class="hn">10–300 ký tự</span></div><div class="fl" style="justify-content:flex-end"><span class="bt g">Hủy</span><span class="bt p">Gửi quyết định</span></div></div></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nội dung đề xuất | Khối chỉ đọc | Có | Không |  |  |
| 2 | Checklist | Ô tích | Có | Có | Chưa chọn | Bắt buộc tích đủ để Duyệt. |
| 3 | Quyết định | Chọn 1 | Có | Có | Chưa chọn | Duyệt / Cần bổ sung / Từ chối. |
| 4 | Ghi chú | Ô nhập | Khi Cần bổ sung / Từ chối | Có |  | 10–300 ký tự. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Xác nhận” | Đã chọn quyết định, hợp lệ | Lưu theo A1 / A2 / A3. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Ghi chú | Có khi Cần bổ sung / Từ chối, 10–300 ký tự. | MSG-A07-01 |
| V-02 | Checklist | Đủ khi Duyệt. | MSG-A07-04 |
| V-03 | Trạng thái hiện tại | Vẫn là Đã gửi. | MSG-A07-02 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A07-01 | Lỗi | Dòng lỗi |  | Bạn nhập ghi chú cho người gửi (10–300 ký tự). |  |
| MSG-A07-02 | Lỗi | Popup | Đề xuất đã được xử lý | {Tên} vừa chuyển đề xuất sang “{trạng thái}”. | Tải lại |
| MSG-A07-03 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A07-04 | Lỗi | Dòng lỗi |  | Tích đủ các mục kiểm tra trước khi duyệt. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Người gửi đã có 4 đề xuất Đã duyệt | Duyệt đề xuất thứ 5 | Người gửi nhận huy hiệu “Người dẫn đường” và MSG-26-01; nhiệm vụ Nháp mới ở ADM-03 |
| AT-02 | Đang chọn Từ chối, ghi chú trống | Bấm Xác nhận | Hiện MSG-A07-01, không lưu |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Đề xuất, nhiệm vụ mới tạo, tiến độ huy hiệu, nhật ký quản trị. |

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| proposal_decision | Ra quyết định | Quyết định |

## 13. Màn hình liên quan

- ADM-06 – Hàng chờ đề xuất (file `ADM-06.md`)
- ADM-04 – Tạo / sửa nhiệm vụ (file `ADM-04.md`)
- APP-29 – Gửi đề xuất nhiệm vụ (file `APP-29.md`)
- APP-31 – Đề xuất của tôi (file `APP-31.md`)
- APP-44 – Chi tiết đề xuất (file `APP-44.md`)
- APP-26 – Bộ sưu tập của tôi (file `APP-26.md`)

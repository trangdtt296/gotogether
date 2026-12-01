# ADM-14 – Soát vé

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Tài trợ, Premium và vé
- **Màn hình làm gì:** Kiểm tra vé ở cửa sự kiện.
- **Thành phần chính:** Ô quét mã QR hoặc nhập mã vé, kết quả Hợp lệ / Đã dùng / Không hợp lệ / Sai sự kiện.
- **Ghi chú từ danh sách màn hình:** Dùng trên điện thoại của nhân viên soát vé; tài khoản “Nhân viên soát vé” chỉ quét được vé của sự kiện được phân công (QĐ-63).
- **Phiên bản SRS:** 1.2 · Phát triển sau (QĐ-65) – Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

> ⚠️ **PHÁT TRIỂN SAU (QĐ-65).** Tạm hoãn sang giai đoạn sau theo QĐ-65 (chức năng liên quan đến tiền). Đặc tả bên dưới được giữ nguyên để phát triển sau, không xóa. Ở MVP: không có vé để soát, chưa làm ADM-14.
> Không code chức năng thu tiền / hoàn tiền của màn hình này ở MVP. Chỉ làm phần ghi trong câu “Ở MVP” (nếu có) và để chỗ nối sẵn.

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, V-01, V-02, V-03.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-14 |
| Tên màn hình | Soát vé |
| Phân hệ | Web admin – Premium và vé |
| Nền tảng | Web Desktop / Responsive (dùng được trên trình duyệt điện thoại, rộng từ 360 px); tối ưu cho điện thoại của nhân viên soát vé |
| Vai trò được phép truy cập | Nhân viên soát vé (QĐ-63), Quản trị |
| Màn hình trước | ADM-01 |
| Màn hình tiếp theo | — |
| Màn hình liên quan | APP-38, ADM-12, ADM-23 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-14 kiểm tra vé ở cửa sự kiện: quét QR trên APP-38 (hoặc ảnh vé đã lưu) hoặc nhập mã vé; mỗi vé vào cửa đúng 1 lần.

**Điều kiện trước**

- Nhân viên được phân công sự kiện ở ADM-23.

**Sự kiện kích hoạt**

- Mở trang Soát vé, chọn sự kiện được phân công.

**Kết quả sau khi hoàn thành**

- Vé hợp lệ chuyển “Đã vào cửa lúc {giờ}” (BR-03 của APP-38).

## 3. Luồng xử lý

### Luồng chính

1. Chọn sự kiện (chỉ sự kiện được phân công).
2. Quét QR hoặc nhập mã vé 10 ký tự.
3. Kết quả: Hợp lệ (xanh, kèm tên người giữ) / Đã dùng / Sai sự kiện / Không hợp lệ.
4. Hợp lệ: ghi nhận vào cửa ngay.

### Luồng thay thế – A1. Mạng chập chờn

1. Quá 5 giây: MSG-A14-04, cho thử lại; không soát ngoại tuyến vì mỗi QR dùng 1 lần.

### Luồng ngoại lệ – E1. Vé đã dùng

1. MSG-A14-01.

### Luồng ngoại lệ – E2. Sai sự kiện / sự kiện đã hủy

1. MSG-A14-02.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi QR chỉ vào cửa 01 lần; lần quét hợp lệ đầu tiên được tính. |
| BR-02 | Nhân viên soát vé chỉ quét vé của sự kiện được phân công, không xem danh sách người mua (QĐ-63). |
| BR-03 | Vé của sự kiện đã hủy không vào được; vé sự kiện dời lịch vẫn hợp lệ ở thời gian / địa điểm mới. |
| BR-04 | Mọi lần quét ghi nhật ký. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Soát vé (phát triển sau, trên điện thoại) (`a14-checkin`)

```html
<div class="aw mob"><div class="mh">GoTogether · Soát vé</div><div style="padding:16px;display:flex;flex-direction:column;gap:12px"><div class="nt wr">⚠ Phát triển sau (QĐ-65).</div><div class="fd"><label>Sự kiện</label><span class="sel">Chung kết mùa Đông – Hà Nội</span></div><div style="height:220px;border-radius:14px;background:#111;display:grid;place-items:center"><div style="width:160px;height:160px;border:3px solid #fff;border-radius:16px"></div></div><div class="fd"><label>Hoặc nhập mã vé 10 ký tự</label><span class="inp ph">Nhập mã vé</span></div><div class="nt er" style="flex-direction:column;gap:4px"><b style="font-size:15px">✕ Vé đã được dùng</b><span>Quét lúc 18:04 bởi soatve.02</span></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Chọn sự kiện | Danh sách chọn | Có | Có | Sự kiện gần nhất |  |
| 2 | Camera quét | Camera | Có | Không | Bật sẵn |  |
| 3 | Ô nhập mã vé | Ô nhập | Có | Có |  | 10 ký tự. |
| 4 | Thẻ kết quả | Thẻ màu | Sau khi quét | Không |  |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Quét / nhập mã | Đã chọn sự kiện | Kiểm tra, hiện kết quả. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Mã tồn tại |  | MSG-A14-03 |
| V-02 | Đúng sự kiện được phân công, chưa hủy |  | MSG-A14-02 |
| V-03 | Chưa vào cửa |  | MSG-A14-01 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A14-01 | Lỗi | Thẻ cam | Vé đã dùng | Vé đã vào cửa lúc {giờ}. |  |
| MSG-A14-02 | Lỗi | Thẻ đỏ | Sai sự kiện | Vé không thuộc sự kiện này hoặc sự kiện đã hủy. |  |
| MSG-A14-03 | Lỗi | Thẻ đỏ | Không hợp lệ | Mã vé không tồn tại. |  |
| MSG-A14-04 | Lỗi | Banner | Mạng chậm | Chưa kiểm tra được vé. Bấm Thử lại. | Thử lại |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Vé A đã vào cửa lúc 18:05 | Quét lại vé A lúc 18:20 | Thẻ cam MSG-A14-01 kèm 18:05 |
| AT-02 | Nhân viên được phân công sự kiện Hà Nội | Quét vé sự kiện TP.HCM | Thẻ đỏ MSG-A14-02 |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Vé, trạng thái soát, phân công, nhật ký quét. |

## 12. Yêu cầu phi chức năng riêng

- Kết quả soát ≤ 1,5 giây mỗi vé.

## 13. Màn hình liên quan

- ADM-01 – Đăng nhập (file `ADM-01.md`)
- APP-38 – Vé của tôi (file `APP-38.md`)
- ADM-12 – Sự kiện chung kết (file `ADM-12.md`)
- ADM-23 – Tài khoản quản trị (file `ADM-23.md`)

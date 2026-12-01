# ADM-20 – Mẫu poster và tem

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cấu hình
- **Màn hình làm gì:** Quản lý thiết kế dùng trong app.
- **Thành phần chính:** Tải lên mẫu poster, tem thường, tem hiếm (Premium).
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-20 |
| Tên màn hình | Mẫu poster và tem |
| Phân hệ | Web admin – Cấu hình |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Nội dung |
| Màn hình trước | Menu Cấu hình |
| Màn hình tiếp theo | — |
| Màn hình liên quan | APP-22, APP-23, APP-25, APP-26 (huy hiệu) |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-20 quản lý thiết kế dùng trong app: mẫu poster cuối mùa (khổ 9:16 và 1:1) và bộ biểu tượng tem theo loại nhiệm vụ.

**Sự kiện kích hoạt**

- Mở menu Cấu hình → Mẫu poster và tem.

## 3. Luồng xử lý

### Luồng chính

1. Tab Mẫu poster: tên, ảnh xem trước 2 khổ, số ảnh tối thiểu, trạng thái (Bật / Tắt), mức (Cơ bản / Premium).
2. Tab Tem: biểu tượng (SVG), tên, màu theo độ khó (xanh bạc hà Dễ, vàng Vừa, đỏ Khó).
3. Tab Huy hiệu: 8 huy hiệu của APP-26 (ví dụ “Người dẫn đường” đủ 5 đề xuất được duyệt): tên, biểu tượng, mô tả cách đạt, điều kiện (loại chỉ số + ngưỡng), bật / tắt.
4. Tải lên mẫu mới (tệp thiết kế theo khung chuẩn), xem trước với dữ liệu mẫu, bấm “Bật”.

### Luồng ngoại lệ – E1. Tệp sai định dạng

1. MSG-A20-01.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Luôn có ít nhất 1 mẫu “Cơ bản” đang bật; không tắt được mẫu Cơ bản cuối cùng. |
| BR-02 | Phạm vi MVP (QĐ-65): chỉ dùng mẫu “Cơ bản”; mẫu mức Premium và tem hiếm tạm ẩn, phát triển sau. |
| BR-03 | Đổi mẫu không làm đổi poster người dùng đã xuất. |
| BR-04 | Huy hiệu: đổi điều kiện chỉ áp dụng từ lúc lưu, không thu hồi huy hiệu người dùng đã nhận; tắt huy hiệu thì ẩn khỏi APP-26 với người chưa đạt. Thay đổi ghi nhật ký (ADM-25). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Mẫu poster và tem (`a20-assets`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch phát hành tuần</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it on">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cấu hình / <b>Poster và tem</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Mẫu poster và tem</h1><div class="sp"></div><span class="bt p">Tải lên mẫu mới</span></div><div class="tabs"><span class="">Mẫu poster</span><span class="on">Tem</span></div><div style="display:grid;grid-template-columns:repeat(6,1fr);gap:12px"><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#2ED3A0;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #2ED3A0"></div><div style="font-weight:700;font-size:12.5px">Hà Nội – Dễ</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#FFC83A;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #FFC83A"></div><div style="font-weight:700;font-size:12.5px">Hà Nội – Vừa</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#FF5A47;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #FF5A47"></div><div style="font-weight:700;font-size:12.5px">Hà Nội – Khó</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#2ED3A0;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #2ED3A0"></div><div style="font-weight:700;font-size:12.5px">TP.HCM – Dễ</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#FFC83A;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #FFC83A"></div><div style="font-weight:700;font-size:12.5px">TP.HCM – Vừa</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#FF5A47;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #FF5A47"></div><div style="font-weight:700;font-size:12.5px">Đà Nẵng – Khó</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#4CB8FF;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #4CB8FF"></div><div style="font-weight:700;font-size:12.5px">Tem hiếm</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#1E2A4A;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #1E2A4A"></div><div style="font-weight:700;font-size:12.5px">Tem sự kiện</div><div class="mu">SVG · <span class="pl gy">Ẩn</span></div></div><div class="dz" style="display:grid;place-items:center">+ Tải tem SVG ≤ 200 KB</div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Tab Mẫu poster / Tem | Thanh tab + lưới | Có | Không |  |  |
| 2 | Tải lên | Tải tệp | Có | Có |  | Poster: PNG / SVG ≤ 5 MB; tem: SVG ≤ 200 KB. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Tải lên, xem trước, Bật | Tệp hợp lệ | Mẫu dùng được ở APP-25. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Định dạng, dung lượng, kích thước khung |  | MSG-A20-01 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A20-01 | Lỗi | Dòng lỗi |  | Tệp chưa đúng định dạng hoặc kích thước khung chuẩn. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Chỉ còn 1 mẫu Cơ bản đang bật | Bấm Tắt | Không cho tắt, hiện cảnh báo |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Mẫu poster, tem. |

## 12. Màn hình liên quan

- APP-22 – Hộ chiếu của tôi (file `APP-22.md`)
- APP-23 – Chi tiết tem (file `APP-23.md`)
- APP-25 – Poster cuối mùa (file `APP-25.md`)
- APP-26 – Bộ sưu tập của tôi (file `APP-26.md`)

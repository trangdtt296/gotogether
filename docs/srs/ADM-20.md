# ADM-20 – Mẫu poster và tem

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cấu hình
- **Màn hình làm gì:** Quản lý thiết kế dùng trong app.
- **Thành phần chính:** Tải lên mẫu poster, quản lý hình tem, sửa huy hiệu.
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

1. Tab Mẫu poster: tên, xem trước 2 khổ với dữ liệu mẫu, trạng thái (Bật / Tắt), màu chữ. Số ảnh cố định theo khổ: 9:16 dùng 4 ảnh, 1:1 dùng 3 ảnh. Ở MVP mọi mẫu đều mức Cơ bản nên không hiện cột mức.
2. Tab Tem (chốt 28/12/2026): danh sách hình tem để chọn ở ADM-04. Mỗi hình có tên, xem trước trên 3 loại con dấu (Dễ tròn, Vừa chữ nhật, Khó 8 cạnh), nguồn (có sẵn / tải lên), số nhiệm vụ và huy hiệu đang dùng, bật / tắt. Bấm “Thêm hình”: nhập tên, tải PNG, xem trước, Lưu; hình mới ở trạng thái Tắt. Hình đã tải lên đổi được tên; muốn đổi hình thì thêm hình mới rồi tắt hình cũ.
3. Tab Huy hiệu: 8 huy hiệu của APP-26 (ví dụ “Người dẫn đường” đủ 5 đề xuất được duyệt): tên, biểu tượng, mô tả cách đạt, điều kiện (loại chỉ số + ngưỡng), số người đã nhận, bật / tắt, cùng các huy hiệu admin thêm. Bấm “Thêm huy hiệu”: nhập tên, chọn điều kiện, ngưỡng, mô tả, chọn hình, Lưu; huy hiệu mới ở trạng thái Tắt (BR-09). Bấm một huy hiệu để sửa tên, mô tả, ngưỡng, hình, bật / tắt; loại chỉ số cố định từ lúc tạo. “Săn tem hiếm” ẩn (BR-02).
4. Bấm “Thêm mẫu”: nhập tên, tải ảnh nền PNG cho 2 khổ, chọn màu chữ (chữ tối cho nền sáng, chữ sáng cho nền tối), xem trước với dữ liệu mẫu, Lưu. Mẫu mới ở trạng thái Tắt; bật ở danh sách thì app dùng được.
5. Mẫu đã tải lên sửa được tên và màu chữ. Muốn đổi ảnh nền thì thêm mẫu mới rồi tắt mẫu cũ.

### Luồng ngoại lệ – E1. Tệp sai định dạng

1. MSG-A20-01.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Luôn có ít nhất 1 mẫu “Cơ bản” đang bật; không tắt được mẫu Cơ bản cuối cùng. |
| BR-02 | Phạm vi MVP (QĐ-65): chỉ dùng mẫu mức Cơ bản, gồm mẫu có sẵn tên “Cơ bản” và các mẫu admin tải lên; mẫu mức Premium và tem hiếm tạm ẩn, phát triển sau. |
| BR-03 | Đổi mẫu không làm đổi poster người dùng đã xuất. |
| BR-04 | Huy hiệu: đổi điều kiện chỉ áp dụng từ lúc lưu, không thu hồi huy hiệu người dùng đã nhận; tắt huy hiệu thì ẩn khỏi APP-26 với người chưa đạt. Người đã đạt vẫn thấy huy hiệu đã tắt. “Đủ mùa” tính theo số tuần thật của mùa (QĐ-74) nên không sửa được ngưỡng. Thay đổi mẫu poster, huy hiệu đều ghi nhật ký (ADM-25). |
| BR-05 | Mẫu là ảnh nền: app vẽ logo, mùa, thành phố, ảnh kép, số tem, nhóm lên trên. Mẫu có sẵn “Cơ bản” không có ảnh nền, màu đổi theo bộ giao diện người dùng chọn (APP-42 BR-14), không sửa được, chỉ bật / tắt. Mẫu có ảnh nền thì màu chữ theo lựa chọn của admin, không theo bộ giao diện. |
| BR-06 | Hình tem chỉ có một màu, app tự tô theo độ khó và bộ giao diện. Có sẵn 29 hình dùng chung cho mọi thành phố, theo chủ đề, chỉ bật / tắt được: đồ ăn, bánh mì, tô mì, hải sản, kem, món ngọt, cà phê, trà sữa, đồ uống, chợ, mua sắm, phố đi bộ, biển, núi, công viên, hoa, vườn, cắm trại, thuyền, cầu, tòa nhà cao, tháp, thành cổ, bảo tàng, chùa, nhà thờ, đèn lồng, âm nhạc, sách, chụp ảnh, đạp xe, chạy bộ. Một hình dùng lại được cho nhiều nhiệm vụ. Hình tải lên là PNG, không nhận SVG vì tệp SVG có thể chứa mã độc. |
| BR-07 | Hình tem đang dùng chỉ tắt, không xóa (BR-10). Hình đã tắt không còn trong danh sách chọn ở ADM-04; nhiệm vụ đang dùng và tem đã nhận vẫn giữ hình. Tắt hết cũng được, vì nhiệm vụ không bắt buộc chọn hình. |
| BR-08 | Thêm, đổi tên, bật, tắt, xóa hình tem đều ghi nhật ký (ADM-25). |
| BR-09 | Huy hiệu admin thêm (chốt 28/12/2026): điều kiện chọn 1 trong 5 loại chỉ số (số tem, số nhiệm vụ Khó, số thành phố có tem, số tuần liên tiếp có tem, số đề xuất được duyệt) và ngưỡng 1–999. Bắt buộc chọn hình từ danh sách đang bật ở tab Tem; app tô màu theo bộ giao diện. Huy hiệu có sẵn không bắt buộc chọn hình, chọn “Mặc định” thì dùng biểu tượng riêng của huy hiệu đó. Hình bị tắt sau đó thì huy hiệu vẫn giữ. Bật lên thì người đã đủ điều kiện từ trước cũng được nhận, khi có tem mới hoặc mở APP-26. Xóa theo BR-10. |
| BR-10 | (Người dùng chốt 28/12/2026: thêm được thì xóa được) Xóa được mẫu poster, hình tem, huy hiệu do admin thêm; hàng có sẵn cùng hệ thống chỉ bật / tắt. Xóa là xóa hẳn cả tệp ảnh, không khôi phục, có ghi nhật ký (ADM-25). Hình tem còn nhiệm vụ hoặc huy hiệu dùng, huy hiệu đã có người nhận thì không xóa được, chỉ tắt (MSG-A20-06), để người chơi không mất tem, huy hiệu. Mẫu poster đang bật cuối cùng không xóa được (BR-01); người đang chọn mẫu bị xóa về mẫu đầu tiên đang bật, poster đã xuất không đổi. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp ngày 24/12/2026, dữ liệu và ảnh nền mẫu. Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy.

![ADM-20 Mẫu poster](images/ADM-20.jpg)

### 5.1 Trạng thái: Mẫu poster và tem (`a20-assets`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it on">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cấu hình / <b>Poster và tem</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Mẫu poster và tem</h1><div class="sp"></div><span class="bt p">Tải lên mẫu mới</span></div><div class="tabs"><span class="">Mẫu poster</span><span class="on">Tem</span></div><div style="display:grid;grid-template-columns:repeat(6,1fr);gap:12px"><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#2ED3A0;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #2ED3A0"></div><div style="font-weight:700;font-size:12.5px">Hà Nội – Dễ</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#FFC83A;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #FFC83A"></div><div style="font-weight:700;font-size:12.5px">Hà Nội – Vừa</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#FF5A47;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #FF5A47"></div><div style="font-weight:700;font-size:12.5px">Hà Nội – Khó</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#2ED3A0;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #2ED3A0"></div><div style="font-weight:700;font-size:12.5px">TP.HCM – Dễ</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#FFC83A;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #FFC83A"></div><div style="font-weight:700;font-size:12.5px">TP.HCM – Vừa</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#FF5A47;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #FF5A47"></div><div style="font-weight:700;font-size:12.5px">Đà Nẵng – Khó</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#4CB8FF;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #4CB8FF"></div><div style="font-weight:700;font-size:12.5px">Tem hiếm</div><div class="mu">SVG · <span class="pl gr">Đang dùng</span></div></div><div class="card" style="padding:10px;text-align:center"><div style="width:74px;height:74px;margin:4px auto 8px;border-radius:12px;background:#1E2A4A;transform:rotate(-6deg);box-shadow:inset 0 0 0 4px #fff,0 0 0 2px #1E2A4A"></div><div style="font-weight:700;font-size:12.5px">Tem sự kiện</div><div class="mu">SVG · <span class="pl gy">Ẩn</span></div></div><div class="dz" style="display:grid;place-items:center">+ Tải tem SVG ≤ 200 KB</div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Tab Mẫu poster / Tem / Huy hiệu | Thanh tab + lưới, bảng | Có | Không | Mẫu poster |  |
| 2 | Ảnh nền khổ 9:16, khổ 1:1 | Tải tệp | Khi thêm mẫu | Có |  | PNG, 1080 × 1920 và 1080 × 1080, mỗi tệp ≤ 5 MB. Bắt buộc cả hai. |
| 3 | Tên mẫu | Ô nhập | Khi thêm, sửa mẫu | Có |  | 1–30 ký tự, người chơi thấy tên này. |
| 4 | Màu chữ | Chọn một | Khi thêm, sửa mẫu | Có | Chữ tối | Chữ tối / Chữ sáng. |
| 5 | Dùng trên app | Công tắc | Có | Có | Tắt với mẫu mới | Có hiệu lực ngay (BR-01). |
| 6 | Biểu mẫu huy hiệu | Ngăn bên phải | Khi bấm một huy hiệu | Có |  | Tên ≤ 60 ký tự, mô tả ≤ 200 ký tự, ngưỡng 1–999, công tắc Đang bật ở đầu ngăn kèm dòng giải thích (có hiệu lực khi bấm Lưu). Đổi ngưỡng mà mô tả chưa có số mới thì nhắc sửa mô tả. |
| 7 | Hình tem | Tải tệp | Khi thêm hình | Có |  | PNG 512 × 512, nền trong suốt, ≤ 1 MB. |
| 8 | Tên hình tem | Ô nhập | Khi thêm, sửa hình | Có |  | 1–30 ký tự, chỉ admin thấy. |
| 9 | Cho chọn khi tạo nhiệm vụ | Công tắc | Có | Có | Tắt với hình mới | Có hiệu lực ngay (BR-07). |
| 10 | Điều kiện huy hiệu | Danh sách chọn | Khi thêm huy hiệu | Có |  | 5 loại chỉ số ở BR-09, không đổi được sau khi tạo. |
| 11 | Hình huy hiệu | Lưới chọn một | Khi thêm, sửa huy hiệu | Có | Biểu tượng có sẵn với huy hiệu có sẵn | Các hình đang bật ở tab Tem, có xem trước huy hiệu tròn. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Tải lên, xem trước, Bật | Tệp hợp lệ | Mẫu dùng được ở APP-25. |
| AC-02 | Thêm hình tem, xem trước, Bật | Tệp hợp lệ (V-03) | Hình chọn được ở ADM-04. |
| AC-03 | Thêm huy hiệu, Bật | Đủ thông tin (V-05) | Huy hiệu hiện ở APP-26. |
| AC-04 | Bấm “Xóa” (trên thẻ mẫu, thẻ hình; trong ngăn sửa huy hiệu) | Do admin thêm, chưa được dùng (BR-10) | Hỏi MSG-A20-05; đồng ý thì xóa, hiện MSG-A20-07. Đang được dùng thì hiện MSG-A20-06, không hỏi. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Định dạng, dung lượng, kích thước khung | PNG mở được, ≤ 5 MB, đúng 1080 × 1920 và 1080 × 1080 | MSG-A20-01 |
| V-02 | Tên, mô tả, ngưỡng | Theo STT 3, STT 6, STT 8 | Dòng lỗi dưới ô |
| V-03 | Hình tem | PNG mở được, ≤ 1 MB, đúng 512 × 512 | MSG-A20-01 |
| V-04 | Nền hình tem | 4 góc trong suốt, có ít nhất 1% điểm ảnh nhìn thấy được | MSG-A20-04 |
| V-05 | Điều kiện, hình huy hiệu | Bắt buộc với huy hiệu admin thêm; hình đang bật | Dòng lỗi dưới ô |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A20-01 | Lỗi | Dòng lỗi |  | Tệp chưa đúng định dạng hoặc kích thước khung chuẩn. |  |
| MSG-A20-02 | Lỗi | Toast |  | Không tắt hoặc xóa được: phải luôn có ít nhất 1 mẫu poster đang bật. |  |
| MSG-A20-03 | Thành công | Toast |  | Đã lưu {tên}. |  |
| MSG-A20-04 | Lỗi | Dòng lỗi |  | Hình cần nền trong suốt: 4 góc để trống, hình nằm ở giữa. |  |
| MSG-A20-05 | Xác nhận | Popup | Xóa {tên}? | Xóa rồi không khôi phục được. Nếu chỉ muốn tạm ngừng dùng thì tắt đi. | Hủy, Xóa |
| MSG-A20-06 | Lỗi | Toast |  | Không xóa được {tên}: {lý do}. Bạn có thể tắt để ngừng dùng. |  |
| MSG-A20-07 | Thành công | Toast |  | Đã xóa {tên}. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Chỉ còn 1 mẫu Cơ bản đang bật | Bấm Tắt | Không cho tắt, hiện toast MSG-A20-02 |
| AT-02 | Đang ở tab Tem | Thêm hình hợp lệ rồi bật | Hình mới ở trạng thái Tắt, xem trước được trên 3 loại con dấu; bật xong thì chọn được ở ADM-04, có nhật ký (AC-02, BR-08) |
| AT-03 | Hình đang được nhiệm vụ và tem đã nhận dùng | Tắt hình | Nhiệm vụ và tem vẫn giữ hình; nhiệm vụ khác không chọn được nữa (BR-07) |
| AT-04 | Tệp có nền đặc, hoặc trống không | Thêm hình | Không lưu, hiện MSG-A20-04 (V-04) |
| AT-05 | Đang ở tab Huy hiệu | Thêm huy hiệu đủ thông tin rồi bật | Tạo xong ở trạng thái Tắt, người chơi chưa thấy; bật thì hiện ở APP-26 đúng hình và ngưỡng, có nhật ký; hình bị tắt sau đó vẫn giữ (AC-03, BR-09) |
| AT-06 | Thêm huy hiệu | Chưa chọn hình, hoặc điều kiện ngoài 5 loại | Không lưu, báo lỗi (V-05) |
| AT-07 | Huy hiệu có sẵn | Chọn hình, rồi chọn lại “Mặc định” | App đổi theo hình, rồi về biểu tượng có sẵn (BR-09) |
| AT-08 | Mẫu poster, hình tem, huy hiệu do admin thêm, chưa được dùng | Bấm Xóa, xác nhận | Mất khỏi danh sách và app, có nhật ký; người đang chọn mẫu đó về mẫu đang bật; hàng có sẵn không có nút Xóa (AC-04, BR-10) |
| AT-09 | Hình đang có nhiệm vụ hoặc huy hiệu dùng; huy hiệu đã có người nhận | Bấm Xóa | Không xóa, hiện MSG-A20-06 nêu rõ đang dùng ở đâu (BR-10) |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Mẫu poster, hình tem (`stamp_icon`) và số nhiệm vụ đang dùng, huy hiệu, số người đã nhận từng huy hiệu. |

## 12. Màn hình liên quan

- ADM-04 – Tạo / sửa nhiệm vụ (file `ADM-04.md`)
- APP-22 – Hộ chiếu của tôi (file `APP-22.md`)
- APP-23 – Chi tiết tem (file `APP-23.md`)
- APP-25 – Poster cuối mùa (file `APP-25.md`)
- APP-26 – Bộ sưu tập của tôi (file `APP-26.md`)

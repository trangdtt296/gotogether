# ADM-19 – Mùa chơi

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cấu hình
- **Màn hình làm gì:** Quản lý mùa.
- **Thành phần chính:** Tạo mùa, ngày bắt đầu và kết thúc, nút Chốt mùa (chốt bảng xếp hạng và mở poster cuối mùa, QĐ-82).
- **Ghi chú từ danh sách màn hình:** Một mùa = 4–52 tuần liên tiếp, mặc định 12 (QĐ-74), bắt đầu ngày bất kỳ (QĐ-75); mỗi thành phố có mùa riêng (QĐ-77); các mùa của một thành phố được sát nhau, không trùng thời gian (QĐ-75). Điểm bảng xếp hạng reset khi sang mùa mới.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-05, BR-06, BR-07, V-01, V-03.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-19 |
| Tên màn hình | Mùa chơi |
| Phân hệ | Web admin – Cấu hình |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị |
| Màn hình trước | Menu Cấu hình |
| Màn hình tiếp theo | ADM-05, ADM-12 |
| Màn hình liên quan | ADM-27, APP-22, APP-25, APP-27 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-19 tạo mùa chơi; hết mùa đủ 1 ngày thì admin bấm “Chốt mùa” để chốt bảng xếp hạng và mở poster cuối mùa (QĐ-82, thay QĐ-79: máy chủ không có tác vụ tự chạy theo giờ). 1 mùa = 4–52 tuần liên tiếp (QĐ-74); mỗi thành phố có mùa riêng với ngày bắt đầu và số tuần riêng (QĐ-77); các mùa của một thành phố được sát nhau, không trùng thời gian (QĐ-75).

**Sự kiện kích hoạt**

- Mở menu Cấu hình → Mùa chơi.

## 3. Luồng xử lý

### Luồng chính

1. Danh sách mùa (lọc được theo thành phố): thành phố, tên, ngày bắt đầu, kết thúc, trạng thái (Nháp, Sắp diễn ra, Đang chạy, Đã kết thúc, Đã hủy). Mùa Đã kết thúc có nhãn phụ “Chờ chốt” (nổi bật, kèm nút “Chốt mùa”) hoặc “Đã chốt {ngày}” (BR-07).
2. Tạo mùa: thành phố, tên, ngày bắt đầu, số tuần (điền sẵn theo ADM-22); hệ thống tự tính ngày kết thúc = ngày bắt đầu + số tuần × 7 − 1. Biểu mẫu có ô “Trạng thái” và một nút “Lưu”: tạo mới chọn Nháp hoặc Sắp diễn ra (ngày bắt đầu đã tới thì là Đang chạy), bắt buộc chọn; mùa Nháp chọn Nháp / Sắp diễn ra / Đã hủy; mùa Sắp diễn ra chọn Sắp diễn ra / Đã hủy; mùa Đang chạy khóa ô này. Bấm “Lưu” là công bố ngay, không hỏi lại; chỉ hủy mới hỏi xác nhận (MSG-A19-12 / 14) (QĐ-78).
3. Hết 23:59:59 ngày kết thúc: mùa sang Đã kết thúc, APP-27 hiện MSG-27-02.
4. Sau đó 1 ngày (BR-09 của APP-27) dòng mùa hiện nút “Chốt mùa”; ô “Việc cần làm” ở ADM-02 đếm mùa chờ chốt. Admin xử lý xong báo cáo, lượt check-in sai (ADM-15) rồi bấm “Chốt mùa”, xác nhận MSG-A19-15 (AC-02).
5. Máy chủ chốt bảng xếp hạng, thứ hạng và điểm cố định theo tiêu chí QĐ-59, đồng thời mở poster cuối mùa (AC-03), hiện MSG-A19-16.
6. Người dùng đủ điều kiện nhận thông báo MSG-25-02 và thấy nút “Poster mùa của tôi” (APP-22, APP-26).

### Luồng ngoại lệ – E2. Không chốt được

1. Mùa chưa kết thúc đủ 1 ngày, hoặc đã được chốt (ví dụ admin khác vừa chốt): MSG-A19-17, danh sách tải lại.

### Luồng ngoại lệ – E1. Mùa chồng lấn

1. MSG-A19-01.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mùa bắt đầu 00:00:00 ngày bắt đầu, kết thúc 23:59:59 ngày cuối; mỗi tuần 7 ngày tính từ ngày bắt đầu; dài 4–52 tuần (QĐ-74, QĐ-75). |
| BR-02 | Mỗi mùa thuộc một thành phố, không đổi được thành phố sau khi tạo. Các mùa của cùng thành phố không trùng thời gian; được sát nhau, không bắt buộc nghỉ giữa 2 mùa (QĐ-75, QĐ-77). |
| BR-03 | Chốt mùa ghi nhật ký quản trị với người thực hiện là admin đã bấm (NFR-08); sau khi chốt không đổi điểm, hạng. Không hoàn tác được. |
| BR-05 | Mùa Nháp (QĐ-78): app không thấy (thành phố chỉ có mùa Nháp coi như chưa mở mùa), không chốt bảng. Vẫn tính khi kiểm tra trùng thời gian (V-01). Nháp đã qua ngày bắt đầu không tự chạy; công bố muộn thì chạy ngay từ tuần hiện tại, đã qua ngày kết thúc thì không công bố được. Công bố rồi không quay lại Nháp. |
| BR-06 | Hủy mùa (QĐ-78): chỉ mùa Nháp hoặc Sắp diễn ra, không khôi phục được. Lịch đã xếp bị bỏ (nhiệm vụ dùng lại được); mùa Đã hủy còn trong danh sách để tra cứu, app không thấy, không tính trùng thời gian. Mùa Đang chạy không hủy, chỉ kết thúc sớm (AC-04). |
| BR-04 | (đã bỏ) Email nhắc chốt bảng: thay bằng ô “Việc cần làm” ở ADM-02 (QĐ-82). |
| BR-07 | Chốt mùa bằng tay (QĐ-82): nút “Chốt mùa” chỉ có ở mùa Đã kết thúc đủ 1 ngày (từ 00:00:00 ngày thứ 2 sau ngày kết thúc, giờ Việt Nam), chưa chốt, không phải Nháp / Đã hủy. Một lần bấm chốt bảng xếp hạng và mở poster cùng lúc. Máy chủ kiểm tra lại điều kiện; hai admin bấm cùng lúc thì chỉ một lần chốt có hiệu lực. Chưa chốt thì APP-27 vẫn hiện nhãn MSG-27-02, poster chưa mở, dù đã quá 1 ngày. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-19 – Danh sách mùa](images/ADM-19.jpg)

_Danh sách mùa_

### 5.1 Trạng thái: Mùa chơi (`a19-season`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it on">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Cấu hình / <b>Mùa chơi</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Mùa chơi</h1><div class="sp"></div><span class="bt p">+ Tạo mùa</span></div><table class="t"><thead><tr><th>Tên mùa</th><th>Bắt đầu</th><th>Kết thúc</th><th>Trạng thái</th><th></th></tr></thead><tbody><tr class="hl"><td>Mùa Thu 2026</td><td>07/09/2026</td><td>29/11/2026</td><td><span class="pl yl">Chờ chốt</span></td><td><span class="bt p">Chốt bảng xếp hạng</span> <span class="bt g x">Mở poster cuối mùa</span></td></tr><tr><td>Mùa Đông 2026</td><td>07/12/2026</td><td>28/02/2027</td><td><span class="pl bl">Sắp diễn ra</span></td><td></td></tr><tr><td>Mùa Hè 2026</td><td>08/06/2026</td><td>30/08/2026</td><td><span class="pl gr">Đã chốt</span></td><td><span class="bt g">Mở poster cuối mùa</span></td></tr></tbody></table><div class="nt wr">Mùa Thu 2026 đã kết thúc lúc 23:59:59 Chủ nhật 29/11/2026. Chốt bảng xếp hạng trong tối đa 1 ngày (BR-09 của APP-27).</div></div></div><div class="ov"><div class="md"><h2>Chốt bảng xếp hạng Mùa Thu 2026?</h2><div class="mu" style="font-size:13.5px">Thứ hạng và điểm sẽ cố định theo tiêu chí QĐ-59, không sửa được sau khi chốt.</div><div class="ac"><span class="bt g">Hủy</span><span class="bt p">Chốt bảng</span></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Danh sách mùa | Bảng | Có | Không |  |  |
| 2 | Biểu mẫu tạo mùa | Biểu mẫu | Khi tạo | Có |  | Thành phố (khóa khi sửa), tên ≤ 40 ký tự, ngày bắt đầu (gợi ý nối tiếp mùa cuối của thành phố), số tuần 4–52. |
| 3 | (đã bỏ) Nút Chốt bảng xếp hạng, Mở poster cuối mùa; cột Ngày chốt, Mở poster | | | | | QĐ-79, thay bằng STT 4, 5. |
| 4 | Nhãn phụ trạng thái | Nhãn | Khi mùa Đã kết thúc | Không | | “Chờ chốt” (màu nổi bật) hoặc “Đã chốt {ngày}”. |
| 5 | Nút “Chốt mùa” | Nút chính ở cột thao tác | Khi đủ điều kiện BR-07 | Không | | Bấm mở MSG-A19-15. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Tạo mùa | Hợp lệ, đã chọn trạng thái | Nháp: lưu Nháp. Sắp diễn ra: lưu và công bố ngay, hiện MSG-A19-08. |
| AC-02 | Bấm “Chốt mùa”, xác nhận MSG-A19-15 | Đủ điều kiện BR-07 (V-03) | Cố định hạng, ghi nhật ký với tên admin, hiện MSG-A19-16; nhãn phụ thành “Đã chốt {ngày}”. Bấm “Đóng” ở MSG-A19-15 thì không làm gì. |
| AC-03 | Mở poster | Cùng lúc chốt bảng (AC-02) | Lưu thời điểm mở. Gửi MSG-25-02 cho người chơi đủ điều kiện (APP-25 BR-02, APP-39). |
| AC-04 | Sửa mùa | Nháp: sửa tên, ngày bắt đầu, số tuần; lịch đã xếp giữ theo số tuần, tuần bị bớt thì bỏ lịch. Sắp diễn ra (đã xếp lịch nhiệm vụ thì chỉ sửa tên); Đang chạy chỉ đổi tên hoặc kết thúc sớm | Lưu, kiểm tra V-01. Kết thúc sớm (xác nhận trước): giảm số tuần, sớm nhất là ngày cuối của tuần hiện tại và không dưới 4 tuần; xóa lịch nhiệm vụ của các tuần bị bỏ; không kéo dài lại được. Mùa sau giữ nguyên ngày, admin tự sửa. |
| AC-05 | Xóa mùa | (đã thay thế) bằng AC-07: không xóa hẳn mùa. | |
| AC-07 | Hủy mùa | Mùa Nháp (MSG-A19-14) hoặc Sắp diễn ra (MSG-A19-12): thao tác ở danh sách, hoặc chọn trạng thái Đã hủy trong biểu mẫu | Mùa sang Đã hủy, còn trong danh sách; bỏ lịch đã xếp, nhiệm vụ trở về kho; ghi nhật ký quản trị, hiện MSG-A19-13. |
| AC-06 | Công bố mùa | Sửa mùa Nháp, chọn trạng thái Sắp diễn ra, chưa qua ngày kết thúc | Mùa sang Sắp diễn ra / Đang chạy, ghi nhật ký quản trị, hiện MSG-A19-08. Không hỏi xác nhận; danh sách không còn thao tác “Công bố”. |
| AC-08 | Bấm vào dòng một mùa | | Mùa Nháp, Sắp diễn ra, Đang chạy: mở thẳng biểu mẫu sửa (AC-04), đầu biểu mẫu có nhãn trạng thái. Mùa khác: mở bảng chi tiết chỉ xem (trạng thái, thành phố, ngày bắt đầu, kết thúc, số tuần). |
| AC-09 | Bấm “Xem bảng xếp hạng” ở cột thao tác | Mùa Đang chạy hoặc Đã kết thúc | Mở ADM-27 đúng thành phố và mùa. Bấm vào dòng vẫn theo AC-08. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Ngày bắt đầu, số tuần | Không chồng lấn mùa khác của cùng thành phố. | MSG-A19-01 |
| V-02 | Ngày bắt đầu | Được chọn ngày trong quá khứ (quyết định 10/12/2026). |  |
| V-03 | Chốt mùa (máy chủ) | Mùa Đã kết thúc đủ 1 ngày, chưa chốt, không phải Nháp / Đã hủy (BR-07). | MSG-A19-17 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A19-01 | Lỗi | Dòng lỗi |  | Thời gian của mùa không được trùng với mùa khác của thành phố này. |  |
| MSG-A19-02 | (đã bỏ) | | | QĐ-79: hệ thống tự chốt và mở poster. | |
| MSG-A19-03 | (đã bỏ) | | | QĐ-79: hệ thống tự chốt và mở poster. | |
| MSG-A19-04 | (đã bỏ) | | | Thay bằng MSG-A19-12. | |
| MSG-A19-05 | (đã bỏ) | | | QĐ-79: hệ thống tự chốt và mở poster. | |
| MSG-A19-06 | (đã bỏ) | | | QĐ-79: hệ thống tự chốt và mở poster. | |
| MSG-A19-07 | (đã bỏ) | | | Thay bằng MSG-A19-13. | |
| MSG-A19-08 | Thông báo | Toast |  | Đã lưu {x}. |  |
| MSG-A19-09 | (đã bỏ) | | | Bấm “Lưu” là lưu luôn, không hỏi lại. | |
| MSG-A19-10 | (đã bỏ) | | | Bấm “Lưu” là lưu luôn, không hỏi lại. | |
| MSG-A19-11 | (đã bỏ) | | | Bấm “Lưu” là lưu luôn, không hỏi lại. | |
| MSG-A19-12 | Xác nhận | Popup | Hủy {x}? | Mùa đã hủy không khôi phục được. Nhiệm vụ đã xếp trở về lại kho. Bạn có chắc chắn hủy không? | Đóng, Hủy |
| MSG-A19-13 | Thông báo | Toast |  | Đã hủy {x}. |  |
| MSG-A19-14 | Xác nhận | Popup | Hủy bản nháp {x}? | Bản nháp chuyển sang Đã hủy. Bạn có chắc chắn hủy không? | Đóng, Hủy |
| MSG-A19-15 | Xác nhận | Popup | Chốt {x}? | Sau khi chốt, thứ hạng và điểm của mùa không đổi được nữa và người chơi nhận thông báo poster cuối mùa. Bạn đã xử lý xong báo cáo và lượt check-in sai của mùa này chưa? | Đóng, Chốt mùa |
| MSG-A19-16 | Thông báo | Toast |  | Đã chốt {x} và mở poster cuối mùa. |  |
| MSG-A19-17 | Lỗi | Toast |  | Chưa chốt được {x}: mùa chưa kết thúc đủ 1 ngày hoặc đã được chốt. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Mùa 1 bắt đầu Thứ Hai 07/09/2026 | Tạo mùa 1 | Ngày kết thúc tự tính Chủ nhật 29/11/2026 (mùa 12 tuần, 84 ngày) |
| AT-02 | Mùa 2 dự kiến bắt đầu khi mùa 1 của cùng thành phố chưa kết thúc | Lưu | Hiện MSG-A19-01 |
| AT-04 | Mùa A đã kết thúc đủ 1 ngày, mùa B vừa kết thúc hôm nay | Mở danh sách mùa | A có nhãn “Chờ chốt” và nút “Chốt mùa”; B không có nút (BR-07) |
| AT-05 | Mùa A chờ chốt | Bấm “Chốt mùa”, xác nhận MSG-A19-15 | Bảng xếp hạng cố định, poster mở, người chơi đủ điều kiện nhận MSG-25-02; nhật ký ghi tên admin; hiện MSG-A19-16 (AC-02, AC-03, BR-03) |
| AT-06 | Mùa B vừa kết thúc hôm nay, hoặc mùa A đã chốt | Gọi thẳng API chốt mùa | Máy chủ từ chối, trả MSG-A19-17; bảng không đổi (V-03) |
| AT-07 | Mùa A đã kết thúc 3 ngày, admin chưa chốt | Mở APP-27 mùa A | Vẫn hiện nhãn MSG-27-02, poster chưa mở (BR-07) |
| AT-03 | Mùa 1 đã chốt | Admin hủy một lượt cũ của mùa 1 ở ADM-15 | Không hủy được, báo MSG-A15-05; tem, điểm và bảng mùa 1 không đổi (BR-06 của ADM-15) |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Mùa, bảng xếp hạng đã chốt, nhật ký quản trị. |

## 12. Màn hình liên quan

- ADM-05 – Lịch nhiệm vụ (file `ADM-05.md`)
- ADM-12 – Sự kiện chung kết (file `ADM-12.md`)
- APP-22 – Hộ chiếu của tôi (file `APP-22.md`)
- APP-25 – Poster cuối mùa (file `APP-25.md`)
- APP-27 – Bảng xếp hạng (file `APP-27.md`)
- ADM-27 – Bảng xếp hạng (file `ADM-27.md`)
- APP-26 – Bộ sưu tập của tôi (file `APP-26.md`)

# ADM-04 – Tạo / sửa nhiệm vụ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Nhiệm vụ
- **Màn hình làm gì:** Soạn nội dung một nhiệm vụ.
- **Thành phần chính:** Tên, mô tả, thành phố, loại (một điểm hoặc tự do), địa điểm và bán kính, độ khó, nhà tài trợ và voucher, đánh dấu nhiệm vụ bí mật.
- **Ghi chú từ danh sách màn hình:** Bán kính mặc định 100 m. Nhân bản được sang thành phố bất kỳ, kể cả thành phố hiện tại.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, V-01, V-02, V-03, V-05. (V-04 đã bỏ.)

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-04 |
| Tên màn hình | Tạo / sửa nhiệm vụ |
| Phân hệ | Web admin – Nhiệm vụ |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Nội dung |
| Màn hình trước | ADM-03, ADM-05 (bấm ô đã xếp), ADM-07 (duyệt đề xuất) |
| Màn hình tiếp theo | ADM-03 |
| Màn hình liên quan | APP-09 (hiển thị), APP-17 (bán kính check-in), ADM-08, ADM-09 (tài trợ) |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-04 soạn nội dung một nhiệm vụ: tên, mô tả, thành phố, loại, địa điểm và bán kính, độ khó, tài trợ. Nội dung này là những gì người chơi thấy ở APP-09.

**Sự kiện kích hoạt**

- Bấm “Tạo nhiệm vụ” hoặc mở một nhiệm vụ.

**Kết quả sau khi hoàn thành**

- Nhiệm vụ được lưu ở trạng thái Nháp hoặc Sẵn sàng.

## 3. Luồng xử lý

### Luồng chính

1. Nhập tên (5–60 ký tự), mô tả (20–500 ký tự), chọn thành phố (ADM-18).
2. Chọn loại: “Một điểm” (chọn tọa độ trên bản đồ, nhập tên địa điểm không bắt buộc, + bán kính {ban_kinh}, mặc định 100 m, 30–500 m) hoặc “Tự do trong thành phố” (check-in ở bất kỳ đâu trong vùng địa lý của thành phố, ADM-18).
3. Chọn độ khó Dễ (+1) / Vừa (+2) / Khó (+3). Chọn hình tem nếu muốn (BR-09), xem trước con dấu theo độ khó đang chọn.
4. (đã bỏ) Tải ảnh minh họa. Chọn có tài trợ hay không (chọn nhà tài trợ ở ADM-08) làm sau.
5. Bấm “Lưu nháp” (chỉ cần có tên và thành phố, BR-07) hoặc “Lưu và đánh dấu Sẵn sàng” (đủ V-01 tới V-03). Sửa nhiệm vụ đang Nháp thì nút “Lưu nháp” ghi là “Lưu”; đang Sẵn sàng thì hai nút này là “Chuyển về Nháp” và “Lưu” (giữ Sẵn sàng). Lưu xong hiện MSG-A04-05 và quay về ADM-03.

### Luồng thay thế – A1. Từ đề xuất

1. Mở từ ADM-07: các ô điền sẵn từ đề xuất, admin được sửa trước khi lưu. Nội dung gốc của đề xuất ở APP-44 không đổi (BR-01 của APP-44).

### Luồng thay thế – A2. Sửa nhiệm vụ đã lên lịch hoặc đã phát hành

1. Chỉ sửa được tên, mô tả; không đổi thành phố, loại, địa điểm, bán kính, độ khó, hình tem, tài trợ (BR-03). Hiện MSG-A04-09, chỉ có một nút “Lưu”, giữ trạng thái Sẵn sàng. Mọi lần sửa ghi nhật ký quản trị (BR-05).

### Luồng thay thế – A3. (đã bỏ) Mở nhiệm vụ đã lưu trữ

1. (đã bỏ) Không còn lưu trữ; nhiệm vụ đã xóa không mở được.

### Luồng ngoại lệ – E1. Dữ liệu chưa hợp lệ

1. Lỗi dưới từng ô (MSG-A04-01).

### Luồng ngoại lệ – E2. Địa điểm ngoài vùng thành phố

1. MSG-A04-02.

### Luồng ngoại lệ – E3. Mất mạng / máy chủ lỗi

1. MSG-A04-03 / MSG-A04-04, giữ nội dung đang soạn.

### Luồng ngoại lệ – E4. Nhiệm vụ đổi trạng thái khi đang mở

1. (đã bỏ) Không còn lưu trữ.
2. Đang sửa thì nhiệm vụ được xếp lịch hoặc phát hành mà có đổi trường bị khóa: bấm lưu hiện MSG-A04-07 (tải lại trang để xem bản mới nhất).

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Bán kính mặc định {ban_kinh} = 100 m (ADM-22), đặt riêng từng nhiệm vụ trong khoảng 30–500 m (BR-01 của APP-17). |
| BR-02 | (đã bỏ) Không còn ô “Có yêu cầu app không kiểm tra được”; độ khó chọn tự do (quyết định 09/12/2026). |
| BR-03 | Khi nhiệm vụ đã lên lịch, đang phát hành hoặc đã từng phát hành, khóa các trường ảnh hưởng tới luật chơi (loại, địa điểm, bán kính, độ khó, tài trợ) và hình tem, vì tem người chơi đã nhận gắn với luật lúc đó (QĐ-52). Địa điểm đổi thì lưu trữ nhiệm vụ cũ và tạo nhiệm vụ mới. |
| BR-04 | Lọc từ cấm ở tên và mô tả (danh sách ở ADM-22). |
| BR-05 | Mọi lần sửa nhiệm vụ đã phát hành ghi nhật ký quản trị. |
| BR-06 | Phạm vi MVP (QĐ-65): không có lựa chọn loại “Bí mật”. |
| BR-07 | Lưu nháp chỉ cần có tên (1–60 ký tự) và thành phố; tên 5–60, mô tả 20–500, địa điểm và bán kính chỉ bắt buộc khi đánh dấu Sẵn sàng. Thành phố cũng bị khóa khi đã lên lịch / phát hành (BR-03). |
| BR-08 | (đã bỏ) Không còn lưu trữ. |
| BR-09 | Hình tem không bắt buộc, một hình dùng được cho nhiều nhiệm vụ, chọn từ các hình đang bật ở ADM-20 tab Tem. Bỏ trống thì tem dùng hình theo độ khó (Dễ ghim, Vừa máy ảnh, Khó ngôi sao). Nhiệm vụ đang dùng hình đã tắt thì vẫn giữ và lưu được. Nhân bản (ADM-03) chép cả hình tem, trừ hình đã tắt. |
| BR-10 | Mỗi nhiệm vụ chỉ có một lượt check-in và một ảnh kép, nên nội dung phải làm xong ở một nơi và nhìn ảnh là biết đã làm. Form có dòng nhắc dưới ô Mô tả; không chặn lưu. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

> Bản dựng thực tế chia 2 cột: bên trái nội dung, độ khó; bên phải bản đồ (hiện ranh giới tỉnh, bấm để đặt điểm, vẽ vòng bán kính), tên địa điểm, bán kính. Các nút Hủy, Lưu nháp, Lưu và đánh dấu Sẵn sàng nằm đầu trang. Wireframe dưới đây là bản gốc để tham khảo.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

![ADM-04 – Sửa nhiệm vụ đã lên lịch](images/ADM-04.jpg)

_Sửa nhiệm vụ đã lên lịch_

![ADM-04 – Tạo nhiệm vụ](images/ADM-04-new.jpg)

_Tạo nhiệm vụ_

### 5.1 Trạng thái: Tạo / sửa nhiệm vụ (`a04-form`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard</div><div class="gh">Nhiệm vụ</div><div class="it on">Kho nhiệm vụ</div><div class="it">Lịch nhiệm vụ</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Nhiệm vụ / Kho nhiệm vụ / <b>Tạo nhiệm vụ</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Tạo nhiệm vụ</h1><div class="sp"></div><span class="pl gy">Nháp</span><span class="bt g">Hủy</span><span class="bt s">Lưu nháp</span><span class="bt p">Đánh dấu Sẵn sàng</span></div><div style="display:grid;grid-template-columns:1.1fr 1fr;gap:14px"><div class="card"><div style="display:flex;flex-direction:column;gap:12px"><div class="fd"><label>Tên nhiệm vụ</label><span class="inp">Thử món mới ở quán chè Nhà Mây</span><span class="hn">5–60 ký tự · 30/60</span></div><div class="fd"><label>Mô tả</label><span class="inp ta">Cả nhóm gọi mỗi người một món chè khác nhau rồi đổi cho nhau nếm thử…</span><span class="hn">20–500 ký tự</span></div><div class="g2"><div class="fd"><label>Thành phố</label><span class="sel">Hà Nội</span></div><div class="fd"><label>Loại</label><div class="fl" style="height:36px"><span class="ck"><i class="r on"></i>Một điểm</span><span class="ck"><i class="r "></i>Tự do trong thành phố</span></div></div></div><div class="fd"><label>Độ khó</label><div class="fl"><span class="ck"><i class="r "></i>Dễ +1</span><span class="ck"><i class="r on"></i>Vừa +2</span><span class="ck"><i class="r "></i>Khó +3</span></div></div></div><div class="card"><h3>Địa điểm</h3><div style="display:flex;flex-direction:column;gap:10px"><span class="inp">📍 Quán chè Nhà Mây, 12 Hàng Bè, Hoàn Kiếm</span><div class="map" style="height:230px"><svg viewBox="0 0 400 230" preserveAspectRatio="none"><path d="M0 80.5 L400 64.4" stroke="#fff" stroke-width="10"/><path d="M120 0 L160 230" stroke="#fff" stroke-width="8"/><path d="M0 172.5 C120 138 260 207 400 161" stroke="#BFE0F5" stroke-width="14" fill="none"/><circle cx="200" cy="115" r="60" fill="rgba(76,184,255,.18)" stroke="#4CB8FF" stroke-width="2" stroke-dasharray="5 4"/><path d="M200 93 c-9 0 -15 7 -15 15 c0 11 15 24 15 24 s15 -13 15 -24 c0 -8 -6 -15 -15 -15z" fill="#FF5A47"/><circle cx="200" cy="108" r="5" fill="#fff"/></svg></div><div class="g2"><div class="fd"><label>Bán kính check-in</label><span class="inp">100 m</span><span class="hn">30–500 m</span></div><div class="fd"><label>Tài trợ</label><div class="fl" style="height:36px"><span class="tg on"></span><span>Có tài trợ</span></div></div></div><div class="fd"><label>Nhà tài trợ</label><span class="sel">Chè Nhà Mây – Hà Nội</span></div></div></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Tên | Ô nhập | Có | Có | Trống | 5–60 ký tự. |
| 2 | Mô tả | Ô nhập nhiều dòng | Có | Có | Trống | 20–500 ký tự. |
| 3 | Thành phố | Danh sách chọn | Có | Có | Thành phố đầu tiên trong danh sách khi tạo mới; trống khi chưa có thành phố nào | Bản đồ hiện ngay theo thành phố đang chọn. Chưa có thành phố nào thì chỗ bản đồ ghi “Chưa có thành phố nào.” |
| 4 | Loại | Chọn 1 | Có | Có | Một điểm |  |
| 5 | Bản đồ, bán kính | Bản đồ + ô số | Khi Một điểm | Có | 100 m | 30–500 m. |
| 5b | Bản đồ vùng thành phố | Bản đồ chỉ xem | Khi Tự do trong thành phố | Không |  | Hiện ranh giới tỉnh của thành phố đã chọn (nét đứt); không chọn địa điểm, không có bán kính. |
| 5a | Tìm địa điểm | Ô tìm kiếm | Khi Một điểm | Có | Rỗng | Gõ từ 3 ký tự, gợi ý địa điểm theo tên, chọn thì bản đồ nhảy tới, điền tọa độ và Tên địa điểm. Không bắt buộc. Chỉ hiện kết quả trong khung của thành phố đã chọn (địa điểm thành phố khác không ra; máy chủ vẫn kiểm tra ranh giới khi lưu, MSG-A04-02). Dưới bản đồ có dòng nhắc: "Người chơi cần đứng trong vòng tròn này để check-in. Hãy chắc chắn rằng điểm ghim nằm đúng vị trí quán." Kết quả chỉ là đường / khu vực thì cảnh báo: "Kết quả này chỉ là đường hoặc khu vực nên vị trí có thể lệch. Hãy bấm lại trên bản đồ vào đúng cửa quán." Lỗi hoặc hết hạn mức thì báo bấm trực tiếp lên bản đồ. Dùng Nominatim (OpenStreetMap) ở cả dev và prod, chốt 09/12/2026 (`docs/architecture/external-services.md`). Giới hạn 30 lần tìm / phút / admin. |
| 6 | Độ khó | Chọn 1 | Có | Có | Dễ |  |
| 7 | (đã bỏ) Có yêu cầu app không kiểm tra được |  |  |  |  | Quyết định 09/12/2026. |
| 8 | (đã bỏ) Ảnh minh họa |  |  |  |  | Quyết định 09/12/2026: admin không phải đi chụp ảnh từng nơi. Không có ô chi phí (quyết định 09/12/2026). |
| 9 | Tài trợ | Công tắc + chọn nhà tài trợ | Có | Có | Tắt | Ở MVP chưa có ô này (nhà tài trợ làm sau, quyết định 04/12/2026); bảng DB giữ nguyên. |
| 10 | Tên địa điểm | Ô nhập | Khi Một điểm | Có | Trống | Bắt buộc khi Sẵn sàng (Nháp thì không), tối đa 255 ký tự, vd tên quán và địa chỉ. APP-09 hiện ở dòng “Địa điểm”. Lưu ở `mission.address`. |
| 11 | Hình tem | Chọn 1, có hình | Có | Có | Theo độ khó | Danh sách hình đang bật (ADM-20), cạnh đó là con dấu xem trước theo độ khó và thành phố đang chọn (BR-09). |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Lưu nháp” | Có tên và thành phố (BR-07) | Lưu Nháp. |
| AC-02 | Bấm “Lưu và đánh dấu Sẵn sàng” | Hợp lệ V-01 tới V-03 (V-05 chưa áp dụng ở MVP) | Lưu Sẵn sàng. |
| AC-03 | (đã bỏ) Tích “Có yêu cầu app không kiểm tra được” |  |  |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Tên, mô tả | Độ dài đúng, không từ cấm. | MSG-A04-01 |
| V-02 | Địa điểm (Một điểm) | Đã chọn, nằm trong vùng thành phố; Tên địa điểm không trống khi Sẵn sàng (lỗi tên trống: MSG-A04-01). | MSG-A04-02 |
| V-03 | Bán kính | 30–500 m. | MSG-A04-01 |
| V-04 | (đã bỏ) Ảnh | Không còn ô ảnh minh họa. | |
| V-05 | Tài trợ | Đã chọn nhà tài trợ đang hoạt động. (Chưa áp dụng ở MVP.) | MSG-A04-01 |
| V-06 | Hình tem | Trống, hình đang bật, hoặc đúng hình nhiệm vụ đang giữ. | MSG-A04-01 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A04-01 | Lỗi | Dòng lỗi dưới ô |  | {Chi tiết lỗi của ô}. |  |
| MSG-A04-02 | Lỗi | Dòng lỗi dưới bản đồ |  | Địa điểm nằm ngoài vùng của {thành phố}. |  |
| MSG-A04-03 | Lỗi | Toast | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |
| MSG-A04-04 | Lỗi | Toast | Hệ thống đang bận | Máy chủ chưa phản hồi. Bạn thử lại sau ít phút. | Thử lại |
| MSG-A04-05 | Thành công | Toast |  | Đã lưu {mã nhiệm vụ}. |  |
| MSG-A04-06 | Lỗi | Banner đầu trang |  | (đã bỏ) |  |
| MSG-A04-07 | Lỗi | Banner đầu trang |  | Nhiệm vụ đã lên lịch hoặc đã phát hành: chỉ sửa được tên, mô tả. Tải lại trang để xem bản mới nhất. |  |
| MSG-A04-08 | Thông tin | Banner đầu trang |  | (đã bỏ) |  |
| MSG-A04-09 | Thông tin | Banner đầu trang |  | Nhiệm vụ đã lên lịch hoặc đã phát hành: chỉ sửa được tên, mô tả. Mọi lần sửa được ghi nhật ký quản trị. |  |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | (đã bỏ) |  |  |
| AT-02 | Nhiệm vụ đang phát hành tuần này | Mở ADM-04 | Không sửa được loại, địa điểm, bán kính, độ khó, tài trợ |
| AT-03 | Nhiệm vụ đã lên lịch hoặc đã phát hành | Mở ADM-04 | Không đổi được hình tem; hình đang dùng vẫn hiện dù đã tắt ở ADM-20 (BR-03, BR-09) |
| AT-04 | Nhiệm vụ chưa lên lịch | Mở form, đổi hình tem | Mặc định “Theo độ khó” và lưu được khi không chọn; chọn hình thì con dấu xem trước đổi theo (BR-09) |
| AT-05 | Một hình tem đã có nhiệm vụ dùng | Tạo nhiệm vụ khác và chọn lại hình đó | Lưu được; ADM-20 đếm đủ số nhiệm vụ đang dùng (BR-09) |
| AT-06 | Có ít nhất 1 thành phố | Mở form tạo nhiệm vụ | Đã chọn sẵn thành phố đầu tiên trong danh sách, bản đồ hiện ngay; chưa nhập gì thì rời trang không bị hỏi. Sửa nhiệm vụ thì giữ thành phố của nhiệm vụ (STT 3) |
| AT-07 | Chưa có thành phố nào | Mở form tạo nhiệm vụ | Không có bản đồ, ghi “Chưa có thành phố nào.” (STT 3) |
| AT-08 | – | Mở form tạo nhiệm vụ | Dưới ô Mô tả có dòng nhắc mỗi nhiệm vụ chỉ check-in và chụp một ảnh (BR-10) |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Nhiệm vụ; hình tem đang bật (ADM-20); vùng địa lý thành phố (ADM-18); danh sách từ cấm (ADM-22). |

## 12. Màn hình liên quan

- ADM-03 – Kho nhiệm vụ (file `ADM-03.md`)
- ADM-05 – Lịch nhiệm vụ (file `ADM-05.md`)
- ADM-07 – Duyệt đề xuất (file `ADM-07.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)
- APP-17 – Check-in vị trí (file `APP-17.md`)
- ADM-08 – Nhà tài trợ (file `ADM-08.md`)
- ADM-09 – Voucher (file `ADM-09.md`)
- ADM-18 – Danh mục (file `ADM-18.md`)
- ADM-20 – Mẫu poster và tem (file `ADM-20.md`)

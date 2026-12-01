# ADM-10 – Báo cáo nhà tài trợ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Tài trợ, Premium và vé
- **Màn hình làm gì:** Gửi kết quả cho từng nhà tài trợ.
- **Thành phần chính:** Số nhóm nhận nhiệm vụ, số nhóm hoàn thành, số voucher đã dùng, nút Xuất Excel.
- **Phiên bản SRS:** 1.2 · Hoàn thiện theo SRS v1.2 · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Dựng giao diện Web admin giống mockup ở mục Thiết kế màn hình: bố cục menu trái + thanh trên, bảng, biểu mẫu, màu và chữ theo token ở file Quy tắc chung (CSS các class `aw` ở mục 4). Dữ liệu trong mockup chỉ là ví dụ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-10 |
| Tên màn hình | Báo cáo nhà tài trợ |
| Phân hệ | Web admin – Tài trợ |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Tài trợ |
| Màn hình trước | ADM-08, ADM-09 |
| Màn hình tiếp theo | — |
| Màn hình liên quan | ADM-02 |
| Thiết kế | Web admin cho team vận hành; mockup ở mục Thiết kế màn hình, team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

ADM-10 tổng hợp kết quả cho từng nhà tài trợ để gửi báo cáo sau mỗi đợt: số nhóm nhận nhiệm vụ, số nhóm hoàn thành, số voucher đã phát, đã dùng; xuất Excel.

**Sự kiện kích hoạt**

- Mở ADM-10, chọn nhà tài trợ và khoảng thời gian.

## 3. Luồng xử lý

### Luồng chính

1. Chọn nhà tài trợ, đợt voucher hoặc khoảng thời gian.
2. Bảng chỉ số: số nhóm bấm “Làm nhiệm vụ” với nhiệm vụ tài trợ, số nhóm hoàn thành, tỷ lệ hoàn thành, số voucher đã phát, đã dùng, tỷ lệ dùng, theo tuần.
3. Một vài ảnh kép tiêu biểu đã được nhóm chia sẻ công khai (chỉ khi có), không kèm tên người dùng.
4. Bấm “Xuất Excel”: tải file .xlsx.

### Luồng ngoại lệ – E1. Chưa có dữ liệu

1. MSG-A10-01.

### Luồng ngoại lệ – E2. Mất mạng

1. MSG-A10-02.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Báo cáo chỉ có số liệu tổng hợp, không có tên, email hay thông tin cá nhân người chơi (NFR-06). |
| BR-02 | Lượt bị hủy ở ADM-15 không tính. |
| BR-03 | Vai trò Tài trợ chỉ xem báo cáo của nhà tài trợ mình quản lý. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các mockup dưới đây. Khung trang 1280×800 px (trang quét trên điện thoại 390×760 px); CSS các class `aw…` nằm trong file Quy tắc chung mục 4. Để xem trước: dán HTML vào `<div style="width:1280px;height:800px">…</div>` cùng CSS đó. Dữ liệu trong mockup chỉ là ví dụ.

### 5.1 Trạng thái: Báo cáo nhà tài trợ (`a10-report`)

```html
<div class="aw"><div class="sd"><div class="lg"><b>G</b>GoTogether Admin</div><div class="gh">Tổng quan</div><div class="it">Dashboard go/kill</div><div class="gh">Nhiệm vụ</div><div class="it">Kho nhiệm vụ</div><div class="it">Lịch phát hành tuần</div><div class="it">Đề xuất nhiệm vụ</div><div class="gh">Tài trợ</div><div class="it">Nhà tài trợ</div><div class="it">Voucher</div><div class="it on">Báo cáo nhà tài trợ</div><div class="it">Gói Premium<span class="lk">Sau</span></div><div class="it">Sự kiện chung kết<span class="lk">Sau</span></div><div class="it">Đơn hàng<span class="lk">Sau</span></div><div class="it">Soát vé<span class="lk">Sau</span></div><div class="gh">Cộng đồng</div><div class="it">Báo cáo vi phạm</div><div class="it">Người dùng</div><div class="it">Nhóm</div><div class="gh">Cấu hình</div><div class="it">Danh mục</div><div class="it">Mùa chơi</div><div class="it">Poster và tem</div><div class="it">Thông báo</div><div class="it">Tham số hệ thống</div><div class="it">Tài khoản quản trị</div><div class="it">Nhật ký quản trị</div><div class="it">Điều khoản</div></div><div class="mn"><div class="tb"><div class="bc">Tài trợ / <b>Báo cáo nhà tài trợ</b></div><div class="us"><span class="pl gy">Quản trị</span><span>linh.tran@gotogether.vn</span><div class="av">LT</div></div></div><div class="ct"><div class="hd"><h1>Báo cáo nhà tài trợ</h1><div class="sp"></div><span class="bt s">Xuất Excel</span></div><div class="fl"><span class="sel" style="width:200px">Chè Nhà Mây</span><span class="sel" style="width:220px">Đợt: Giảm 20% hóa đơn</span><span class="sel" style="width:180px">01/11 – 30/11/2026</span></div><div class="g4"><div class="kp"><div class="l">Nhóm bấm “Làm nhiệm vụ”</div><div class="v">186</div></div><div class="kp"><div class="l">Nhóm hoàn thành</div><div class="v">142</div><div class="s">Tỷ lệ 76%</div></div><div class="kp"><div class="l">Voucher đã phát</div><div class="v">142</div></div><div class="kp"><div class="l">Voucher đã dùng</div><div class="v">96</div><div class="s">Tỷ lệ dùng 68%</div></div></div><table class="t"><thead><tr><th>Tuần</th><th>Bấm làm</th><th>Hoàn thành</th><th>Tỷ lệ hoàn thành</th><th>Đã phát</th><th>Đã dùng</th><th>Tỷ lệ dùng</th></tr></thead><tbody><tr><td>Tuần 1 (03–09/11)</td><td>52</td><td>40</td><td>77%</td><td>40</td><td>29</td><td>73%</td></tr><tr><td>Tuần 2 (10–16/11)</td><td>47</td><td>35</td><td>74%</td><td>35</td><td>24</td><td>69%</td></tr><tr><td>Tuần 3 (17–23/11)</td><td>44</td><td>34</td><td>77%</td><td>34</td><td>22</td><td>65%</td></tr><tr><td>Tuần 4 (24–30/11)</td><td>43</td><td>33</td><td>77%</td><td>33</td><td>21</td><td>64%</td></tr></tbody></table><div class="card"><h3>Ảnh kép tiêu biểu (nhóm đã chia sẻ công khai, không kèm tên)</h3><div class="g4"><div class="pho" style="height:80px">Ảnh kép</div><div class="pho" style="height:80px">Ảnh kép</div><div class="pho" style="height:80px">Ảnh kép</div><div class="pho" style="height:80px">Ảnh kép</div></div></div></div></div></div>
```

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Bộ lọc | Danh sách chọn | Có | Có |  |  |
| 2 | Bảng chỉ số | Bảng | Có | Không |  |  |
| 3 | Nút “Xuất Excel” | Nút | Có | Không |  |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Xuất Excel” | Có dữ liệu | Tải file. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-A10-01 | Thông báo | Khung |  | Chưa có dữ liệu cho lựa chọn này. |  |
| MSG-A10-02 | Lỗi | Banner đầu trang | Mất kết nối | Chưa thực hiện được thao tác. Kiểm tra mạng rồi bấm Thử lại. | Thử lại |

## 9. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Đợt voucher quán A: 30 nhóm làm, 18 nhóm hoàn thành, 12 voucher đã dùng | Xuất Excel | File có đúng 30, 18, 60,0%, 18 phát, 12 dùng, 66,7%; không có thông tin cá nhân |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Lượt làm, lượt hoàn thành nhiệm vụ tài trợ, voucher. |

## 11. Màn hình liên quan

- ADM-08 – Nhà tài trợ (file `ADM-08.md`)
- ADM-09 – Voucher (file `ADM-09.md`)
- ADM-02 – Dashboard go/kill (file `ADM-02.md`)

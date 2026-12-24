# ADM-27 – Bảng xếp hạng

> Tài liệu đặc tả cho lập trình FE + BE.
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** Web admin
- **Phân hệ:** Cộng đồng và kiểm duyệt
- **Màn hình làm gì:** Xem số nhóm chơi và bảng xếp hạng của từng mùa theo thành phố.
- **Thành phần chính:** Ô chọn thành phố và mùa, số nhóm đã chơi, bảng xếp hạng, tên thành viên của từng nhóm.
- **Phiên bản SRS:** 1.0 · Thêm mới ngày 15/12/2026 · KAN-104

## 0. Checklist cho lập trình

**Front-end (Web admin)**

- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG.
- Hiển thị theo các quy tắc BR-01 tới BR-09.

**Back-end (API, dữ liệu)**

- Kiểm tra quyền ở máy chủ.
- Dùng chung cách tính hạng với APP-27 (BR-03), không viết cách tính riêng.
- Phân trang ở máy chủ.

**Kiểm thử:** mỗi tiêu chí AT-xx là ít nhất 1 test tự động (tên test chứa mã AT).

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | ADM-27 |
| Tên màn hình | Bảng xếp hạng |
| Phân hệ | Web admin – Cộng đồng và kiểm duyệt |
| Nền tảng | Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px) |
| Vai trò được phép truy cập | Quản trị, Kiểm duyệt (như ADM-17 vì có tên thành viên) |
| Đường dẫn | `/leaderboard` |
| Màn hình trước | Menu Cộng đồng → Bảng xếp hạng (dưới “Nhóm”); ADM-19 (nút “Xem bảng xếp hạng”) |
| Màn hình tiếp theo | ADM-17 (bấm “Xem chi tiết nhóm” trong danh sách thành viên) |
| Màn hình liên quan | ADM-17, ADM-19, APP-27 |

## 2. Mô tả nghiệp vụ

Bảng xếp hạng là chức năng chính người chơi quan tâm, nên admin cần một chỗ xem nhanh nhóm nào đang dẫn đầu và mỗi mùa có bao nhiêu nhóm chơi. Màn này chỉ để xem, không sửa điểm hay hạng.

**Sự kiện kích hoạt**

- Mở menu Cộng đồng → Bảng xếp hạng, hoặc bấm “Xem bảng xếp hạng” ở ADM-19.

## 3. Luồng xử lý

### Luồng chính

1. Chọn sẵn một thành phố có mùa đang chạy (BR-02) và mùa đang chạy của thành phố đó.
2. Hiển thị nhãn trạng thái mùa, số nhóm đã chơi và bảng xếp hạng.
3. Bấm một dòng nhóm: mở ngay bên dưới danh sách tên thành viên, đánh dấu trưởng nhóm (mùa đang chạy). Bấm lại thì đóng.

### Luồng thay thế – A1. Đổi thành phố / mùa

1. Đổi thành phố: ô mùa chọn lại theo BR-02, bảng tải lại.
2. Đổi mùa: bảng tải lại.

### Luồng thay thế – A2. Mở từ ADM-19

1. Bảng Mùa chơi mở màn này với đúng thành phố và mùa của dòng được bấm.

### Luồng ngoại lệ – E1. Chưa có nhóm nào ghi điểm

1. Số nhóm ghi 0, bảng hiện MSG-A27-01.

### Luồng ngoại lệ – E2. Thành phố chưa có mùa để xem

1. Ô mùa trống, bảng hiện MSG-A27-02.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Ô mùa chỉ liệt kê mùa Đang chạy và Đã kết thúc của thành phố đang chọn. Mùa Nháp, Sắp diễn ra, Đã hủy chưa có điểm nên không liệt kê. |
| BR-02 | Mùa chọn sẵn: mùa đang chạy; không có thì mùa kết thúc gần nhất. |
| BR-03 | Cách xếp hạng và cách tính điểm giống APP-27 (BR-02, BR-04; QĐ-59). |
| BR-04 | “Số nhóm đã chơi” là số nhóm có ít nhất 1 lượt hoàn thành được tính điểm trong mùa, bằng số dòng của bảng. |
| BR-05 | Admin thấy tất cả các nhóm, phân trang (không giới hạn top 100 như APP-27). |
| BR-06 | Nhóm giải tán: ẩn khỏi bảng mùa đang chạy; bảng đã chốt giữ nguyên tên và hạng (APP-27 BR-10). |
| BR-07 | Mùa đã chốt hiện bảng đã chốt, không tính lại (APP-27 BR-09). Trong 1 ngày chờ chốt, đầu bảng hiện nhãn “Đang chốt kết quả”. |
| BR-08 | Thành viên hiện theo thời điểm: mùa đang chạy là thành viên hiện tại; mùa đã kết thúc là thành viên tại lúc mùa kết thúc, người vào hoặc rời sau đó không làm đổi danh sách. Chỉ mùa đang chạy đánh dấu trưởng nhóm. |
| BR-09 | Chỉ hiện tên thành viên, không hiện email, ngày sinh, giới tính. |

## 5. Thiết kế màn hình

### 5.0 Ảnh chụp bản dựng thật

Chụp từ Web admin (Chrome, 1440×900) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và phác thảo khác nhau, ảnh là bản đang chạy; phác thảo bên dưới giữ để tham khảo.

![ADM-27 – Bảng xếp hạng mùa](images/ADM-27.jpg)

_Bảng xếp hạng mùa_

### Phác thảo

```
Bảng xếp hạng
[ Thành phố: Hà Nội ▾ ]  [ Mùa: Mùa 1 (đang chạy) ▾ ]

[Đang chạy]   Số nhóm đã chơi: 24

 Hạng   Tên nhóm           Thành viên   Điểm
 #1     Mây Lang Thang          5        18   ▾
          An (trưởng nhóm), Bình, Chi, Dũng, Giang
 #2     Đi Là Chụp              3        15   ▸
                                          < 1 2 3 >
```

Menu: nhóm “Cộng đồng”, ngay dưới “Nhóm”, dùng icon xếp hạng; “Mùa chơi” đổi sang icon khác.

## 6. Mô tả thành phần

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định |
| --- | --- | --- | --- | --- | --- |
| 1 | Thành phố | Ô chọn | Có | Có | Theo luồng chính bước 1. Chưa có thành phố thì ô ghi “Chọn thành phố”, mở ra và trong bảng đều ghi “Chưa có thành phố nào” |
| 2 | Mùa | Ô chọn | Có | Có | Theo BR-02. Chưa có mùa thì ô ghi “Chọn mùa”, mở ra ghi rõ lý do |
| 3 | Trạng thái mùa | Nhãn | Khi có mùa | Không | Đang chạy / Đã kết thúc, kèm “Đang chốt kết quả” (BR-07) |
| 4 | Số nhóm đã chơi | Text | Khi có mùa | Không | BR-04 |
| 5 | Bảng xếp hạng | Bảng phân trang | Có | Không | Hạng, tên nhóm, số thành viên (theo BR-08), điểm |
| 6 | Danh sách thành viên | Vùng mở rộng dưới dòng | Khi bấm dòng | Không | Tên; đánh dấu trưởng nhóm (chỉ mùa đang chạy) |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Đổi thành phố | | Chọn lại mùa theo BR-02, tải bảng. |
| AC-02 | Đổi mùa | | Tải bảng của mùa. |
| AC-03 | Bấm dòng nhóm | | Mở / đóng danh sách thành viên. |
| AC-04 | Bấm “Xem bảng xếp hạng” ở ADM-19 | Mùa Đang chạy hoặc Đã kết thúc | Mở màn này đúng thành phố, mùa. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Nội dung |
| --- | --- | --- | --- |
| MSG-A27-01 | Thông báo | Trong bảng | Chưa có nhóm nào ghi điểm ở {thành phố} mùa này. |
| MSG-A27-02 | Thông báo | Trong bảng | {thành phố} chưa có mùa nào để xem. |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Thành phố, mùa, điểm và hạng (đang chạy), bảng đã chốt, nhóm, thành viên. |

## 10. Yêu cầu phi chức năng riêng

- Mùa đang chạy cập nhật như APP-27 (chậm tối đa 1 phút).

## 11. Tiêu chí nghiệm thu

| Mã | Given | When | Then |
| --- | --- | --- | --- |
| AT-01 | Mùa đang chạy có 3 nhóm ghi điểm, 1 nhóm bằng điểm nhưng đạt sớm hơn | Mở màn | Số nhóm là 3, thứ tự đúng QĐ-59. |
| AT-02 | Mùa đang chạy, một nhóm vừa giải tán | Mở màn | Nhóm đó không còn trong bảng, các nhóm dưới lên hạng. |
| AT-03 | Mùa đã chốt, sau đó một thành viên rời nhóm | Bấm dòng nhóm | Hạng, điểm không đổi; vẫn hiện thành viên tại lúc mùa kết thúc. |
| AT-04 | Tài khoản vai trò Nội dung | Gọi API | Bị từ chối. |

## 12. Màn hình liên quan

- ADM-17 – Nhóm (file `ADM-17.md`)
- ADM-19 – Mùa chơi (file `ADM-19.md`)
- APP-27 – Bảng xếp hạng (file `APP-27.md`)

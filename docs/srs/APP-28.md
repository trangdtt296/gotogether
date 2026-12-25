# APP-28 – Chi tiết hạng nhóm

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bảng xếp hạng
- **Màn hình làm gì:** Xem điểm và thứ hạng của một nhóm trong bảng xếp hạng thành phố.
- **Thành phần chính:** Tên nhóm, hạng hiện tại, tổng điểm mùa, điểm theo từng tuần của mùa, số tem trong mùa.
- **Ghi chú từ danh sách màn hình:** Mở khi bấm một dòng ở bảng xếp hạng thành phố.
- **Phiên bản SRS:** 1.0 · Đã cập nhật theo review · cập nhật 27/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-28 |
| Tên màn hình | Chi tiết hạng nhóm |
| Phân hệ | Bảng xếp hạng |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-27 (bấm một dòng trong bảng, hoặc bấm thanh ghim hạng của nhóm mình) |
| Màn hình tiếp theo | — |
| Màn hình liên quan | APP-15 (nhóm của mình) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-28 là nơi duy nhất xem điểm và thứ hạng của một nhóm trong bảng xếp hạng thành phố: hạng, điểm mùa, số tem và lịch sử điểm theo từng tuần của cả mùa. Xem được cả nhóm khác (không thấy ảnh, thành viên). Các ô số ở APP-11 và APP-15 chỉ hiển thị con số, không dẫn vào đây.

**Sự kiện kích hoạt**

- Bấm một dòng nhóm ở APP-27.
- Bấm thanh ghim hạng của nhóm mình ở cuối APP-27.

## 3. Luồng xử lý

### Luồng chính

1. Hiển thị ảnh, tên nhóm, số thành viên, thành phố; 3 ô số; biểu đồ cột điểm theo tuần; dòng giải thích cách tính.

### Luồng thay thế – A1. Là nhóm của mình

1. Thêm nút “Xem nhóm” mở APP-15.

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); biểu đồ và danh sách tuần phía dưới để rỗng (QĐ-15).

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; biểu đồ và danh sách tuần phía dưới để rỗng (QĐ-16).

### Luồng ngoại lệ – E3. Nhóm chưa có điểm nào trong mùa

1. Biểu đồ hiện đường 0 điểm, danh sách tuần hiện “Chưa có nhiệm vụ nào hoàn thành trong mùa này.”

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Nhóm khác: chỉ thấy tên, ảnh nhóm, số thành viên, số liệu điểm; không thấy thành viên, ảnh kép. |
| BR-02 | Biểu đồ hiện đủ các tuần của mùa (QĐ-74); tuần chưa tới để trống; tuần hiện tại tô đậm. |
| BR-03 | Số liệu theo mùa đang chọn ở APP-27. Nhóm đã giải tán chỉ xem được khi còn tên trong bảng của mùa đó. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-28.jpg" width="250" alt="APP-28 – Hạng của nhóm khác">

_Hạng của nhóm khác_

### 5.1 Trạng thái: Mặc định (`rank`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Hạng của nhóm</div></div><div style="position:absolute;left:24px;right:24px;top:116px;display:flex;gap:14px;align-items:center"><div style="width:64px;height:64px;border-radius:20px;background:#FF5A47;display:grid;place-items:center;flex:none;color:#fff;font-weight:900;font-size:20px"><svg width="32" height="32" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="#fff" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg></div><div><div style="font-size:21px;font-weight:900;color:#1E2A4A">Nhóm Đi Đâu Đó</div><div style="font-size:13.5px;font-weight:750;color:#6A7390">5 thành viên, Hà Nội</div></div></div><div style="position:absolute;left:24px;top:200px;width:327px;display:flex;gap:8px"><div style="flex:1;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px"><div style="font-size:12px;font-weight:800;color:#6A7390">Hạng</div><div style="font-size:22px;font-weight:900;color:#1E2A4A">#8</div></div><div style="flex:1;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px"><div style="font-size:12px;font-weight:800;color:#6A7390">Điểm mùa</div><div style="font-size:22px;font-weight:900;color:#1E2A4A">24</div></div><div style="flex:1;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px"><div style="font-size:12px;font-weight:800;color:#6A7390">Tem</div><div style="font-size:22px;font-weight:900;color:#1E2A4A">11</div></div></div><div style="position:absolute;left:24px;top:292px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:16px"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A;margin-bottom:12px">Điểm theo tuần, mùa 1</div><div style="display:flex;gap:8px;align-items:flex-end;height:120px"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><span style="font-size:11px;font-weight:900;color:#1E2A4A">3</span><i style="width:100%;height:42px;border-radius:5px;background:#FFB3A8"></i></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><span style="font-size:11px;font-weight:900;color:#1E2A4A">5</span><i style="width:100%;height:70px;border-radius:5px;background:#FFB3A8"></i></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><span style="font-size:11px;font-weight:900;color:#1E2A4A">2</span><i style="width:100%;height:28px;border-radius:5px;background:#FFB3A8"></i></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><span style="font-size:11px;font-weight:900;color:#1E2A4A">6</span><i style="width:100%;height:84px;border-radius:5px;background:#FFB3A8"></i></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><span style="font-size:11px;font-weight:900;color:#1E2A4A">6</span><i style="width:100%;height:84px;border-radius:5px;background:#FFB3A8"></i></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><span style="font-size:11px;font-weight:900;color:#1E2A4A">2</span><i style="width:100%;height:28px;border-radius:5px;background:#FF5A47"></i></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><span style="font-size:11px;font-weight:900;color:#1E2A4A"></span><i style="width:100%;height:4px;border-radius:5px;background:#EBDCC8"></i></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><span style="font-size:11px;font-weight:900;color:#1E2A4A"></span><i style="width:100%;height:4px;border-radius:5px;background:#EBDCC8"></i></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><span style="font-size:11px;font-weight:900;color:#1E2A4A"></span><i style="width:100%;height:4px;border-radius:5px;background:#EBDCC8"></i></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px"><span style="font-size:11px;font-weight:900;color:#1E2A4A"></span><i style="width:100%;height:4px;border-radius:5px;background:#EBDCC8"></i></div></div><div style="display:flex;gap:8px;margin-top:6px"><span style="flex:1;text-align:center;font-size:10.5px;font-weight:800;color:#6A7390">T1</span><span style="flex:1;text-align:center;font-size:10.5px;font-weight:800;color:#6A7390">T2</span><span style="flex:1;text-align:center;font-size:10.5px;font-weight:800;color:#6A7390">T3</span><span style="flex:1;text-align:center;font-size:10.5px;font-weight:800;color:#6A7390">T4</span><span style="flex:1;text-align:center;font-size:10.5px;font-weight:800;color:#6A7390">T5</span><span style="flex:1;text-align:center;font-size:10.5px;font-weight:800;color:#6A7390">T6</span><span style="flex:1;text-align:center;font-size:10.5px;font-weight:800;color:#6A7390">T7</span><span style="flex:1;text-align:center;font-size:10.5px;font-weight:800;color:#6A7390">T8</span><span style="flex:1;text-align:center;font-size:10.5px;font-weight:800;color:#6A7390">T9</span><span style="flex:1;text-align:center;font-size:10.5px;font-weight:800;color:#6A7390">T10</span></div></div><div style="position:absolute;left:24px;right:24px;top:520px;border-radius:16px;background:#F4EADB;padding:12px 14px;font-size:13.5px;font-weight:700;color:#1E2A4A;line-height:1.5">Cách tính: mỗi nhiệm vụ Dễ +1, Vừa +2, Khó +3 (gồm cả nhiệm vụ bí mật). Bằng điểm thì nhóm đạt mốc điểm sớm hơn xếp trên.</div><div class="hi"></div><span class="pin" style="left:8px;top:126px">1</span><span class="pin" style="left:8px;top:212px">2</span><span class="pin" style="left:8px;top:304px">3</span><span class="pin" style="left:8px;top:528px">4</span></div>
```

## 6. Mô tả thành phần

> APP-28 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Thông tin nhóm | Ảnh + text | Có | Không | Ảnh, tên, số thành viên hiện tại, thành phố |  |
| 2 | 3 ô số | Ô thông tin | Có | Không | Hạng, Điểm mùa, Tem | “Tem” là số nhiệm vụ hợp lệ của nhóm trong mùa. |
| 3 | Biểu đồ điểm theo tuần | Biểu đồ cột | Có | Không |  | Mùa dài thì cuộn ngang, mở ra ở tuần hiện tại. |
| 4 | Cách tính điểm | Text | Có | Không | Giải thích điểm và cách xếp khi bằng điểm | Điểm Dễ / Vừa / Khó lấy từ ADM-22. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Quay lại | Bất kỳ | Về APP-27. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-28-01 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |
| MSG-28-02 | (đã bỏ) |  |  | Màn hình không còn khối báo lỗi riêng. Máy chủ lỗi thì hiện banner MSG-47-08, lỗi mạng thì MSG-47-01; danh sách phía dưới để rỗng (QĐ-16). |  |

## 8b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Một nhóm khác có điểm trong mùa | Mở APP-28 | Thấy ảnh, tên, số thành viên, thành phố, 3 ô số, biểu đồ theo tuần và dòng cách tính; không thấy thành viên, ảnh kép (BR-01) |
| AT-02 | Mùa đang chạy | Xem biểu đồ | Đủ các tuần của mùa, tuần chưa tới để trống, tuần hiện tại tô đậm (BR-02) |
| AT-03 | Nhóm đang xem là nhóm của người dùng | Bấm “Xem nhóm” | Mở APP-15; nhóm khác không có nút này (A1) |
| AT-04 | Nhóm chưa có điểm trong mùa | Mở APP-28 | Biểu đồ 0 điểm, hiện “Chưa có nhiệm vụ nào hoàn thành trong mùa này.” (E3) |
| AT-05 | Máy mất mạng | Mở APP-28 | Hiện banner MSG-47-01, biểu đồ và danh sách tuần để rỗng (E1) |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Điểm nhóm theo tuần, hạng, số tem trong mùa. |

## 10. Yêu cầu phi chức năng riêng

- Biểu đồ 12 tuần vẽ xong trong 500 ms sau khi có dữ liệu.

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| rank_detail_view | Mở APP-28 | Nhóm của mình hay không |

## 12. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. (Đã chốt 25/12/2026) Hiện số liệu của mùa đang chọn ở APP-27, không có bộ chọn mùa riêng; chọn mùa cũ ở APP-27 thì xem được mùa cũ (BR-03).

## 13. Màn hình liên quan

- APP-27 – Bảng xếp hạng (file `APP-27.md`)
- APP-15 – Chi tiết nhóm (file `APP-15.md`)

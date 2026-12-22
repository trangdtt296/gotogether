# APP-44 – Chi tiết đề xuất

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Đề xuất nhiệm vụ
- **Màn hình làm gì:** Xem lại một đề xuất nhiệm vụ đã gửi.
- **Thành phần chính:** Trạng thái, nội dung đã gửi, địa điểm trên bản đồ, ghi chú / lý do của admin, nút Sửa và gửi lại (Cần bổ sung) hoặc Rút đề xuất (Đã gửi).
- **Ghi chú từ danh sách màn hình:** Từ chối thì bị khóa, không sửa (QĐ-58).
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-014, GT-046) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-44 |
| Tên màn hình | Chi tiết đề xuất |
| Phân hệ | Đề xuất nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người đã gửi đề xuất |
| Màn hình trước | APP-31 Đề xuất của tôi |
| Màn hình tiếp theo | APP-29 Gửi đề xuất (khi gửi lại), APP-09 Chi tiết nhiệm vụ (khi đề xuất đã thành nhiệm vụ) |
| Màn hình liên quan | ADM-07 Duyệt đề xuất |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-44 cho người gửi xem lại đúng những gì mình đã gửi và tình trạng xử lý. Ở bản trước đây là một trạng thái phụ nằm trong APP-31, không có mã riêng nên khó ước lượng và khó viết test case (QĐ-07).

**Điều kiện trước**

- Người dùng đã gửi ít nhất 1 đề xuất.

**Sự kiện kích hoạt**

- Bấm một dòng trong danh sách ở APP-31.

**Kết quả sau khi hoàn thành**

- Người dùng nắm được trạng thái đề xuất và bước tiếp theo nếu có.

## 3. Luồng xử lý

### Luồng chính

1. Hiển thị nhãn trạng thái theo bảng trạng thái dùng chung ở APP-31 (QĐ-58): Đã gửi, Cần bổ sung, Đã duyệt, Từ chối.
2. Hiển thị nội dung đã gửi: tên nhiệm vụ, mô tả, thành phố, địa điểm (kèm bản đồ tĩnh khi có điểm ghim), hiện tên trên nhiệm vụ, thời điểm gửi. Không hiện độ khó gợi ý.
3. Trạng thái Cần bổ sung: hiện ghi chú của admin và nút “Sửa và gửi lại”. Trạng thái Từ chối: hiện lý do từ chối, không có nút (bị khóa). Trạng thái Đã gửi: có nút “Rút đề xuất”.

### Luồng thay thế – A1. Sửa và gửi lại

1. Chỉ ở trạng thái “Cần bổ sung”: bấm “Sửa và gửi lại” mở APP-29 với nội dung cũ điền sẵn. Chỉ lần gửi lại của đề xuất “Cần bổ sung” được miễn giới hạn 3 đề xuất mỗi tuần (BR-06 của APP-29); đề xuất đã rút vẫn tính vào giới hạn; gửi lại vẫn qua kiểm tra trùng (BR-10 của APP-29).

### Luồng thay thế – A3. Rút đề xuất

1. Trạng thái “Đã gửi”: bấm “Rút đề xuất”, xác nhận MSG-31-02 thì đề xuất bị xóa; vẫn tính vào giới hạn tuần.

### Luồng thay thế – A2. Đề xuất đã thành nhiệm vụ

(đã bỏ) Duyệt đề xuất không còn gắn với nhiệm vụ, không có trạng thái “Đã lên lịch” (QĐ-58 sửa ngày 19/12/2026).

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); nội dung đề xuất và bản đồ tĩnh phía dưới để rỗng (QĐ-15, QĐ-16).

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; danh sách phía dưới để rỗng (QĐ-16).

### Luồng ngoại lệ – E3. Đề xuất đã bị xóa

1. Hiện MSG-44-03 và nút “Về danh sách”.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Nội dung đề xuất hiển thị đúng như lúc gửi, kể cả khi quản trị viên đã sửa lại khi đưa thành nhiệm vụ; phần đã sửa chỉ thấy ở nhiệm vụ thật (APP-09). |
| BR-02 | Lý do từ chối chỉ hiện với người gửi, không hiện công khai. |
| BR-03 | Nút “Sửa và gửi lại” chỉ hiện ở trạng thái Cần bổ sung; nút “Rút đề xuất” chỉ hiện ở trạng thái Đã gửi; trạng thái Từ chối bị khóa (QĐ-58). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-44.jpg" width="250" alt="APP-44 – Cần bổ sung (có ghi chú admin)"> <img src="images/APP-44-approved.jpg" width="250" alt="APP-44 – Đã duyệt">

_1. Cần bổ sung (có ghi chú admin) · 2. Đã duyệt_

### 5.1 Trạng thái: Chi tiết đề xuất (Cần bổ sung) (`proposal-detail`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Chi tiết đề xuất</div></div><div style="position:absolute;left:24px;right:24px;top:112px;display:flex;justify-content:space-between;align-items:center"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Cần bổ sung</span><span style="font-size:12.5px;font-weight:700;color:#6A7390">Gửi lúc 10:12, 20/11</span></div><div style="position:absolute;left:24px;right:24px;top:152px;border-radius:16px;background:#FFE5E1;padding:12px 14px"><div style="font-size:12.5px;font-weight:900;color:#D63A2A">Ghi chú của admin</div><div style="font-size:14.5px;font-weight:750;color:#1E2A4A;line-height:1.45;margin-top:2px">Bạn ghi rõ 5 cây cầu nào nhé.</div></div><div style="position:absolute;left:24px;top:240px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:2px 16px 4px"><div style="padding:10px 0;"><div style="font-size:12.5px;font-weight:800;color:#6A7390">Tên nhiệm vụ</div><div style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.45;margin-top:2px">Chụp ảnh ở 5 cây cầu</div></div><div style="padding:10px 0;border-top:1.5px solid #F0E4D2"><div style="font-size:12.5px;font-weight:800;color:#6A7390">Mô tả</div><div style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.45;margin-top:2px">Cả nhóm chụp ảnh ở 5 cây cầu khác nhau trong cùng một buổi.</div></div><div style="padding:10px 0;border-top:1.5px solid #F0E4D2"><div style="font-size:12.5px;font-weight:800;color:#6A7390">Thành phố</div><div style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.45;margin-top:2px">Hà Nội</div></div><div style="padding:10px 0;border-top:1.5px solid #F0E4D2"><div style="font-size:12.5px;font-weight:800;color:#6A7390">Địa điểm</div><div style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.45;margin-top:2px">Tự do trong thành phố</div></div><div style="padding:10px 0;border-top:1.5px solid #F0E4D2"><div style="font-size:12.5px;font-weight:800;color:#6A7390">Hiện tên trên nhiệm vụ</div><div style="font-size:15px;font-weight:800;color:#1E2A4A;line-height:1.45;margin-top:2px">Có</div></div></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Sửa và gửi lại</div><div class="hi"></div><span class="pin" style="left:8px;top:116px">4</span><span class="pin" style="left:8px;top:160px">5</span><span class="pin" style="left:8px;top:250px">6</span><span class="pin" style="left:8px;top:738px">7</span></div>
```

## 6. Mô tả thành phần

> APP-44 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nhãn trạng thái | Nhãn | Có | Không | Đã gửi / Cần bổ sung / Đã duyệt / Từ chối | Màu theo trạng thái (bảng ở APP-31). |
| 2 | Nội dung đã gửi | Danh sách dòng | Có | Không | Tên, mô tả, thành phố, thời điểm gửi |  |
| 3 | Bản đồ tĩnh | Ảnh bản đồ | Khi có địa điểm | Không |  | Không tương tác. |
| 4 | (đã bỏ) Ảnh minh họa |  |  |  |  | Form gửi đề xuất không còn ô ảnh. |
| 5 | Ghi chú / lý do của admin | Ô thông tin | Khi Cần bổ sung hoặc Từ chối | Không |  | Theo BR-02. |
| 6 | Nút “Sửa và gửi lại” / “Rút đề xuất” | Nút chính / nút phụ | Khi Cần bổ sung / Đã gửi | Không |  | Theo BR-03. |
| 7 | (đã bỏ) Nút “Xem nhiệm vụ” |  |  |  |  | QĐ-58. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Sửa và gửi lại” | Trạng thái Cần bổ sung | Mở APP-29 với nội dung cũ (A1). |
| AC-04 | Bấm “Rút đề xuất” | Trạng thái Đã gửi | MSG-31-02, đồng ý thì xóa (A3). |
| AC-02 | (đã bỏ) Bấm “Xem nhiệm vụ” |  | QĐ-58. |
| AC-03 | Bấm Back | Luôn | Về APP-31. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-44-01 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |
| MSG-44-02 | (đã bỏ) |  |  | Màn hình không còn khối báo lỗi riêng. Máy chủ lỗi thì hiện banner MSG-47-08, lỗi mạng thì MSG-47-01; danh sách phía dưới để rỗng (QĐ-16). |  |
| MSG-44-03 | Lỗi | Popup | Đề xuất không còn | Đề xuất này đã bị xóa khỏi hệ thống. | Về danh sách |

## 8b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Đề xuất “Đã gửi” | Mở APP-44 từ APP-31 | Nhãn “Đã gửi”; thấy tên, mô tả, thành phố, địa điểm, thời điểm gửi, đúng như lúc gửi; nút “Rút đề xuất”; không có “Sửa và gửi lại” (luồng chính 1 đến 3, BR-01, BR-03) |
| AT-02 | Đề xuất có điểm ghim | Mở APP-44 | Hiện bản đồ tĩnh không tương tác; đề xuất không có điểm ghim thì không hiện bản đồ (STT 3, ba-notes 19/12/2026) |
| AT-03 | Đề xuất “Cần bổ sung” có ghi chú của admin | Mở APP-44 | Nhãn “Cần bổ sung”, hiện ghi chú của admin và nút “Sửa và gửi lại” (luồng chính 3, BR-02, BR-03) |
| AT-04 | Đề xuất “Từ chối” có lý do | Mở APP-44 | Nhãn “Từ chối”, hiện lý do từ chối, không có nút nào vì bị khóa (BR-03, QĐ-58) |
| AT-05 | Đề xuất “Đã duyệt” | Mở APP-44 | Nhãn “Đã duyệt”, không có nút “Xem nhiệm vụ” và không có nút nào (QĐ-58 sửa 19/12/2026) |
| AT-06 | Đề xuất “Cần bổ sung” | Bấm “Sửa và gửi lại” | Mở APP-29 với nội dung cũ điền sẵn (A1, AC-01) |
| AT-07 | Đề xuất “Đã gửi” | Bấm “Rút đề xuất”, đồng ý ở MSG-31-02 | Đề xuất bị xóa, về APP-31, không có toast; vẫn tính vào giới hạn 3 đề xuất mỗi tuần (A3, AC-04, ba-notes 19/12/2026) |
| AT-08 | Đề xuất “Đã gửi” | Bấm “Rút đề xuất”, chọn không đồng ý | Đề xuất giữ nguyên, ở lại APP-44 |
| AT-09 | Admin vừa đổi trạng thái nên không còn rút được | Bấm “Rút đề xuất” | Tải lại màn hình để hiện trạng thái mới (ba-notes 19/12/2026) |
| AT-10 | Đề xuất đã bị xóa khỏi hệ thống | Mở APP-44 | Popup MSG-44-03 “Đề xuất không còn”, nút “Về danh sách” về APP-31 (E3) |
| AT-11 | Đề xuất của người khác | Mở APP-44 bằng đường dẫn | Máy chủ không trả nội dung, lý do từ chối chỉ hiện với người gửi (BR-02) |
| AT-12 | Đang ở APP-44 | Bấm Back | Về APP-31 (AC-03) |
| AT-13 | Mất mạng | Mở APP-44 | Banner MSG-47-01, nội dung và bản đồ phía dưới để rỗng (E1) |
| AT-14 | Máy chủ lỗi | Mở APP-44 | Banner MSG-47-08, phía dưới để rỗng (E2) |
| AT-15 | Đang ở APP-44 | Kéo để tải lại sau khi admin đổi trạng thái | Nhãn và nút cập nhật theo trạng thái mới (ba-notes 19/12/2026) |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Nội dung đề xuất, trạng thái, lý do từ chối, tuần dự kiến phát hành, mã nhiệm vụ nếu đã mở. |

## 10. Yêu cầu phi chức năng riêng

- Bản đồ tĩnh tải dưới 1 giây hoặc hiện ảnh giữ chỗ.

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| proposal_detail_view | Mở APP-44 | Trạng thái đề xuất |

## 12. Màn hình liên quan

- APP-31 – Đề xuất của tôi (file `APP-31.md`)
- APP-29 – Gửi đề xuất nhiệm vụ (file `APP-29.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)
- ADM-07 – Duyệt đề xuất (file `ADM-07.md`)

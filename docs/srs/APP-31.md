# APP-31 – Đề xuất của tôi

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Đề xuất nhiệm vụ
- **Màn hình làm gì:** Theo dõi các đề xuất đã gửi.
- **Thành phần chính:** Danh sách đề xuất kèm trạng thái theo bảng dùng chung: Đã gửi, Cần bổ sung, Đã duyệt, Từ chối (kèm lý do).
- **Ghi chú từ danh sách màn hình:** Đủ 5 đề xuất Đã duyệt thì nhận huy hiệu “Người dẫn đường”. Không cộng điểm (QĐ-58).
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-014, GT-082) · cập nhật 30/11/2026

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
| Mã màn hình | APP-31 |
| Tên màn hình | Đề xuất của tôi |
| Phân hệ | Đề xuất nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-40, APP-29 (sau khi gửi), thông báo trạng thái đề xuất |
| Màn hình tiếp theo | APP-29 (gửi mới / sửa), APP-44 Chi tiết đề xuất |
| Màn hình liên quan | ADM-07 Duyệt đề xuất |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-31 theo dõi các đề xuất đã gửi và trạng thái duyệt, kèm ghi chú từ admin. Mọi đề xuất đều mở được màn Chi tiết đề xuất; đề xuất “Cần bổ sung” sửa và gửi lại được.

**Sự kiện kích hoạt**

- Bấm “Đề xuất của tôi” ở APP-40; bấm thông báo đổi trạng thái.

## 3. Luồng xử lý

### Luồng chính

1. Hiển thị số đề xuất đã gửi và danh sách đề xuất, mới nhất trên cùng, mỗi thẻ có nhãn trạng thái và ghi chú. Mỗi khi admin đổi trạng thái một đề xuất, người gửi nhận thông báo đẩy MSG-31-01; bấm vào mở APP-44.
2. Bấm một thẻ bất kỳ: mở APP-44 Chi tiết đề xuất gồm nhãn trạng thái, thời điểm gửi, ghi chú của admin (nếu có) và toàn bộ nội dung đã gửi (tên, mô tả, thành phố, địa điểm, hiện tên).
3. Đề xuất “Cần bổ sung”: bấm “Sửa và gửi lại” mở APP-29 ở chế độ sửa (A1 của APP-29); gửi lại thành công thì về APP-31 và hiện toast MSG-31-03.

### Luồng thay thế – A1. Rút đề xuất

1. Đề xuất “Đã gửi” (admin chưa xem): APP-44 có nút “Rút đề xuất”; xác nhận MSG-31-02 rồi xóa.

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); danh sách đề xuất phía dưới để rỗng (QĐ-15, QĐ-16).

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; danh sách đề xuất phía dưới để rỗng (QĐ-16).

### Luồng ngoại lệ – E3. Chưa có đề xuất nào

1. Hiện khối trống: hình minh họa, câu “Bạn chưa gửi đề xuất nào.” và nút “Gửi đề xuất” mở APP-29.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Đề xuất có đúng 4 trạng thái theo bảng ngay dưới (QĐ-58): Đã gửi, Cần bổ sung, Đã duyệt, Từ chối. Bỏ trạng thái “Đang xem xét”. Đây là bảng gốc; APP-29 và APP-44 dùng chung. |
| BR-02 | Mỗi lần đổi trạng thái người gửi nhận thông báo. |
| BR-03 | Đủ 5 đề xuất ở trạng thái “Đã duyệt” thì nhận huy hiệu “Người dẫn đường” (cùng mốc với BR-09 của APP-29 và BR-02 của APP-26). |

### Bảng trạng thái đề xuất dùng chung cho APP-29, APP-31, APP-44 (BR-01, QĐ-58)

| Trạng thái | Khi nào | Thao tác của người gửi |
| --- | --- | --- |
| Đã gửi | Người dùng vừa gửi (hoặc gửi lại), admin chưa xử lý | Rút đề xuất (MSG-31-02). Đề xuất đã rút vẫn tính vào giới hạn 3 đề xuất mỗi tuần. |
| Cần bổ sung | Admin yêu cầu sửa, kèm ghi chú | Sửa và gửi lại (APP-29 chế độ sửa); lần gửi lại không tính vào giới hạn tuần, trạng thái về “Đã gửi”. |
| Đã duyệt | Admin chấp nhận ý tưởng, chưa xếp tuần | Không có thao tác. Tính vào mốc 5 đề xuất của huy hiệu “Người dẫn đường”. |
| Từ chối | Admin từ chối, kèm lý do | Bị khóa: không sửa, không gửi lại. Muốn gửi ý tưởng khác thì tạo đề xuất mới (tính vào giới hạn tuần). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-31.jpg" width="250" alt="APP-31 – 3 đề xuất với 3 trạng thái">

_3 đề xuất với 3 trạng thái_

### 5.1 Trạng thái: Danh sách đề xuất (`proposals`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Đề xuất của tôi</div><div style="position:absolute;right:20px"><span style="width:40px;height:40px;border-radius:50%;background:#FF5A47;display:grid;place-items:center"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:112px;font-size:13.5px;font-weight:800;color:#6A7390">4 đề xuất đã gửi</div><div style="position:absolute;left:24px;top:142px;width:327px"><div style="background:#FFFFFF;border-radius:18px;padding:12px 14px;box-shadow:inset 0 0 0 1.5px #F0E4D2;margin-bottom:10px"><div style="display:flex;justify-content:space-between;gap:8px"><span style="font-size:15.5px;font-weight:900;color:#1E2A4A">Ăn kem que ở 3 quán khác nhau</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#E1F2FF;color:#1E7FCC;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Đã gửi</span></div><div style="font-size:13px;font-weight:700;color:#6A7390;margin-top:6px;line-height:1.4">Gửi lúc 10:12 hôm nay</div></div><div style="background:#FFFFFF;border-radius:18px;padding:12px 14px;box-shadow:inset 0 0 0 1.5px #F0E4D2;margin-bottom:10px"><div style="display:flex;justify-content:space-between;gap:8px"><span style="font-size:15.5px;font-weight:900;color:#1E2A4A">Chụp ảnh ở 5 cây cầu</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFE5E1;color:#D63A2A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Cần bổ sung</span></div><div style="font-size:13px;font-weight:700;color:#D63A2A;margin-top:6px;line-height:1.4">Admin: bạn ghi rõ 5 cây cầu nào nhé.</div></div><div style="background:#FFFFFF;border-radius:18px;padding:12px 14px;box-shadow:inset 0 0 0 1.5px #F0E4D2;margin-bottom:10px"><div style="display:flex;justify-content:space-between;gap:8px"><span style="font-size:15.5px;font-weight:900;color:#1E2A4A">Đạp xe quanh hồ Tây buổi sáng</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#DDF7EC;color:#109A70;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Đã lên lịch tuần 8</span></div><div style="font-size:13px;font-weight:700;color:#6A7390;margin-top:6px;line-height:1.4">Được dùng ở Hà Nội, tuần 8. Huy hiệu: 1/5 đề xuất được duyệt.</div></div><div style="background:#FFFFFF;border-radius:18px;padding:12px 14px;box-shadow:inset 0 0 0 1.5px #F0E4D2;margin-bottom:10px"><div style="display:flex;justify-content:space-between;gap:8px"><span style="font-size:15.5px;font-weight:900;color:#1E2A4A">Nhảy ở phố đi bộ</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#EFE6D8;color:#6A7390;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Từ chối</span></div><div style="font-size:13px;font-weight:700;color:#6A7390;margin-top:6px;line-height:1.4">Lý do: trùng nhiệm vụ đã có.</div></div></div><div class="hi"></div><span class="pin" style="left:300px;top:56px">1</span><span class="pin" style="left:8px;top:116px">2</span><span class="pin" style="left:8px;top:150px">3</span></div>
```

## 6. Mô tả thành phần

> APP-31 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nút “+” | Nút biểu tượng | Có | Không |  | Mở APP-29. |
| 2 | Số đề xuất đã gửi | Text | Có | Không | “x đề xuất đã gửi” | Không tính đề xuất đã rút; đề xuất đã rút cũng không hiện trong danh sách. |
| 3 | Thẻ đề xuất | Thẻ có thể bấm | Có | Không | Tên, nhãn trạng thái, ghi chú | Theo BR-01. Bấm mở Chi tiết đề xuất. Nhãn trạng thái có biểu tượng, đặt dưới tên. Thẻ “Đã duyệt” ghi tiến độ huy hiệu “Huy hiệu: x/5 đề xuất được duyệt.” |
| 4 | Nhãn trạng thái và thời điểm gửi | Nhãn + text | Ở Chi tiết đề xuất | Không |  |  |
| 5 | Ghi chú của admin | Ô thông tin | Khi admin có ghi chú | Không |  |  |
| 6 | Nội dung đề xuất | Danh sách dòng chỉ đọc | Ở Chi tiết đề xuất | Không | Tên, Mô tả, Thành phố, Địa điểm, Hiện tên trên nhiệm vụ |  |
| 7 | Nút theo trạng thái | Nút | Khi “Cần bổ sung” hoặc “Đã gửi” | Không | “Sửa và gửi lại” / “Rút đề xuất” | Trạng thái khác không có nút. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm thẻ | Bất kỳ | Mở APP-44 Chi tiết đề xuất. |
| AC-02 | Bấm “+” | Bất kỳ | Mở APP-29. |
| AC-03 | Bấm “Sửa và gửi lại” | Cần bổ sung | Mở APP-29 chế độ sửa. |
| AC-04 | Bấm “Rút đề xuất” | Đã gửi | MSG-31-02, đồng ý thì xóa đề xuất. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-31-01 | Thông báo | Thông báo đẩy |  | Đề xuất “{tên}” đã chuyển sang “{trạng thái}”. |  |
| MSG-31-02 | Xác nhận | Popup | Rút đề xuất? | Đề xuất sẽ bị xóa. | Hủy, Rút |
| MSG-31-03 | Thông báo | Toast |  | Đã gửi lại đề xuất. |  |
| MSG-31-04 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |
| MSG-31-05 | (đã bỏ) |  |  | Màn hình không còn khối báo lỗi riêng. Máy chủ lỗi thì hiện banner MSG-47-08, lỗi mạng thì MSG-47-01; danh sách phía dưới để rỗng (QĐ-16). |  |

## 8b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Người dùng có nhiều đề xuất | Mở APP-31 | Thấy số đề xuất đã gửi, danh sách mới nhất ở trên, mỗi thẻ có nhãn trạng thái và ghi chú; đề xuất đã rút không hiện (BR-01) |
| AT-02 | Đang ở APP-31 | Bấm một thẻ, rồi bấm “+” | Thẻ mở APP-44; “+” mở APP-29 (AC-01, AC-02) |
| AT-03 | Đề xuất “Đã gửi” | Bấm “Rút đề xuất” và đồng ý MSG-31-02 | Đề xuất bị xóa khỏi danh sách (A1, AC-04) |
| AT-04 | Đề xuất “Đã duyệt” hoặc “Từ chối” | Mở chi tiết | Không có nút sửa, gửi lại hay rút; “Từ chối” có lý do (bảng trạng thái) |
| AT-05 | Admin đổi trạng thái đề xuất | Người gửi bấm thông báo MSG-31-01 | Mở APP-44 của đề xuất đó (BR-02) |
| AT-06 | Chưa gửi đề xuất nào | Mở APP-31 | Hiện “Bạn chưa gửi đề xuất nào.” và nút “Gửi đề xuất” mở APP-29 (E3) |
| AT-07 | Máy mất mạng | Mở APP-31 | Hiện banner MSG-47-01, danh sách rỗng (E1) |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Danh sách đề xuất của người dùng và trạng thái, ghi chú admin. |

## 10. Yêu cầu phi chức năng riêng

- Danh sách 50 đề xuất cuộn mượt.

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| proposals_view | Mở APP-31 | Số đề xuất |

## 12. Màn hình liên quan

- APP-40 – Hồ sơ cá nhân (file `APP-40.md`)
- APP-29 – Gửi đề xuất nhiệm vụ (file `APP-29.md`)
- APP-44 – Chi tiết đề xuất (file `APP-44.md`)
- ADM-07 – Duyệt đề xuất (file `ADM-07.md`)
- ADM-05 – Lịch nhiệm vụ (file `ADM-05.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)

# APP-29 – Gửi đề xuất nhiệm vụ

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Đề xuất nhiệm vụ
- **Màn hình làm gì:** Cho người chơi góp ý tưởng nhiệm vụ.
- **Thành phần chính:** Bắt buộc: tên nhiệm vụ, mô tả, thành phố, địa điểm. Không bắt buộc (hiện sẵn): độ khó gợi ý. Nút Gửi đề xuất.
- **Ghi chú từ danh sách màn hình:** Mỗi người gửi tối đa 3 đề xuất mỗi tuần (đề xuất đã rút vẫn tính; chỉ gửi lại “Cần bổ sung” được miễn). Chặn đề xuất trùng tên cùng thành phố đang xử lý.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-014, GT-045, GT-046, GT-056) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, V-01, V-02, V-03, V-04, V-05, V-06, V-07.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-10, V-07.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-29 |
| Tên màn hình | Gửi đề xuất nhiệm vụ |
| Phân hệ | Đề xuất nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Mọi người dùng đã đăng nhập |
| Màn hình trước | APP-31 (nút +), APP-40 |
| Màn hình tiếp theo | APP-30 Chọn địa điểm, APP-31 (sau khi gửi) |
| Màn hình liên quan | ADM-06, ADM-07 (duyệt) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-29 cho người chơi góp ý tưởng nhiệm vụ để team vận hành không bí ý tưởng. Mọi người dùng đều gửi được, tối đa 3 đề xuất mỗi tuần (BR-06). Có đủ 5 đề xuất được duyệt thì người gửi nhận huy hiệu “Người dẫn đường” và được ghi tên trên nhiệm vụ (có thể ẩn), không cộng điểm.

**Sự kiện kích hoạt**

- Bấm “+” ở APP-31 hoặc “Đề xuất nhiệm vụ” ở APP-40.

**Kết quả sau khi hoàn thành**

- Đề xuất ở trạng thái “Đã gửi”, người dùng ở APP-31.

## 3. Luồng xử lý

### Luồng chính

1. Hiện lời giới thiệu: có 5 đề xuất được duyệt sẽ nhận huy hiệu “Người dẫn đường”.
2. Người dùng nhập tên nhiệm vụ, mô tả, chọn thành phố, chọn địa điểm (APP-30) hoặc “Tự do trong thành phố”.
3. Tùy chọn: điền các ô không bắt buộc hiện sẵn bên dưới (độ khó gợi ý); không có nút mở thêm.
4. (đã bỏ) Công tắc “Hiện tên tôi trên nhiệm vụ” (19/12/2026).
5. Bấm “Gửi đề xuất”: kiểm tra (V-01 tới V-07; MSG-29-01 tới 03, 07 tới 11), gửi lên máy chủ, mở APP-31 và hiện MSG-29-05. Đề xuất ở trạng thái “Đã gửi” theo bảng trạng thái dùng chung ở APP-31 (QĐ-58).

### Luồng thay thế – A1. Sửa đề xuất “Cần bổ sung”

1. Bấm “Sửa và gửi lại” ở Chi tiết đề xuất (APP-44): form mở với tiêu đề “Sửa đề xuất”, điền sẵn nội dung cũ, ghi chú của admin ở đầu; nút đổi thành “Gửi lại”. Trạng thái về “Đã gửi”.

### Luồng ngoại lệ – E1. Thông tin chưa hợp lệ

1. Lỗi dưới từng ô, cuộn tới ô đầu tiên.

### Luồng ngoại lệ – E2. Mất mạng

1. Lệnh gửi thất bại vì lỗi mạng: hiện banner MSG-47-01 của APP-47 ở đầu màn hình (QĐ-16, GT-056), không khóa app, giữ nguyên nội dung đã nhập để bấm “Thử lại”.

### Luồng ngoại lệ – E5. Đề xuất trùng

1. Máy chủ thấy cùng tài khoản đã có đề xuất cùng tên (không phân biệt hoa thường, bỏ dấu cách thừa) ở cùng thành phố đang ở trạng thái Đã gửi, Cần bổ sung hoặc Đã duyệt (BR-10): hiện MSG-29-10 dưới ô tên, không gửi.

### Luồng ngoại lệ – E3. Máy chủ lỗi

1. Hiện banner MSG-47-08, giữ nguyên nội dung.

### Luồng ngoại lệ – E4. Đã gửi đủ 3 đề xuất trong tuần

1. Nút “Gửi đề xuất” bị khóa và hiện MSG-29-07 (BR-06).

### Luồng ngoại lệ – E6. Danh sách trống (trạng thái rỗng)

1. Biểu mẫu mở ở trạng thái trống. Danh sách thành phố chưa tải được thì ô Thành phố khóa, hiện “Chưa tải được danh sách thành phố”.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Bắt buộc: tên (5–60 ký tự), mô tả (20–300 ký tự), thành phố, địa điểm hoặc “Tự do”. Không bắt buộc: độ khó gợi ý (Dễ, Vừa, Khó). |
| BR-02 | (đã bỏ) Không giới hạn số đề xuất. Thay bằng giới hạn 3 đề xuất mỗi tuần ở BR-06. |
| BR-03 | Lọc từ cấm ở tên và mô tả (máy chủ); có từ cấm thì hiện MSG-29-11 dưới đúng ô. |
| BR-04 | (đã bỏ) Nhiệm vụ không ghi tên người đề xuất (19/12/2026). |
| BR-05 | Đề xuất được duyệt không cộng điểm bảng xếp hạng. |
| BR-06 | Mỗi người gửi tối đa 3 đề xuất mỗi tuần (tính theo tuần lịch từ 00:00:00 Thứ Hai tới 23:59:59 Chủ nhật, giờ Việt Nam; không theo tuần chơi của mùa ở QĐ-75). Chỉ lần gửi lại của đề xuất “Cần bổ sung” không tính thêm; đề xuất đã rút vẫn tính (GT-046). Vượt giới hạn thì nút gửi bị khóa và hiện MSG-29-07. Tham số cấu hình ở ADM-22. |
| BR-07 | (đã bỏ) Ảnh minh họa của đề xuất. Quyết định 09/12/2026. |
| BR-08 | Thành phố của đề xuất mặc định là thành phố đang xem ở APP-07 và phải là thành phố đang hoạt động (V-04, MSG-29-09). |
| BR-09 | Huy hiệu “Người dẫn đường” trao khi người dùng có đủ 5 đề xuất ở trạng thái “Đã duyệt”. Mốc này dùng thống nhất ở APP-26 và APP-31. |
| BR-10 | Chống trùng (GT-046): máy chủ từ chối đề xuất mới hoặc gửi lại nếu cùng tài khoản đã có đề xuất cùng tên ở cùng thành phố đang ở trạng thái Đã gửi, Cần bổ sung hoặc Đã duyệt (MSG-29-10). Đề xuất bị Từ chối không chặn đề xuất mới cùng tên. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-29.jpg" width="250" alt="APP-29 – Form gửi đề xuất"> <img src="images/APP-29-limit.jpg" width="250" alt="APP-29 – Đã gửi đủ 3 đề xuất tuần này">

_1. Form gửi đề xuất · 2. Đã gửi đủ 3 đề xuất tuần này_

### 5.1 Trạng thái: Mặc định (`propose`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Đề xuất nhiệm vụ</div></div><div style="position:absolute;left:24px;right:24px;top:108px;border-radius:14px;background:#DDF7EC;padding:10px 14px;font-size:13.5px;font-weight:800;color:#1E2A4A">Có 5 đề xuất được duyệt sẽ nhận huy hiệu “Người dẫn đường”. Mỗi tuần gửi tối đa 3 đề xuất.</div><div style="position:absolute;left:24px;top:166px;font-size:14px;font-weight:800;color:#1E2A4A">Tên nhiệm vụ <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:188px;width:327px;height:52px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;padding:0px 16px;box-sizing:border-box;display:flex;align-items:center;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45">Ăn kem que ở 3 quán khác nhau</div><div style="position:absolute;left:24px;top:266px;font-size:14px;font-weight:800;color:#1E2A4A">Mô tả <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:288px;width:327px;height:82px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;padding:14px 16px;box-sizing:border-box;display:flex;align-items:flex-start;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45">Cả nhóm thử kem que ở 3 quán, chấm điểm và chọn ra quán ngon nhất.</div><div style="position:absolute;left:24px;top:392px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:414px;width:327px;height:52px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;padding:0px 16px;box-sizing:border-box;display:flex;align-items:center;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45">Hà Nội<span style="margin-left:auto"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></span></div><div style="position:absolute;left:24px;top:490px;font-size:14px;font-weight:800;color:#1E2A4A">Địa điểm <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:512px;width:327px;height:52px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;padding:0px 16px;box-sizing:border-box;display:flex;align-items:center;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#4CB8FF"/><circle r="5.5" fill="#fff"/></svg><span style="margin-left:8px">Tự do trong thành phố</span><span style="margin-left:auto;font-size:14px;font-weight:900;color:#E0402F">Đổi</span></div><div style="position:absolute;left:24px;top:588px;width:327px;display:flex;gap:7px"><span style="flex:1;height:38px;border-radius:12px;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Dễ</span><span style="flex:1;height:38px;border-radius:12px;box-shadow:inset 0 0 0 2px #1E2A4A;display:grid;place-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Vừa</span><span style="flex:1;height:38px;border-radius:12px;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Khó</span></div><div style="position:absolute;left:24px;top:566px;font-size:12.5px;font-weight:900;color:#6A7390">Độ khó gợi ý (không bắt buộc)</div><div style="position:absolute;left:24px;right:24px;top:622px;display:flex;justify-content:space-between;align-items:center"><span style="font-size:14px;font-weight:800;color:#1E2A4A">Hiện tên tôi trên nhiệm vụ</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Gửi đề xuất</div><div class="hi"></div><span class="pin" style="left:8px;top:116px">1</span><span class="pin" style="left:340px;top:186px">2</span><span class="pin" style="left:340px;top:288px">3</span><span class="pin" style="left:340px;top:414px">4</span><span class="pin" style="left:340px;top:512px">5</span><span class="pin" style="left:8px;top:580px">6</span><span class="pin" style="left:8px;top:626px">7</span><span class="pin" style="left:8px;top:738px">8</span></div>
```

### 5.2 Trạng thái: Lỗi tên nhiệm vụ (`propose-err`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Đề xuất nhiệm vụ</div></div><div style="position:absolute;left:24px;right:24px;top:108px;border-radius:14px;background:#DDF7EC;padding:10px 14px;font-size:13.5px;font-weight:800;color:#1E2A4A">Có 5 đề xuất được duyệt sẽ nhận huy hiệu “Người dẫn đường”. Mỗi tuần gửi tối đa 3 đề xuất.</div><div style="position:absolute;left:24px;top:166px;font-size:14px;font-weight:800;color:#1E2A4A">Tên nhiệm vụ <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:188px;width:327px;height:52px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;padding:0px 16px;box-sizing:border-box;display:flex;align-items:center;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45">A</div><div style="position:absolute;left:24px;right:24px;top:244px;font-size:13.5px;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Tên nhiệm vụ cần từ 5 đến 60 ký tự.</div><div style="position:absolute;left:24px;top:266px;font-size:14px;font-weight:800;color:#1E2A4A">Mô tả <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:288px;width:327px;height:82px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;padding:14px 16px;box-sizing:border-box;display:flex;align-items:flex-start;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45">Cả nhóm thử kem que ở 3 quán, chấm điểm và chọn ra quán ngon nhất.</div><div style="position:absolute;left:24px;top:392px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:414px;width:327px;height:52px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;padding:0px 16px;box-sizing:border-box;display:flex;align-items:center;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45">Hà Nội<span style="margin-left:auto"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></span></div><div style="position:absolute;left:24px;top:490px;font-size:14px;font-weight:800;color:#1E2A4A">Địa điểm <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:512px;width:327px;height:52px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;padding:0px 16px;box-sizing:border-box;display:flex;align-items:center;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#4CB8FF"/><circle r="5.5" fill="#fff"/></svg><span style="margin-left:8px">Tự do trong thành phố</span><span style="margin-left:auto;font-size:14px;font-weight:900;color:#E0402F">Đổi</span></div><div style="position:absolute;left:24px;top:588px;width:327px;display:flex;gap:7px"><span style="flex:1;height:38px;border-radius:12px;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Dễ</span><span style="flex:1;height:38px;border-radius:12px;box-shadow:inset 0 0 0 2px #1E2A4A;display:grid;place-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Vừa</span><span style="flex:1;height:38px;border-radius:12px;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Khó</span></div><div style="position:absolute;left:24px;top:566px;font-size:12.5px;font-weight:900;color:#6A7390">Độ khó gợi ý (không bắt buộc)</div><div style="position:absolute;left:24px;right:24px;top:622px;display:flex;justify-content:space-between;align-items:center"><span style="font-size:14px;font-weight:800;color:#1E2A4A">Hiện tên tôi trên nhiệm vụ</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Gửi đề xuất</div><div class="hi"></div><span class="pin" style="left:340px;top:242px">9</span></div>
```

### 5.3 Trạng thái: Sửa đề xuất “Cần bổ sung” (`propose-fix`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Sửa đề xuất</div></div><div style="position:absolute;left:24px;right:24px;top:108px;border-radius:14px;background:#FFE5E1;padding:10px 14px;font-size:13.5px;font-weight:800;color:#1E2A4A"><span style="color:#D63A2A">Admin:</span> Bạn ghi rõ 5 cây cầu nào nhé.</div><div style="position:absolute;left:24px;top:166px;font-size:14px;font-weight:800;color:#1E2A4A">Tên nhiệm vụ <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:188px;width:327px;height:52px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;padding:0px 16px;box-sizing:border-box;display:flex;align-items:center;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45">Chụp ảnh ở 5 cây cầu</div><div style="position:absolute;left:24px;top:266px;font-size:14px;font-weight:800;color:#1E2A4A">Mô tả <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:288px;width:327px;height:82px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;padding:14px 16px;box-sizing:border-box;display:flex;align-items:flex-start;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45">Chụp ảnh ở cầu Long Biên, Chương Dương, Vĩnh Tuy, Nhật Tân, Thăng Long trong một buổi.</div><div style="position:absolute;left:24px;top:392px;font-size:14px;font-weight:800;color:#1E2A4A">Thành phố <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:414px;width:327px;height:52px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;padding:0px 16px;box-sizing:border-box;display:flex;align-items:center;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45">Hà Nội<span style="margin-left:auto"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B7AE9F" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg></span></div><div style="position:absolute;left:24px;top:490px;font-size:14px;font-weight:800;color:#1E2A4A">Địa điểm <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:512px;width:327px;height:52px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;padding:0px 16px;box-sizing:border-box;display:flex;align-items:center;font-size:15.5px;font-weight:700;color:#1E2A4A;line-height:1.45"><svg width="14" height="14" viewBox="-16 -16 32 48" style="flex:none"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#4CB8FF"/><circle r="5.5" fill="#fff"/></svg><span style="margin-left:8px">Tự do trong thành phố</span><span style="margin-left:auto;font-size:14px;font-weight:900;color:#E0402F">Đổi</span></div><div style="position:absolute;left:24px;top:588px;width:327px;display:flex;gap:7px"><span style="flex:1;height:38px;border-radius:12px;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Dễ</span><span style="flex:1;height:38px;border-radius:12px;box-shadow:inset 0 0 0 2px #1E2A4A;display:grid;place-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Vừa</span><span style="flex:1;height:38px;border-radius:12px;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center;font-size:14px;font-weight:900;color:#1E2A4A">Khó</span></div><div style="position:absolute;left:24px;top:566px;font-size:12.5px;font-weight:900;color:#6A7390">Độ khó gợi ý (không bắt buộc)</div><div style="position:absolute;left:24px;right:24px;top:622px;display:flex;justify-content:space-between;align-items:center"><span style="font-size:14px;font-weight:800;color:#1E2A4A">Hiện tên tôi trên nhiệm vụ</span><span style="width:46px;height:28px;border-radius:14px;background:#2ED3A0;position:relative"><i style="position:absolute;right:3px;top:3px;width:22px;height:22px;border-radius:50%;background:#fff"></i></span></div><div class="btn-p" style="position:absolute;left:24px;top:724px;width:327px">Gửi lại</div><div class="hi"></div><span class="pin" style="left:8px;top:116px">10</span></div>
```

## 6. Mô tả thành phần

> APP-29 có 4 ô bắt buộc và 2 ô không bắt buộc (mục 2–6).

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Lời giới thiệu | Ô thông tin | Có | Không | “Có 5 đề xuất được duyệt sẽ nhận huy hiệu “Người dẫn đường”. Mỗi tuần gửi tối đa 3 đề xuất.” |  |
| 2 | Tên nhiệm vụ | Ô nhập | Có | Có | Trống | Bắt buộc, 5–60 ký tự. |
| 3 | Mô tả | Ô nhập nhiều dòng | Có | Có | Trống | Bắt buộc, 20–300 ký tự, có bộ đếm. |
| 4 | Thành phố | Ô chọn | Có | Có | Thành phố đang xem | Danh sách ADM-18. |
| 5 | Địa điểm | Ô chọn | Có | Có | Chưa chọn | Mở APP-30. |
| 6 | Ô không bắt buộc | 1 ô hiện sẵn | Có | Có | Độ khó gợi ý (Dễ / Vừa / Khó) | Luôn hiện sẵn dưới các ô bắt buộc, có nhãn “(không bắt buộc)”. Đã bỏ nút chữ “+ Thêm…”. |
| 7 | (đã bỏ) Hiện tên tôi |  |  |  |  |  |
| 8 | Nút “Gửi đề xuất” | Nút chính | Có | Không |  |  |
| 9 | Dòng báo lỗi | Text | Không | Không | Ẩn |  |
| 10 | Ghi chú của admin | Ô thông tin | Khi sửa đề xuất “Cần bổ sung” | Không | “Admin: {ghi chú}” | Thay cho ô lời giới thiệu. Tiêu đề màn hình đổi thành “Sửa đề xuất”, nút chính thành “Gửi lại”. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm ô Địa điểm | Bất kỳ | Mở APP-30. |
| AC-02 | Bấm “Gửi đề xuất” | Không đang gửi | Kiểm tra, gửi, mở APP-31. |
| AC-03 | Quay lại có nội dung | Bất kỳ | Hỏi bỏ thay đổi (MSG-29-06). |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Tên | 5–60 ký tự, không từ cấm. | MSG-29-01; từ cấm: MSG-29-11 |
| V-02 | Mô tả | 20–300 ký tự, không từ cấm. | MSG-29-02; từ cấm: MSG-29-11 |
| V-03 | Địa điểm | Đã chọn hoặc “Tự do”. | MSG-29-03 |
| V-04 | Thành phố hợp lệ | Thành phố của đề xuất nằm trong danh sách thành phố đang hoạt động. | MSG-29-09 |
| V-05 | (đã bỏ) Ảnh minh họa hợp lệ | Không còn ô ảnh. | |
| V-06 | Số đề xuất trong tuần | Tối đa 3 đề xuất mỗi tuần. | MSG-29-07 |
| V-07 | Không trùng đề xuất đang xử lý (máy chủ) | Theo BR-10. | MSG-29-10 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-29-01 | Lỗi | Dưới ô |  | Tên nhiệm vụ cần từ 5 đến 60 ký tự. |  |
| MSG-29-02 | Lỗi | Dưới ô |  | Mô tả cần từ 20 đến 300 ký tự. |  |
| MSG-29-03 | Lỗi | Dưới ô |  | Bạn chọn địa điểm hoặc chọn “Tự do trong thành phố” nhé. |  |
| MSG-29-04 | (đã bỏ) | Dùng banner MSG-47-01 của APP-47 (QĐ-16, GT-056) |  |  |  |
| MSG-29-05 | Thông báo | Toast |  | Đã gửi đề xuất. Cảm ơn bạn! |  |
| MSG-29-06 | Xác nhận | Popup | Bỏ đề xuất này? | Nội dung bạn vừa nhập sẽ không được lưu. | Ở lại, Bỏ |
| MSG-29-07 | Lỗi | Popup | Bạn đã gửi đủ đề xuất tuần này | Mỗi người gửi tối đa 3 đề xuất mỗi tuần. Bạn quay lại vào tuần sau nhé. | Đã hiểu |
| MSG-29-08 | (đã bỏ) | | | Không còn ô ảnh minh họa. | |
| MSG-29-09 | Lỗi | Dòng báo lỗi dưới ô thành phố |  | Thành phố này chưa hoạt động. Bạn chọn Hà Nội, TP.HCM hoặc Đà Nẵng nhé. |  |
| MSG-29-10 | Lỗi | Dòng báo lỗi dưới ô tên |  | Bạn đã có một đề xuất cùng tên ở thành phố này đang được xử lý. |  |
| MSG-29-11 | Lỗi | Dòng báo lỗi dưới ô tên hoặc ô mô tả |  | Tên hoặc mô tả có từ không được phép. Bạn sửa lại nhé. |  |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Điền đủ tên, mô tả, thành phố và chọn “Tự do trong thành phố” | Bấm “Gửi đề xuất” | Đề xuất ở trạng thái “Đã gửi”, mở APP-31, hiện MSG-29-05 (BR-01, AC-02) |
| AT-02 | Tên dưới 5 hoặc trên 60 ký tự, mô tả dưới 20 hoặc trên 300, chưa chọn địa điểm | Bấm “Gửi đề xuất” | Hiện MSG-29-01, 02, 03 dưới đúng ô, cuộn tới ô lỗi đầu tiên, không gửi (E1, V-01 tới V-03) |
| AT-03 | Tên hoặc mô tả có từ cấm | Gửi | Máy chủ từ chối, hiện MSG-29-11 dưới đúng ô (BR-03) |
| AT-04 | Đã có đề xuất cùng tên, cùng thành phố đang Đã gửi, Cần bổ sung hoặc Đã duyệt | Gửi (khác hoa thường, thừa dấu cách) | Hiện MSG-29-10 dưới ô tên, không tạo đề xuất; đề xuất bị Từ chối thì không chặn (BR-10) |
| AT-05 | Đã gửi 3 đề xuất trong tuần lịch này, kể cả đề xuất đã rút | Mở APP-29 | Nút gửi bị khóa, hiện MSG-29-07; sang Thứ Hai gửi lại được (BR-06) |
| AT-06 | Thành phố của đề xuất không còn hoạt động | Gửi | Hiện MSG-29-09 dưới ô thành phố (V-04) |
| AT-07 | Đề xuất đang “Cần bổ sung” | Bấm “Sửa và gửi lại”, sửa rồi “Gửi lại” | Form điền sẵn và có ghi chú admin; gửi xong về “Đã gửi”, hiện MSG-31-03, không tính vào giới hạn tuần (A1, BR-06) |
| AT-08 | Đã nhập một phần nội dung | Bấm quay lại | Hiện MSG-29-06; “Ở lại” giữ nội dung, “Bỏ” thì rời màn (AC-03) |
| AT-09 | Máy mất mạng | Bấm “Gửi đề xuất” | Hiện banner MSG-47-01, nội dung đã nhập còn nguyên (E2) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Đề xuất: tên, mô tả, thành phố, địa điểm hoặc tự do, độ khó gợi ý, cờ hiện tên, người gửi, thời điểm, trạng thái. |

## 11. Yêu cầu phi chức năng riêng


## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| proposal_submit | Gửi đề xuất | Tự do hay một điểm |

## 13. Màn hình liên quan

- APP-31 – Đề xuất của tôi (file `APP-31.md`)
- APP-40 – Hồ sơ cá nhân (file `APP-40.md`)
- APP-30 – Chọn địa điểm (file `APP-30.md`)
- ADM-06 – Hàng chờ đề xuất (file `ADM-06.md`)
- ADM-07 – Duyệt đề xuất (file `ADM-07.md`)

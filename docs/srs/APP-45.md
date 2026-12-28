# APP-45 – Tem theo thành phố

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Hộ chiếu, tem và poster
- **Màn hình làm gì:** Xem toàn bộ tem cá nhân của một thành phố qua mọi mùa.
- **Thành phần chính:** Lưới tem gom theo mùa, tổng số tem, số mùa đã chơi.
- **Ghi chú từ danh sách màn hình:** Mở từ APP-26. Xem theo tuần của một mùa thì dùng APP-22.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-077, GT-078) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-45 |
| Tên màn hình | Tem theo thành phố |
| Phân hệ | Hộ chiếu, tem và poster |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-26 Bộ sưu tập của tôi |
| Màn hình tiếp theo | APP-23 Chi tiết tem |
| Màn hình liên quan | APP-22 Hộ chiếu của tôi |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-45 hiện toàn bộ tem cá nhân của người dùng trong một thành phố qua mọi mùa, mở từ Bộ sưu tập (APP-26). APP-22 là cùng cuốn hộ chiếu cá nhân nhưng xem theo các tuần của một mùa; APP-45 là dạng lưới gọn để xem hết tem đã có. Cả hai đi theo tài khoản nên vẫn còn nguyên khi người dùng đổi nhóm hoặc nhóm giải tán.

**Điều kiện trước**

- Người dùng có ít nhất 1 tem ở thành phố đó.

**Sự kiện kích hoạt**

- Bấm một thành phố trong APP-26.

**Kết quả sau khi hoàn thành**

- Người dùng xem được tem của mình theo từng mùa.

## 3. Luồng xử lý

### Luồng chính

1. Thanh tiêu đề “Tem ở {thành phố}”; bên dưới là tổng số tem và số mùa đã tham gia (số mùa đã có tem ở thành phố này).
2. Bộ lọc mùa ở đầu màn hình, mặc định là mùa hiện tại.
3. Lưới tem theo tuần của mùa đang chọn: mỗi tuần 3 ô thường và 1 ô bí mật.
4. Bấm một con tem: mở APP-23.

### Luồng thay thế – A1. Đổi mùa

1. Chọn mùa khác trong bộ lọc: lưới tem vẽ lại theo mùa đó.

### Luồng thay thế – A2. Tem nhận ở nhóm cũ

1. Tem nhận khi còn ở nhóm cũ vẫn hiện bình thường, có ghi tên nhóm lúc nhận ở APP-23.

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); lưới tem phía dưới để rỗng (QĐ-15).

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47 ở đầu màn hình; danh sách phía dưới để rỗng (QĐ-16).

### Luồng ngoại lệ – E3. Mùa đang chọn chưa có tem

1. Hiện khối trống: “Mùa này bạn chưa có tem nào ở {thành phố}.” kèm nút “Xem nhiệm vụ tuần này”.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Tem cá nhân thuộc về tài khoản, không thuộc về nhóm. Rời nhóm hay nhóm giải tán thì tem vẫn còn. |
| BR-02 | Một mùa có 4–52 tuần (QĐ-74), mỗi tuần 3 ô thường và 1 ô bí mật. Lưới chỉ hiện các tuần đã bắt đầu, tuần mới nhất ở trên. |
| BR-03 | Ô chưa có tem hiện trạng thái trống. Ô bí mật theo đúng BR-04 của APP-22: cột tem hiếm riêng bên phải mỗi tuần; tài khoản chưa có Premium (và nhóm không có ai mở nhiệm vụ bí mật tuần đó) thấy ổ khóa kèm nhãn “Premium” thay cho ô nét đứt; tuần không có nhiệm vụ bí mật thì ghi “Không có nhiệm vụ bí mật”. |
| BR-04 | Phạm vi MVP (QĐ-65): không hiện ô bí mật / tem hiếm (theo BR-10 của APP-22). |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-45.jpg" width="250" alt="APP-45 – Tem ở Hà Nội qua các mùa">

_Tem ở Hà Nội qua các mùa_

### 5.1 Trạng thái: Mặc định (`stamps-city`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Tem ở Hà Nội</div></div><div style="position:absolute;left:24px;right:24px;top:112px"><div style="font-size:22px;font-weight:900;color:#1E2A4A">Hà Nội</div><div style="font-size:13.5px;font-weight:750;color:#6A7390">12 tem · 2 mùa đã tham gia</div></div><div style="position:absolute;left:24px;top:176px;width:327px;display:flex;gap:8px"><div style="height:36px;padding:0 14px;border-radius:12px;display:grid;place-items:center;font-size:13.5px;font-weight:850;white-space:nowrap;background:#1E2A4A;color:#fff">Mùa 3 · 2026</div><div style="height:36px;padding:0 14px;border-radius:12px;display:grid;place-items:center;font-size:13.5px;font-weight:850;white-space:nowrap;background:#fff;color:#1E2A4A;box-shadow:inset 0 0 0 1.5px #F0E4D2">Mùa 2</div><div style="height:36px;padding:0 14px;border-radius:12px;display:grid;place-items:center;font-size:13.5px;font-weight:850;white-space:nowrap;background:#fff;color:#1E2A4A;box-shadow:inset 0 0 0 1.5px #F0E4D2">Mùa 1</div></div><div style="position:absolute;left:24px;top:232px;width:327px"><div style="font-size:13px;font-weight:900;color:#6A7390;margin-bottom:6px">Tuần 12</div><div style="display:flex;gap:9px"><div style="width:66px;height:80px;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="58" height="58" viewBox="-29 -29 58 58"><g transform="translate(0 0) rotate(-7)"><circle r="24" fill="none" stroke="#FF5A47" stroke-width="3"/><circle r="18" fill="none" stroke="#FF5A47" stroke-width="1.4" stroke-dasharray="2 3"/><text y="5" text-anchor="middle" font-family="Nunito,sans-serif" font-size="13" font-weight="900" fill="#FF5A47">T12</text></g></svg></div><div style="width:66px;height:80px;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="58" height="58" viewBox="-29 -29 58 58"><g transform="translate(0 0) rotate(-7)"><circle r="24" fill="none" stroke="#2ED3A0" stroke-width="3"/><circle r="18" fill="none" stroke="#2ED3A0" stroke-width="1.4" stroke-dasharray="2 3"/><text y="5" text-anchor="middle" font-family="Nunito,sans-serif" font-size="13" font-weight="900" fill="#2ED3A0">CHỢ</text></g></svg></div><div style="width:66px;height:80px;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="58" height="58" viewBox="-29 -29 58 58"><g transform="translate(0 0) rotate(-7)"><circle r="24" fill="none" stroke="#4CB8FF" stroke-width="3"/><circle r="18" fill="none" stroke="#4CB8FF" stroke-width="1.4" stroke-dasharray="2 3"/><text y="5" text-anchor="middle" font-family="Nunito,sans-serif" font-size="13" font-weight="900" fill="#4CB8FF">CẦU</text></g></svg></div><div style="width:66px;height:80px;border-radius:14px;box-shadow:inset 0 0 0 2px #E3D8C6;display:grid;place-items:center"><span style="font-size:11px;font-weight:800;color:#B7AE9F;text-align:center;line-height:1.2">Chưa<br>có</span></div></div></div><div style="position:absolute;left:24px;top:352px;width:327px"><div style="font-size:13px;font-weight:900;color:#6A7390;margin-bottom:6px">Tuần 11</div><div style="display:flex;gap:9px"><div style="width:66px;height:80px;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="58" height="58" viewBox="-29 -29 58 58"><g transform="translate(0 0) rotate(-7)"><circle r="24" fill="none" stroke="#2ED3A0" stroke-width="3"/><circle r="18" fill="none" stroke="#2ED3A0" stroke-width="1.4" stroke-dasharray="2 3"/><text y="5" text-anchor="middle" font-family="Nunito,sans-serif" font-size="13" font-weight="900" fill="#2ED3A0">T11</text></g></svg></div><div style="width:66px;height:80px;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="58" height="58" viewBox="-29 -29 58 58"><g transform="translate(0 0) rotate(-7)"><circle r="24" fill="none" stroke="#FF5A47" stroke-width="3"/><circle r="18" fill="none" stroke="#FF5A47" stroke-width="1.4" stroke-dasharray="2 3"/><text y="5" text-anchor="middle" font-family="Nunito,sans-serif" font-size="13" font-weight="900" fill="#FF5A47">PHỐ</text></g></svg></div><div style="width:66px;height:80px;border-radius:14px;box-shadow:inset 0 0 0 2px #E3D8C6;display:grid;place-items:center"><span style="font-size:11px;font-weight:800;color:#B7AE9F;text-align:center;line-height:1.2">Chưa<br>có</span></div><div style="width:66px;height:80px;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="58" height="58" viewBox="-29 -29 58 58"><g transform="translate(0 0) rotate(-7)"><circle r="24" fill="none" stroke="#FFC83A" stroke-width="3"/><circle r="18" fill="none" stroke="#FFC83A" stroke-width="1.4" stroke-dasharray="2 3"/><text y="5" text-anchor="middle" font-family="Nunito,sans-serif" font-size="13" font-weight="900" fill="#FFC83A">BÍ</text></g></svg></div></div></div><div style="position:absolute;left:24px;top:472px;width:327px"><div style="font-size:13px;font-weight:900;color:#6A7390;margin-bottom:6px">Tuần 10</div><div style="display:flex;gap:9px"><div style="width:66px;height:80px;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="58" height="58" viewBox="-29 -29 58 58"><g transform="translate(0 0) rotate(-7)"><circle r="24" fill="none" stroke="#4CB8FF" stroke-width="3"/><circle r="18" fill="none" stroke="#4CB8FF" stroke-width="1.4" stroke-dasharray="2 3"/><text y="5" text-anchor="middle" font-family="Nunito,sans-serif" font-size="13" font-weight="900" fill="#4CB8FF">T10</text></g></svg></div><div style="width:66px;height:80px;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="58" height="58" viewBox="-29 -29 58 58"><g transform="translate(0 0) rotate(-7)"><circle r="24" fill="none" stroke="#FF5A47" stroke-width="3"/><circle r="18" fill="none" stroke="#FF5A47" stroke-width="1.4" stroke-dasharray="2 3"/><text y="5" text-anchor="middle" font-family="Nunito,sans-serif" font-size="13" font-weight="900" fill="#FF5A47">HỒ</text></g></svg></div><div style="width:66px;height:80px;border-radius:14px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="58" height="58" viewBox="-29 -29 58 58"><g transform="translate(0 0) rotate(-7)"><circle r="24" fill="none" stroke="#2ED3A0" stroke-width="3"/><circle r="18" fill="none" stroke="#2ED3A0" stroke-width="1.4" stroke-dasharray="2 3"/><text y="5" text-anchor="middle" font-family="Nunito,sans-serif" font-size="13" font-weight="900" fill="#2ED3A0">ĐÌNH</text></g></svg></div><div style="width:66px;height:80px;border-radius:14px;box-shadow:inset 0 0 0 2px #E3D8C6;display:grid;place-items:center"><span style="font-size:11px;font-weight:800;color:#B7AE9F;text-align:center;line-height:1.2">Chưa<br>có</span></div></div></div><div style="position:absolute;left:24px;top:600px;width:327px;border-radius:16px;background:#FFF1CC;padding:12px 14px;font-size:13.5px;font-weight:750;color:#1E2A4A;line-height:1.45">Ô có tem bấm được để xem chi tiết. Ô mờ là nhiệm vụ nhóm bạn chưa làm trong tuần đó.</div><div class="hi"></div><span class="pin" style="left:344px;top:130px">1</span><span class="pin" style="left:344px;top:197px">2</span><span class="pin" style="left:344px;top:246px">3</span></div>
```

## 6. Mô tả thành phần

> APP-45 không có ô nhập chữ; chỉ có bộ lọc mùa.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Đầu trang | Text | Có | Không | “Tem ở {thành phố}”; “x tem · y mùa đã tham gia” |  |
| 2 | Bộ lọc mùa | Danh sách chọn 1 | Có | Có | Mùa hiện tại | Gồm các mùa đã có tem và mùa đang diễn ra. |
| 3 | Lưới tem theo tuần | Lưới | Có | Không |  | Bấm được từng ô có tem. Hình tem theo độ khó như STT 5 của APP-22; ở dưới ghi độ khó thay cho ngày. Câu hướng dẫn đặt trên lưới. |
| 4 | Khối trống | Khối | Khi mùa chưa có tem | Không |  | Theo E3. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Chọn mùa | Luôn | Vẽ lại lưới tem (A1). |
| AC-02 | Bấm một con tem | Ô đã có tem | Mở APP-23. |
| AC-03 | Bấm Back | Luôn | Về APP-26. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-45-01 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |
| MSG-45-02 | (đã bỏ) |  |  | Màn hình không còn khối báo lỗi riêng. Máy chủ lỗi thì hiện banner MSG-47-08, lỗi mạng thì MSG-47-01; danh sách phía dưới để rỗng (QĐ-16). |  |

## 8b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 21/12/2026, BA đã duyệt ngày 21/12/2026.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Có 8 tem ở Hà Nội qua 2 mùa | Bấm Hà Nội ở APP-26 | Tiêu đề “Tem ở Hà Nội”, thấy tổng 8 tem và số mùa 2; bộ lọc mùa mặc định là mùa hiện tại (luồng chính, STT 1, 2, ba-notes 19/12/2026) |
| AT-02 | Mùa đang chọn có tem ở một số tuần | Xem lưới | Lưới theo tuần, mới nhất ở trên, chỉ gồm các tuần đã bắt đầu, không hiện tuần chưa tới; ô chưa có tem hiện trạng thái trống (luồng chính 3, BR-03, ba-notes 19/12/2026) |
| AT-03 | Ở MVP | Xem lưới | Mỗi tuần 3 ô thường, không có ô bí mật, tem hiếm, ổ khóa “Premium” (BR-04, QĐ-65) |
| AT-04 | Ô tem theo độ khó | Xem ô có tem | Dùng hình theo độ khó giống APP-22 (ba-notes 19/12/2026) |
| AT-05 | Bộ lọc mùa đang mở | Xem danh sách mùa | Chỉ có các mùa đã có tem ở thành phố này và mùa đang diễn ra (ba-notes 19/12/2026) |
| AT-06 | Đang xem mùa hiện tại | Chọn mùa khác | Lưới vẽ lại theo mùa đó (A1, AC-01) |
| AT-07 | Ô đã có tem | Bấm ô | Mở APP-23 của tem đó (AC-02) |
| AT-08 | Ô chưa có tem | Bấm ô | Không mở gì |
| AT-09 | Người dùng đã rời nhóm hoặc nhóm đã giải tán | Mở APP-45 | Tem vẫn còn đủ, tem nhận ở nhóm cũ vẫn hiện bình thường (BR-01, A2) |
| AT-10 | Mùa đang chọn chưa có tem | Mở APP-45 | Khối trống “Mùa này bạn chưa có tem nào ở {thành phố}.” kèm nút “Xem nhiệm vụ tuần này” mở APP-07 (E3, STT 4) |
| AT-11 | Mùa có 4 tuần, mùa có 52 tuần | Xem lưới | Lưới có đúng số tuần đã bắt đầu của mùa, không cố định 12 tuần (BR-02, QĐ-74) |
| AT-12 | Đang ở APP-45 | Bấm Back | Về APP-26 (AC-03) |
| AT-13 | Mất mạng | Mở APP-45 | Banner MSG-47-01, lưới phía dưới để rỗng (E1) |
| AT-14 | Máy chủ lỗi | Mở APP-45 | Banner MSG-47-08, phía dưới để rỗng (E2) |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Tem cá nhân theo thành phố và mùa, tên nhóm lúc nhận, mã nhiệm vụ. |

## 10. Yêu cầu phi chức năng riêng

- Lưới 48 ô của một mùa vẽ xong trong 500 ms.

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| stamp_city_view | Mở APP-45 | Thành phố, mùa đang chọn |

## 12. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Có cho tải toàn bộ bộ sưu tập thành một ảnh để chia sẻ không?

## 13. Màn hình liên quan

- APP-26 – Bộ sưu tập của tôi (file `APP-26.md`)
- APP-23 – Chi tiết tem (file `APP-23.md`)
- APP-22 – Hộ chiếu của tôi (file `APP-22.md`)

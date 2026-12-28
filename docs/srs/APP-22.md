# APP-22 – Hộ chiếu của tôi

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Hộ chiếu, tem và poster
- **Màn hình làm gì:** Xem các tem cá nhân đã sưu tầm ở từng thành phố.
- **Thành phần chính:** Ô thả xuống chọn thành phố và mùa, lưới (số tuần của mùa) × 4 cột (3 ô thường + 1 cột tem hiếm), tổng số tem, tem hiếm, nút Poster mùa của tôi.
- **Ghi chú từ danh sách màn hình:** Hộ chiếu gắn với tài khoản, mỗi thành phố một cuốn, gom tem qua mọi nhóm; tối đa 48 ô mỗi mùa. Ô bí mật của người chưa Premium hiện ổ khóa “Premium”; tuần không có nhiệm vụ bí mật ghi “Không có nhiệm vụ bí mật”.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-043, GT-044, GT-077, GT-078) · cập nhật 30/11/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, V-01.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): V-01.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-22 |
| Tên màn hình | Hộ chiếu của tôi (tab “Hộ chiếu”) |
| Phân hệ | Hộ chiếu, tem và poster |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập (có hoặc chưa có nhóm) |
| Màn hình trước | Tab “Hộ chiếu”, APP-15 (lối tắt, mở sẵn thành phố của nhóm), APP-20 (Xem hộ chiếu), APP-39 (thông báo) |
| Màn hình tiếp theo | APP-23 Chi tiết tem, APP-09 (ô tuần này chưa làm), APP-07 (khi hộ chiếu trống), APP-25 Poster cuối mùa (nút “Poster mùa của tôi”), APP-34 (ô khóa Premium) |
| Màn hình liên quan | APP-26 Bộ sưu tập, APP-45 Tem theo thành phố, ADM-19 Mùa chơi, ADM-20 Mẫu tem |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-22 là hộ chiếu cá nhân của người dùng, gắn với tài khoản (User ID) và tách theo từng thành phố. Mỗi cuốn gom toàn bộ tem người dùng đạt được ở thành phố đó qua mọi nhóm đã tham gia, kể cả nhóm đã rời hoặc đã giải tán.

Tem xếp theo các tuần của mùa (4–52 tuần, QĐ-74); mỗi tuần có 3 ô (Dễ, Vừa, Khó) và 1 ô bí mật, nên nhìn là biết tuần nào mình đi đủ, tuần nào bỏ lỡ.

**Điều kiện trước**

- Người dùng đã đăng nhập.

**Sự kiện kích hoạt**

- Bấm tab “Hộ chiếu”.
- Bấm “Hộ chiếu” ở APP-15 hoặc “Xem hộ chiếu” ở APP-20.
- Bấm thông báo “Lượt hoàn thành bị hủy” (APP-39).

**Kết quả sau khi hoàn thành**

- Người dùng thấy tem cá nhân theo thành phố và mùa đang chọn.

## 3. Luồng xử lý

### Luồng chính

1. App mở hộ chiếu của thành phố đang xem ở APP-07 (mở từ APP-15, APP-20 thì là thành phố của nhóm đó), mùa mặc định là mùa đang diễn ra.
2. Phần đầu (bìa) hiện tên người dùng, hai ô thả xuống cạnh nhau: thành phố và mùa (giống APP-27) và 3 ô số: số tem, số tem hiếm (phát triển sau, BR-10), tuần hiện tại trên tổng số tuần của mùa.
3. Danh sách các tuần của mùa: tuần này trên cùng, rồi các tuần đã qua (mới nhất trước), cuối cùng là các tuần chưa tới dưới tiêu đề “Sắp tới” (gần nhất trước); mỗi tuần 3 ô tem và 1 ô bí mật, kèm số tem đạt được trong tuần (BR-03, BR-04).
4. Người dùng bấm một con tem: mở APP-23.

### Luồng thay thế – A1. Đổi thành phố

1. Bấm ô thành phố, chọn một thành phố trong danh sách thả xuống: hiện cuốn hộ chiếu của thành phố đó. Danh sách luôn có đủ các thành phố đang hoạt động (ADM-18); thành phố chưa có tem thì hiện trạng thái trống (A3).

### Luồng thay thế – A2. Xem mùa cũ

1. Bấm bộ lọc mùa: danh sách các mùa người dùng đã có tem ở thành phố đang chọn. Mùa đã kết thúc hiện đủ các tuần, ô trống của tuần đã qua ghi “Chưa hoàn thành”.

### Luồng thay thế – A3. Hộ chiếu trống

1. Thành phố đang chọn chưa có tem nào trong mùa: hiện ô trống, lời nhắc và nút “Xem nhiệm vụ tuần này” mở APP-07.

### Luồng thay thế – A4. Không có nhóm

1. Người dùng chưa có nhóm vẫn mở được hộ chiếu (hộ chiếu là của cá nhân). Nếu chưa có tem nào thì hiện trạng thái trống A3 kèm 2 nút “Tạo nhóm” (APP-12) và “Nhập mã nhóm” (APP-14).

### Luồng thay thế – A5. Tem của nhóm đã rời

1. Tem nhận khi còn ở nhóm cũ vẫn hiện bình thường. Bấm tem mở APP-23 thì xem đủ ảnh kép, con tem, ngày giờ, địa điểm như lúc còn ở nhóm; dưới ảnh có chú thích MSG-23-04 cho biết ảnh chụp trước khi rời (A4, BR-01 của APP-23). Người dùng chỉ không mở được Album nhóm cũ (APP-24).

### Luồng ngoại lệ – E1. Lỗi mạng khi tải nội dung

1. Hiện banner MSG-47-01 của APP-47 ở đầu màn hình (không khóa app); lưới tem phía dưới để rỗng, không có nội dung cũ vì app không lưu dữ liệu trên máy (QĐ-15).
2. Bấm “Thử lại”: gọi lại đúng lệnh vừa thất bại.

### Luồng ngoại lệ – E2. Máy chủ lỗi

1. Hiện banner MSG-47-08 của APP-47; lưới tem để rỗng (QĐ-16).

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Hộ chiếu là của cá nhân, gắn với User ID: mỗi người có 1 cuốn cho mỗi thành phố đang hoạt động. Tem người dùng nhận qua bất kỳ nhóm nào ở thành phố đó đều vào cuốn này. |
| BR-02 | Tem giữ vĩnh viễn, không mất khi sang mùa mới, khi rời nhóm, bị xóa khỏi nhóm hay nhóm giải tán. Điểm bảng xếp hạng (của nhóm) mới reset theo mùa. |
| BR-03 | Ô tem theo trạng thái: đã hoàn thành → con tem (màu theo độ khó: xanh bạc hà Dễ, vàng Vừa, đỏ Khó); tuần hiện tại chưa làm → ô trống ghi độ khó, có dấu cộng khi còn làm được; tuần đã qua chưa làm → ô ghi độ khó, bên dưới ghi “Chưa hoàn thành”; tuần chưa tới → ô mờ có ổ khóa và độ khó. |
| BR-04 | Bố cục mỗi tuần (QĐ-57): 4 cột gồm 3 ô nhiệm vụ thường Dễ / Vừa / Khó và 1 cột riêng bên phải cho Tem hiếm từ nhiệm vụ bí mật; tối đa 4 ô mỗi tuần (mùa 12 tuần: 36 ô thường + 12 ô tem hiếm). Tem hiếm là tem thêm, không thay ô thường. Ô bí mật theo trạng thái: đã hoàn thành → tem hiếm hình ngôi sao; tài khoản đã có Premium (hoặc nhóm đã có người mở nhiệm vụ bí mật tuần đó) nhưng chưa làm → ô ngôi sao nét đứt; tài khoản chưa có Premium và nhóm không có ai mở nhiệm vụ bí mật tuần đó → biểu tượng ổ khóa kèm nhãn “Premium”, không dùng ô nét đứt để không gây hiểu nhầm là đã bỏ lỡ (GT-077); tuần không có nhiệm vụ bí mật → ghi “Không có nhiệm vụ bí mật” trên nền nhạt. |
| BR-05 | Tuần hiện tại có viền nổi bật và nhãn “(tuần này)”. |
| BR-06 | Mỗi con tem ứng với 1 lần người dùng cùng nhóm hoàn thành 1 nhiệm vụ. Mỗi người có tối đa 1 tem cho mỗi mã nhiệm vụ (BR-10 của APP-19, QĐ-52): đổi sang nhóm khác cùng thành phố rồi làm lại nhiệm vụ đó thì không nhận tem thứ 2. |
| BR-07 | Bộ lọc mùa: 1 mùa = 4–52 tuần, ngày bắt đầu và số tuần đặt ở ADM-19 (QĐ-74). Lưới luôn hiện đủ các tuần của mùa đang chọn. |
| BR-08 | Lượt hoàn thành bị admin hủy thì tem tương ứng bị gỡ khỏi hộ chiếu của mọi thành viên lúc đó, người dùng nhận thông báo hệ thống (APP-39). |
| BR-09 | Lối vào “Poster mùa của tôi” (GT-043): nút ở đầu cuốn hộ chiếu khi mùa đang chọn đã mở poster (ADM-19) và người dùng đủ điều kiện ở BR-01 của APP-25; bấm mở APP-25 với thành phố và mùa đang xem. Người chưa có nhóm hoặc đã rời nhóm vẫn vào được. Điều kiện hiển thị chỉ là đủ số tem tối thiểu của APP-25 (BR-01), không cần mùa đã chốt, vì poster mở ngay khi đủ tem kể cả mùa đang diễn ra (APP-25 BR-02) (chốt 21/12/2026). |
| BR-10 | Phạm vi MVP (QĐ-65): hộ chiếu chỉ hiện 3 ô thường mỗi tuần (3 × số tuần của mùa); cột tem hiếm và ô khóa “Premium” (BR-04) phát triển sau cùng Premium. MVP cũng bỏ ô số “Tem hiếm”. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-22.jpg" width="250" alt="APP-22 – Hộ chiếu mùa đang chạy">

_Hộ chiếu mùa đang chạy_ (ảnh chụp trước 28/12/2026: thành phố và mùa nay là hai ô thả xuống cạnh nhau)

### 5.1 Trạng thái: Mùa đang diễn ra (tuần 4 không có nhiệm vụ bí mật) (`pass`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:0;height:236px;background:#1E2A4A"></div><div class="sb" style="color:#fff"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#fff"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#fff"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#fff"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#fff"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#fff"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#fff"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#fff" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;right:24px;top:58px;color:#fff;display:flex;justify-content:space-between;align-items:flex-start"><div><div style="font-size:12px;font-weight:900;letter-spacing:2px;opacity:.7">HỘ CHIẾU CỦA TÔI</div><div style="font-size:25px;font-weight:900;margin-top:2px">Minh Anh</div></div><span style="height:34px;padding:0 10px;border-radius:12px;background:rgba(255,255,255,.12);font-size:13px;font-weight:900;display:flex;gap:4px;align-items:center">Mùa 1<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="position:absolute;left:24px;top:132px;display:flex;gap:8px"><span style="height:34px;padding:0 14px;border-radius:17px;font-size:14px;font-weight:900;display:inline-flex;align-items:center;background:#1E2A4A;color:#fff">Hà Nội</span><span style="height:34px;padding:0 14px;border-radius:17px;font-size:14px;font-weight:900;display:inline-flex;align-items:center;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 1.5px #F0E4D2">TP.HCM</span><span style="height:34px;padding:0 14px;border-radius:17px;font-size:14px;font-weight:900;display:inline-flex;align-items:center;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 1.5px #F0E4D2">Đà Nẵng</span></div><div style="position:absolute;left:24px;top:180px;width:327px;display:flex;gap:8px"><div style="flex:1;border-radius:14px;background:rgba(255,255,255,.1);padding:8px 12px;color:#fff"><div style="font-size:11.5px;font-weight:800;opacity:.7">Tem</div><div style="font-size:19px;font-weight:900">11</div></div><div style="flex:1;border-radius:14px;background:rgba(255,255,255,.1);padding:8px 12px;color:#fff"><div style="font-size:11.5px;font-weight:800;opacity:.7">Tem hiếm</div><div style="font-size:19px;font-weight:900">1</div></div><div style="flex:1;border-radius:14px;background:rgba(255,255,255,.1);padding:8px 12px;color:#fff"><div style="font-size:11.5px;font-weight:800;opacity:.7">Tuần</div><div style="font-size:19px;font-weight:900">6/12</div></div></div><div style="position:absolute;left:24px;right:24px;top:248px;display:flex;justify-content:space-between;align-items:center;font-size:12px;font-weight:800;color:#6A7390"><span>Dễ, Vừa, Khó · 12 tuần / mùa</span><span>Bí mật</span></div><div style="position:absolute;left:24px;top:270px;width:327px"><div style="background:#FFFFFF;border-radius:18px;box-shadow:inset 0 0 0 2px #FF5A47;padding:10px 12px;margin-bottom:8px"><div style="display:flex;justify-content:space-between;margin-bottom:4px"><span style="font-size:13px;font-weight:900;color:#1E2A4A">Tuần 6 <span style="color:#E0402F">(tuần này)</span></span><span style="font-size:12px;font-weight:800;color:#6A7390">1/3</span></div><div style="display:flex;justify-content:space-between;align-items:center"><svg width="62" height="62" viewBox="-34 -34 68 68"><g transform="rotate(-8)"><circle r="27" fill="#fff" stroke="#13B381" stroke-width="3"/><circle r="21" fill="none" stroke="#13B381" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#13B381" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><circle cx="1" cy="-9" r="2.6"/><path d="M0 -5l-3 7 4 3 1 6M-3 2l-4 2M1 -3l5 3"/></g></g></svg><div style="width:56px;height:56px;border-radius:50%;box-shadow:inset 0 0 0 2px #E3D4BC;display:grid;place-items:center;font-size:11px;font-weight:900;color:#C9BDA9;"></div><div style="width:56px;height:56px;border-radius:50%;box-shadow:inset 0 0 0 2px #E3D4BC;display:grid;place-items:center;font-size:11px;font-weight:900;color:#C9BDA9;"></div><span style="width:1.5px;height:44px;background:#F0E4D2"></span><div style="width:58px;height:58px;display:grid;place-items:center"><svg width="58" height="58" viewBox="-34 -34 68 68"><path d="M0 -30l8.8 18 19.7 2.6-14.4 13.7 3.6 19.6L0 14.3-17.7 23.9-14.1 4.3-28.5-9.4-8.8-12z" fill="none" stroke="#E3C77A" stroke-width="2" stroke-dasharray="4 4" stroke-linejoin="round"/></svg></div></div></div><div style="background:#FFFFFF;border-radius:18px;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px;margin-bottom:8px"><div style="display:flex;justify-content:space-between;margin-bottom:4px"><span style="font-size:13px;font-weight:900;color:#1E2A4A">Tuần 5</span><span style="font-size:12px;font-weight:800;color:#6A7390">3/3</span></div><div style="display:flex;justify-content:space-between;align-items:center"><svg width="62" height="62" viewBox="-34 -34 68 68"><g transform="rotate(-8)"><circle r="27" fill="#fff" stroke="#13B381" stroke-width="3"/><circle r="21" fill="none" stroke="#13B381" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#13B381" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-10 0h20a10 9 0 0 1-20 0z"/><path d="M3 -1l7-10"/></g></g></svg><svg width="62" height="62" viewBox="-34 -34 68 68"><g transform="rotate(6)"><circle r="27" fill="#fff" stroke="#E6A000" stroke-width="3"/><circle r="21" fill="none" stroke="#E6A000" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#E6A000" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-8 -3h13v5a6.5 6.5 0 0 1-13 0z"/><path d="M5 -1h2.2a2.8 2.8 0 0 1 0 5.6H5"/><path d="M-4 -8q2-2 0-4M1 -8q2-2 0-4"/></g></g></svg><svg width="62" height="62" viewBox="-34 -34 68 68"><g transform="rotate(-4)"><circle r="27" fill="#fff" stroke="#FF5A47" stroke-width="3"/><circle r="21" fill="none" stroke="#FF5A47" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#FF5A47" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-11 6h22M-11 6q11-16 22 0M-6 6v-5M0 6v-8M6 6v-5"/></g></g></svg><span style="width:1.5px;height:44px;background:#F0E4D2"></span><svg width="62" height="62" viewBox="-34 -34 68 68"><g transform="rotate(8)"><path d="M0 -30l8.8 18 19.7 2.6-14.4 13.7 3.6 19.6L0 14.3-17.7 23.9-14.1 4.3-28.5-9.4-8.8-12z" fill="#FFC83A" stroke="#1E2A4A" stroke-width="2" stroke-linejoin="round"/><path d="M0 -8l2.4 4.9 5.4.8-3.9 3.8.9 5.4L0 4.4-4.8 6.9l.9-5.4-3.9-3.8 5.4-.8z" fill="#1E2A4A"/></g></svg></div></div><div style="background:#FFFFFF;border-radius:18px;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px;margin-bottom:8px"><div style="display:flex;justify-content:space-between;margin-bottom:4px"><span style="font-size:13px;font-weight:900;color:#1E2A4A">Tuần 4</span><span style="font-size:12px;font-weight:800;color:#6A7390">2/3</span></div><div style="display:flex;justify-content:space-between;align-items:center"><svg width="62" height="62" viewBox="-34 -34 68 68"><g transform="rotate(-8)"><circle r="27" fill="#fff" stroke="#13B381" stroke-width="3"/><circle r="21" fill="none" stroke="#13B381" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#13B381" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M0 -12l7 9h-3.5l5.5 7h-18l5.5-7H-7z"/><path d="M0 4v7"/></g></g></svg><div style="width:56px;height:56px;border-radius:50%;box-shadow:inset 0 0 0 2px #E3D4BC;display:grid;place-items:center;font-size:11px;font-weight:900;color:#C9BDA9;background:#F4EADB">Lỡ</div><svg width="62" height="62" viewBox="-34 -34 68 68"><g transform="rotate(-4)"><circle r="27" fill="#fff" stroke="#FF5A47" stroke-width="3"/><circle r="21" fill="none" stroke="#FF5A47" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#FF5A47" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><circle r="5"/><path d="M0 -11v2.5M0 8.5v2.5M-11 0h2.5M8.5 0h2.5M-7.8 -7.8l1.8 1.8M6 6l1.8 1.8M-7.8 7.8l1.8-1.8M6 -6l1.8-1.8"/></g></g></svg><span style="width:1.5px;height:44px;background:#F0E4D2"></span><div style="width:58px;height:58px;border-radius:14px;background:#F1EADF;display:grid;place-items:center;text-align:center;font-size:8.5px;font-weight:850;color:#9A8F7E;line-height:1.15;padding:3px;box-sizing:border-box">Không có nhiệm vụ bí mật</div></div></div><div style="background:#FFFFFF;border-radius:18px;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px;margin-bottom:8px"><div style="display:flex;justify-content:space-between;margin-bottom:4px"><span style="font-size:13px;font-weight:900;color:#1E2A4A">Tuần 3</span><span style="font-size:12px;font-weight:800;color:#6A7390">2/3</span></div><div style="display:flex;justify-content:space-between;align-items:center"><svg width="62" height="62" viewBox="-34 -34 68 68"><g transform="rotate(-8)"><circle r="27" fill="#fff" stroke="#13B381" stroke-width="3"/><circle r="21" fill="none" stroke="#13B381" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#13B381" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-9 9V-5l7-4v18M-2 9V-1h11v10M-6 -2v1M-6 3v1M3 3v1"/></g></g></svg><svg width="62" height="62" viewBox="-34 -34 68 68"><g transform="rotate(6)"><circle r="27" fill="#fff" stroke="#E6A000" stroke-width="3"/><circle r="21" fill="none" stroke="#E6A000" stroke-width="1.3" stroke-dasharray="2 3"/><g fill="none" stroke="#E6A000" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M-8 -3h13v5a6.5 6.5 0 0 1-13 0z"/><path d="M5 -1h2.2a2.8 2.8 0 0 1 0 5.6H5"/><path d="M-4 -8q2-2 0-4M1 -8q2-2 0-4"/></g></g></svg><div style="width:56px;height:56px;border-radius:50%;box-shadow:inset 0 0 0 2px #E3D4BC;display:grid;place-items:center;font-size:11px;font-weight:900;color:#C9BDA9;background:#F4EADB">Lỡ</div><span style="width:1.5px;height:44px;background:#F0E4D2"></span><div style="width:58px;height:58px;display:grid;place-items:center"><svg width="58" height="58" viewBox="-34 -34 68 68"><path d="M0 -30l8.8 18 19.7 2.6-14.4 13.7 3.6 19.6L0 14.3-17.7 23.9-14.1 4.3-28.5-9.4-8.8-12z" fill="none" stroke="#E3C77A" stroke-width="2" stroke-dasharray="4 4" stroke-linejoin="round"/></svg></div></div></div></div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><span class="pin" style="left:8px;top:136px">1</span><span class="pin" style="left:300px;top:54px">2</span><span class="pin" style="left:8px;top:186px">3</span><span class="pin" style="left:8px;top:280px">4</span><span class="pin" style="left:300px;top:300px">5</span><span class="pin" style="left:344px;top:560px">6</span><span class="pin" style="left:8px;top:742px">7</span></div>
```

### 5.2 Trạng thái: Thành phố chưa có tem (`pass-empty`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:0;height:250px;background:#1E2A4A"></div><div class="sb" style="color:#fff"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#fff"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#fff"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#fff"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#fff"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#fff"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#fff"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#fff" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:24px;right:24px;top:58px;color:#fff;display:flex;justify-content:space-between;align-items:flex-start"><div><div style="font-size:12px;font-weight:900;letter-spacing:2px;opacity:.7">HỘ CHIẾU CỦA TÔI</div><div style="font-size:25px;font-weight:900;margin-top:2px">Minh Anh</div></div><span style="height:34px;padding:0 10px;border-radius:12px;background:rgba(255,255,255,.12);font-size:13px;font-weight:900;display:flex;gap:4px;align-items:center">Mùa 1<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.8" stroke-linecap="round"><path d="M6 9l6 6 6-6"/></svg></span></div><div style="position:absolute;left:24px;top:132px;display:flex;gap:8px"><span style="height:34px;padding:0 14px;border-radius:17px;font-size:14px;font-weight:900;display:inline-flex;align-items:center;background:#1E2A4A;color:#fff">Hà Nội</span><span style="height:34px;padding:0 14px;border-radius:17px;font-size:14px;font-weight:900;display:inline-flex;align-items:center;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 1.5px #F0E4D2">TP.HCM</span><span style="height:34px;padding:0 14px;border-radius:17px;font-size:14px;font-weight:900;display:inline-flex;align-items:center;background:#FFFFFF;color:#1E2A4A;box-shadow:inset 0 0 0 1.5px #F0E4D2">Đà Nẵng</span></div><div style="position:absolute;left:24px;top:180px;width:327px;display:flex;gap:8px"><div style="flex:1;border-radius:14px;background:rgba(255,255,255,.1);padding:8px 12px;color:#fff"><div style="font-size:11.5px;font-weight:800;opacity:.7">Tem</div><div style="font-size:19px;font-weight:900">0</div></div><div style="flex:1;border-radius:14px;background:rgba(255,255,255,.1);padding:8px 12px;color:#fff"><div style="font-size:11.5px;font-weight:800;opacity:.7">Tem hiếm</div><div style="font-size:19px;font-weight:900">0</div></div><div style="flex:1;border-radius:14px;background:rgba(255,255,255,.1);padding:8px 12px;color:#fff"><div style="font-size:11.5px;font-weight:800;opacity:.7">Tuần</div><div style="font-size:19px;font-weight:900">1/12</div></div></div><div style="position:absolute;left:24px;right:24px;top:300px;text-align:center"><div style="display:flex;justify-content:center;gap:10px"><div style="width:64px;height:64px;border-radius:50%;box-shadow:inset 0 0 0 2px #E3D4BC;display:grid;place-items:center;font-size:11px;font-weight:900;color:#C9BDA9;"></div><div style="width:64px;height:64px;border-radius:50%;box-shadow:inset 0 0 0 2px #E3D4BC;display:grid;place-items:center;font-size:11px;font-weight:900;color:#C9BDA9;"></div><div style="width:64px;height:64px;border-radius:50%;box-shadow:inset 0 0 0 2px #E3D4BC;display:grid;place-items:center;font-size:11px;font-weight:900;color:#C9BDA9;"></div></div><div style="font-size:20px;font-weight:900;color:#1E2A4A;margin-top:18px">Hộ chiếu Hà Nội đang trống</div><div style="font-size:15px;font-weight:650;color:#6A7390;line-height:1.5;margin-top:6px">Hoàn thành nhiệm vụ đầu tiên ở Hà Nội để nhận con tem đầu tiên.</div></div><div class="btn-p" style="position:absolute;left:24px;top:520px;width:327px">Xem nhiệm vụ tuần này</div><div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;display:flex;padding:8px 6px 0;box-sizing:border-box"><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Tuần này</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M2.5 20c.8-3.4 3.4-5.2 6.5-5.2s5.7 1.8 6.5 5.2" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><path d="M16 5a3 3 0 0 1 0 6M17.5 14.6c2.2.5 3.6 2.3 4 5.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Nhóm</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#E0402F"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M6 3.5h10.5A2.5 2.5 0 0 1 19 6v14.5H8.5A2.5 2.5 0 0 1 6 18z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12.5" cy="11" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg><span style="font-size:11px;font-weight:900">Hộ chiếu</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><path d="M4 20v-7h4.5v7zM9.75 20V5h4.5v15zM15.5 20v-10H20v10z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg><span style="font-size:11px;font-weight:900">Xếp hạng</span></div><div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;color:#9AA0B4"><svg width="25" height="25" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4.5 20.5c1.2-3.8 4-5.6 7.5-5.6s6.3 1.8 7.5 5.6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg><span style="font-size:11px;font-weight:900">Tôi</span></div></div><div class="hi"></div><span class="pin" style="left:8px;top:310px">8</span></div>
```

## 6. Mô tả thành phần

> APP-22 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Chọn thành phố | Ô thả xuống | Có | Có | Thành phố đang xem ở APP-07 | Các thành phố đang hoạt động, giống APP-27. Theo A1. |
| 2 | Bộ lọc mùa | Nút chọn | Có | Có | Mùa đang diễn ra | Theo A2, BR-07. |
| 3 | 3 ô số | Ô thông tin | Có | Không | Tem, Tuần x/{số tuần của mùa} | MVP có 2 ô, ô “Tem hiếm” phát triển sau (BR-10). Tuần x là tuần hiện tại; mùa đã xong thì ghi đủ số tuần. |
| 4 | Hàng tuần | Thẻ | Có | Không | 3 ô tem + 1 cột tem hiếm bên phải, “x/3” | Theo BR-03 tới BR-05. Mỗi tuần của mùa 1 hàng (BR-07). |
| 5 | Con tem | Ảnh có thể bấm | Khi đã hoàn thành | Không | Con dấu mực hai viền, mỗi độ khó một hình và màu: Dễ dấu tròn có ghim, Vừa dấu chữ nhật có máy ảnh, Khó dấu 8 cạnh có ngôi sao; tên thành phố ở trên, ngày hoàn thành ở dưới, cỡ chữ 3 loại tem bằng nhau. Nhiệm vụ có chọn hình tem (ADM-04 BR-09) thì hình đó thay ghim / máy ảnh / ngôi sao. Dưới con dấu có tên nhiệm vụ, tối đa 3 dòng, dài hơn thì “…” | Bấm con dấu hoặc tên nhiệm vụ mở APP-23. Ô chưa có tem là viền nét đứt cùng hình; ô tuần này còn làm được có dấu cộng (AC-04). |
| 6 | Ô bí mật | Ô | Có | Không | Tem hiếm / ngôi sao nét đứt / ổ khóa “Premium” / “Không có nhiệm vụ bí mật” | Theo BR-04. |
| 9 | Nút “Poster mùa của tôi” | Nút phụ | Khi mùa đã mở poster và đủ điều kiện | Không | “Poster mùa của tôi” | Mở APP-25 (BR-09). |
| 7 | Thanh điều hướng dưới | Thanh tab | Có | Không | Tab “Hộ chiếu” đang chọn |  |
| 8 | Trạng thái trống | Ô trống + text + nút | Khi thành phố chưa có tem | Không | “Hộ chiếu {thành phố} đang trống”; “Hoàn thành nhiệm vụ đầu tiên ở {thành phố} để nhận con tem đầu tiên.”; nút “Xem nhiệm vụ tuần này” |  |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm con tem | Đã có tem | Mở APP-23. |
| AC-02 | Chọn thành phố ở ô thả xuống | Bất kỳ | Đổi cuốn hộ chiếu (A1). |
| AC-03 | Bấm bộ lọc mùa | Bất kỳ | Mở danh sách mùa (A2). |
| AC-04 | Bấm ô trống tuần này | Tuần hiện tại, thành phố đang có nhóm | Mở APP-09 của nhiệm vụ đó. |
| AC-05 | Kéo xuống | Đầu trang | Tải lại. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Kết nối mạng | Gọi được máy chủ khi tải. | Banner MSG-47-01 / MSG-47-08 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-22-01 | (đã bỏ) |  |  | App không lưu dữ liệu trên máy nên không còn chế độ xem ngoại tuyến. Lỗi mạng dùng banner MSG-47-01 của APP-47, nội dung phía dưới để rỗng. |  |

## 9b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Người dùng có tem ở thành phố đang xem, mùa đang diễn ra | Mở tab “Hộ chiếu” | Thấy tên, số tem, tuần hiện tại trên tổng số tuần; các tuần xếp theo luồng chính bước 3, mỗi tuần 3 ô Dễ, Vừa, Khó; không có ô tem hiếm (BR-04, BR-10) |
| AT-02 | Một mùa có tuần đã làm, tuần bỏ lỡ, tuần này và tuần chưa tới | Xem lưới | Ô đã làm có con tem theo độ khó, ô đã qua ghi độ khó và “Chưa hoàn thành”, tuần này có viền và “(tuần này)”, ô tuần chưa tới mờ, có ổ khóa và Dễ / Vừa / Khó (BR-03, BR-05) |
| AT-03 | Người dùng có tem | Bấm một con tem | Mở APP-23 của tem đó (AC-01) |
| AT-04 | Ô của tuần này còn trống, thành phố đang có nhóm | Bấm ô đó | Mở APP-09 của nhiệm vụ tương ứng (AC-04) |
| AT-05 | Người dùng có tem ở mùa cũ | Chọn mùa đó ở bộ lọc | Hiện đủ các tuần của mùa, ô không làm ghi “Chưa hoàn thành” (A2, BR-07) |
| AT-06 | Thành phố đang chọn chưa có tem nào | Chọn thành phố đó | Hiện trạng thái trống và nút “Xem nhiệm vụ tuần này” mở APP-07 (A1, A3) |
| AT-07 | Người dùng chưa có nhóm và chưa có tem | Mở APP-22 | Trạng thái trống có thêm “Tạo nhóm” và “Nhập mã nhóm” (A4) |
| AT-08 | Người dùng đã rời nhóm từng làm nhiệm vụ cùng | Mở APP-22 | Tem nhận trước đó vẫn còn và bấm mở được (BR-02, A5) |
| AT-09 | Người dùng đổi nhóm cùng thành phố rồi làm lại nhiệm vụ đã có tem | Hoàn thành | Không nhận tem thứ 2 cho nhiệm vụ đó (BR-06) |
| AT-10 | Máy mất mạng | Mở APP-22 | Hiện banner MSG-47-01, lưới tem để rỗng; bấm “Thử lại” khi có mạng thì tải được (E1, V-01) |
| AT-11 | Có từ 2 thành phố đang hoạt động | Bấm ô thành phố, chọn thành phố khác | Ô thả xuống hiện đủ thành phố; chọn xong hiện cuốn hộ chiếu của thành phố đó, mùa về mặc định (A1, AC-02) |
| AT-12 | Máy Android, bộ giao diện có bìa nền đậm | Mở APP-22 | Giờ, sóng, pin trên thanh trạng thái màu sáng, đọc được trên bìa |
| AT-13 | Có tem ở thành phố đang xem | Mở hộ chiếu trên máy hẹp và máy thường | Con dấu có tên thành phố và ngày hoàn thành, không bị cắt chữ hay méo hình; ô chưa có tem chỉ có viền nét đứt (STT 5) |
| AT-14 | Mùa có tuần đã qua, tuần này và tuần chưa tới | Mở hộ chiếu | Tuần này trên cùng, rồi tuần đã qua mới nhất trước, tuần chưa tới nằm cuối dưới tiêu đề “Sắp tới” (luồng chính bước 3) |
| AT-15 | Hộ chiếu dài hơn màn hình | Kéo xuống | Giờ, sóng, pin vẫn nằm trên dải nền của bìa, nội dung không đè lên |
| AT-16 | Có tem Dễ, Vừa, Khó ở cùng thành phố | Xem 3 con tem cạnh nhau | Tên thành phố và ngày trên 3 con tem có cỡ chữ bằng nhau (STT 5) |
| AT-17 | Nhiệm vụ có chọn hình tem, có sẵn hoặc admin tải lên | Xem con tem | Hiện hình của nhiệm vụ, tô một màu theo độ khó và bộ giao diện (STT 5) |
| AT-18 | Nhiệm vụ không chọn hình, app chưa có hình đó, hoặc hình tải lỗi | Xem con tem | Dùng hình theo độ khó, không để trống (STT 5) |
| AT-19 | Có tem của nhiệm vụ tên ngắn và nhiệm vụ tên dài | Xem lưới, bấm tên nhiệm vụ | Tên nhiệm vụ nằm dưới con tem, tên dài xuống dòng và không đè ô bên cạnh, các con dấu vẫn thẳng hàng; bấm mở APP-23 (STT 5) |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Tem cá nhân của người dùng theo thành phố, mùa, tuần (gồm tên nhóm lúc nhận); nhiệm vụ từng tuần và tuần nào có nhiệm vụ bí mật; thông tin mùa (ADM-19). |

## 11. Yêu cầu phi chức năng riêng

- Mùa 12 tuần (36 ô nhiệm vụ + 12 ô bí mật) hiển thị mượt khi cuộn; ảnh tem là vector nhẹ.

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| passport_view | Mở APP-22 | Thành phố, mùa, số tem |
| passport_city_switch | Đổi thành phố | Thành phố đích |
| stamp_tap | Bấm tem | Mã tem |

## 13. Màn hình liên quan

- APP-15 – Chi tiết nhóm (file `APP-15.md`)
- APP-20 – Hoàn thành nhiệm vụ (file `APP-20.md`)
- APP-39 – Thông báo (file `APP-39.md`)
- APP-23 – Chi tiết tem (file `APP-23.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-25 – Poster cuối mùa (file `APP-25.md`)
- APP-34 – Giới thiệu Premium (file `APP-34.md`)
- APP-26 – Bộ sưu tập của tôi (file `APP-26.md`)
- APP-45 – Tem theo thành phố (file `APP-45.md`)
- ADM-19 – Mùa chơi (file `ADM-19.md`)
- ADM-20 – Mẫu poster và tem (file `ADM-20.md`)
- APP-27 – Bảng xếp hạng (file `APP-27.md`)

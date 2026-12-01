# APP-52 – Đăng ký – Bước 2: Tạo tên đăng nhập và mật khẩu

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 01/12/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Bắt đầu và tài khoản
- **Màn hình làm gì:** Hoàn tất tạo tài khoản sau khi email đã được xác thực.
- **Thành phần chính:** Email đã xác thực (chỉ đọc), ô Tên đăng nhập, Mật khẩu, Xác nhận mật khẩu (có nút ẩn / hiện), danh sách điều kiện mật khẩu, nút Hoàn tất đăng ký.
- **Ghi chú từ danh sách màn hình:** Tên đăng nhập 4–20 ký tự, viết liền không dấu, chữ thường, số, dấu _, duy nhất; trùng thì gợi ý 2 tên. Mật khẩu 8–20 ký tự, có chữ hoa, chữ thường, số và ký tự đặc biệt (QĐ-70). Tài khoản chỉ được tạo khi bấm Hoàn tất (QĐ-42); phiên đăng ký 30 phút.
- **Phiên bản SRS:** 1.2 · Màn hình mới theo review SRS v1.1 (QĐ-42) · cập nhật 01/12/2026

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09, V-01, V-02, V-03, V-04, V-05, V-06, V-07, V-08.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-06, BR-08, V-03, V-06, V-07, V-08.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-52 |
| Tên màn hình | Đăng ký tài khoản – Bước 2: Tạo tên đăng nhập và mật khẩu |
| Phân hệ | Bắt đầu và tài khoản |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng vừa xác thực email đăng ký ở APP-04 (luồng 1) |
| Màn hình trước | APP-04 Nhập mã OTP (luồng 1, mã đúng) |
| Màn hình tiếp theo | APP-05 Tạo hồ sơ (tạo tài khoản thành công); APP-49 (popup MSG-52-09 phiên đăng ký hết hạn, hoặc bấm quay lại và xác nhận MSG-52-10) |
| Màn hình liên quan | APP-49 Đăng ký – Bước 1, ADM-22 Tham số hệ thống (danh sách tên đăng nhập dành riêng, giới hạn kiểm tra tên) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-52 là bước 2 của đăng ký bằng email (QĐ-42). Email đã được xác thực ở APP-04, người dùng đặt Tên đăng nhập (Username) và Mật khẩu. Bấm “Hoàn tất đăng ký”: máy chủ tạo tài khoản ở trạng thái “Đang hoạt động”, lưu sự đồng ý điều khoản đã tích ở APP-49, trả về phiên đăng nhập và app chuyển sang APP-05 Tạo hồ sơ.

Nếu người dùng thoát giữa chừng thì không có tài khoản nào được tạo; muốn đăng ký lại phải xác thực email lại từ APP-49 khi phiên đăng ký hết hạn.

**Điều kiện trước**

- Người dùng đã nhập đúng mã OTP luồng 1 ở APP-04; máy chủ đã cấp phiên đăng ký còn hiệu lực (BR-12 của APP-04).

**Sự kiện kích hoạt**

- APP-04 chuyển sang APP-52 khi mã OTP luồng 1 đúng.

**Kết quả sau khi hoàn thành**

- Thành công: tài khoản được tạo (tên đăng nhập, email đã xác thực, mật khẩu đã băm, đồng ý điều khoản); phiên đăng nhập được lưu trên máy; phiên đăng ký bị hủy; người dùng ở APP-05, hiện toast MSG-52-08.
- Thất bại hoặc thoát: không có tài khoản nào được tạo.

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị email đã xác thực (chỉ đọc, kèm dấu tích xanh) và 3 ô trống: Tên đăng nhập, Mật khẩu, Xác nhận mật khẩu. Nút “Hoàn tất đăng ký” luôn bấm được.
2. Người dùng nhập tên đăng nhập. App tự đổi chữ hoa thành chữ thường và không nhận ký tự ngoài a–z, 0–9 và dấu _ (BR-02). Khi rời ô (hoặc ngừng gõ 0,5 giây), app kiểm tra định dạng (V-02) và hỏi máy chủ tên đã có người dùng chưa (V-03, BR-06); trùng thì báo MSG-52-03 kèm 2 tên gợi ý, còn trống thì hiện dấu tích xanh trong ô.
3. Người dùng nhập mật khẩu. Danh sách điều kiện dưới ô (“8–20 ký tự”, “Hoa, thường, số”, “Ký tự đặc biệt”) tự đánh dấu khi đạt (BR-04).
4. Người dùng nhập lại mật khẩu ở ô “Xác nhận mật khẩu”.
5. Người dùng bấm “Hoàn tất đăng ký”. App kiểm tra lại V-01 tới V-05 trên máy; có lỗi thì báo dưới từng ô lỗi, cuộn tới ô lỗi đầu tiên.
6. Hợp lệ: app gửi yêu cầu kèm mã phiên đăng ký. Máy chủ kiểm tra phiên còn hiệu lực (V-06), kiểm tra lại tên đăng nhập chưa có người dùng và email vẫn chưa thuộc tài khoản nào (V-03, V-07), tạo tài khoản, lưu đồng ý điều khoản (BR-10 của APP-03), trả về phiên đăng nhập.
7. App lưu phiên trên máy, chuyển sang APP-05 và hiện toast MSG-52-08.

### Luồng thay thế – A1. Chọn tên gợi ý

1. Khi tên đăng nhập bị trùng, MSG-52-03 kèm 2 tên gợi ý còn trống; người dùng bấm vào một tên thì tên đó được điền vào ô và dòng báo lỗi tự ẩn.

### Luồng thay thế – A2. Quay lại

1. Người dùng bấm nút quay lại (hoặc Back trên Android): app hiện popup MSG-52-10.
2. Bấm “Ở lại”: đóng popup. Bấm “Thoát”: hủy phiên đăng ký, về APP-49 với email điền sẵn; muốn đăng ký tiếp phải nhận mã mới.

### Luồng thay thế – A3. Có link đang chờ mở

1. Link do APP-01 lưu được giữ qua APP-49, APP-04, APP-52 và mở sau khi tạo hồ sơ xong ở APP-05.

### Luồng ngoại lệ – E1. Ô bắt buộc trống

1. Bấm “Hoàn tất đăng ký” khi còn ô trống: mỗi ô trống có viền đỏ và MSG-52-01 bên dưới.

### Luồng ngoại lệ – E2. Tên đăng nhập sai định dạng

1. Dưới 4 hoặc trên 20 ký tự: hiện MSG-52-02. Khi người dùng dán chuỗi có ký tự không hợp lệ, app tự loại bỏ ký tự đó và hiện MSG-52-02.

### Luồng ngoại lệ – E3. Tên đăng nhập đã có người dùng hoặc là tên dành riêng

1. Tên đã có người dùng: MSG-52-03 kèm 2 tên gợi ý (A1).
2. Tên nằm trong danh sách dành riêng ở ADM-22: MSG-52-04, không kèm gợi ý.

### Luồng ngoại lệ – E4. Mật khẩu chưa đạt yêu cầu

1. Hiện MSG-52-05 dưới ô Mật khẩu; điều kiện chưa đạt trong danh sách hiện màu xám.

### Luồng ngoại lệ – E5. Xác nhận mật khẩu không khớp

1. Hiện MSG-52-06 dưới ô Xác nhận mật khẩu.

### Luồng ngoại lệ – E6. Kiểm tra tên quá nhiều lần

1. Thiết bị vượt giới hạn kiểm tra tên đăng nhập (BR-06): app tạm ngừng báo sớm, hiện MSG-52-07 dưới ô; máy chủ vẫn kiểm tra khi bấm “Hoàn tất đăng ký”.

### Luồng ngoại lệ – E7. Phiên đăng ký hết hạn

1. Quá 30 phút kể từ khi xác thực email (BR-12 của APP-04): hiện popup MSG-52-09. Bấm “Đăng ký lại” thì về APP-49 với email điền sẵn.

### Luồng ngoại lệ – E8. Email vừa được dùng cho tài khoản khác

1. Trong lúc người dùng ở APP-52, email đó đã được dùng để tạo tài khoản qua Google hoặc Apple (V-07): hiện popup MSG-49-06 của APP-49; bấm “Đăng nhập” về APP-03.

### Luồng ngoại lệ – E9. Mất mạng, máy chủ lỗi

1. Lỗi mạng: banner MSG-47-01; máy chủ lỗi: banner MSG-47-08. Giữ nguyên nội dung đã nhập (2 ô mật khẩu vẫn giữ trong bộ nhớ cho tới khi rời màn hình).

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Ba trường đều bắt buộc. Mỗi tên đăng nhập chỉ thuộc một tài khoản GoTogether. |
| BR-02 | Tên đăng nhập (Username): 4–20 ký tự, viết liền không dấu, chỉ gồm chữ thường a–z, chữ số 0–9 và dấu gạch dưới _; duy nhất trên toàn hệ thống. App tự đổi chữ hoa thành chữ thường khi gõ; ký tự không hợp lệ không gõ được, khi dán thì bị loại bỏ. Không được dùng tên dành riêng (ví dụ admin, gotogether, hotro, support; danh sách đầy đủ ở ADM-22). Tên đăng nhập không đổi được sau khi tạo (MVP). |
| BR-03 | Email hiển thị là email đã xác thực ở APP-04, không sửa được ở màn hình này. |
| BR-04 | Mật khẩu: 8–20 ký tự, có ít nhất 1 chữ hoa, 1 chữ thường, 1 chữ số và 1 ký tự đặc biệt (không phải chữ cái, chữ số), không chứa dấu cách, phân biệt hoa thường (QĐ-70). Cùng quy tắc với APP-50, APP-51 và mật khẩu quản trị (ADM-01). |
| BR-05 | Xác nhận mật khẩu phải giống hệt Mật khẩu. Mỗi ô mật khẩu có nút ẩn / hiện riêng, mặc định ẩn. |
| BR-06 | Kiểm tra trùng tên đăng nhập khi rời ô (hoặc ngừng gõ 0,5 giây) chỉ để báo sớm; máy chủ luôn kiểm tra lại khi bấm “Hoàn tất đăng ký”. Giới hạn kiểm tra tên: tối đa {so_lan_kiem_tra_ten} lần mỗi phút cho mỗi thiết bị (mặc định 5, ADM-22), chống dò danh sách tên đăng nhập. |
| BR-07 | Tài khoản chỉ được tạo khi bấm “Hoàn tất đăng ký” thành công. Tài khoản tạo ra luôn ở trạng thái “Đang hoạt động” (không có trạng thái “Chưa kích hoạt”, QĐ-42). |
| BR-08 | Mật khẩu chỉ gửi qua HTTPS và được băm ngay trên máy chủ; app không lưu mật khẩu, rời APP-52 thì 2 ô mật khẩu bị xóa. |
| BR-09 | Nút “Hoàn tất đăng ký” khóa tạm trong lúc đang xử lý, tránh gửi trùng. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: Đã điền hợp lệ (`cred`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:58px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;top:112px;font-size:13px;font-weight:800;color:#6A7390">Bước 2 trên 2</div><div style="position:absolute;left:24px;right:24px;top:134px;font-size:26px;font-weight:900;line-height:1.2;color:#1E2A4A;letter-spacing:-.01em">Tạo tên đăng nhập và mật khẩu</div><div style="position:absolute;left:24px;right:24px;top:206px;display:flex;align-items:center;gap:8px;font-size:15px;font-weight:700;color:#6A7390"><span style="white-space:nowrap;overflow:hidden;text-overflow:ellipsis">minhanh@gmail.com</span><span style="flex:none;display:inline-flex;align-items:center;gap:4px;height:24px;padding:0 8px;border-radius:999px;background:#DDF6EC;color:#13865F;font-size:12.5px;font-weight:900">✓ Đã xác thực</span></div><div style="position:absolute;left:24px;top:248px;font-size:14px;font-weight:800;color:#1E2A4A">Tên đăng nhập <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:270px;width:327px"><div style="height:50px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #2ED3A0;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="white-space:nowrap;overflow:hidden">minhanh_hn</span><svg width="20" height="20" viewBox="0 0 20 20" style="margin-left:auto;flex:none"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div></div><div style="position:absolute;left:24px;right:24px;top:326px;font-size:12.5px;font-weight:700;color:#6A7390">4–20 ký tự: chữ thường không dấu, số, dấu gạch dưới _</div><div style="position:absolute;left:24px;top:360px;font-size:14px;font-weight:800;color:#1E2A4A">Mật khẩu <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:382px;width:327px"><div style="height:50px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">••••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:440px;display:flex;flex-wrap:wrap;row-gap:6px"><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>8–20 ký tự</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>Hoa, thường, số</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>Ký tự đặc biệt</span></div><div style="position:absolute;left:24px;top:494px;font-size:14px;font-weight:800;color:#1E2A4A">Xác nhận mật khẩu <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:516px;width:327px"><div style="height:50px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">••••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div class="btn-p" style="position:absolute;left:24px;top:618px;width:327px">Hoàn tất đăng ký</div><div class="hi"></div><span class="pin" style="left:64px;top:62px">1</span><span class="pin" style="left:4px;top:128px">2</span><span class="pin" style="left:300px;top:206px">3</span><span class="pin" style="left:340px;top:282px">4</span><span class="pin" style="left:340px;top:394px">5</span><span class="pin" style="left:340px;top:528px">6</span><span class="pin" style="left:8px;top:632px">8</span></div>
```

### 5.2 Trạng thái: Lỗi kiểm tra (MSG-52-03, MSG-52-06) (`cred-err`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:58px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;top:112px;font-size:13px;font-weight:800;color:#6A7390">Bước 2 trên 2</div><div style="position:absolute;left:24px;right:24px;top:134px;font-size:26px;font-weight:900;line-height:1.2;color:#1E2A4A;letter-spacing:-.01em">Tạo tên đăng nhập và mật khẩu</div><div style="position:absolute;left:24px;right:24px;top:206px;display:flex;align-items:center;gap:8px;font-size:15px;font-weight:700;color:#6A7390"><span style="white-space:nowrap;overflow:hidden;text-overflow:ellipsis">minhanh@gmail.com</span><span style="flex:none;display:inline-flex;align-items:center;gap:4px;height:24px;padding:0 8px;border-radius:999px;background:#DDF6EC;color:#13865F;font-size:12.5px;font-weight:900">✓ Đã xác thực</span></div><div style="position:absolute;left:24px;top:248px;font-size:14px;font-weight:800;color:#1E2A4A">Tên đăng nhập <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:270px;width:327px"><div style="height:50px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="white-space:nowrap;overflow:hidden">minhanh</span><span style="margin-left:auto;width:22px;height:22px;border-radius:50%;background:#E3D8C6;display:grid;place-items:center;flex:none"><svg width="10" height="10" viewBox="0 0 10 10"><path d="M2 2l6 6M8 2l-6 6" stroke="#FFFFFF" stroke-width="1.8" stroke-linecap="round"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:328px;font-size:12px;line-height:1.25;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Tên đã có người dùng. Thử: minhanh_hn, ma_2005.</div><div style="position:absolute;left:24px;top:360px;font-size:14px;font-weight:800;color:#1E2A4A">Mật khẩu <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:382px;width:327px"><div style="height:50px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">••••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:440px;display:flex;flex-wrap:wrap;row-gap:6px"><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>8–20 ký tự</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>Hoa, thường, số</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#13865F"><svg width="15" height="15" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round"/></svg>Ký tự đặc biệt</span></div><div style="position:absolute;left:24px;top:494px;font-size:14px;font-weight:800;color:#1E2A4A">Xác nhận mật khẩu <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:516px;width:327px"><div style="height:50px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #FF5A47;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="letter-spacing:2px;font-size:20px">•••••••••</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:574px;font-size:12px;line-height:1.25;font-weight:700;color:#E0402F;display:flex;gap:6px;align-items:center"><svg width="15" height="15" viewBox="0 0 16 16" style="flex:none"><circle cx="8" cy="8" r="7" fill="#E0402F"/><path d="M8 4.5v4.2" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11.3" r="1" fill="#fff"/></svg>Mật khẩu xác nhận chưa khớp.</div><div class="btn-p" style="position:absolute;left:24px;top:618px;width:327px">Hoàn tất đăng ký</div><div class="hi"></div><span class="pin" style="left:340px;top:328px">7</span></div>
```

### 5.3 Trạng thái: MSG-52-09 Phiên đăng ký hết hạn (`cred-expired`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:58px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;top:112px;font-size:13px;font-weight:800;color:#6A7390">Bước 2 trên 2</div><div style="position:absolute;left:24px;right:24px;top:134px;font-size:26px;font-weight:900;line-height:1.2;color:#1E2A4A;letter-spacing:-.01em">Tạo tên đăng nhập và mật khẩu</div><div style="position:absolute;left:24px;right:24px;top:206px;display:flex;align-items:center;gap:8px;font-size:15px;font-weight:700;color:#6A7390"><span style="white-space:nowrap;overflow:hidden;text-overflow:ellipsis">minhanh@gmail.com</span><span style="flex:none;display:inline-flex;align-items:center;gap:4px;height:24px;padding:0 8px;border-radius:999px;background:#DDF6EC;color:#13865F;font-size:12.5px;font-weight:900">✓ Đã xác thực</span></div><div style="position:absolute;left:24px;top:248px;font-size:14px;font-weight:800;color:#1E2A4A">Tên đăng nhập <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:270px;width:327px"><div style="height:50px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #2ED3A0;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="white-space:nowrap;overflow:hidden">minhanh_hn</span><svg width="20" height="20" viewBox="0 0 20 20" style="margin-left:auto;flex:none"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></div></div><div style="position:absolute;left:24px;right:24px;top:326px;font-size:12.5px;font-weight:700;color:#6A7390">4–20 ký tự: chữ thường không dấu, số, dấu gạch dưới _</div><div style="position:absolute;left:24px;top:360px;font-size:14px;font-weight:800;color:#1E2A4A">Mật khẩu <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:382px;width:327px"><div style="height:50px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="color:#B7AE9F;font-weight:600;white-space:nowrap;overflow:hidden">8–20 ký tự</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div style="position:absolute;left:24px;right:24px;top:440px;display:flex;flex-wrap:wrap;row-gap:6px"><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#6A7390"><span style="width:13px;height:13px;border-radius:50%;box-shadow:inset 0 0 0 2px #C9BDA9;display:inline-block"></span>8–20 ký tự</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#6A7390"><span style="width:13px;height:13px;border-radius:50%;box-shadow:inset 0 0 0 2px #C9BDA9;display:inline-block"></span>Hoa, thường, số</span><span style="display:inline-flex;align-items:center;gap:6px;margin-right:14px;font-size:12.5px;font-weight:800;color:#6A7390"><span style="width:13px;height:13px;border-radius:50%;box-shadow:inset 0 0 0 2px #C9BDA9;display:inline-block"></span>Ký tự đặc biệt</span></div><div style="position:absolute;left:24px;top:494px;font-size:14px;font-weight:800;color:#1E2A4A">Xác nhận mật khẩu <span style="color:#E0402F">*</span></div><div style="position:absolute;left:24px;top:516px;width:327px"><div style="height:50px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 2px #F0E4D2;display:flex;align-items:center;padding:0 16px;font-size:17px;font-weight:700;color:#1E2A4A"><span style="color:#B7AE9F;font-weight:600;white-space:nowrap;overflow:hidden">Nhập lại mật khẩu</span><span style="margin-left:auto;display:grid;place-items:center;flex:none"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6A7390" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18M10.6 5.1A10.6 10.6 0 0 1 12 5c6.4 0 10 7 10 7a17.6 17.6 0 0 1-3 3.9M6.6 6.6C3.8 8.4 2 12 2 12s3.6 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg></span></div></div><div class="btn-p" style="position:absolute;left:24px;top:618px;width:327px">Hoàn tất đăng ký</div><div style="position:absolute;inset:0;background:rgba(31,42,68,.55)"></div><div class="dlg"><div class="dlg-ic"><svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="#FF5A47" stroke-width="2.2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg></div><div class="dlg-t">Phiên đăng ký đã hết hạn</div><div class="dlg-b">Bạn xác nhận lại email để tiếp tục đăng ký nhé.</div><div class="dlg-acts"><div class="btn-p" style="width:100%">Đăng ký lại</div></div></div><div class="hi"></div></div>
```

## 6. Mô tả thành phần

> APP-52 có 3 ô nhập: Tên đăng nhập (mục 4), Mật khẩu (mục 5), Xác nhận mật khẩu (mục 6).

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Nút quay lại | Nút biểu tượng | Có | Không | Mũi tên quay lại | Hiện popup MSG-52-10 (A2). |
| 2 | Tiêu đề | Text | Có | Không | “Tạo tên đăng nhập và mật khẩu” | Kèm nhãn nhỏ “Bước 2 trên 2”. |
| 3 | Email đã xác thực | Text (chỉ đọc) | Có | Không | Email + dấu tích xanh “Đã xác thực” |  |
| 4 | Ô “Tên đăng nhập” | Ô nhập (input) | Có | Có | Trống; gợi ý mờ “vd: minhanh_hn” | Bắt buộc. Tối đa 20 ký tự. Tắt tự viết hoa, tự sửa chính tả. Dòng gợi ý: “4–20 ký tự: chữ thường không dấu, số, dấu gạch dưới _”. Tên còn trống: viền xanh và dấu tích trong ô. |
| 5 | Ô “Mật khẩu” | Ô nhập mật khẩu | Có | Có | Trống; gợi ý mờ “8–20 ký tự” | Bắt buộc. Tối đa 20 ký tự. Có nút ẩn / hiện. Dưới ô là danh sách điều kiện, mỗi điều kiện đổi sang dấu tích xanh khi đạt. |
| 6 | Ô “Xác nhận mật khẩu” | Ô nhập mật khẩu | Có | Có | Trống; gợi ý mờ “Nhập lại mật khẩu” | Bắt buộc. Có nút ẩn / hiện riêng. |
| 7 | Dòng báo lỗi | Text | Không | Không | Ẩn | Hiện dưới ô tương ứng (MSG-52-01 tới MSG-52-07); ô đổi viền màu báo lỗi. Tự ẩn khi người dùng sửa. |
| 8 | Nút “Hoàn tất đăng ký” | Nút chính | Có | Không | “Hoàn tất đăng ký” | Luôn bấm được (trừ lúc đang xử lý, BR-09). |
| 9 | Thông báo | Popup / Toast | Không | Không | Ẩn | Popup MSG-52-09, MSG-52-10, MSG-49-06; toast MSG-52-08 ở đầu APP-05. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Gõ hoặc dán vào ô Tên đăng nhập | Bất kỳ | Tự đổi chữ thường, loại ký tự không hợp lệ (BR-02); ẩn dòng báo lỗi của ô. |
| AC-02 | Rời ô Tên đăng nhập / ngừng gõ 0,5 giây | Ô có nội dung | Kiểm tra V-02; hợp lệ thì hỏi máy chủ V-03 (BR-06). |
| AC-03 | Gõ vào ô Mật khẩu | Bất kỳ | Cập nhật danh sách điều kiện theo BR-04. |
| AC-04 | Bấm biểu tượng con mắt | Bất kỳ | Hiện / ẩn mật khẩu của đúng ô đó. |
| AC-05 | Bấm “Hoàn tất đăng ký” | Không đang xử lý | Kiểm tra V-01 tới V-05; hợp lệ thì gửi máy chủ theo bước 6 luồng chính; thành công chuyển APP-05; lỗi theo E3, E6 tới E9. |
| AC-06 | Bấm một tên gợi ý trong MSG-52-03 | Đang báo trùng tên | Điền tên vào ô, ẩn dòng báo lỗi (A1). |
| AC-07 | Bấm nút quay lại hoặc Back (Android) | Bất kỳ | Hiện MSG-52-10 (A2). |
| AC-08 | Bấm phím “Tiếp” trên bàn phím | Đang ở một ô | Chuyển sang ô kế tiếp; ở ô cuối thì có tác dụng như bấm “Hoàn tất đăng ký”. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | 3 ô bắt buộc không trống | Mỗi ô có ít nhất 1 ký tự. | MSG-52-01 |
| V-02 | Định dạng tên đăng nhập | Theo BR-02: 4–20 ký tự a–z, 0–9, _. | MSG-52-02 |
| V-03 | Tên đăng nhập chưa có người dùng, không phải tên dành riêng (máy chủ) | Theo BR-02, BR-06. | MSG-52-03, MSG-52-04 |
| V-04 | Mật khẩu hợp lệ | Theo BR-04. | MSG-52-05 |
| V-05 | Xác nhận mật khẩu khớp | Theo BR-05. | MSG-52-06 |
| V-06 | Phiên đăng ký còn hiệu lực (máy chủ) | Chưa quá 30 phút kể từ khi xác thực email, chưa dùng (BR-12 của APP-04). | MSG-52-09 |
| V-07 | Email chưa thuộc tài khoản nào (máy chủ) | Như V-06 của APP-49. | MSG-49-06 |
| V-08 | Giới hạn kiểm tra tên (máy chủ) | Chưa vượt BR-06. | MSG-52-07 |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-52-01 | Lỗi | Dòng báo lỗi dưới ô |  | Bạn nhập {tên đăng nhập / mật khẩu / xác nhận mật khẩu} nhé. |  |
| MSG-52-02 | Lỗi | Dòng báo lỗi dưới ô |  | Tên đăng nhập gồm 4–20 ký tự, chỉ dùng chữ thường không dấu, số và dấu gạch dưới _. |  |
| MSG-52-03 | Lỗi | Dòng báo lỗi dưới ô |  | Tên đã có người dùng. Thử: {gợi ý 1}, {gợi ý 2}. |  |
| MSG-52-04 | Lỗi | Dòng báo lỗi dưới ô |  | Tên này được GoTogether dành riêng. Bạn chọn tên khác nhé. |  |
| MSG-52-05 | Lỗi | Dòng báo lỗi dưới ô |  | Mật khẩu cần 8–20 ký tự, có chữ hoa, chữ thường, số và ký tự đặc biệt, không chứa dấu cách. |  |
| MSG-52-06 | Lỗi | Dòng báo lỗi dưới ô |  | Mật khẩu xác nhận chưa khớp. |  |
| MSG-52-07 | Thông báo | Dòng chữ xám dưới ô |  | Hệ thống sẽ kiểm tra tên khi bạn bấm “Hoàn tất đăng ký”. |  |
| MSG-52-08 | Thông báo | Toast ở đầu APP-05, tự ẩn sau 3 giây |  | Tạo tài khoản thành công. Cùng tạo hồ sơ nhé! |  |
| MSG-52-09 | Lỗi | Popup | Phiên đăng ký đã hết hạn | Bạn xác nhận lại email để tiếp tục đăng ký nhé. | Đăng ký lại |
| MSG-52-10 | Xác nhận | Popup | Thoát đăng ký? | Tài khoản chưa được tạo. Nếu thoát, bạn cần nhận mã xác nhận mới để đăng ký lại. | Ở lại, Thoát |

## 10. Tiêu chí nghiệm thu (Given / When / Then)

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Email đã xác thực lúc 10:00 (phiên đăng ký 30 phút) | Bấm “Hoàn tất đăng ký” lúc 10:31 | Hiện MSG-52-09; không có tài khoản nào được tạo; bấm “Đăng ký lại” về APP-49 với email điền sẵn |
| AT-02 | Người dùng đang ở APP-52 | Bấm quay lại rồi chọn “Thoát” | Phiên đăng ký bị hủy, không có tài khoản; đăng nhập bằng email đó báo MSG-03-03 |
| AT-03 | Tên “minhanh” đã có người dùng | Rời ô Tên đăng nhập | Hiện MSG-52-03 kèm 2 tên gợi ý còn trống; bấm một tên thì điền vào ô và ẩn lỗi |

## 11. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Nhận từ APP-04 | Email đã xác thực, mã phiên đăng ký (chỉ trong bộ nhớ), link đang chờ mở (nếu có). |
| Máy chủ (phiên đăng ký) | Mã phiên, email chuẩn hóa, phiên bản điều khoản đã đồng ý, thời hạn 30 phút, đã dùng hay chưa. |
| Máy chủ (tài khoản) | Tạo bản ghi tài khoản: tên đăng nhập, email (bản gốc và bản chuẩn hóa), mật khẩu đã băm, trạng thái “Đang hoạt động”, kênh đăng ký “email”, đồng ý điều khoản. |
| Máy chủ (cấu hình, ADM-22) | Danh sách tên đăng nhập dành riêng, giới hạn kiểm tra tên mỗi phút. |
| Lưu trên điện thoại | Phiên đăng nhập (sau khi tạo tài khoản). |

## 12. Yêu cầu phi chức năng riêng

- Kiểm tra trùng tên đăng nhập trả kết quả trong vòng 1 giây trong điều kiện mạng bình thường.
- Trình đọc màn hình đọc danh sách điều kiện mật khẩu và trạng thái đạt / chưa đạt của từng điều kiện.

## 13. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| register_cred_view | Mở APP-52 |  |
| register_username_taken | Báo tên đăng nhập trùng | Có chọn tên gợi ý hay không |
| register_complete | Kết quả bấm “Hoàn tất đăng ký” | Kết quả (thành công / lỗi kiểm tra / phiên hết hạn / email đã có / lỗi mạng) |

## 14. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Có cần chặn mật khẩu quá phổ biến (ví dụ 12345678a, password1) theo một danh sách đen không?

## 15. Màn hình liên quan

- APP-04 – Nhập mã OTP (file `APP-04.md`)
- APP-05 – Tạo hồ sơ (file `APP-05.md`)
- APP-49 – Đăng ký – Bước 1: Xác thực email (file `APP-49.md`)
- ADM-22 – Tham số hệ thống (file `ADM-22.md`)
- APP-03 – Đăng nhập (file `APP-03.md`)

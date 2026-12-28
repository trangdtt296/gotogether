# APP-26 – Bộ sưu tập của tôi

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Hộ chiếu, tem và poster
- **Màn hình làm gì:** Tổng hợp thành tích cá nhân qua mọi nhóm.
- **Thành phần chính:** Tổng tem, tem theo thành phố, huy hiệu (gồm huy hiệu đề xuất nhiệm vụ).
- **Ghi chú từ danh sách màn hình:** Huy hiệu “Người dẫn đường” khi có 5 đề xuất ở trạng thái Đã duyệt.
- **Phiên bản SRS:** 1.2 · Cập nhật theo review SRS v1.1 (GT-043, GT-082) · cập nhật 30/11/2026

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
| Mã màn hình | APP-26 |
| Tên màn hình | Bộ sưu tập của tôi |
| Phân hệ | Hộ chiếu, tem và poster |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Người dùng đã đăng nhập |
| Màn hình trước | APP-40 Hồ sơ cá nhân |
| Màn hình tiếp theo | APP-45 Tem theo thành phố (bấm thành phố), APP-22 Hộ chiếu của tôi, APP-25 Poster cuối mùa (nút “Poster mùa của tôi”) |
| Màn hình liên quan | APP-31 Đề xuất của tôi (huy hiệu Người dẫn đường) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-26 là thành tích cá nhân, gom số tem trong các cuốn Hộ chiếu cá nhân (APP-22) của mọi thành phố, qua tất cả các nhóm, kể cả nhóm đã rời. Kèm huy hiệu để khuyến khích đi đều và đi nhiều nơi.

Hộ chiếu cá nhân gắn với tài khoản và tách theo từng thành phố: bấm một thành phố để mở APP-45 (toàn bộ tem qua mọi mùa); xem theo tuần của một mùa thì dùng tab Hộ chiếu (APP-22). Tem và huy hiệu đã nhận thuộc sở hữu vĩnh viễn, không mất khi rời nhóm hay nhóm giải tán (BR-03 của APP-16).

**Điều kiện trước**

- Người dùng đã đăng nhập.

**Sự kiện kích hoạt**

- Bấm “Bộ sưu tập” ở APP-40.

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị ảnh, tên, số nhóm; 3 ô số: tổng tem, số thành phố, số đề xuất được duyệt (ô tem hiếm phát triển sau, QĐ-65).
2. Phần “Tem theo thành phố”: mỗi thành phố một dòng với số tem và thanh so sánh.
3. Phần “Huy hiệu”: huy hiệu đã đạt hiện màu, chưa đạt hiện mờ. Khi người dùng vừa đạt một huy hiệu, máy chủ gửi thông báo đẩy MSG-26-01; bấm vào mở APP-26.
4. Bấm một thành phố: mở APP-45 Tem theo thành phố (lưới tem, bấm mở APP-23).

### Luồng thay thế – A1. Bấm huy hiệu

1. Hiện bảng nhỏ: tên huy hiệu, điều kiện đạt, ngày đạt (hoặc tiến độ nếu chưa đạt).

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Tem cá nhân: mỗi lần nhóm của người dùng hoàn thành nhiệm vụ (mọi thành viên của nhóm lúc đó đều được tính). Rời nhóm hay nhóm giải tán vẫn giữ. |
| BR-02 | Huy hiệu MVP: Chuyến đi đầu tiên (tem đầu tiên); Người dẫn đường (có 5 đề xuất nhiệm vụ được duyệt); Dân phượt (tem ở 2 thành phố); Săn tem hiếm (1 tem hiếm); Chăm chỉ 4 tuần (có tem 4 tuần liên tiếp); Ba thành phố (tem ở 3 thành phố); Khó mà vẫn đi (5 nhiệm vụ Khó); Đủ mùa (có tem tất cả các tuần của 1 mùa). Tên, mô tả, ngưỡng, hình, bật / tắt do admin chỉnh ở ADM-20; admin thêm được huy hiệu mới (ADM-20 BR-09); huy hiệu đã tắt chỉ còn hiện với người đã đạt. Huy hiệu “Đủ mùa” tính theo số tuần thật của mùa (QĐ-74). Thành phố mở giữa mùa (tuần 1 của mùa chưa có nhiệm vụ) không cấp huy hiệu “Đủ mùa” trong mùa đó. “Săn tem hiếm” phát triển sau nên MVP hiện 7 huy hiệu (QĐ-65). “Chăm chỉ 4 tuần” tính 4 tuần liên tiếp trong cùng một mùa. Máy chủ xét huy hiệu khi có tem mới và mỗi lần mở APP-26; đã trao thì không thu hồi. |
| BR-03 | Huy hiệu đạt được nhận thông báo “Bạn vừa nhận huy hiệu {tên}”. Áp dụng cho mọi huy hiệu; gửi đẩy theo công tắc “Đề xuất, huy hiệu, voucher” ở APP-42, luôn lưu ở APP-39. |
| BR-04 | Thanh so sánh thành phố tính theo thành phố có nhiều tem nhất là 100%. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.0 Ảnh chụp bản dựng thật

Chụp từ app (iOS Simulator, bản dev) ngày 22/12/2026, dữ liệu mẫu do `scripts/screenshots/seed.mjs` tạo (người chơi, nhóm, ảnh đều giả). Khi ảnh và wireframe khác nhau, ảnh là bản đang chạy; wireframe bên dưới giữ để tham khảo.

<img src="images/APP-26.jpg" width="250" alt="APP-26 – Bộ sưu tập">

_Bộ sưu tập_

### 5.1 Trạng thái: Mặc định (`collection`)

```html
<div class="screen" style="background:#FFF8EE"><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:0;right:0;top:50px;height:52px;display:flex;align-items:center;justify-content:center"><div style="position:absolute;left:16px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="font-size:17px;font-weight:900;color:#1E2A4A">Bộ sưu tập của tôi</div></div><div style="position:absolute;left:24px;right:24px;top:112px;display:flex;gap:12px;align-items:center"><div style="width:52px;height:52px;border-radius:50%;background:#FF5A47;color:#fff;font-size:19px;font-weight:900;display:grid;place-items:center;flex:none;">MA</div><div><div style="font-size:19px;font-weight:900;color:#1E2A4A">Minh Anh</div><div style="font-size:13px;font-weight:700;color:#6A7390">Thành viên của 2 nhóm</div></div></div><div style="position:absolute;left:24px;top:180px;width:327px;display:flex;gap:8px"><div style="flex:1;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px"><div style="font-size:20px;font-weight:900;color:#1E2A4A">14</div><div style="font-size:11.5px;font-weight:800;color:#6A7390">Tem</div></div><div style="flex:1;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px"><div style="font-size:20px;font-weight:900;color:#A37400">1</div><div style="font-size:11.5px;font-weight:800;color:#6A7390">Tem hiếm</div></div><div style="flex:1;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px"><div style="font-size:20px;font-weight:900;color:#1E2A4A">2</div><div style="font-size:11.5px;font-weight:800;color:#6A7390">Thành phố</div></div><div style="flex:1;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 12px"><div style="font-size:20px;font-weight:900;color:#1E2A4A">1</div><div style="font-size:11.5px;font-weight:800;color:#6A7390">Đề xuất duyệt</div></div></div><div style="position:absolute;left:24px;top:262px;font-size:16px;font-weight:900;color:#1E2A4A">Tem theo thành phố</div><div style="position:absolute;left:24px;top:290px;width:327px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:0 14px"><div style="height:52px;display:flex;align-items:center;gap:12px;"><span style="flex:1;font-size:15px;font-weight:900;color:#1E2A4A">Hà Nội</span><div style="width:110px;height:8px;border-radius:4px;background:#EBDCC8;overflow:hidden"><i style="display:block;height:100%;width:80%;background:#FF5A47"></i></div><span style="width:44px;text-align:right;font-size:14px;font-weight:900;color:#1E2A4A">12</span></div><div style="height:52px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:900;color:#1E2A4A">Đà Nẵng</span><div style="width:110px;height:8px;border-radius:4px;background:#EBDCC8;overflow:hidden"><i style="display:block;height:100%;width:14%;background:#FF5A47"></i></div><span style="width:44px;text-align:right;font-size:14px;font-weight:900;color:#1E2A4A">2</span></div><div style="height:52px;display:flex;align-items:center;gap:12px;border-top:1.5px solid #F0E4D2"><span style="flex:1;font-size:15px;font-weight:900;color:#1E2A4A">TP. Hồ Chí Minh</span><div style="width:110px;height:8px;border-radius:4px;background:#EBDCC8;overflow:hidden"><i style="display:block;height:100%;width:0%;background:#FF5A47"></i></div><span style="width:44px;text-align:right;font-size:14px;font-weight:900;color:#1E2A4A">0</span></div></div><div style="position:absolute;left:24px;top:470px;font-size:16px;font-weight:900;color:#1E2A4A">Huy hiệu</div><div style="position:absolute;left:24px;top:500px;width:327px;display:flex;flex-wrap:wrap;gap:12px 13px"><div style="width:72px;text-align:center;opacity:1"><div style="width:60px;height:60px;margin:0 auto;border-radius:50%;background:#FFF1CC;box-shadow:inset 0 0 0 2.5px #FFC83A;display:grid;place-items:center"><svg width="28" height="28" viewBox="-14 -14 28 28" fill="none" stroke="#A37400" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="1" cy="-9" r="2.6"/><path d="M0 -5l-3 7 4 3 1 6M-3 2l-4 2M1 -3l5 3"/></svg></div><div style="font-size:11px;font-weight:850;color:#1E2A4A;margin-top:5px;line-height:1.25">Chuyến đi đầu tiên</div></div><div style="width:72px;text-align:center;opacity:1"><div style="width:60px;height:60px;margin:0 auto;border-radius:50%;background:#FFF1CC;box-shadow:inset 0 0 0 2.5px #FFC83A;display:grid;place-items:center"><svg width="28" height="28" viewBox="-14 -14 28 28" fill="none" stroke="#A37400" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M0 -10v20M0 -10l8 4-8 4"/></svg></div><div style="font-size:11px;font-weight:850;color:#1E2A4A;margin-top:5px;line-height:1.25">Người dẫn đường</div></div><div style="width:72px;text-align:center;opacity:1"><div style="width:60px;height:60px;margin:0 auto;border-radius:50%;background:#FFF1CC;box-shadow:inset 0 0 0 2.5px #FFC83A;display:grid;place-items:center"><svg width="28" height="28" viewBox="-14 -14 28 28" fill="none" stroke="#A37400" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M-9 4l18-8-6 15-3-5z"/></svg></div><div style="font-size:11px;font-weight:850;color:#1E2A4A;margin-top:5px;line-height:1.25">Dân phượt</div></div><div style="width:72px;text-align:center;opacity:1"><div style="width:60px;height:60px;margin:0 auto;border-radius:50%;background:#FFF1CC;box-shadow:inset 0 0 0 2.5px #FFC83A;display:grid;place-items:center"><svg width="28" height="28" viewBox="-14 -14 28 28" fill="none" stroke="#A37400" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M0 -10l3 6 6.5.9-4.7 4.5 1.1 6.5L0 4.8-5.9 7.9l1.1-6.5L-9.5-3.1-3-4z"/></svg></div><div style="font-size:11px;font-weight:850;color:#1E2A4A;margin-top:5px;line-height:1.25">Săn tem hiếm</div></div><div style="width:72px;text-align:center;opacity:0.4"><div style="width:60px;height:60px;margin:0 auto;border-radius:50%;background:#EFE6D8;box-shadow:inset 0 0 0 2.5px #D9CDB8;display:grid;place-items:center"><svg width="28" height="28" viewBox="-14 -14 28 28" fill="none" stroke="#9A8F7E" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><rect x="-9" y="-7" width="18" height="16" rx="3"/><path d="M-9 -2h18M-4 -10v5M4 -10v5"/></svg></div><div style="font-size:11px;font-weight:850;color:#1E2A4A;margin-top:5px;line-height:1.25">Chăm chỉ 4 tuần</div></div><div style="width:72px;text-align:center;opacity:0.4"><div style="width:60px;height:60px;margin:0 auto;border-radius:50%;background:#EFE6D8;box-shadow:inset 0 0 0 2.5px #D9CDB8;display:grid;place-items:center"><svg width="28" height="28" viewBox="-14 -14 28 28" fill="none" stroke="#9A8F7E" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M-9 9V-5l7-4v18M-2 9V-1h11v10M-6 -2v1M-6 3v1M3 3v1"/></svg></div><div style="font-size:11px;font-weight:850;color:#1E2A4A;margin-top:5px;line-height:1.25">Ba thành phố</div></div><div style="width:72px;text-align:center;opacity:0.4"><div style="width:60px;height:60px;margin:0 auto;border-radius:50%;background:#EFE6D8;box-shadow:inset 0 0 0 2.5px #D9CDB8;display:grid;place-items:center"><svg width="28" height="28" viewBox="-14 -14 28 28" fill="none" stroke="#9A8F7E" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle r="5"/><path d="M0 -11v2.5M0 8.5v2.5M-11 0h2.5M8.5 0h2.5M-7.8 -7.8l1.8 1.8M6 6l1.8 1.8M-7.8 7.8l1.8-1.8M6 -6l1.8-1.8"/></svg></div><div style="font-size:11px;font-weight:850;color:#1E2A4A;margin-top:5px;line-height:1.25">Khó mà vẫn đi</div></div><div style="width:72px;text-align:center;opacity:0.4"><div style="width:60px;height:60px;margin:0 auto;border-radius:50%;background:#EFE6D8;box-shadow:inset 0 0 0 2.5px #D9CDB8;display:grid;place-items:center"><svg width="28" height="28" viewBox="-14 -14 28 28" fill="none" stroke="#9A8F7E" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M-8 0l5 5 11-11"/></svg></div><div style="font-size:11px;font-weight:850;color:#1E2A4A;margin-top:5px;line-height:1.25">Đủ mùa</div></div></div><div class="hi"></div><span class="pin" style="left:8px;top:122px">1</span><span class="pin" style="left:8px;top:190px">2</span><span class="pin" style="left:8px;top:300px">3</span><span class="pin" style="left:8px;top:510px">4</span></div>
```

## 6. Mô tả thành phần

> APP-26 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Thông tin người dùng | Ảnh + text | Có | Không | Ảnh, tên, “Thành viên của x nhóm” |  |
| 2 | 3 ô số | Ô thông tin | Có | Không | Tem, Thành phố, Đề xuất duyệt | Ô “Tem hiếm” phát triển sau (QĐ-65). |
| 3 | Tem theo thành phố | Danh sách | Có | Không | Tên, thanh so sánh, số tem | Bấm mở APP-45. Thành phố của nhóm đang tham gia hiện cả khi 0 tem, lúc đó không bấm được. |
| 4 | Huy hiệu | Lưới biểu tượng | Có | Không | Các huy hiệu đang bật (7 có sẵn, cộng huy hiệu admin thêm) | Theo BR-02, A1. Huy hiệu có chọn hình ở ADM-20 thì hiện hình đó, tô màu theo bộ giao diện; không có hình hoặc hình tải lỗi thì dùng biểu tượng theo mã. |
| 5 | Nút “Poster mùa của tôi” | Nút phụ | Khi có mùa đã mở poster và người dùng đủ điều kiện | Không | “Poster mùa của tôi” | Mở APP-25 (GT-043). Chỉ một thành phố đủ điều kiện thì mở thẳng; nhiều thành phố thì hiện bảng trượt “Chọn thành phố”, bấm thành phố nào mở poster của thành phố đó (chốt 21/12/2026). |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm thành phố | Có tem | Mở APP-45. |
| AC-02 | Bấm huy hiệu | Bất kỳ | A1. |
| AC-03 | Quay lại | Bất kỳ | Về APP-40. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-26-01 | Thông báo | Thông báo đẩy |  | Bạn vừa nhận huy hiệu “{tên}”! |  |

## 8b. Tiêu chí nghiệm thu (Given / When / Then)

> Bổ sung ngày 20/12/2026, chờ BA duyệt.

| Mã | Cho trước (Given) | Khi (When) | Thì (Then) |
| --- | --- | --- | --- |
| AT-01 | Người dùng có tem ở ít nhất 1 thành phố | Mở APP-26 | Thấy ảnh, tên, số nhóm, 3 ô số (tem, thành phố, đề xuất duyệt), không có ô tem hiếm và mỗi thành phố một dòng số tem; thành phố nhiều tem nhất có thanh dài 100% (BR-04) |
| AT-02 | Có thành phố đã có tem | Bấm dòng thành phố đó | Mở APP-45 của thành phố (AC-01) |
| AT-03 | Có huy hiệu đã đạt và chưa đạt | Bấm từng huy hiệu | Đã đạt hiện màu, chưa đạt hiện mờ; bảng nhỏ ghi tên, điều kiện và ngày đạt hoặc tiến độ; “Săn tem hiếm” không hiện (A1, AC-02, QĐ-65) |
| AT-04 | Người dùng vừa hoàn thành nhiệm vụ đầu tiên | Máy chủ xét huy hiệu | Trao “Chuyến đi đầu tiên” một lần và gửi thông báo MSG-26-01; bấm vào mở APP-26 (BR-02, BR-03) |
| AT-05 | Người dùng đã rời nhóm hoặc nhóm đã giải tán | Mở APP-26 | Số tem và huy hiệu đã đạt vẫn giữ (BR-01) |
| AT-06 | Thành phố mở giữa mùa, người dùng có tem mọi tuần còn lại | Máy chủ xét huy hiệu | Không trao “Đủ mùa” cho mùa đó (BR-02) |
| AT-07 | Huy hiệu admin thêm có hình; huy hiệu không có hình | Mở APP-26 | Hiện đúng hình đã chọn; không có hình thì dùng biểu tượng theo mã (STT 4) |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Tem cá nhân, huy hiệu và tiến độ, số nhóm, số đề xuất được duyệt. |

## 10. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| collection_view | Mở APP-26 | Số tem, số huy hiệu |
| badge_earned | Đạt huy hiệu | Mã huy hiệu |

## 11. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Có muốn thêm huy hiệu theo mùa không? (MVP dùng 7 huy hiệu ở BR-02, chưa có “Săn tem hiếm”.)

## 12. Màn hình liên quan

- APP-40 – Hồ sơ cá nhân (file `APP-40.md`)
- APP-45 – Tem theo thành phố (file `APP-45.md`)
- APP-22 – Hộ chiếu của tôi (file `APP-22.md`)
- APP-25 – Poster cuối mùa (file `APP-25.md`)
- APP-31 – Đề xuất của tôi (file `APP-31.md`)
- APP-23 – Chi tiết tem (file `APP-23.md`)

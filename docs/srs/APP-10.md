# APP-10 – Nhiệm vụ bí mật

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Trang chủ và nhiệm vụ
- **Màn hình làm gì:** Nhiệm vụ thêm mỗi tuần dành cho tài khoản Premium.
- **Thành phần chính:** Thẻ bị che nội dung với tài khoản chưa có Premium, giá “Từ {gia_thang}/tháng” đọc từ cửa hàng ứng dụng, nút Mở khóa bằng Premium (mở APP-34); tài khoản Premium thấy tên, độ khó và mở APP-09.
- **Ghi chú từ danh sách màn hình:** Premium tính theo tài khoản cá nhân. Mỗi nhóm hoàn thành tối đa 1 nhiệm vụ bí mật mỗi tuần; mỗi tài khoản Premium mở tối đa 1 mỗi tuần mỗi thành phố (QĐ-53). Hoàn thành cùng nhóm: mọi thành viên nhận tem hiếm, nhóm được cộng điểm (tối đa +3).
- **Phiên bản SRS:** 1.2 · Phát triển sau (QĐ-65) – Cập nhật theo review SRS v1.1 (GT-034, GT-049, GT-050) · cập nhật 30/11/2026

> ⚠️ **PHÁT TRIỂN SAU (QĐ-65).** Tạm hoãn sang giai đoạn sau theo QĐ-65 (chức năng liên quan đến tiền). Đặc tả bên dưới được giữ nguyên để phát triển sau, không xóa. Ở MVP: nhiệm vụ bí mật là quyền lợi của Premium nên tạm ẩn cùng Premium: APP-07 không hiện thẻ nhiệm vụ bí mật, ADM-05 không xếp chỗ “Bí mật”.
> Không code chức năng thu tiền / hoàn tiền của màn hình này ở MVP. Chỉ làm phần ghi trong câu “Ở MVP” (nếu có) và để chỗ nối sẵn.

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, V-01, V-02, V-03.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-10 |
| Tên màn hình | Nhiệm vụ bí mật (khi tài khoản chưa có Premium) |
| Phân hệ | Trang chủ và nhiệm vụ |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Tài khoản chưa có Premium |
| Màn hình trước | APP-07 Trang chủ (bấm thẻ nhiệm vụ bí mật) |
| Màn hình tiếp theo | APP-34 Giới thiệu Premium; APP-07 khi quay lại |
| Màn hình liên quan | APP-09 Chi tiết nhiệm vụ (tài khoản Premium xem nhiệm vụ bí mật ở đây), ADM-05 Lịch phát hành tuần (ô nhiệm vụ bí mật) |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-10 là thẻ nhiệm vụ bí mật của tuần, nằm dưới 3 nhiệm vụ thường ở APP-07. Đây là quyền lợi chính của gói Premium và là điểm chạm tự nhiên để giới thiệu gói.

Premium tính theo tài khoản cá nhân: mỗi người tự mua cho mình. Tài khoản Premium là người bấm Bắt đầu, check-in và chụp ảnh kép; khi hoàn thành cùng nhóm thì toàn bộ thành viên nhóm nhận tem hiếm vào hộ chiếu và nhóm được cộng điểm xếp hạng (QĐ-05).

**Điều kiện trước**

- Thành phố đang xem có nhiệm vụ bí mật tuần này.
- Tài khoản đang đăng nhập chưa có Premium.

**Sự kiện kích hoạt**

- Bấm thẻ nhiệm vụ bí mật hoặc nút “Mở khóa” ở APP-07.

**Kết quả sau khi hoàn thành**

- Bấm “Mở khóa bằng Premium”: người dùng ở APP-34 để mua gói cho tài khoản của mình.

## 3. Luồng xử lý

### Luồng chính

1. App hiển thị hình minh họa khóa, các nhãn “Bí mật”, “Tem hiếm”, “Có tính điểm”, tiêu đề “Nhiệm vụ bí mật tuần này” và các dòng nội dung bị che.
2. Bên dưới là hộp “Tài khoản Premium được gì?” tóm tắt quyền lợi trong 3 dòng (BR-07); danh sách đầy đủ ở APP-34.
3. Thanh dưới cùng hiển thị giá khởi điểm và nút “Mở khóa bằng Premium”.
4. Người dùng bấm nút: mở APP-34.

### Luồng thay thế – A1. Chưa có nhóm

1. Bấm “Mở khóa bằng Premium”: hiện MSG-10-02, nút “Tạo nhóm” mở APP-12 (Premium vẫn mua được, nhưng nhiệm vụ bí mật phải làm cùng nhóm).

### Luồng thay thế – A2. Tài khoản vừa mua Premium

1. Mua gói thành công qua cửa hàng ứng dụng ở APP-34 (QĐ-54) rồi quay lại: APP-10 tự chuyển sang APP-09 với nội dung nhiệm vụ bí mật.

### Luồng thay thế – A3. Tài khoản Premium

1. Bấm thẻ nhiệm vụ bí mật ở APP-07 mở thẳng APP-09; nhãn là “Bí mật”, “Tem hiếm”, kèm nhãn độ khó và điểm như nhiệm vụ thường.

### Luồng ngoại lệ – E1. Tuần không có nhiệm vụ bí mật

1. Mở từ link cũ: hiện MSG-10-03 và quay về APP-07.

### Luồng ngoại lệ – E2. Mất mạng

1. Hiện banner MSG-10-04 (dùng MSG-47-01) ở đầu màn hình, không khóa app; phần nội dung bị che vẫn hiện vì đóng gói sẵn.

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Mỗi tuần mỗi thành phố có tối đa 1 nhiệm vụ bí mật (admin xếp ở ADM-05). Giới hạn (QĐ-53): mỗi nhóm hoàn thành tối đa 1 nhiệm vụ bí mật mỗi tuần, dù có nhiều thành viên Premium; mỗi tài khoản Premium mở khóa (bấm Bắt đầu / check-in) tối đa 1 nhiệm vụ bí mật mỗi tuần cho mỗi thành phố. Người Premium có nhóm ở nhiều thành phố được làm nhiệm vụ bí mật ở từng thành phố; đổi nhóm giữa tuần trong cùng thành phố thì không mở thêm lượt ở nhóm mới nếu đã dùng lượt của thành phố đó. |
| BR-02 | Hiển thị theo trạng thái tài khoản đang đăng nhập: tài khoản chưa có Premium thấy thẻ ở trạng thái khóa kèm nút “Mở khóa bằng Premium” (mở APP-34); tài khoản Premium thấy thẻ đã mở khóa và nút “Bắt đầu”, thao tác trực tiếp Bắt đầu / Check-in / Chụp ảnh kép. |
| BR-03 | Chỉ tài khoản Premium mới thao tác được với nhiệm vụ bí mật: bấm Bắt đầu, check-in và chụp ảnh kép. Thành viên chưa có Premium đi cùng vẫn được ghi nhận hoàn thành. |
| BR-04 | Khi một tài khoản Premium hoàn thành nhiệm vụ bí mật cùng nhóm: toàn bộ thành viên của nhóm lúc đó đều nhận tem hiếm vào Hộ chiếu cá nhân (APP-22) và nhóm được cộng điểm xếp hạng theo độ khó, tối đa +3 điểm mỗi nhiệm vụ (ADM-22). Với thành viên chưa có Premium, thẻ nhiệm vụ đó chuyển sang trạng thái “Đã hoàn thành”; sau này nếu họ mua Premium thì thẻ vẫn giữ trạng thái đã hoàn thành. |
| BR-05 | Tài khoản chưa có Premium chỉ thấy ô ngôi sao và dòng gợi ý, không thấy tên, mô tả, địa điểm (trừ khi nhóm đã hoàn thành, BR-04). Tài khoản Premium thấy tên và độ khó ngay ở thẻ APP-07; bấm thẻ mở APP-09 với đầy đủ nội dung (GT-034, đồng bộ BR-07 của APP-07). |
| BR-06 | Nhiệm vụ bí mật cũng theo hạn chót 23:59:59 Chủ nhật như nhiệm vụ thường. |
| BR-07 | Quyền lợi của gói Premium cá nhân (thống nhất ở APP-10, APP-34, APP-35 và bảng so sánh): (1) Mở khóa 1 nhiệm vụ bí mật mỗi tuần, tính điểm xếp hạng như nhiệm vụ thường theo độ khó, tối đa +3 điểm; hoàn thành cùng nhóm thì toàn bộ thành viên nhóm lúc đó đều nhận tem hiếm vào Hộ chiếu (APP-10); (2) Nhận tem hiếm độc quyền khi hoàn thành nhiệm vụ bí mật; (3) Avatar có khung viền vàng nổi bật và huy hiệu vương miện ở góc trên bên phải (hiển thị tại tab Tôi và danh sách thành viên nhóm); (4) Mở khóa toàn bộ mẫu poster cuối mùa (bản miễn phí chỉ có 1 mẫu cơ bản) (APP-25); (5) Ưu đãi vé chung kết mùa: mua sớm {gio_mua_som} giờ trước giờ mở bán công khai và giảm {muc_giam}% cho vé duy nhất mà tài khoản được mua ở mỗi mùa tại mỗi thành phố (giá theo từng sự kiện ở ADM-12, QĐ-41) (APP-36, APP-35). Hộp “Tài khoản Premium được gì?” ở APP-10 tóm tắt đủ 5 nhóm này trong 3 dòng; nút “Mở khóa bằng Premium” mở APP-34 để xem bảng so sánh đầy đủ. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: Tài khoản chưa có Premium (bị khóa) (`secret`)

```html
<div class="screen" style="background:#FFF8EE"><svg width="375" height="300" viewBox="0 0 375 300" style="position:absolute;left:0;top:0"><rect width="375" height="300" fill="#1E2A4A"/><g fill="#FFC83A"><path d="M60 80l3 8 8 3-8 3-3 8-3-8-8-3 8-3z"/><path d="M318 200l2.4 6 6 2.4-6 2.4-2.4 6-2.4-6-6-2.4 6-2.4z"/><circle cx="300" cy="96" r="4"/><circle cx="80" cy="220" r="3.5"/></g><g transform="translate(188 158) rotate(-8)"><path d="M0 -62l18 36.6 40.4 5.9-29.2 28.5 6.9 40.2L0 30.2-36.1 49.2l6.9-40.2-29.2-28.5 40.4-5.9z" fill="#FFC83A" fill-opacity=".22" stroke="#FFC83A" stroke-width="3" stroke-dasharray="7 6"/></g><g transform="translate(164 132)"><rect x="0" y="22" width="48" height="38" rx="9" fill="#FFC83A"/><path d="M10 22v-7a14 14 0 0 1 28 0v7" fill="none" stroke="#FFC83A" stroke-width="7"/><circle cx="24" cy="38" r="4.5" fill="#1E2A4A"/><path d="M24 41v8" stroke="#1E2A4A" stroke-width="4" stroke-linecap="round"/></g></svg><div class="sb" style="color:#FFFFFF"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#FFFFFF"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#FFFFFF"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#FFFFFF"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#FFFFFF"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#FFFFFF" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#FFFFFF"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#FFFFFF" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#FFFFFF"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#FFFFFF" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:0;right:0;top:270px;bottom:0;background:#FFF8EE;border-radius:28px 28px 0 0;padding:20px 24px 0;box-sizing:border-box"><div style="display:flex;gap:6px"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFC83A;color:#1E2A4A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Bí mật</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tem hiếm</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#DDF7EC;color:#109A70;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Có tính điểm</span></div><div style="font-size:23px;font-weight:900;color:#1E2A4A;margin-top:10px">Nhiệm vụ bí mật tuần này</div><div style="margin-top:4px"><div style="height:12px;width:92%;border-radius:6px;background:#EBDCC8;margin-top:9px"></div><div style="height:12px;width:78%;border-radius:6px;background:#EBDCC8;margin-top:9px"></div><div style="height:12px;width:55%;border-radius:6px;background:#EBDCC8;margin-top:9px"></div></div><div style="margin-top:18px;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:14px 16px"><div style="font-size:15.5px;font-weight:900;color:#1E2A4A;margin-bottom:6px">Tài khoản Premium được gì?</div><div style="display:flex;gap:8px;align-items:center;font-size:14px;font-weight:700;color:#1E2A4A;margin-top:6px"><svg width="16" height="16" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>1 nhiệm vụ bí mật mỗi tuần, tính điểm tới +3</div><div style="display:flex;gap:8px;align-items:center;font-size:14px;font-weight:700;color:#1E2A4A;margin-top:6px"><svg width="16" height="16" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>Cả nhóm nhận tem hiếm độc quyền</div><div style="display:flex;gap:8px;align-items:center;font-size:14px;font-weight:700;color:#1E2A4A;margin-top:6px"><svg width="16" height="16" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>Avatar viền vàng, đủ mẫu poster, vé sớm, −20%</div></div></div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div style="font-size:13px;font-weight:750;color:#6A7390;margin-bottom:8px">Từ 49.000đ/tháng hoặc 129.000đ/mùa (3 tháng). Dùng thử 7 ngày.</div><div class="btn-p" style="height:50px">Mở khóa bằng Premium</div></div><div class="hi"></div><span class="pin" style="left:8px;top:150px">1</span><span class="pin" style="left:8px;top:286px">2</span><span class="pin" style="left:340px;top:326px">3</span><span class="pin" style="left:340px;top:362px">4</span><span class="pin" style="left:8px;top:452px">5</span><span class="pin" style="left:8px;top:700px">6</span><span class="pin" style="left:8px;top:742px">7</span></div>
```

### 5.2 Trạng thái: Tài khoản Premium (đã mở khóa) (`secret-open`)

```html
<div class="screen" style="background:#FFF8EE"><svg width="375" height="300" viewBox="0 0 375 300" style="position:absolute;left:0;top:0"><rect width="375" height="300" fill="#FFF4E6"/><g fill="#FFE9D2"><rect x="-10" y="70" width="120" height="80" rx="12"/><rect x="130" y="70" width="110" height="80" rx="12"/><rect x="260" y="70" width="130" height="80" rx="12"/><rect x="-10" y="170" width="120" height="90" rx="12"/><rect x="130" y="170" width="110" height="90" rx="12"/><rect x="260" y="170" width="130" height="90" rx="12"/></g><path d="M150 190c0-14 14-22 30-22 12 0 16 6 28 6 10 0 14 8 14 15 0 14-14 22-32 22-12 0-16-6-26-6-9 0-14-6-14-15z" fill="#BDE6FF"/><path d="M40 96l90-26 120 10 95 40-14 120-120 34-150-20z" fill="#4CB8FF" fill-opacity=".12" stroke="#4CB8FF" stroke-width="3" stroke-dasharray="8 7"/><g transform="translate(188 132)"><rect x="-74" y="-17" width="148" height="34" rx="17" fill="#fff"/><text y="5.5" text-anchor="middle" font-family="Nunito,sans-serif" font-size="14" font-weight="900" fill="#1E2A4A">Bất kỳ đâu ở Hà Nội</text></g></svg><div class="sb"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#1E2A4A"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#1E2A4A"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#1E2A4A"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#1E2A4A"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#1E2A4A" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#1E2A4A"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#1E2A4A" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#1E2A4A"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#1E2A4A" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;right:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="#1E2A4A"><circle cx="5" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="19" cy="12" r="2"/></svg></div><div style="position:absolute;right:68px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M12 15V3.5M7.5 8L12 3.5 16.5 8M5 12.5V19a1.5 1.5 0 0 0 1.5 1.5h11A1.5 1.5 0 0 0 19 19v-6.5"/></svg></div><div style="position:absolute;left:0;right:0;top:270px;bottom:0;background:#FFF8EE;border-radius:28px 28px 0 0;padding:20px 24px 0;box-sizing:border-box"><div style="display:flex;gap:6px;flex-wrap:wrap"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFC83A;color:#1E2A4A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Bí mật</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Tem hiếm</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">Vừa</span><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFF1CC;color:#A37400;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap">+2 điểm</span></div><div style="font-size:23px;font-weight:900;color:#1E2A4A;line-height:1.22;margin-top:10px;letter-spacing:-.01em">Ăn sáng ở một khu chợ chưa từng ghé</div><div style="font-size:14.5px;font-weight:600;color:#6A7390;line-height:1.5;margin-top:6px">Cả nhóm dậy sớm, tìm một khu chợ chưa ai từng tới và ăn sáng ở đó.</div><div style="margin-top:10px"><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="13" height="13" viewBox="-16 -16 32 48"><path d="M0 30 C-5 21 -15 13 -15 0 A15 15 0 1 1 15 0 C15 13 5 21 0 30 Z" fill="#1E2A4A"/><circle r="5.5" fill="#F4EADB"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Khu vực</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Bất kỳ đâu ở Hà Nội</span></div><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Hạn</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">23:59:59 Chủ nhật, 23/11</span></div><div style="height:38px;display:flex;align-items:center;gap:10px"><span style="width:28px;height:28px;border-radius:9px;background:#F4EADB;display:grid;place-items:center;flex:none"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.5"/><path d="M14.5 9.2c-.5-.9-1.4-1.3-2.5-1.3-1.5 0-2.6.8-2.6 1.9 0 2.6 5.4 1.3 5.4 4.2 0 1.2-1.2 2-2.8 2-1.2 0-2.2-.5-2.7-1.4M12 6.5v1.4M12 16.6V18"/></svg></span><span style="font-size:13px;font-weight:800;color:#6A7390;width:68px;flex:none">Chi phí</span><span style="flex:1;font-size:14px;font-weight:800;color:#1E2A4A;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Tùy nhóm</span></div></div></div><div style="position:absolute;left:0;right:0;bottom:0;background:#FFFFFF;box-shadow:0 -1px 0 #F0E4D2;padding:12px 24px 30px"><div style="font-size:13px;font-weight:750;color:#6A7390;margin-bottom:8px">Nhóm Đi Đâu Đó chưa làm. Chụp ảnh kép tại nơi làm nhiệm vụ là xong.</div><div class="btn-p" style="height:50px">Làm nhiệm vụ</div></div><div class="hi"></div><span class="pin" style="left:8px;top:286px">8</span></div>
```

## 6. Mô tả thành phần

> APP-10 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Hình minh họa | Ảnh | Có | Không | Ổ khóa trên nền tối, ngôi sao tem hiếm | Chỉ trang trí. |
| 2 | Các nhãn | Nhãn | Có | Không | “Bí mật”, “Tem hiếm”, “Có tính điểm” | Không hiện độ khó cụ thể khi còn bị khóa. |
| 3 | Tiêu đề | Text | Có | Không | “Nhiệm vụ bí mật tuần này” |  |
| 4 | Nội dung bị che | Khối giữ chỗ | Có | Không | 3 dòng xám | Thể hiện nội dung đã bị ẩn (BR-03). |
| 5 | Hộp quyền lợi | Ô thông tin | Có | Không | “Tài khoản Premium được gì?”: mở nhiệm vụ bí mật mỗi tuần; nhận tem hiếm; avatar viền vàng có huy hiệu vương miện; mua vé chung kết sớm và giảm giá; mở khóa toàn bộ mẫu poster |  |
| 6 | Dòng giá | Text | Có | Không | “Từ {gia_thang}/tháng hoặc {gia_3_thang} cho 3 tháng” | Kèm dòng phụ “Dùng thử {ngay_dung_thu} ngày”. Giá đọc trực tiếp từ App Store / Google Play (QĐ-41, GT-050); ADM-11 chỉ hiển thị lại để tham chiếu (MSG-10-01). |
| 7 | Nút “Mở khóa bằng Premium” | Nút chính | Có | Không | “Mở khóa bằng Premium” | Mở APP-34 (hoặc MSG-10-02 khi chưa có nhóm). |
| 8 | Nhãn bí mật trên APP-09 | Nhãn | Khi tài khoản có Premium | Không | “Bí mật”, “Tem hiếm”, độ khó, điểm | Đặt trước nhãn độ khó và điểm ở APP-09. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Bấm “Mở khóa bằng Premium” | Có nhóm | Mở APP-34 để mua gói cho tài khoản. |
| AC-02 | Bấm “Mở khóa bằng Premium” | Chưa có nhóm | Hiện MSG-10-02. |
| AC-03 | Bấm quay lại / Back | Bất kỳ | Về APP-07. |

## 8. Kiểm tra dữ liệu

| Mã | Nội dung kiểm tra | Điều kiện hợp lệ | Khi không hợp lệ |
| --- | --- | --- | --- |
| V-01 | Có nhiệm vụ bí mật | Thành phố có nhiệm vụ bí mật tuần này. | MSG-10-03 |
| V-02 | Có nhóm | Người dùng có nhóm đang chọn. | MSG-10-02 |
| V-03 | Tài khoản có Premium | Nếu có thì mở APP-09 thay vì APP-10. |  |

## 9. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-10-01 | Thông báo | Dòng trên nút |  | Từ {giá tháng}/tháng hoặc {giá mùa}/mùa (3 tháng). Dùng thử {số ngày} ngày. |  |
| MSG-10-02 | Thông báo | Popup | Bạn chưa có nhóm | Nhiệm vụ bí mật vẫn phải làm cùng nhóm. Bạn tạo hoặc vào một nhóm trước nhé. | Để sau, Tạo nhóm |
| MSG-10-03 | Thông báo | Popup | Tuần này không có nhiệm vụ bí mật | Bạn quay lại vào tuần sau nhé. | Đã hiểu |
| MSG-10-04 | Lỗi | Banner đầu màn hình — dùng MSG-47-01 của APP-47 (không khóa app) | Mất kết nối mạng | Bạn kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại nhé. | Thử lại, × |

## 10. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Có nhiệm vụ bí mật tuần này hay không (không kèm nội dung với tài khoản chưa có Premium), trạng thái Premium của tài khoản. |
| Cửa hàng ứng dụng | Giá {gia_thang}, {gia_3_thang} và số ngày dùng thử {ngay_dung_thu} (QĐ-41, GT-050). |

## 11. Yêu cầu phi chức năng riêng

- Nội dung nhiệm vụ bí mật chỉ được máy chủ trả về cho tài khoản Premium (BR-03, BR-05).

## 12. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| secret_locked_view | Mở APP-10 | Có nhóm hay không |
| secret_unlock_tap | Bấm “Mở khóa bằng Premium” | Có nhóm hay không |

## 13. Màn hình liên quan

- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-34 – Giới thiệu Premium (file `APP-34.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)
- ADM-05 – Lịch phát hành tuần (file `ADM-05.md`)

# APP-34 – Giới thiệu Premium

> Tài liệu đặc tả cho lập trình FE + BE, xuất từ SRS GoTogether (Baseline v1.2, xuất ngày 30/11/2026).
> **Đọc kèm file `GoTogether_00_Quy-tac-chung.md`** (bộ nhận diện, CSS wireframe, quy ước mã, yêu cầu phi chức năng, quyết định QĐ). Khi hai file mâu thuẫn: file màn hình này thắng cho phạm vi màn hình; quyết định QĐ mới hơn thắng quyết định cũ.

- **Nền tảng:** App người dùng (mobile)
- **Phân hệ:** Voucher, Premium và vé
- **Màn hình làm gì:** Giới thiệu và bán gói Premium cá nhân bằng In-App Purchase.
- **Thành phần chính:** Bảng so sánh Miễn phí / Premium, Gói tháng {gia_thang} hoặc Gói 3 tháng (90 ngày) {gia_3_thang}, dùng thử {ngay_dung_thu} ngày (giá đọc từ cửa hàng), nút Khôi phục giao dịch.
- **Ghi chú từ danh sách màn hình:** Mua qua App Store / Google Play thật, máy chủ xác thực biên nhận (QĐ-54); không qua APP-35. Vòng đời 6 trạng thái: Dùng thử, Hiệu lực, Đã hủy còn hạn, Gia hạn lỗi, Hết hạn, Hoàn tiền.
- **Phiên bản SRS:** 1.2 · Phát triển sau (QĐ-65) – Cập nhật theo review SRS v1.1 (QĐ-54, GT-015, GT-016, GT-044, GT-048, GT-056) · cập nhật 30/11/2026

> ⚠️ **PHÁT TRIỂN SAU (QĐ-65).** Tạm hoãn sang giai đoạn sau theo QĐ-65 (chức năng liên quan đến tiền). Đặc tả bên dưới được giữ nguyên để phát triển sau, không xóa. Ở MVP: không bán Premium, không hiện màn hình này và mọi lối vào (banner Premium ở APP-07, mục Premium ở APP-40, “Gói Premium của tôi” ở APP-42, mẫu poster khóa ở APP-25).
> Không code chức năng thu tiền / hoàn tiền của màn hình này ở MVP. Chỉ làm phần ghi trong câu “Ở MVP” (nếu có) và để chỗ nối sẵn.

## 0. Checklist cho lập trình

**Front-end (mobile app)**

- Dựng UI giống wireframe ở mục Thiết kế màn hình: đúng bố cục, màu, chữ, khoảng cách, bo góc (HTML gốc có trong file này, CSS ở file Quy tắc chung).
- Số xanh trên wireframe (class `pin`) chỉ là chú thích, ứng với cột STT ở Mô tả thành phần; không đưa vào app.
- Mỗi wireframe (caption) là một trạng thái của màn hình: phải dựng đủ.
- Mọi mục trong Mô tả hành động (AC-xx) phải có xử lý.
- Mọi thông báo dùng đúng mã MSG, đúng cách hiển thị, tiêu đề, nội dung, nút.
- Hiển thị và chặn thao tác theo các quy tắc / kiểm tra: BR-01, BR-02, BR-03, BR-04, BR-05, BR-06, BR-07, BR-08, BR-09.

**Back-end (API, dữ liệu)**

- Kiểm tra lại ở máy chủ mọi điều liên quan đến dữ liệu, quyền, thời gian và giới hạn; không tin dữ liệu từ app.
- Trả mã lỗi để FE hiện đúng MSG tương ứng.
- Lưu và đọc đúng các nguồn ở mục Dữ liệu sử dụng; ghi sự kiện ở mục Sự kiện đo lường.
- Quy tắc SRS ghi rõ phía máy chủ (bắt buộc làm ở BE): BR-03, BR-07.

**Kiểm thử:** mỗi tiêu chí AT-xx ở mục Tiêu chí nghiệm thu là ít nhất 1 test tự động (tên test chứa mã AT). Ghi mã BR / V / AC / MSG trong comment ở chỗ code xử lý quy tắc đó.

## 1. Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Mã màn hình | APP-34 |
| Tên màn hình | Giới thiệu Premium |
| Phân hệ | Voucher, Premium và vé |
| Nền tảng | App iOS, Android (chỉ hướng dọc) |
| Người dùng | Tài khoản chưa có Premium (hoặc đang có, để xem trạng thái gói) |
| Màn hình trước | APP-10, APP-07 (banner), APP-25 (mẫu poster khóa), APP-40, APP-42 (Gói Premium của tôi) |
| Màn hình tiếp theo | Hộp thoại mua hàng của App Store / Google Play (In-App Purchase, không qua APP-35); mua xong quay lại màn hình đã mở APP-34 (APP-10 → APP-09, APP-25, APP-42) |
| Màn hình liên quan | ADM-11 Gói Premium |
| Thiết kế | Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau |

## 2. Mô tả nghiệp vụ

APP-34 giới thiệu gói Premium và bán gói trực tiếp qua In-App Purchase của App Store / Google Play (QĐ-54); thanh toán Premium không đi qua APP-35 (APP-35 chỉ còn thanh toán vé). Mở từ thẻ nhiệm vụ bí mật đang khóa (APP-10), từ Cài đặt (APP-42) hoặc từ màn chọn mẫu poster (APP-25).

Premium là gói của từng tài khoản cá nhân, không phải của nhóm. Một nhóm có thể có người mua, người không; nhóm vẫn chơi bình thường (QĐ-05).

**Điều kiện trước**

- Người dùng đã đăng nhập. Không bắt buộc có nhóm vì Premium là gói cá nhân.

**Sự kiện kích hoạt**

- Bấm các lối vào Premium.

**Kết quả sau khi hoàn thành**

- Mua hoặc khôi phục thành công: máy chủ đã xác thực biên nhận với cửa hàng và mở quyền lợi theo trạng thái ở bảng vòng đời (BR-07); app hiện toast MSG-34-03 và quay lại màn hình trước.

## 3. Luồng xử lý

### Luồng chính

1. Hiển thị bảng so sánh Miễn phí / Premium gồm đủ 5 nhóm quyền lợi ở BR-02 và 2 gói đọc giá từ cửa hàng: Gói tháng {gia_thang}/tháng hoặc Gói 3 tháng (90 ngày) {gia_3_thang}, mặc định Gói 3 tháng, kèm nhãn “Tiết kiệm {phan_tram_tiet_kiem}%” tính từ 2 giá (QĐ-56). Không có bước chọn nhóm áp dụng vì gói tính theo tài khoản.
2. Nút chính “Dùng thử {ngay_dung_thu} ngày miễn phí” nếu tài khoản cửa hàng đang dùng còn quyền dùng thử (do cửa hàng xác định), nếu không là “Đăng ký {giá gói đang chọn}”.
3. Bấm nút: app mở hộp thoại mua của cửa hàng (StoreKit trên iOS, Google Play Billing trên Android).
4. Cửa hàng xử lý thanh toán và trả biên nhận (receipt / purchase token). App gửi biên nhận lên máy chủ.
5. Máy chủ xác thực biên nhận trực tiếp với Apple (App Store Server API) hoặc Google (Google Play Developer API), ghi trạng thái gói theo BR-07, mở quyền lợi. App hiện toast MSG-34-03 và quay lại màn hình trước.

### Luồng thay thế – A1. Tài khoản đã có Premium

1. Hiện trạng thái gói theo bảng vòng đời (BR-07), ví dụ “Bạn đang dùng Premium đến {ngày}”, nút “Quản lý gói” mở trang quản lý đăng ký của cửa hàng ứng dụng.

### Luồng thay thế – A2. Khôi phục giao dịch

1. Bấm “Khôi phục giao dịch” (có ở APP-34 và APP-42): app gọi chức năng khôi phục của cửa hàng, gửi các biên nhận nhận được lên máy chủ để xác thực.
2. Có gói còn hiệu lực: cập nhật trạng thái, hiện MSG-34-03. Không có giao dịch nào: MSG-34-04. Gói đang gắn với tài khoản GoTogether khác: MSG-34-07 (BR-09).

### Luồng thay thế – A3. Hủy hộp thoại mua

1. Người dùng đóng hộp thoại của cửa hàng: ở lại APP-34, không báo lỗi.

### Luồng ngoại lệ – E1. Lỗi mạng (gộp E1, E4 cũ, GT-056)

1. Hiện banner MSG-47-01 ở đầu màn hình (QĐ-16). Phần chữ giới thiệu và bảng so sánh đóng gói sẵn trong app nên vẫn hiện; khối giá hiện “Đang cập nhật giá” (MSG-34-02) và nút mua tạm khóa vì thiếu giá, không phải vì dò thấy mất mạng (BR-14 của APP-47). Máy chủ lỗi thì dùng banner MSG-47-08.

### Luồng ngoại lệ – E2. Không đọc được giá từ cửa hàng ứng dụng

1. Ẩn con số giá, hiện “Đang cập nhật giá” và nút “Thử lại” (MSG-34-02). Không cho bấm mua khi chưa có giá.

### Luồng ngoại lệ – E3. Tài khoản đang có gói còn hiệu lực

1. Thay khối mua bằng khối trạng thái gói và nút “Quản lý trong cửa hàng ứng dụng” (BR-07).

### Luồng ngoại lệ – E4. Giao dịch đang chờ xử lý

1. Cửa hàng báo giao dịch đang chờ (pending, ví dụ chờ người quản lý gia đình duyệt hoặc chờ thanh toán): hiện MSG-34-05, chưa mở quyền lợi; khi cửa hàng báo hoàn tất, máy chủ nhận thông báo từ cửa hàng và mở quyền lợi.

### Luồng ngoại lệ – E5. Máy chủ không xác thực được biên nhận

1. Biên nhận không hợp lệ hoặc cửa hàng không phản hồi: hiện MSG-34-06; app thử gửi lại biên nhận ở lần mở app kế tiếp. Không mở quyền lợi khi chưa xác thực.

### Luồng ngoại lệ – E6. Danh sách trống (trạng thái rỗng)

1. Chưa đọc được bảng giá từ cửa hàng: ẩn số tiền, hiện MSG-34-02 (E2).

## 4. Quy tắc nghiệp vụ

| Mã | Quy tắc |
| --- | --- |
| BR-01 | Premium tính theo tài khoản cá nhân, không mua chung theo nhóm (QĐ-05). Có 2 gói: Gói tháng và Gói 3 tháng (90 ngày) (đổi tên từ “gói mùa” vì mùa chơi là 84 ngày, QĐ-56). Giá {gia_thang}, {gia_3_thang} và số ngày dùng thử {ngay_dung_thu} do App Store / Google Play quyết định (cài trong App Store Connect / Google Play Console); app đọc từ cửa hàng để hiển thị, không ghi cứng; ADM-11 chỉ hiển thị lại để tham chiếu, không đổi được giá (QĐ-41). Nhãn “Tiết kiệm {phan_tram_tiet_kiem}%” do app tính từ 2 giá đọc được. Mỗi tài khoản cửa hàng dùng thử 1 lần (do cửa hàng quyết định). |
| BR-02 | Quyền lợi của gói Premium cá nhân (thống nhất ở APP-10, APP-34, APP-35 và bảng so sánh): (1) Mở khóa 1 nhiệm vụ bí mật mỗi tuần, tính điểm xếp hạng như nhiệm vụ thường theo độ khó, tối đa +3 điểm; hoàn thành cùng nhóm thì toàn bộ thành viên nhóm lúc đó đều nhận tem hiếm vào Hộ chiếu (APP-10); (2) Nhận tem hiếm độc quyền khi hoàn thành nhiệm vụ bí mật; (3) Avatar có khung viền vàng nổi bật và huy hiệu vương miện ở góc trên bên phải (hiển thị tại tab Tôi và danh sách thành viên nhóm); (4) Mở khóa toàn bộ mẫu poster cuối mùa (bản miễn phí chỉ có 1 mẫu cơ bản) (APP-25); (5) Ưu đãi vé chung kết mùa: mua sớm {gio_mua_som} giờ trước giờ mở bán công khai và được giảm {muc_giam}% cho vé duy nhất mà tài khoản được mua ở mỗi mùa tại mỗi thành phố; số giờ mua sớm và mức giảm cấu hình theo từng sự kiện ở ADM-12 (APP-36, APP-35, QĐ-41). |
| BR-03 | Thanh toán Premium là In-App Purchase thật qua App Store / Google Play (QĐ-54), tách khỏi APP-35; gói tự gia hạn, người dùng hủy trong cài đặt cửa hàng. Máy chủ là nguồn sự thật duy nhất về trạng thái gói: xác thực mọi biên nhận với Apple / Google, nhận thông báo máy chủ của cửa hàng (App Store Server Notifications, Google Real-time Developer Notifications) để cập nhật gia hạn, hủy, gia hạn lỗi, hoàn tiền. App không tự mở quyền lợi khi chưa có xác thực của máy chủ và không tự hủy gói thay người dùng. |
| BR-04 | Gói đi theo tài khoản. Người dùng rời nhóm, bị xóa khỏi nhóm hoặc nhóm giải tán thì gói vẫn còn hiệu lực và dùng tiếp được cho nhóm mới. Không có trường hợp phải hoàn tiền vì đổi nhóm. |
| BR-05 | Khi quyền lợi kết thúc (trạng thái Hết hạn hoặc Hoàn tiền ở BR-07): giữ nguyên tem hiếm và poster đã tạo; mất các quyền lợi mới; mẫu poster Premium bị khóa lại nhưng poster đã xuất vẫn giữ. Nhiệm vụ bí mật của tuần hiện tại: lượt đã check-in hợp lệ trước thời điểm kết thúc vẫn hoàn thành được (BR-08 của APP-19); chưa check-in thì khóa ngay. “Đã hủy còn hạn” vẫn giữ đủ quyền lợi tới ngày hết hạn. |
| BR-06 | Xóa tài khoản không tự hủy gói trên cửa hàng. APP-42 phải nhắc người dùng tự hủy gia hạn trước khi xóa tài khoản (MSG-42-04). |
| BR-07 | Vòng đời gói Premium có 6 trạng thái (bảng ngay dưới, QĐ-54). Máy chủ cập nhật trạng thái từ thông báo của cửa hàng; app đọc lại trạng thái từ máy chủ mỗi lần mở app và sau khi khôi phục giao dịch. |
| BR-08 | Dùng thử và ưu đãi vé (GT-016): tài khoản đang Dùng thử được hưởng quyền lợi như Hiệu lực, gồm mua vé sớm và giảm giá vé. Nếu người dùng hủy dùng thử (gói không chuyển sang trả phí) sau khi đã mua vé giá ưu đãi: vé đã mua giữ nguyên (không thu hồi chênh lệch vì vé không hoàn tiền và cửa hàng không cho thu thêm), nhưng tài khoản bị gắn cờ “đã hưởng ưu đãi vé bằng dùng thử”; từ đó ưu đãi vé chỉ áp dụng khi gói ở trạng thái Hiệu lực (đã trả phí), không áp dụng cho các lần dùng thử sau. |
| BR-09 | Một gói trên cửa hàng chỉ gắn với 1 tài khoản GoTogether tại một thời điểm. Khôi phục giao dịch trên tài khoản GoTogether khác thì báo MSG-34-07, không chuyển gói. |

### Bảng vòng đời gói Premium (BR-07, QĐ-54)

| Trạng thái | Khi nào | Quyền lợi và chuyển trạng thái |
| --- | --- | --- |
| Dùng thử | Đăng ký lần đầu, còn quyền dùng thử của cửa hàng | Đủ quyền lợi (gồm ưu đãi vé, BR-08). Hết dùng thử thì cửa hàng tự thu tiền → Hiệu lực; hủy trước khi hết → Hết hạn khi hết thời gian dùng thử. |
| Hiệu lực | Đã thanh toán, đang trong kỳ | Đủ quyền lợi. Tới kỳ gia hạn: thu tiền được → giữ Hiệu lực; thu lỗi → Gia hạn lỗi. |
| Đã hủy còn hạn | Người dùng tắt tự gia hạn trong cửa hàng | Giữ đủ quyền lợi tới hết kỳ đã trả, rồi → Hết hạn. Bật lại tự gia hạn → Hiệu lực. |
| Gia hạn lỗi | Cửa hàng chưa thu được tiền gia hạn (thẻ hết hạn, không đủ tiền) | Giữ quyền lợi trong thời gian ân hạn của cửa hàng (grace period); thu được → Hiệu lực; hết ân hạn → Hết hạn. Gửi thông báo luôn gửi (APP-39). |
| Hết hạn | Hết kỳ mà không gia hạn | Mất quyền lợi mới theo BR-05. Gửi thông báo luôn gửi “Gói Premium đã hết hạn”. |
| Hoàn tiền | Apple / Google hoàn tiền giao dịch (người dùng yêu cầu với cửa hàng) | Thu hồi quyền lợi ngay theo BR-05 (như Hết hạn), ghi nhận ở ADM-13, gửi thông báo luôn gửi “Gói Premium đã được hoàn tiền”. |

## 5. Thiết kế màn hình (wireframe)

UI phải giống các wireframe dưới đây. Khung máy 391×829 px (viền 8 px), vùng màn hình bo góc 48 px; CSS các class (`screen`, `sb`, `hi`, `btn-p`, `btn-s`, `dlg`…) nằm trong file Quy tắc chung. Để xem trước: dán HTML vào trong `<div class="device">…</div>` cùng CSS đó.

### 5.1 Trạng thái: Giới thiệu gói (`premium`)

```html
<div class="screen" style="background:#FFF8EE"><div style="position:absolute;left:0;right:0;top:0;height:244px;background:#1E2A4A"></div><div class="sb" style="color:#fff"><span>9:41</span><span class="sb-r"><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx="1" fill="#fff"/><rect x="5" y="5.5" width="3" height="6.5" rx="1" fill="#fff"/><rect x="10" y="3" width="3" height="9" rx="1" fill="#fff"/><rect x="15" y="0" width="3" height="12" rx="1" fill="#fff"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M1 4.2a10.5 10.5 0 0 1 14 0M3.5 6.9a7 7 0 0 1 9 0M6 9.5a3.4 3.4 0 0 1 4 0" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round"/><circle cx="8" cy="11" r="1" fill="#fff"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".6" y=".6" width="22.8" height="11.8" rx="3.4" fill="none" stroke="#fff" stroke-opacity=".45" stroke-width="1.2"/><rect x="2.4" y="2.4" width="17" height="8.2" rx="2" fill="#fff"/><path d="M25 4.3v4.4c.9-.3 1.5-1.2 1.5-2.2s-.6-1.9-1.5-2.2z" fill="#fff" fill-opacity=".45"/></svg></span></div><div style="position:absolute;left:16px;top:54px;width:44px;height:44px;border-radius:50%;background:#FFFFFF;box-shadow:0 2px 8px rgba(30,42,74,.12);display:grid;place-items:center"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1E2A4A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg></div><div style="position:absolute;left:24px;right:24px;top:108px;color:#fff"><div style="display:inline-flex"><span style="height:26px;padding:0 10px;border-radius:13px;background:#FFC83A;color:#1E2A4A;font-size:12.5px;font-weight:900;display:inline-flex;align-items:center;white-space:nowrap"><svg width="12" height="12" viewBox="0 0 20 20" style="margin-right:3px"><path d="M10 1.5l2.5 5.2 5.7.8-4.1 4 1 5.7L10 14.5 4.9 17.2l1-5.7-4.1-4 5.7-.8z" fill="#1E2A4A"/></svg>Premium</span></div><div style="font-size:25px;font-weight:900;margin-top:6px;line-height:1.15">Tài khoản Premium</div><div style="font-size:14px;font-weight:650;opacity:.85;margin-top:4px;line-height:1.4">Gói của riêng tài khoản bạn, đổi nhóm vẫn giữ nguyên. Từ 49.000đ/tháng hoặc 129.000đ/mùa (3 tháng).</div></div><div style="position:absolute;left:24px;top:256px;width:327px;border-radius:20px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:2px 14px 4px"><div style="display:flex;height:30px;align-items:center;font-size:12px;font-weight:900;color:#6A7390"><span style="flex:1.7">Quyền lợi</span><span style="flex:.9;text-align:center">Miễn phí</span><span style="flex:.9;text-align:center;color:#A37400">Premium</span></div><div style="display:flex;align-items:center;min-height:34px;border-top:1.5px solid #F0E4D2;font-size:12.5px;font-weight:750;color:#1E2A4A;line-height:1.25"><span style="flex:1.7;padding:4px 0">1 nhiệm vụ bí mật mỗi tuần (tối đa +3 điểm)</span><span style="flex:.9;text-align:center;color:#6A7390">—</span><span style="flex:.9;text-align:center;font-weight:900"><svg width="18" height="18" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></span></div><div style="display:flex;align-items:center;min-height:34px;border-top:1.5px solid #F0E4D2;font-size:12.5px;font-weight:750;color:#1E2A4A;line-height:1.25"><span style="flex:1.7;padding:4px 0">Tem hiếm độc quyền, cả nhóm cùng nhận</span><span style="flex:.9;text-align:center;color:#6A7390">—</span><span style="flex:.9;text-align:center;font-weight:900"><svg width="18" height="18" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></span></div><div style="display:flex;align-items:center;min-height:34px;border-top:1.5px solid #F0E4D2;font-size:12.5px;font-weight:750;color:#1E2A4A;line-height:1.25"><span style="flex:1.7;padding:4px 0">Avatar viền vàng có vương miện</span><span style="flex:.9;text-align:center;color:#6A7390">—</span><span style="flex:.9;text-align:center;font-weight:900"><svg width="18" height="18" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></span></div><div style="display:flex;align-items:center;min-height:34px;border-top:1.5px solid #F0E4D2;font-size:12.5px;font-weight:750;color:#1E2A4A;line-height:1.25"><span style="flex:1.7;padding:4px 0">Mẫu poster cuối mùa</span><span style="flex:.9;text-align:center;color:#6A7390">1 mẫu</span><span style="flex:.9;text-align:center;font-weight:900">Tất cả</span></div><div style="display:flex;align-items:center;min-height:34px;border-top:1.5px solid #F0E4D2;font-size:12.5px;font-weight:750;color:#1E2A4A;line-height:1.25"><span style="flex:1.7;padding:4px 0">Mua vé chung kết sớm 48 giờ</span><span style="flex:.9;text-align:center;color:#6A7390">—</span><span style="flex:.9;text-align:center;font-weight:900"><svg width="18" height="18" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="#2ED3A0"/><path d="M6 10.2l2.6 2.6L14 7.4" stroke="#fff" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></span></div><div style="display:flex;align-items:center;min-height:34px;border-top:1.5px solid #F0E4D2;font-size:12.5px;font-weight:750;color:#1E2A4A;line-height:1.25"><span style="flex:1.7;padding:4px 0">Giảm 20% vé chung kết (vé của mùa tại mỗi thành phố)</span><span style="flex:.9;text-align:center;color:#6A7390">—</span><span style="flex:.9;text-align:center;font-weight:900">−20%</span></div></div><div style="position:absolute;left:24px;top:580px;width:327px;display:flex;gap:10px"><div style="flex:1;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 1.5px #F0E4D2;padding:10px 14px;position:relative"><div style="font-size:13px;font-weight:800;color:#6A7390">Theo tháng</div><div style="font-size:20px;font-weight:900;color:#1E2A4A">49.000đ</div><div style="font-size:12px;font-weight:750;color:#6A7390">/tài khoản/tháng</div></div><div style="flex:1;border-radius:18px;background:#FFFFFF;box-shadow:inset 0 0 0 3px #FF5A47;padding:10px 14px;position:relative"><span style="position:absolute;top:-10px;right:10px;height:22px;padding:0 8px;border-radius:11px;background:#FF5A47;color:#fff;font-size:11px;font-weight:900;display:grid;place-items:center">Tiết kiệm 12%</span><div style="font-size:13px;font-weight:800;color:#6A7390">Theo mùa</div><div style="font-size:20px;font-weight:900;color:#1E2A4A">129.000đ</div><div style="font-size:12px;font-weight:750;color:#6A7390">/3 tháng</div></div></div><div class="btn-p" style="position:absolute;left:24px;top:676px;width:327px;height:50px">Dùng thử 7 ngày miễn phí</div><div style="position:absolute;left:24px;right:24px;top:734px;text-align:center;font-size:12px;font-weight:700;color:#6A7390">Sau 7 ngày tự gia hạn 129.000đ/mùa. Hủy bất cứ lúc nào.</div><div class="hi"></div><span class="pin" style="left:330px;top:140px">1</span><span class="pin" style="left:4px;top:262px">2</span><span class="pin" style="left:4px;top:590px">3</span><span class="pin" style="left:4px;top:686px">4</span><span class="pin" style="left:340px;top:760px">5</span></div>
```

## 6. Mô tả thành phần

> APP-34 không có ô nhập liệu.

| STT | Thành phần | Loại | Luôn hiển thị | Người dùng sửa được | Nội dung / giá trị mặc định | Mô tả |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Đầu trang | Nhãn + text | Có | Không | “Tài khoản Premium”; “Gói của riêng tài khoản bạn, đổi nhóm vẫn giữ nguyên. Từ {gia_thang}/tháng hoặc {gia_3_thang} cho 3 tháng.” | Mô tả tối đa 3 dòng, nằm gọn trong khối đầu trang màu tối; khối đầu trang cao theo nội dung, không đè lên bảng so sánh. |
| 2 | Bảng so sánh | Bảng 3 cột (Quyền lợi / Miễn phí / Premium) | Có | Không | 6 dòng: Nhiệm vụ bí mật 1/tuần (tối đa +3 điểm); Tem hiếm độc quyền; Avatar có khung viền vàng nổi bật và huy hiệu vương miện ở góc trên bên phải (tab Tôi, danh sách thành viên nhóm); Mẫu poster cuối mùa (1 mẫu cơ bản / Tất cả); Mua vé chung kết sớm (số giờ theo từng sự kiện); Giảm giá vé chung kết (mức giảm theo từng sự kiện, vé của mùa tại mỗi thành phố) | Nội dung đúng theo BR-02. Không ghi cứng số giờ, mức giảm vì cấu hình riêng từng sự kiện ở ADM-12. |
| 3 | Chọn gói | 2 thẻ chọn 1 | Có | Có | Gói 3 tháng (90 ngày) | Gói tháng {gia_thang}; Gói 3 tháng {gia_3_thang} kèm nhãn “Tiết kiệm {phan_tram_tiet_kiem}%”. |
| 4 | Nút chính | Nút | Có | Không | “Dùng thử {ngay_dung_thu} ngày miễn phí” / “Đăng ký {giá}” | Mở hộp thoại mua của cửa hàng. |
| 5 | Dòng điều khoản | Text | Có | Không | Tự gia hạn, hủy bất cứ lúc nào trong cài đặt App Store / Google Play |  |
| 6 | Liên kết “Khôi phục giao dịch” | Nút chữ | Có | Không | “Khôi phục giao dịch” | A2. Bắt buộc theo quy định của App Store. |

## 7. Mô tả hành động

| Mã | Hành động | Điều kiện | Kết quả |
| --- | --- | --- | --- |
| AC-01 | Chọn gói | Bất kỳ | Đổi gói. |
| AC-02 | Bấm nút chính | Có giá, chưa có gói | Mở hộp thoại mua của cửa hàng; xử lý theo luồng chính, A3, E4, E5. |
| AC-03 | Bấm “Khôi phục giao dịch” | Bất kỳ | A2. |

## 8. Thông báo

| Mã | Loại | Cách hiển thị | Tiêu đề | Nội dung | Nút |
| --- | --- | --- | --- | --- | --- |
| MSG-34-01 | (đã bỏ) | Dùng banner MSG-47-01 của APP-47 (QĐ-16, GT-056) |  |  |  |
| MSG-34-02 | Lỗi | Khối thay chỗ giá | Đang cập nhật giá | Chưa đọc được giá từ cửa hàng ứng dụng. | Thử lại |
| MSG-34-03 | Thông báo | Toast, tự ẩn sau 3 giây |  | Premium đã sẵn sàng. Chúc nhóm bạn đi chơi vui! |  |
| MSG-34-04 | Thông báo | Toast |  | Không tìm thấy giao dịch Premium nào để khôi phục. |  |
| MSG-34-05 | Thông báo | Khối trạng thái thay khối mua | Giao dịch đang chờ xử lý | Cửa hàng ứng dụng đang xử lý giao dịch. Quyền lợi Premium sẽ mở ngay khi giao dịch hoàn tất. |  |
| MSG-34-06 | Lỗi | Popup | Chưa xác nhận được giao dịch | GoTogether chưa xác nhận được giao dịch với cửa hàng. Bạn không bị trừ tiền thêm; app sẽ tự thử lại. Cần hỗ trợ: hotro@gotogether.vn. | Đã hiểu |
| MSG-34-07 | Lỗi | Popup | Gói đang dùng cho tài khoản khác | Gói Premium trên cửa hàng này đang gắn với một tài khoản GoTogether khác. | Đã hiểu |

## 9. Dữ liệu sử dụng

| Nguồn | Dữ liệu |
| --- | --- |
| Máy chủ | Quyền lợi (ADM-11), trạng thái Premium của tài khoản theo 6 trạng thái (BR-07), biên nhận đã xác thực, mã giao dịch gốc (original transaction ID / purchase token), cờ “đã hưởng ưu đãi vé bằng dùng thử” (BR-08). |
| Cửa hàng ứng dụng | Giá {gia_thang}, {gia_3_thang}, quyền dùng thử {ngay_dung_thu}; hộp thoại mua; khôi phục giao dịch; thông báo máy chủ về gia hạn, hủy, hoàn tiền. |

## 10. Yêu cầu phi chức năng riêng

- Giá đọc từ cửa hàng ứng dụng, không ghi cứng trong app, để đổi giá không cần cập nhật bản mới. Đổi giá thực hiện trên App Store Connect / Google Play Console, không phải trên Web admin (QĐ-41).

## 11. Sự kiện đo lường

| Tên sự kiện | Khi nào ghi nhận | Thông tin kèm theo |
| --- | --- | --- |
| premium_view | Mở APP-34 | Nguồn mở |
| premium_continue | Bấm nút chính | Gói, dùng thử hay không |

## 12. Câu hỏi mở (chưa chốt, không tự đoán khi code)

1. Có làm gói tặng cho người khác (gift) không? Hiện chưa thuộc phạm vi.

## 13. Màn hình liên quan

- APP-10 – Nhiệm vụ bí mật (file `APP-10.md`)
- APP-07 – Trang chủ (Tuần này) (file `APP-07.md`)
- APP-25 – Poster cuối mùa (file `APP-25.md`)
- APP-40 – Hồ sơ cá nhân (file `APP-40.md`)
- APP-42 – Cài đặt (file `APP-42.md`)
- APP-35 – Thanh toán vé (giả lập) (file `APP-35.md`)
- APP-09 – Chi tiết nhiệm vụ (file `APP-09.md`)
- ADM-11 – Gói Premium (phát triển sau, QĐ-65) (file `ADM-11.md`)
- APP-39 – Thông báo (file `APP-39.md`)
- ADM-13 – Đơn hàng (file `ADM-13.md`)

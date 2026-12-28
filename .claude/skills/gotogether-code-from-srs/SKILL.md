---
name: "gotogether-code-from-srs"
description: "Dùng khi code một chức năng GoTogether (FE và/hoặc BE) từ file APP-xx.md / ADM-xx.md và GoTogether_00_Quy-tac-chung.md xuất từ SRS."
---

# Code một chức năng GoTogether từ SRS (.md)

Bộ tài liệu đầu vào được xuất từ SRS GoTogether (nút “Tải … .md” trên từng trang SRS):
- `GoTogether_00_Quy-tac-chung.md`: design tokens, CSS wireframe, quy ước mã, Web admin, quy ước chung, danh sách màn hình, luồng, NFR, quyết định QĐ, hạng mục hoãn.
- `APP-xx.md` / `ADM-xx.md`: đặc tả đầy đủ của 1 màn hình (checklist FE/BE, thông tin, luồng, BR, wireframe HTML, thành phần, hành động AC, kiểm tra V, thông báo MSG, tiêu chí AT, dữ liệu, NFR riêng, sự kiện, câu hỏi mở, màn hình liên quan).

## Bước 0 – Đủ tài liệu chưa
1. Trong repo, SRS nằm ở `docs/srs/`: `GoTogether_00_Quy-tac-chung.md` và file màn hình `APP-xx.md` / `ADM-xx.md`. Đọc từ đây, không code từ trí nhớ hay đoán.
2. Mục “Màn hình liên quan” cần dữ liệu / điều hướng của màn hình khác: mở thêm file `.md` của màn hình đó trong `docs/srs/`.
3. Stack đã chốt (xem `CLAUDE.md`): Flutter + Riverpod (app), Next.js (web admin), Spring Boot + PostgreSQL (backend). Lược đồ dữ liệu ở `docs/architecture/database-v1.md`, quy ước ở `docs/conventions/`. Dùng đúng cấu trúc thư mục, quy ước đặt tên đang có trong repo.

## Chiến lược ưu tiên MVP (API + Mobile App trước, Web Admin sau)
- **Thứ tự ưu tiên:** Code Backend API (`/public`, `/auth`, `/app`) và Mobile App (`APP-xx`) trước; Web Admin (`ADM-xx`) làm sau (ngoại lệ: trang công khai `/delete-account` `ADM-24` cần có trước khi phát hành store).
- **Giữ tương thích sẵn cho Web Admin sau này:**
  - Khi code DB/entity/service cho App, giữ đúng lược đồ trong `docs/architecture/database-v1.md` và đọc tham số vận hành qua `SystemParameterApi` + `ParamKey` (ADM-22), không ghi cứng để về sau làm `ADM-xx` không phải sửa lại bảng hay logic.
  - Cập nhật đồng bộ `contracts/openapi/gotogether-api.yaml` và `contracts/messages/msg-catalog.json` khi thêm API/MSG mới, để `admin-web` sau này chỉ cần chạy `node scripts/gen-api.mjs` và `node scripts/gen-messages.mjs`.
- **Test E2E các luồng App có điểm chạm từ Admin** (duyệt đề xuất `ADM-06/07`, xử lý báo cáo / khóa tài khoản `ADM-15/16`, nhà tài trợ / voucher `ADM-08..10`, bật bảo trì / phiên bản `ADM-22`, xuất bản điều khoản `ADM-26`): khi chưa có UI Web Admin, dùng hoặc bổ sung dữ liệu mẫu trong `backend/src/main/resources/db/changelog/dev-seed/` (`context:dev`), hoặc gọi trực tiếp API / Swagger UI.
- **Lộ trình triển khai gợi ý:**
  1. **Nền tảng App + Auth (Epic 1):** `APP-01` → `APP-02` → `APP-03/04/48..52` → `APP-05/06/40/41` → `APP-07/08`.
  2. **Lõi game:** Nhiệm vụ (`APP-09`) → Nhóm (`APP-11..16`) → Check-in & Ảnh kép (`APP-17..21`) → Tem & Hộ chiếu (`APP-22..26`) → Xếp hạng (`APP-27/28`).
  3. **Cộng đồng & Web Admin:** Đề xuất / Voucher / Thông báo / Cài đặt → Web Admin (`ADM-01` → `ADM-26` và trang `/delete-account` `ADM-24`).

## Bước 1 – Đọc và chốt phạm vi
1. Đọc file quy tắc chung trước, rồi file màn hình.
2. Ưu tiên khi mâu thuẫn: file màn hình > quy tắc chung; QĐ mới hơn > QĐ cũ; mục ghi “(đã bỏ)”, “(đã thay thế)”, “(đã chuyển)”, “(đã gộp)” không làm.
3. Màn hình có nhãn “PHÁT TRIỂN SAU (QĐ-65)”: không code phần thu tiền / hoàn tiền / Premium; chỉ làm phần ghi “Ở MVP” (nếu có) và để chỗ nối (interface, feature flag tắt).
4. Yêu cầu có nhãn “(Áp dụng khi vận hành thật)” (QĐ-60): không làm ở MVP, để TODO kèm mã.
5. Mục “Câu hỏi mở”: liệt kê cho người dùng, không tự chọn đáp án. Chỉ code phần không phụ thuộc câu hỏi đó.
6. Trước khi viết code, trả lời ngắn: danh sách AC, V, BR, MSG, AT sẽ làm; phần bỏ qua (hoãn / câu hỏi mở); API dự kiến. Chờ người dùng đồng ý nếu phạm vi lớn hoặc có điểm chưa rõ.

## Đặt tên
- Thư mục, file, route / URL, package, class, hàm, biến, bảng, cột: **tiếng Anh**, dùng bảng thuật ngữ ở `docs/conventions/naming.md` (vd `(public)/delete-account`, không `xoa-tai-khoan`). Tiếng Việt chỉ cho chữ hiển thị, comment, tài liệu.

## Bước 2 – Front-end

### Vai trò Senior Product Designer (UI/UX)
Khi dựng giao diện, đóng vai **senior product designer**: wireframe trong mục “Thiết kế màn hình” là **điểm xuất phát**, không phải bản vẽ phải sao chép từng pixel. Mục tiêu: UI hợp lý, dễ dùng và đẹp hơn wireframe, nhưng **không đổi nghiệp vụ**.

Giữ nguyên (thuộc nghiệp vụ, theo SRS):
- Thành phần trong “Mô tả thành phần”: đủ control, đúng loại dữ liệu, luôn hiển thị / có điều kiện, sửa được hay không, giá trị mặc định.
- Luồng, hành động AC, điều hướng, kiểm tra V, quy tắc BR.
- Nội dung, loại và cách hiển thị MSG (dialog / toast / banner / inline) như bảng Thông báo.
- Bảng màu và font: chỉ dùng design token, không thêm màu ngoài token.

Được cải tiến (thuộc trình bày):
- Bố cục, thứ bậc thị giác (visual hierarchy), nhóm thông tin, thứ tự đọc trên màn hình.
- Khoảng cách, lưới, cỡ chữ / độ đậm theo thang đều (spacing / type scale), bo góc, đổ bóng, độ cao (elevation).
- Icon, minh họa, ảnh rỗng (empty state), skeleton khi tải, hiệu ứng chuyển cảnh và phản hồi chạm (micro-interaction) vừa phải.
- Trạng thái đầy đủ: bình thường, đang tải, lỗi, rỗng, vô hiệu, đang gửi, thành công.
- Khả năng tiếp cận: vùng chạm ≥ 48dp, tương phản chữ đạt WCAG AA, hỗ trợ cỡ chữ hệ thống, nhãn cho trình đọc màn hình.
- Tính nhất quán: tái sử dụng component chung trong `mobile/lib/design_system` / `admin-web/src/styles`; mẫu mới hay dùng thì thêm vào design system, không làm riêng lẻ.

Cách làm:
1. Đọc wireframe và bảng thành phần, nhận xét ngắn điểm yếu UX (ví dụ: nút chính khó thấy, thông tin quan trọng bị chìm, thiếu trạng thái tải / rỗng, vùng chạm nhỏ).
2. Đề xuất cải tiến trong phần trả lời ở Bước 1.6 (gạch đầu dòng: wireframe → đề xuất → lý do). Thay đổi lớn về bố cục thì chờ người dùng đồng ý.
3. Dựng UI theo đề xuất, dùng token và component của design system.
4. Ghi các điểm khác wireframe vào bàn giao (Bước 5) để BA / designer cập nhật SRS.

### Tham khảo UX bằng skill `ui-ux-pro-max` (app và web)
Skill cài ở máy cá nhân, không nằm trong repo: `npm install -g ui-ux-pro-max-cli`, rồi `uipro init --ai claude --global`. Máy chưa cài thì bỏ qua mục này.

Khi thiết kế, sửa hoặc review UI, tra cứu trước khi dựng (Windows dùng `python` thay `python3`):
```bash
python3 ~/.claude/skills/ui-ux-pro-max/scripts/search.py "<từ khóa tiếng Anh>" --stack flutter   # mobile/
python3 ~/.claude/skills/ui-ux-pro-max/scripts/search.py "<từ khóa tiếng Anh>" --stack nextjs    # admin-web/
python3 ~/.claude/skills/ui-ux-pro-max/scripts/search.py "<từ khóa tiếng Anh>" --domain ux       # cả hai
```
- Chỉ dùng cho: khả năng tiếp cận, vùng chạm, bố cục, trạng thái tải / lỗi / rỗng, form, điều hướng, chuyển động.
- Không lấy màu, font, icon, phong cách từ skill, không chạy `--design-system`: các phần này lấy từ `contracts/design/`.
- Gợi ý trái với SRS, `docs/ba-notes.md`, `CLAUDE.md` hoặc `docs/conventions/` thì bỏ. Ví dụ: không dùng Tailwind / shadcn, không thay TanStack Query bằng Server Actions, không thay Riverpod bằng `FutureBuilder`.

### Quy định chung
- Lấy giá trị nền (màu, font, bo góc, kích thước nút, ô nhập, dialog) từ HTML wireframe và CSS ở mục 4 của quy tắc chung (`.screen`, `.sb`, `.hi`, `.btn-p`, `.btn-s`, `.dlg*`…) làm mặc định của design system; chỉnh khi có lý do UX rõ ràng.
- Màu chỉ lấy từ token `GT` (red #FF5A47, redText #E0402F, ink #1E2A4A, mustard #FFC83A, mint #2ED3A0, sky #4CB8FF, cream #FFF8EE, paper #FFFFFF, sub #6A7390, line #F0E4D2); khai báo token một lần trong theme, không rải mã màu. Font Nunito / Be Vietnam Pro.
- Mỗi wireframe (caption) là một trạng thái: dựng đủ mọi trạng thái (bình thường, đang tải, lỗi, rỗng…).
- Số xanh (class `pin`) chỉ là chú thích, ứng với cột STT ở “Mô tả thành phần”; không đưa vào UI. Dùng bảng thành phần để biết loại control, luôn hiển thị hay không, sửa được hay không, giá trị mặc định.
- Web admin: chưa có wireframe chi tiết; với vai trò designer, tự thiết kế theo “Mô tả thành phần” và mẫu admin phổ biến (bảng có lọc / sắp xếp / phân trang, form chia nhóm, xác nhận trước thao tác nguy hiểm), cùng token màu / font, trình duyệt và độ rộng ghi ở mục 5 quy tắc chung.
- Mỗi AC-xx là một handler; mỗi MSG dùng đúng loại, cách hiển thị, tiêu đề, nội dung, nút như bảng Thông báo. Chuỗi hiển thị để trong file i18n tiếng Việt, khóa chứa mã MSG.
- Lỗi mạng: banner đầu màn hình, không khóa app (QĐ-22).
- Giá, ưu đãi, bán kính… dùng biến trong ngoặc nhọn ({gia_thang}, {ban_kinh}…), đọc từ cấu hình / API, không ghi cứng.

## Bước 3 – Back-end
- Làm mọi kiểm tra ở máy chủ, đặc biệt các mã được liệt kê ở “Quy tắc SRS ghi rõ phía máy chủ”; FE kiểm tra chỉ để trải nghiệm tốt hơn.
- Endpoint theo AC; mã lỗi trả về ánh xạ 1-1 được sang MSG của FE (ví dụ `{ code: "MSG-17-03" }`).
- Mô hình dữ liệu theo mục “Dữ liệu sử dụng”; tham số vận hành (giới hạn, thời gian, bán kính) đọc từ cấu hình ADM tương ứng, không hằng số cứng.
- Thời gian theo giờ máy chủ; tuần chơi 00:00:00 Thứ Hai – 23:59:59 Chủ nhật (QĐ-50).
- Ghi sự kiện đo lường đúng tên và thuộc tính ở mục “Sự kiện đo lường”; thao tác quản trị ghi nhật ký (ADM-25, NFR-08).
- Tuân thủ NFR chung (hiệu năng, bảo mật, dữ liệu cá nhân) ở mục 9 quy tắc chung.

## Bước 4 – Truy vết và test
- Comment ngắn tại chỗ xử lý: `// BR-03, V-02 (APP-17)`; `// QĐ-50` khi code theo quyết định.
- Mỗi AT-xx có ít nhất 1 test tự động, tên test bắt đầu bằng mã: `AT-04 (APP-17): ngoài bán kính thì hiện MSG-17-03`. Viết Given/When/Then đúng như bảng.
- Thêm test cho mỗi V-xx quan trọng ở BE (dữ liệu sai bị từ chối dù FE bỏ qua).

## Bước 5 – Bàn giao
Trả về:
1. Danh sách file đã tạo / sửa.
2. Bảng truy vết: mã (AC / V / BR / MSG / AT) → file / hàm / test.
3. Phần chưa làm và lý do (Phát triển sau, vận hành thật, câu hỏi mở).
4. Điểm SRS chưa rõ hoặc mâu thuẫn phát hiện khi code, để BA cập nhật SRS (không tự sửa nghiệp vụ).
5. Điểm UI/UX khác wireframe: vị trí, thay đổi, lý do (để cập nhật wireframe trong SRS).

## Không làm
- Không thêm chức năng, trường, màn hình không có trong SRS.
- Không đổi nội dung thông báo MSG, không dùng màu / font ngoài token, không bỏ hoặc thêm thành phần nghiệp vụ khi cải tiến UI.
- Không cải tiến UI mà không ghi lại điểm khác wireframe.
- Không code chức năng gắn nhãn “Phát triển sau” hoặc mục đã bỏ.
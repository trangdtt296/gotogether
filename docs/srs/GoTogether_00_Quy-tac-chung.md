# GoTogether – Quy tắc chung cho lập trình (FE + BE)

> Xuất từ SRS GoTogether (Baseline v1.2, ngày 02/12/2026). Gửi file này **kèm** file màn hình (`APP-xx.md` / `ADM-xx.md`) mỗi khi nhờ AI hoặc lập trình viên code một chức năng.

## 1. Cách dùng bộ tài liệu

1. Mỗi chức năng = 1 file màn hình + file quy tắc chung này. Không code từ trí nhớ; chỉ code những gì SRS ghi.
2. Thứ tự ưu tiên khi mâu thuẫn: file màn hình > file quy tắc chung; quyết định QĐ mới hơn > QĐ cũ; mục “(đã bỏ)”, “(đã thay thế)” không còn hiệu lực.
3. Màn hình gắn nhãn “Phát triển sau” (QĐ-65): không code phần thu tiền / hoàn tiền ở MVP.
4. Yêu cầu gắn nhãn “(Áp dụng khi vận hành thật)” (QĐ-60): chưa làm ở MVP, chỉ để chỗ nối.
5. Giá, ưu đãi, bán kính… luôn đọc từ cấu hình (biến trong ngoặc nhọn), không ghi cứng.
6. Câu hỏi mở trong SRS: dừng lại hỏi BA, không tự đoán.
7. File màn hình có mục “Ảnh chụp bản dựng thật” thì ảnh là chuẩn giao diện; wireframe (HTML + CSS ở mục 4 dưới đây) chỉ để tham khảo. Chưa có ảnh thì theo wireframe và phần “Mô tả thành phần”; hai phần này khác nhau thì theo “Mô tả thành phần”.

## 2. Quy ước mã và truy vết

| Mã | Ý nghĩa | Cách dùng khi code |
| --- | --- | --- |
| APP-xx / ADM-xx | Mã màn hình app / Web admin | Tên module, tên route, tên thư mục tính năng |
| BR-xx | Quy tắc nghiệp vụ của màn hình | Comment `// BR-03 (APP-17)` ở chỗ xử lý; BE kiểm tra lại |
| V-xx | Kiểm tra dữ liệu | Validate cả FE (trải nghiệm) và BE (bắt buộc) |
| AC-xx | Hành động của người dùng | Mỗi AC là 1 handler / 1 endpoint |
| MSG-xx-yy / MSG-Axx-yy | Thông báo app / admin | Dùng đúng tiêu đề, nội dung, nút; BE trả mã lỗi ánh xạ được sang MSG |
| AT-xx | Tiêu chí nghiệm thu Given / When / Then | Ít nhất 1 test tự động cho mỗi AT, tên test chứa mã AT |
| QĐ-xx | Quyết định đã chốt | Tham chiếu trong comment khi code theo quyết định đó |
| NFR-xx | Yêu cầu phi chức năng chung | Áp dụng cho mọi màn hình |

Số thứ tự: mã mới lấy số tiếp theo, không dùng lại mã đã bỏ (QĐ-07).

## 3. Bộ nhận diện (design tokens)

| Token | Giá trị | Dùng cho |
| --- | --- | --- |
| red / redBtn | #FF5A47 | Màu chính, điểm nhấn. Nền nút chính (btn-p) trên app dùng sắc đậm #C9301C (`action-strong`) để chữ trắng đạt tương phản 4,5:1 (28/12/2026); wireframe còn vẽ màu cũ |
| redText | #E0402F | Chữ lỗi, chữ đỏ trên nền sáng |
| ink | #1E2A4A | Chữ chính, viền nút phụ, home indicator |
| mustard | #FFC83A | Vàng nắng, viền và huy hiệu Premium (QĐ-37) |
| mint | #2ED3A0 | Thành công, ô nhập hợp lệ |
| sky | #4CB8FF | Thông tin, điểm nhấn phụ |
| cream | #FFF8EE | Nền màn hình |
| paper | #FFFFFF | Thẻ, hộp thoại, ô nhập |
| sub | #6A7390 | Chữ phụ, mô tả |
| line | #F0E4D2 | Viền ô nhập, đường kẻ |

Bảng trên là bộ mặc định “Cam nắng”. Có thêm 5 bộ giao diện, khai báo ở `contracts/design/themes.json`:

| Bộ | Màu chính | Màu phụ | Chữ / nền tối | Nền màn hình app |
| --- | --- | --- | --- | --- |
| Soda chanh (nền sáng) | #1466FF | #FFE100 (vàng chanh) | #0A1F5C | #FFFFFF |
| Matcha dâu (nền sáng) | #5F8F2F | #FF8FAB (hồng dâu) | #23301A | #F7F9EE |
| Đêm neon (nền tối) | #35D6FF | #FF7AD9 (hồng neon) | Chữ #F1F4FF | #0E1430 |
| Tím neon (nền tối) | #B48CFF | #C6F432 (xanh chanh) | Chữ #F5F0FF | #150E26 |
| Hoàng hôn (nền tối) | #FF9248 | #FFD166 (vàng nắng) | Chữ #FFF3EA | #1A1311 |

Màu trạng thái (thành công, cảnh báo, lỗi, thông tin) và độ khó giống nhau ở mọi bộ; các bộ nền tối dùng bản tối của các màu này. Bìa hộ chiếu, poster, ảnh chia sẻ và chữ logo đổi màu theo bộ đang chọn; hình biểu tượng logo giữ nguyên.

```json
{
  "red": "#FF5A47",
  "redBtn": "#FF5A47",
  "redText": "#E0402F",
  "ink": "#1E2A4A",
  "mustard": "#FFC83A",
  "mint": "#2ED3A0",
  "sky": "#4CB8FF",
  "cream": "#FFF8EE",
  "paper": "#FFFFFF",
  "sub": "#6A7390",
  "line": "#F0E4D2"
}
```

- Font: **Nunito** (tiêu đề, nút, nội dung) và **Be Vietnam Pro** (dự phòng, chữ tiếng Việt); thanh trạng thái dùng font hệ thống.
- Khung thiết kế app: 391×829 px gồm viền máy 8 px; vùng màn hình bo góc 48 px; thanh trạng thái cao 50 px; home indicator 134×5 px cách đáy 8 px.
- Nút chính `btn-p`: cao 56, bo 18, nền #FF5A47, chữ trắng 19 px đậm 900. Nút phụ `btn-s`: cao 56, bo 18, viền trong 2 px #1E2A4A.
- Nhãn nút luôn hiện đủ chữ, không cắt bằng “…”. Hai nút đặt cạnh nhau khi đủ chỗ cho cả hai nhãn; không đủ (máy hẹp, cỡ chữ hệ thống lớn) thì xếp dọc, nút chính ở trên. Xếp dọc vẫn thiếu chỗ thì nhãn xuống dòng.
- Ô nhập: cao 56, bo 16, nền trắng, viền trong 2 px: bình thường #F0E4D2, đang nhập #1E2A4A, lỗi #FF5A47, hợp lệ #2ED3A0.
- Hộp thoại `dlg`: cách lề 24 px, bo 28 px, biểu tượng tròn 64 px nền #FFE5E1, tiêu đề 22 px / 900, nội dung 16 px / 600 màu #6A7390.
- Nền mọi màn hình app: màu nền của bộ giao diện với hai quầng màu nhạt, góc trên trái theo màu chính, góc dưới phải theo màu phụ (chốt 14/12/2026).
- Thẻ trong app có bóng mềm để nổi trên nền; không lồng thẻ trong thẻ (chốt 14/12/2026).
- Nút quay lại dùng chung mọi màn hình app: hình tròn 44 px, nền màu thẻ, viền mảnh, mũi tên trái (chốt 15/12/2026).
- Nhóm chưa có ảnh: biểu tượng nhóm trên nền 1 trong 4 màu của bộ giao diện, chọn theo mã nhóm nên mỗi nhóm một màu cố định (chốt 15/12/2026).
- Lỗi mạng: banner đầu màn hình, không khóa app (QĐ-22). Premium chỉ nhận diện qua avatar (QĐ-37).
- Ghi chú thiết kế: Bản mô phỏng theo bộ nhận diện GoTogether để làm prototype; team design hoàn thiện sau.

## 4. CSS của wireframe app và mockup Web admin

HTML wireframe trong file màn hình dùng các class dưới đây. Khi code (React Native / Flutter / web) chuyển sang style tương đương, giữ nguyên số đo và màu.

```css
.screen{position:absolute;inset:8px;border-radius:48px;overflow:hidden;font-family:"Nunito","Be Vietnam Pro",sans-serif;color:#1E2A4A;-webkit-font-smoothing:antialiased}
.screen .sb{position:absolute;top:0;left:0;right:0;height:50px;display:flex;justify-content:space-between;align-items:center;padding:16px 28px 0 40px;font:700 16px/1 -apple-system,"SF Pro Text","Be Vietnam Pro",sans-serif;color:#1E2A4A}
.screen .sb-r{display:flex;gap:6px;align-items:center}
.screen .hi{position:absolute;left:50%;bottom:8px;width:134px;height:5px;margin-left:-67px;border-radius:3px;background:#1E2A4A;opacity:.85}
.screen .ld{display:flex;gap:10px;justify-content:center}
.screen .ld i{width:11px;height:11px;border-radius:50%;background:#FF5A47;animation:gtp 1.2s infinite ease-in-out}
.screen .ld i:nth-child(2){animation-delay:.15s}
.screen .ld i:nth-child(3){animation-delay:.3s}
@keyframes gtp{0%,80%,100%{opacity:.25;transform:scale(.8)}40%{opacity:1;transform:scale(1)}}
.screen .dlg{position:absolute;left:24px;right:24px;top:290px;background:#FFFFFF;border-radius:28px;padding:28px 24px 24px;text-align:center}
.screen .dlg-ic{width:64px;height:64px;border-radius:50%;background:#FFE5E1;display:grid;place-items:center;margin:0 auto 16px}
.screen .dlg-t{font-size:22px;font-weight:900;margin-bottom:8px}
.screen .dlg-b{font-size:16px;font-weight:600;line-height:1.5;color:#6A7390;margin-bottom:24px}
.screen .dlg-acts{display:flex;flex-wrap:wrap;gap:12px}
.screen .btn-p{height:56px;border-radius:18px;background:#FF5A47;color:#FFFFFF;font-size:19px;font-weight:900;display:flex;align-items:center;justify-content:center}
.screen .btn-s{height:56px;border-radius:18px;background:transparent;box-shadow:inset 0 0 0 2px #1E2A4A;color:#1E2A4A;font-size:19px;font-weight:900;display:flex;align-items:center;justify-content:center}
.screen .spin-w{width:24px;height:24px;border-radius:50%;border:3px solid rgba(255,255,255,.45);border-top-color:#fff;animation:gtspin .8s linear infinite}
.screen .spin-d{width:16px;height:16px;border-radius:50%;border:2.5px solid #E3D8C6;border-top-color:#1E2A4A;animation:gtspin .8s linear infinite;display:inline-block}
@keyframes gtspin{to{transform:rotate(360deg)}}
.screen .pin{position:absolute;z-index:5;width:28px;height:28px;border-radius:50%;background:#2F6FEB;color:#fff;font:700 15px/28px "Be Vietnam Pro",sans-serif;text-align:center;box-shadow:0 0 0 3px #fff}
.aw{position:relative;width:100%;height:100%;overflow:hidden;background:#F6F7FA;color:#1E2A4A;font:14px/1.45 "Be Vietnam Pro","Nunito",sans-serif;display:flex}
.aw *{box-sizing:border-box}
.aw .sd{width:232px;flex:none;background:#1E2A4A;color:#C9D0E2;padding:16px 12px;display:flex;flex-direction:column;gap:2px;overflow:hidden}
.aw .sd .lg{display:flex;align-items:center;gap:10px;color:#fff;font:900 18px/1 "Nunito",sans-serif;padding:4px 8px 16px}
.aw .sd .lg b{width:30px;height:30px;border-radius:8px;background:#FF5A47;display:grid;place-items:center;font-size:16px;transform:rotate(-6deg)}
.aw .sd .gh{font-size:11px;font-weight:700;letter-spacing:.04em;text-transform:uppercase;color:#7F8AA8;padding:10px 8px 4px}
.aw .sd .it{display:flex;align-items:center;gap:8px;padding:6px 8px;border-radius:7px;font-size:13.5px;white-space:nowrap}
.aw .sd .it.on{background:#FF5A47;color:#fff;font-weight:700}
.aw .sd .it .lk{margin-left:auto;font-size:10.5px;background:#34405F;color:#AEB7CF;border-radius:6px;padding:1px 6px}
.aw .mn{flex:1;min-width:0;display:flex;flex-direction:column}
.aw .tb{height:56px;flex:none;background:#fff;border-bottom:1px solid #E6E9F0;display:flex;align-items:center;gap:14px;padding:0 24px}
.aw .tb .bc{font-size:13px;color:#6A7390}
.aw .tb .bc b{color:#1E2A4A}
.aw .tb .us{margin-left:auto;display:flex;align-items:center;gap:10px;font-size:13px}
.aw .tb .av{width:32px;height:32px;border-radius:50%;background:#FFC83A;display:grid;place-items:center;font-weight:800}
.aw .ct{flex:1;padding:20px 24px;overflow:hidden;display:flex;flex-direction:column;gap:14px}
.aw .hd{display:flex;align-items:center;gap:10px}
.aw .hd h1{font:900 22px/1.2 "Nunito",sans-serif;margin:0;color:#1E2A4A}
.aw .hd .sp{flex:1}
.aw .bt{height:36px;padding:0 14px;border-radius:9px;display:inline-flex;align-items:center;gap:6px;font-weight:700;font-size:13.5px;white-space:nowrap;border:0}
.aw .bt.p{background:#FF5A47;color:#fff}
.aw .bt.s{background:#fff;box-shadow:inset 0 0 0 1.5px #1E2A4A;color:#1E2A4A}
.aw .bt.g{background:transparent;color:#1E2A4A;box-shadow:inset 0 0 0 1px #D9DEE8}
.aw .bt.d{background:#fff;color:#E0402F;box-shadow:inset 0 0 0 1.5px #E0402F}
.aw .bt.x{opacity:.45}
.aw .card{background:#fff;border-radius:12px;box-shadow:0 0 0 1px #E6E9F0;padding:16px}
.aw .card h3{margin:0 0 10px;font:800 15px/1.3 "Nunito",sans-serif}
.aw .fl{display:flex;gap:8px;flex-wrap:wrap;align-items:center}
.aw .sel,.aw .inp{height:36px;border-radius:9px;background:#fff;box-shadow:inset 0 0 0 1px #D9DEE8;display:flex;align-items:center;padding:0 12px;font-size:13.5px;color:#1E2A4A;gap:8px;white-space:nowrap;overflow:hidden}
.aw .sel:after{content:"";width:6px;height:6px;border-right:1.5px solid #6A7390;border-bottom:1.5px solid #6A7390;transform:rotate(45deg);margin-left:auto;margin-top:-3px}
.aw .inp.ph{color:#9AA2B8}
.aw .inp.err{box-shadow:inset 0 0 0 1.5px #FF5A47}
.aw .inp.ta{height:78px;align-items:flex-start;padding-top:9px;white-space:normal}
.aw .fd{display:flex;flex-direction:column;gap:5px;min-width:0}
.aw .fd>label{font-size:12.5px;font-weight:700;color:#3A4566}
.aw .fd>.hn{font-size:12px;color:#6A7390}
.aw .fd>.em{font-size:12px;color:#E0402F}
.aw [style*="grid-template-columns"]>*,.aw .g2>*,.aw .g3>*,.aw .g4>*{min-width:0}
.aw .g2{display:grid;grid-template-columns:1fr 1fr;gap:12px 16px}
.aw .g3{display:grid;grid-template-columns:repeat(3,1fr);gap:12px}
.aw .g4{display:grid;grid-template-columns:repeat(4,1fr);gap:12px}
.aw table.t{align-self:start;width:100%;border-collapse:separate;border-spacing:0;font-size:13px;background:#fff;border-radius:12px;box-shadow:0 0 0 1px #E6E9F0;overflow:hidden}
.aw table.t th{text-align:left;font-weight:700;color:#6A7390;font-size:12px;background:#F9FAFC;padding:9px 12px;border-bottom:1px solid #E6E9F0;white-space:nowrap}
.aw table.t td{padding:9px 12px;border-bottom:1px solid #F0F2F6;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:220px}
.aw table.t tr.hl td{background:#FFF4F2}
.aw .pl{display:inline-flex;align-items:center;height:22px;padding:0 9px;border-radius:11px;font-size:12px;font-weight:700;white-space:nowrap}
.aw .pl.gr{background:#DDF7EE;color:#0E7A57}
.aw .pl.rd{background:#FFE5E1;color:#C2301F}
.aw .pl.yl{background:#FFF1CC;color:#8A5A00}
.aw .pl.bl{background:#E1F2FF;color:#1D6FA8}
.aw .pl.gy{background:#EEF0F4;color:#5A6482}
.aw .pg{display:flex;align-items:center;gap:6px;font-size:12.5px;color:#6A7390;justify-content:flex-end}
.aw .pg b{width:28px;height:28px;border-radius:7px;display:grid;place-items:center;background:#fff;box-shadow:inset 0 0 0 1px #D9DEE8;color:#1E2A4A}
.aw .pg b.on{background:#1E2A4A;color:#fff;box-shadow:none}
.aw .tabs{overflow:hidden;flex:none;display:flex;gap:4px;border-bottom:1px solid #E6E9F0}
.aw .tabs span{padding:8px 14px;font-weight:700;font-size:13.5px;color:#6A7390;border-bottom:2.5px solid transparent;margin-bottom:-1px;white-space:nowrap}
.aw .tabs span.on{color:#1E2A4A;border-color:#FF5A47}
.aw .tabs span.dis{color:#B3B9C9}
.aw .tabs em{font-style:normal;font-size:11px;background:#FFE5E1;color:#C2301F;border-radius:8px;padding:1px 6px;margin-left:6px}
.aw .kp{background:#fff;border-radius:12px;box-shadow:0 0 0 1px #E6E9F0;padding:14px 16px}
.aw .kp .l{font-size:12.5px;color:#6A7390;font-weight:600}
.aw .kp .v{font:900 26px/1.2 "Nunito",sans-serif;margin-top:4px}
.aw .kp .s{font-size:12px;color:#6A7390;margin-top:2px}
.aw .ck{display:flex;align-items:center;gap:8px;font-size:13.5px}
.aw .ck i{width:18px;height:18px;border-radius:5px;box-shadow:inset 0 0 0 1.5px #9AA2B8;flex:none;display:grid;place-items:center;font-style:normal;font-size:12px;color:#fff}
.aw .ck i.on{background:#1E2A4A;box-shadow:none}
.aw .ck i.r{border-radius:50%}
.aw .ck i.r.on{background:#fff;box-shadow:inset 0 0 0 5px #1E2A4A}
.aw .tg{width:36px;height:20px;border-radius:10px;background:#D3D7E0;position:relative;flex:none}
.aw .tg:after{content:"";position:absolute;top:2px;left:2px;width:16px;height:16px;border-radius:50%;background:#fff}
.aw .tg.on{background:#2ED3A0}
.aw .tg.on:after{left:18px}
.aw .ov{position:absolute;inset:0;background:rgba(30,42,74,.45);display:grid;place-items:center;z-index:5}
.aw .md{width:480px;background:#fff;border-radius:16px;padding:22px;box-shadow:0 20px 50px rgba(0,0,0,.25);display:flex;flex-direction:column;gap:12px}
.aw .md h2{margin:0;font:900 19px/1.3 "Nunito",sans-serif}
.aw .md .ac{display:flex;gap:8px;justify-content:flex-end;margin-top:4px}
.aw .dw{position:absolute;top:0;right:0;bottom:0;width:440px;background:#fff;box-shadow:-10px 0 30px rgba(30,42,74,.18);z-index:4;padding:20px;display:flex;flex-direction:column;gap:12px}
.aw .dw h2{margin:0;font:900 19px/1.3 "Nunito",sans-serif}
.aw .nt{border-radius:10px;padding:10px 14px;font-size:13px;display:flex;gap:10px;align-items:flex-start}
.aw .nt.wr{background:#FFF1CC;color:#6E4800}
.aw .nt.in{background:#E1F2FF;color:#17507A}
.aw .nt.ok{background:#DDF7EE;color:#0B5E43}
.aw .nt.er{background:#FFE5E1;color:#9E2617}
.aw .map{position:relative;border-radius:10px;overflow:hidden;background:#E9F1E4;box-shadow:inset 0 0 0 1px #D9DEE8}
.aw .map svg{position:absolute;inset:0;width:100%;height:100%}
.aw .mu{color:#6A7390;font-size:12.5px}
.aw .dl{display:grid;grid-template-columns:150px 1fr;gap:6px 12px;font-size:13px}
.aw .dl dt{color:#6A7390}
.aw .dl dd{margin:0;font-weight:600}
.aw .pho{border-radius:8px;background:linear-gradient(135deg,#FFD3CC,#FFE9B8);display:grid;place-items:center;color:#8A5A00;font-size:11px;font-weight:700}
.aw .dz{border:1.5px dashed #B3B9C9;border-radius:10px;padding:14px;text-align:center;color:#6A7390;font-size:13px;background:#FBFCFD}
.aw.pub{display:block;background:#FFF8EE;overflow:hidden}
.aw.pub .ph1{height:60px;background:#fff;border-bottom:1px solid #F0E4D2;display:flex;align-items:center;padding:0 40px;gap:10px;font:900 19px "Nunito",sans-serif}
.aw.pub .ph1 b{width:30px;height:30px;border-radius:8px;background:#FF5A47;color:#fff;display:grid;place-items:center;transform:rotate(-6deg)}
.aw.pub .box{width:520px;margin:34px auto 0;background:#fff;border-radius:20px;padding:28px;box-shadow:0 0 0 1px #F0E4D2;display:flex;flex-direction:column;gap:14px}
.aw.pub .box h1{margin:0;font:900 24px/1.25 "Nunito",sans-serif}
.aw.mob{display:block;background:#F6F7FA}
.aw.mob .mh{height:52px;background:#1E2A4A;color:#fff;display:flex;align-items:center;padding:0 16px;font-weight:800;gap:8px}
.aw .otp{display:flex;gap:8px}
.aw .otp span{width:44px;height:50px;border-radius:10px;background:#fff;box-shadow:inset 0 0 0 1.5px #D9DEE8;display:grid;place-items:center;font:800 20px "Nunito",sans-serif}
.aw .otp span.f{box-shadow:inset 0 0 0 1.5px #1E2A4A}
.aw .wk{display:grid;grid-template-columns:70px repeat(3,1fr);gap:6px;font-size:12px}
.aw .wk .h{font-weight:700;color:#6A7390;text-align:center}
.aw .wk .c{height:34px;border-radius:7px;background:#fff;box-shadow:inset 0 0 0 1px #E6E9F0;display:flex;align-items:center;padding:0 8px;overflow:hidden;white-space:nowrap;font-weight:600}
.aw .wk .c.e{box-shadow:none;border:1.5px dashed #C3C9D7;color:#9AA2B8;font-weight:500;justify-content:center}
.aw .wk .c.d1{border-left:4px solid #2ED3A0}
.aw .wk .c.d2{border-left:4px solid #FFC83A}
.aw .wk .c.d3{border-left:4px solid #FF5A47}
.aw .wk .c.drop{box-shadow:inset 0 0 0 2px #4CB8FF;background:#EEF8FF}
.aw .wk .w{font-weight:700;color:#3A4566;display:flex;align-items:center}
.device{position:relative;width:391px;height:829px;border-radius:56px;background:#121418;padding:8px} /* khung máy để xem trước */
```

## 5. Web admin

- Web Desktop (Chrome, Edge, Safari bản mới, rộng từ 1280 px); một số màn hình: Web Desktop / Responsive (dùng được trên trình duyệt điện thoại, rộng từ 360 px).
- Web admin cho team vận hành; màu, font, bo góc theo bộ giao diện đang chọn (`contracts/design/admin-theme.json`, `themes.json`), xem ảnh chụp bản dựng thật ở từng file ADM-xx; mockup HTML là bản gốc để tham khảo.
- Menu trái chia nhóm, mỗi mục có biểu tượng; “Tham số hệ thống” ở cuối menu. Mục thuộc phần phát triển sau vẫn hiện như mục thường, bấm vào mở trang ghi “Chức năng này chưa làm ở giai đoạn MVP”.
- Bảng: nút thao tác hiện ở mép phải khi trỏ chuột vào dòng hoặc dùng bàn phím; phân trang 10 / 20 / 50 / 100 dòng, mặc định 10.
- Mọi ô tìm theo chữ trên Web admin không phân biệt hoa thường. Gõ không dấu thì ra cả chữ có dấu (“an pho” tìm được “Ăn phở”, “thuy” tìm được “Thuỳ”). Xét từng chữ: chữ nào chưa gõ dấu thì ra cả chữ có dấu (“đăng”, “đă” tìm được “Đặng”), chữ nào đã gõ dấu thì phải khớp đúng (“thuỳ” không ra “Thuy”, “Thuý”; “đằng” không ra “Đặng”). Chữ đ cũng vậy: gõ “d” ra cả “d” và “đ”, gõ “đ” chỉ ra “đ”, “Đ”. Hai kiểu đặt dấu của cùng một chữ (“thuỳ” và “thùy”, “hoà” và “hòa”) coi là một.
- Mất kết nối (MSG “Mất kết nối”) và máy chủ bận (MSG “Hệ thống đang bận”), khi tải lẫn khi lưu: chỉ báo bằng toast có nút “Thử lại” (tự đóng sau vài giây), không dùng banner; dữ liệu đang hiện và nội dung đang nhập thì giữ nguyên (chốt 14/12/2026, áp dụng cho mọi màn 25/12/2026). “Thử lại” tải lại dữ liệu, hoặc gửi lại đúng thao tác vừa lỗi; đóng form thì toast cũng ẩn. Chưa có dữ liệu nào để hiện thì phần nội dung ghi “Chưa tải được dữ liệu” kèm nút “Thử lại”. Máy chủ đang khởi động thì trang tự tải lại khi máy chủ chạy. Lỗi dữ liệu nhập vẫn hiện ở ô hoặc trong form.
- Phân quyền theo vai trò ghi ở từng màn hình ADM; vai trò giới hạn: Nhân viên quán, Nhân viên soát vé (QĐ-63). Mọi thao tác quản trị ghi nhật ký (ADM-25, NFR-08).

## 6. Quy ước chung

- Giá và ưu đãi trong SRS viết bằng biến, không ghi cứng (GT-019, GT-048): {gia_thang}, {gia_3_thang}, {ngay_dung_thu}, {phan_tram_tiet_kiem} đọc từ App Store / Google Play; {gia_ve}, {gio_mua_som}, {muc_giam}, {so_tien_giam}, {gia_sau_giam} đọc từ ADM-12 theo từng sự kiện (QĐ-41). Bán kính {ban_kinh} và các tham số khác đọc từ ADM-22 / ADM-04. Con số trong bản vẽ, prototype và video chỉ là dữ liệu minh họa.
- Nhãn “Phát triển sau” (QĐ-65): chức năng liên quan đến tiền (Premium, nhiệm vụ bí mật, bán vé, hoàn tiền) chưa làm ở MVP; đặc tả giữ nguyên để làm sau.
- Nhãn “(Áp dụng khi vận hành thật)” đánh dấu yêu cầu chỉ có hiệu lực khi tích hợp cổng thanh toán vé thật; bản demo / MVP dùng thanh toán vé giả lập (QĐ-60). Premium luôn là In-App Purchase thật (QĐ-54).
- Nhận diện Premium chỉ qua avatar: viền vàng #FFC83A và huy hiệu vương miện ở góc trên bên phải, áp dụng chung toàn app (QĐ-37). App không có cụm avatar xếp chồng ở bất kỳ màn hình nào (QĐ-38).
- App người dùng giữ 52 mã màn hình, từ APP-01 tới APP-52; trong đó APP-37 (Chọn vé) đã bỏ nhưng giữ mã để không gãy truy vết (QĐ-27), nên còn 51 màn hình đang dùng. Mã APP-48 trước đây là màn hình Xác nhận có mặt (đã gỡ hẳn, không giữ mã, QĐ-19) nên được dùng lại cho Quên mật khẩu (QĐ-40); đây là ngoại lệ duy nhất. Từ nay màn hình mới luôn lấy số tiếp theo (APP-52 Tạo tên đăng nhập và mật khẩu, QĐ-42). Web admin có 26 mã ADM-01 tới ADM-26 (ADM-24 là trang web công khai yêu cầu xóa tài khoản; ADM-25, ADM-26 thêm theo QĐ-67).
- Ba điểm hoãn cũ M8-04 (hóa đơn, hoàn tiền, hủy / dời sự kiện), N-02 (chỉ số phi chức năng) và N-03 (ẩn danh hóa khi xóa tài khoản) đã chốt gọn cho MVP (QĐ-28, QĐ-29, QĐ-30); X-14 (SRS Web admin) đã xong; còn X-15 (kiểm tra pháp lý thương hiệu, tạm bỏ qua) và X-16 (chức năng liên quan đến tiền) là điểm hoãn.
- 1 mùa = 4–52 tuần liên tiếp, mặc định 12 tuần (QĐ-74), ngày bắt đầu và số tuần đặt ở ADM-19. Mỗi thành phố có mùa riêng (QĐ-77). Các mùa của một thành phố được sát nhau, không bắt buộc nghỉ giữa 2 mùa (QĐ-75). Gói Premium dài hạn là “Gói 3 tháng (90 ngày)”, không gắn với mùa chơi.
- Mỗi nhóm có 1–10 thành viên, cần tối thiểu 2 thành viên để làm nhiệm vụ, áp dụng đồng nhất cho mọi nhóm (QĐ-20 sửa đổi). Mỗi người tối đa 1 nhóm cho mỗi thành phố (QĐ-01), đổi nhóm tối đa 1 lần mỗi tuần (QĐ-52).
- Tuần chơi là 7 ngày tính từ ngày bắt đầu mùa, từ 00:00:00 ngày đầu tới 23:59:59 ngày thứ 7 theo giờ máy chủ (giờ Việt Nam) (QĐ-50, QĐ-75).
- Không có chế độ ngoại tuyến: không lưu check-in, ảnh hay dữ liệu để gửi sau. Lỗi mạng MSG-47-01 hiện dạng banner ở đầu màn hình, không khóa app. Ngoại lệ duy nhất: lưu vé về điện thoại dưới dạng ảnh ở APP-38 (QĐ-22).
- Baseline v1.2 (QĐ-64): màn hình sửa theo review SRS v1.1 ghi “Phiên bản 1.2 – Cập nhật 30/11/2026” kèm mã lỗi review (GT-xxx) ở trạng thái; màn hình không đổi giữ phiên bản 1.0. Nền tảng app: “App iOS, Android (chỉ hướng dọc)”. Mã BR, AC, V, MSG, AT giữ nguyên để không gãy truy vết; mã bỏ ghi “(đã bỏ)”, mã chuyển ghi “(đã chuyển)”, mã gộp ghi “(đã gộp)”, mã mới lấy số tiếp theo (QĐ-07). Mã AT là tiêu chí nghiệm thu Given / When / Then; MSG của Web admin có dạng MSG-Axx-yy.
- Mẫu Change Request sau baseline (QĐ-64): Mã CR-xx · Ngày · Người yêu cầu · Lý do · Quyết định (QĐ mới) · Màn hình bị ảnh hưởng · Mã thêm / sửa / bỏ (BR, AC, V, MSG, AT) · Ảnh hưởng prototype, video · Người duyệt (PO). Chỉ sửa SRS sau khi CR được duyệt.

## 7. Danh sách màn hình

### App người dùng

**Bắt đầu và tài khoản**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| APP-01 | Màn hình chờ | Màn khởi động của app (nền kem, logo, tên app, khẩu hiệu); đọc dữ liệu trên máy rồi mở thẳng màn hình đầu tiên (QĐ-72). | Có SRS |
| APP-02 | Giới thiệu cách chơi | Giải thích vòng chơi cho người mới trong 3 trang trượt. | Có SRS |
| APP-03 | Đăng nhập | Đăng nhập bằng Tên đăng nhập hoặc Email và Mật khẩu, hoặc đăng nhập / đăng ký nhanh bằng Google, Apple (iOS). | Có SRS |
| APP-49 | Đăng ký – Bước 1: Xác thực email | Bắt đầu tạo tài khoản bằng email: nhận mã OTP xác nhận email. | Có SRS |
| APP-04 | Nhập mã OTP | Xác thực email bằng mã OTP, dùng chung cho đăng ký và đặt lại mật khẩu. | Có SRS |
| APP-52 | Đăng ký – Bước 2: Tạo tên đăng nhập và mật khẩu | Hoàn tất tạo tài khoản sau khi email đã được xác thực. | Có SRS |
| APP-48 | Quên mật khẩu | Bắt đầu đặt lại mật khẩu (hoặc tạo mật khẩu lần đầu) qua email. | Có SRS |
| APP-50 | Đặt mật khẩu mới | Đặt mật khẩu mới sau khi xác thực OTP. | Có SRS |
| APP-05 | Tạo hồ sơ | Lấy thông tin cơ bản ở lần đăng nhập đầu tiên. | Có SRS |
| APP-06 | Xin quyền truy cập | Giải thích lý do trước khi xin quyền vị trí, camera và thông báo. | Có SRS |

**Trang chủ và nhiệm vụ**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| APP-07 | Trang chủ (Tuần này) | Cho thấy ngay tuần này chơi gì và nhóm đang tới đâu. | Có SRS |
| APP-08 | Chọn thành phố | Đổi thành phố để xem nhiệm vụ, ví dụ khi đi du lịch. | Có SRS |
| APP-09 | Chi tiết nhiệm vụ | Cho nhóm đủ thông tin để quyết định đi làm nhiệm vụ. | Có SRS |
| APP-10 | Nhiệm vụ bí mật | Nhiệm vụ thêm mỗi tuần dành cho tài khoản Premium. | Phát triển sau (QĐ-65) |
| APP-47 | Trạng thái hệ thống | Xử lý 4 trạng thái dùng chung: lỗi mạng, bảo trì, bắt buộc cập nhật, gợi ý cập nhật. | Có SRS |

**Nhóm**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| APP-11 | Nhóm của tôi | Tab “Nhóm”: xem và chuyển qua lại giữa các nhóm. | Có SRS |
| APP-12 | Tạo nhóm | Lập nhóm mới. | Có SRS |
| APP-13 | Mời thành viên | Kéo bạn bè vào nhóm. | Có SRS |
| APP-14 | Tham gia nhóm | Xem trước nhóm và gửi yêu cầu tham gia bằng mã. | Có SRS |
| APP-15 | Chi tiết nhóm | Trang chung của nhóm. | Có SRS |
| APP-16 | Quản lý nhóm | Cho trưởng nhóm sửa thông tin, duyệt yêu cầu và quản lý thành viên. | Có SRS |

**Làm nhiệm vụ**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| APP-17 | Check-in vị trí | Xác nhận nhóm đang ở đúng nơi làm nhiệm vụ. | Có SRS |
| APP-18 | Chụp ảnh kép | Tạo bằng chứng bằng ảnh camera sau và camera trước. | Có SRS |
| APP-19 | Xem lại ảnh và gửi | Xem lại ảnh kép và gửi để hoàn thành. | Có SRS |
| APP-20 | Hoàn thành nhiệm vụ | Thưởng ngay khi nhóm làm xong. | Có SRS |
| APP-21 | Không hoàn thành được | Nói rõ vì sao chưa xong và cách làm lại. | Có SRS |

**Hộ chiếu, tem và poster**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| APP-22 | Hộ chiếu của tôi | Xem các tem cá nhân đã sưu tầm ở từng thành phố. | Có SRS |
| APP-23 | Chi tiết tem | Xem lại một lần đi chơi. | Có SRS |
| APP-24 | Album ảnh nhóm | Gom toàn bộ ảnh kép của nhóm theo mùa. | Có SRS |
| APP-25 | Poster cuối mùa | Tạo poster tổng kết mùa cá nhân để đăng mạng xã hội. | Có SRS |
| APP-26 | Bộ sưu tập của tôi | Tổng hợp thành tích cá nhân qua mọi nhóm. | Có SRS |
| APP-45 | Tem theo thành phố | Xem toàn bộ tem cá nhân của một thành phố qua mọi mùa. | Có SRS |
| APP-46 | Bảng chọn nhóm | Chọn nhóm đang thao tác khi người dùng có nhóm ở nhiều thành phố. | Có SRS |

**Bảng xếp hạng**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| APP-27 | Bảng xếp hạng | Cho thấy nhóm nào đang dẫn đầu thành phố mùa này. | Có SRS |
| APP-28 | Chi tiết hạng nhóm | Xem điểm và thứ hạng của một nhóm trong bảng xếp hạng thành phố. | Có SRS |

**Đề xuất nhiệm vụ**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| APP-29 | Gửi đề xuất nhiệm vụ | Cho người chơi góp ý tưởng nhiệm vụ. | Có SRS |
| APP-30 | Chọn địa điểm | Ghim nơi làm nhiệm vụ trên bản đồ. | Có SRS |
| APP-31 | Đề xuất của tôi | Theo dõi các đề xuất đã gửi. | Có SRS |
| APP-44 | Chi tiết đề xuất | Xem lại một đề xuất nhiệm vụ đã gửi. | Có SRS |

**Voucher, Premium và vé**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| APP-32 | Ví voucher | Xem các voucher nhóm nhận từ nhiệm vụ tài trợ. | Có SRS |
| APP-33 | Chi tiết voucher | Đưa mã QR cho nhân viên quán quét. | Có SRS |
| APP-34 | Giới thiệu Premium | Giới thiệu và bán gói Premium cá nhân bằng In-App Purchase. | Phát triển sau (QĐ-65) |
| APP-35 | Thanh toán vé (giả lập) | Thanh toán vé chung kết (giả lập trong bản demo). | Phát triển sau (QĐ-65) |
| APP-36 | Chung kết mùa | Giới thiệu sự kiện offline cuối mùa của thành phố và mua vé. | Phát triển sau (QĐ-65) |
| APP-37 | (đã bỏ) Chọn vé | Đã bỏ: mỗi tài khoản chỉ mua duy nhất 01 vé nên bấm Mua vé ở APP-36 chuyển thẳng sang APP-35 Thanh toán. | Có SRS |
| APP-38 | Vé của tôi | Dùng vé khi vào cửa. | Phát triển sau (QĐ-65) |

**Cá nhân và thông báo**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| APP-39 | Thông báo | Xem lại mọi thông báo trong app. | Có SRS |
| APP-40 | Hồ sơ cá nhân | Trang của tôi. | Có SRS |
| APP-41 | Chỉnh sửa hồ sơ | Sửa thông tin cá nhân. | Có SRS |
| APP-42 | Cài đặt | Tùy chỉnh app và quản lý tài khoản. | Có SRS |
| APP-51 | Đổi mật khẩu | Đổi mật khẩu khi đang đăng nhập. | Có SRS |
| APP-43 | Báo cáo sự cố và Hỗ trợ | Kênh duy nhất để người dùng gửi phản hồi cho đội vận hành. | Có SRS |

### Web admin

**Tổng quan**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| ADM-01 | Đăng nhập | Cho team vận hành vào trang quản trị. | Có SRS |
| ADM-02 | Dashboard | Theo dõi MVP có đạt ngưỡng tiếp tục không. | Có SRS |

**Nhiệm vụ**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| ADM-03 | Kho nhiệm vụ | Quản lý toàn bộ nhiệm vụ. | Có SRS |
| ADM-04 | Tạo / sửa nhiệm vụ | Soạn nội dung một nhiệm vụ. | Có SRS |
| ADM-05 | Lịch nhiệm vụ | Xếp nhiệm vụ cho từng tuần và từng thành phố. | Có SRS |
| ADM-06 | Hàng chờ đề xuất | Xem các đề xuất người chơi gửi. | Có SRS |
| ADM-07 | Duyệt đề xuất | Ra quyết định cho một đề xuất. | Có SRS |

**Tài trợ, Premium và vé**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| ADM-08 | Nhà tài trợ | Quản lý danh sách nhà tài trợ. | Có SRS |
| ADM-09 | Voucher | Tạo voucher và quét mã tại quán. | Có SRS |
| ADM-10 | Báo cáo nhà tài trợ | Gửi kết quả cho từng nhà tài trợ. | Có SRS |
| ADM-11 | Gói Premium (phát triển sau, QĐ-65) | Xem gói và quản lý quyền lợi. | Phát triển sau (QĐ-65) |
| ADM-12 | Sự kiện chung kết | Tạo sự kiện cuối mùa cho từng thành phố. | Phát triển sau (QĐ-65) |
| ADM-13 | Đơn hàng | Xem đơn vé và giao dịch Premium, xác nhận hoàn tiền vé. | Phát triển sau (QĐ-65) |
| ADM-14 | Soát vé | Kiểm tra vé ở cửa sự kiện. | Phát triển sau (QĐ-65) |

**Cộng đồng và kiểm duyệt**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| ADM-15 | Báo cáo vi phạm | Xử lý báo cáo của người chơi và ảnh nghi ngờ do máy chủ đánh dấu. | Có SRS |
| ADM-16 | Người dùng | Tra cứu và quản lý người dùng. | Có SRS |
| ADM-17 | Nhóm | Tra cứu nhóm. | Có SRS |

**Cấu hình**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| ADM-18 | Danh mục | Quản lý dữ liệu nền. | Có SRS |
| ADM-19 | Mùa chơi | Quản lý mùa. | Có SRS |
| ADM-20 | Mẫu poster và tem | Quản lý thiết kế dùng trong app. | Có SRS |
| ADM-21 | Thông báo | Quản lý thông báo đẩy. | Có SRS |
| ADM-22 | Tham số hệ thống | Chỉnh quy tắc mà không cần sửa code. | Có SRS |
| ADM-23 | Tài khoản quản trị | Phân quyền cho team vận hành. | Có SRS |
| ADM-25 | Nhật ký quản trị | Tra cứu ai đã làm gì trên Web admin. | Có SRS |
| ADM-26 | Điều khoản và chính sách | Quản lý phiên bản Điều khoản, Chính sách quyền riêng tư và Chính sách dữ liệu nhạy cảm. | Có SRS |
| ADM-27 | Bảng xếp hạng | Xem số nhóm chơi và bảng xếp hạng từng mùa theo thành phố, kèm thành viên nhóm (KAN-104). | Có SRS |

**Trang web công khai**

| Mã | Tên | Làm gì | Trạng thái |
| --- | --- | --- | --- |
| ADM-24 | Yêu cầu xóa tài khoản và dữ liệu | Cho người dùng yêu cầu xóa tài khoản và dữ liệu mà không cần mở app. | Có SRS |

## 8. Luồng màn hình

### 1. Lần đầu dùng app

Người dùng mới mở app, xem giới thiệu, xác thực email bằng mã OTP, tạo tên đăng nhập và mật khẩu (QĐ-42), tạo hồ sơ và vào Trang chủ.

- Luồng chính: APP-01 Màn hình chờ –(Chưa có phiên, chưa xem giới thiệu)→ APP-02 Giới thiệu, trang 1 –(Vuốt trái hoặc bấm Tiếp)→ APP-02 Giới thiệu, trang 2 –(Vuốt trái hoặc bấm Tiếp)→ APP-02 Giới thiệu, trang 3 –(Bấm Bắt đầu)→ APP-03 Đăng nhập –(Bấm Đăng ký ngay)→ APP-49 Đăng ký – Bước 1: Email –(Nhập email, tích 2 ô đồng ý, bấm Gửi mã xác nhận)→ APP-04 Nhập mã OTP (xác thực email) –(Nhập đủ 6 số từ email)→ APP-52 Đăng ký – Bước 2: Tên đăng nhập, mật khẩu –(Điền đủ, bấm Hoàn tất đăng ký)→ APP-05 Tạo hồ sơ –(Điền đủ, bấm Tiếp tục)→ APP-06 Xin quyền –(Bấm Bắt đầu chơi)→ APP-07 Trang chủ
- Đăng ký nhanh bằng Google / Apple: APP-03 Đăng nhập –(Bấm Google hoặc Apple (iOS))→ APP-03 Bảng đồng ý điều khoản –(Tích 2 ô, bấm Đồng ý và tiếp tục)→ APP-05 Tạo hồ sơ
- Tài khoản đang chờ xóa: APP-03 Đăng nhập –(Đăng nhập đúng thông tin)→ APP-03 MSG-03-12 Khôi phục tài khoản
- Người dùng đã có tài khoản: APP-03 Đăng nhập –(Nhập tên đăng nhập / email, mật khẩu, bấm Đăng nhập)→ APP-07 Trang chủ
- Người dùng đã đăng nhập: APP-01 Màn hình chờ –(Có phiên trên máy)→ APP-07 Trang chủ (kiểm tra phiên, QĐ-71)
- Phiên hết hạn hoặc tài khoản bị khóa khi mở app: APP-01 Màn hình chờ –(Có phiên trên máy)→ APP-07 Trang chủ –(Kiểm tra phiên trả 401 / LOCKED)→ APP-03 Đăng nhập, kèm MSG-01-04 / MSG-01-05
- Sai mật khẩu quá số lần (mặc định 5): APP-03 Báo sai thông tin –(Sai lần thứ 5)→ APP-03 MSG-03-04 Tạm khóa 15 phút
- Quên mật khẩu: APP-03 Đăng nhập –(Bấm Quên mật khẩu?)→ APP-48 Quên mật khẩu –(Bấm Gửi mã xác nhận)→ APP-04 Nhập mã OTP (đặt lại) –(Nhập đủ 6 số)→ APP-50 Đặt mật khẩu mới –(Bấm Lưu mật khẩu)→ APP-03 Đăng nhập lại
- Nhập sai mã OTP: APP-04 Nhập mã OTP –(Nhập sai)→ APP-04 Báo mã chưa đúng
- Chưa đủ 16 tuổi: APP-05 Tạo hồ sơ –(Chọn ngày sinh dưới 16 tuổi)→ APP-05 MSG-05-13

### 2. Làm nhiệm vụ

Đến nơi làm nhiệm vụ, một người check-in, chụp ảnh kép và gửi là xong.

- Luồng chính: APP-07 Trang chủ –(Bấm thẻ nhiệm vụ)→ APP-09 Chi tiết nhiệm vụ –(Bấm Làm nhiệm vụ)→ APP-17 Check-in vị trí –(Bấm Check-in (hợp lệ, chuyển thẳng))→ APP-18 Chụp camera sau –(Bấm nút chụp)→ APP-18 Tự chụp camera trước –(Sau 3 giây)→ APP-19 Xem lại ảnh và gửi (đủ ≥ 2 khuôn mặt) –(Bấm Gửi và hoàn thành)→ APP-20 Hoàn thành –(Bấm Xem hộ chiếu)→ APP-22 Hộ chiếu của tôi
- Chưa tới nơi: APP-17 Còn ở ngoài vùng –(Server báo ngoài vùng)→ APP-21 Bạn chưa tới nơi
- Ảnh chưa đủ 2 khuôn mặt: APP-18 Chụp ảnh kép –(AI đếm dưới 2 khuôn mặt)→ APP-18 MSG-18-04 Chưa đủ 2 người
- Nhóm mới có 1 người: APP-09 Chi tiết nhiệm vụ –(Bấm Mời thêm bạn)→ APP-13 Mời thành viên
- Quá 2 phút sau check-in: APP-18 Chụp ảnh kép –(Hết 2 phút)→ APP-21 Hết 2 phút rồi
- Chưa có nhóm: APP-09 Chi tiết nhiệm vụ –(Bấm Tạo nhóm)→ APP-12 Tạo nhóm –(Tạo xong, bấm Xong ở APP-13)→ APP-09 Quay lại Chi tiết nhiệm vụ

### 3. Nhóm

Tạo nhóm, mời bạn, vào nhóm bằng mã và quản lý nhóm.

- Luồng chính: APP-11 Nhóm của tôi –(Bấm Tạo nhóm)→ APP-12 Tạo nhóm –(Đặt tên, bấm Tạo nhóm)→ APP-13 Mời thành viên –(Bấm Xong)→ APP-15 Chi tiết nhóm –(Bấm bánh răng)→ APP-16 Quản lý nhóm
- Vào nhóm bằng mã / link: APP-11 Nhóm của tôi –(Bấm Nhập mã nhóm)→ APP-14 Nhập mã nhóm –(Bấm Tìm nhóm)→ APP-14 Xem trước nhóm –(Bấm Gửi yêu cầu tham gia)→ APP-14 Chờ trưởng nhóm duyệt –(Trưởng nhóm duyệt ở APP-16)→ APP-15 Chi tiết nhóm
- Đổi nhóm đang thao tác: APP-07 Trang chủ –(Bấm Đổi nhóm)→ APP-46 Bảng chọn nhóm –(Chọn nhóm khác)→ APP-07 Trang chủ
- Trưởng nhóm quản lý thành viên: APP-16 Quản lý nhóm –(Bấm … ở thành viên)→ APP-16 Chuyển quyền / Xóa –()→ APP-16 Giải tán nhóm
- Trưởng nhóm rời nhóm: APP-16 Quản lý nhóm –(Bấm Rời nhóm)→ APP-16 Chọn trưởng nhóm kế nhiệm –(Chọn 1 người, bấm Chuyển quyền và rời nhóm)→ APP-11 Nhóm của tôi

### 4. Nhiệm vụ bí mật và Premium

Tài khoản chưa có Premium mở khóa nhiệm vụ bí mật bằng gói Premium.

- Luồng chính: APP-07 Trang chủ –(Bấm Nhiệm vụ bí mật)→ APP-10 Nhiệm vụ bí mật (khóa) –(Bấm Mở khóa bằng Premium)→ APP-34 Giới thiệu Premium –(Bấm Dùng thử, xác nhận trong hộp thoại mua của App Store / Google Play (không qua APP-35, QĐ-54))→ APP-10 Nhiệm vụ bí mật (mở) –(Bấm Làm nhiệm vụ)→ APP-17 Check-in vị trí

### 5. Hộ chiếu, ảnh và poster

Xem tem đã sưu tầm, ảnh của nhóm và tạo poster cuối mùa.

- Luồng chính: APP-22 Hộ chiếu của tôi –(Bấm con tem)→ APP-23 Chi tiết tem
- Từ Chi tiết nhóm: APP-15 Chi tiết nhóm –(Bấm Album)→ APP-24 Album ảnh nhóm –(Bấm một ảnh)→ APP-23 Chi tiết tem
- Poster mùa: APP-15 Chi tiết nhóm –(Bấm Poster mùa)→ APP-25 Poster mùa –(Bấm Đổi ảnh)→ APP-25 Chọn ảnh cho poster
- Thành tích cá nhân: APP-40 Tab Tôi –(Bấm Bộ sưu tập)→ APP-26 Bộ sưu tập của tôi –(Bấm một thành phố)→ APP-45 Tem theo thành phố

### 6. Bảng xếp hạng

Xem nhóm nào đang dẫn đầu thành phố và điểm của nhóm mình.

- Luồng chính: APP-27 Xếp hạng thành phố –(Bấm một nhóm)→ APP-28 Chi tiết hạng nhóm

### 7. Đề xuất nhiệm vụ

Người chơi gửi ý tưởng nhiệm vụ, theo dõi trạng thái và sửa khi admin yêu cầu.

- Luồng chính: APP-40 Tab Tôi –(Bấm Đề xuất nhiệm vụ)→ APP-31 Đề xuất của tôi –(Bấm +)→ APP-29 Gửi đề xuất –(Bấm ô Địa điểm)→ APP-30 Chọn địa điểm –(Chọn xong, bấm Gửi đề xuất)→ APP-31 Đề xuất của tôi
- Admin yêu cầu bổ sung: APP-31 Đề xuất của tôi –(Bấm đề xuất Cần bổ sung)→ APP-44 Chi tiết đề xuất –(Bấm Sửa và gửi lại)→ APP-29 Sửa đề xuất –(Bấm Gửi lại)→ APP-31 Đề xuất của tôi

### 8. Voucher

Hoàn thành nhiệm vụ tài trợ nhận voucher, quán quét mã QR tại quầy.

- Luồng chính: APP-20 Hoàn thành –(Bấm Xem voucher)→ APP-32 Ví voucher –(Bấm voucher)→ APP-33 Chi tiết voucher, hiện mã QR –(Quán quét mã)→ APP-33 Đã dùng

### 9. Chung kết mùa và vé

Mua 01 vé sự kiện offline cuối mùa (không qua màn chọn vé) và dùng vé ở cửa.

- Luồng chính: APP-07 Trang chủ –(Bấm banner chung kết)→ APP-36 Chung kết mùa –(Bấm Mua vé (01 vé))→ APP-35 Thanh toán vé –(Thanh toán thành công)→ APP-38 Vé của tôi –(Bấm Lưu vé về máy)→ APP-38 Đã lưu ảnh vé

### 10. Cá nhân, thông báo, cài đặt

Các màn hình quản lý tài khoản và thông báo.

- Luồng chính: APP-40 Tab Tôi –(Bấm Cài đặt)→ APP-42 Cài đặt –(Bấm Xóa tài khoản)→ APP-42 Xác nhận xóa
- Sửa hồ sơ: APP-40 Tab Tôi –(Bấm Sửa)→ APP-41 Chỉnh sửa hồ sơ
- Đổi mật khẩu: APP-42 Cài đặt –(Bấm Đổi mật khẩu)→ APP-51 Đổi mật khẩu –(Bấm Cập nhật mật khẩu)→ APP-42 Cài đặt (MSG-51-06)
- Thông báo: APP-07 Trang chủ –(Bấm chuông)→ APP-39 Thông báo
- Báo cáo sự cố và hỗ trợ: APP-40 Tab Tôi –(Bấm Cài đặt)→ APP-42 Cài đặt –(Bấm Báo cáo sự cố và Hỗ trợ)→ APP-43 Báo cáo sự cố và Hỗ trợ (toàn màn hình)

### 11. Thanh điều hướng dưới cùng

5 tab chính, bấm từ bất kỳ màn hình chính nào.

- Luồng chính: APP-07 Tuần này –()→ APP-11 Nhóm –()→ APP-22 Hộ chiếu –()→ APP-27 Xếp hạng –()→ APP-40 Tôi

## 9. Yêu cầu phi chức năng chung

### NFR-01 – Hiệu năng (phía người dùng)

- Chỉ số đo được (QĐ-62, theo QĐ-15; đo trên máy tầm trung, mạng 4G ổn định ≥ 10 Mbps, độ trễ ≤ 100 ms): (1) mở app tới khi thấy nội dung đầu tiên ≤ 2,5 giây; (2) màn hình danh sách hiện khung xương ≤ 0,3 giây sau khi mở; (3) dữ liệu thật hiện ≤ 2 giây; (4) cuộn danh sách 100 dòng đạt ≥ 55 khung hình / giây. Các NFR riêng của từng màn hình dùng đúng các mốc này thay cho cách nói “mượt”, “vài giây”.
- Màn hình danh sách (nhiệm vụ, nhóm, bảng xếp hạng, hộ chiếu) hiện khung xương ngay khi mở, không để trắng, rồi thay bằng dữ liệu thật khi máy chủ trả về.
- Thao tác ghi dữ liệu (lưu hồ sơ, tạo nhóm, gửi đề xuất) có trạng thái đang xử lý rõ ràng và khóa bấm lặp.
- Chỉ số nghiệm thu UAT (hệ điều hành, crash-free, uptime, chịu tải, sao lưu, mã hóa, nhật ký quản trị, tiếp cận) xem bảng NFR-08 – Bộ chỉ số tiêu chuẩn MVP (chốt N-02, QĐ-29).

### NFR-02 – Mạng và dữ liệu

- App không lưu dữ liệu nghiệp vụ trên máy (QĐ-15): mọi nội dung đều gọi máy chủ mỗi lần mở màn hình, nên app không có chế độ xem ngoại tuyến.
- Danh sách duy nhất dữ liệu được lưu trên máy (QĐ-15, GT-058; lúc mở app (QĐ-72), APP-47 và mọi màn hình dùng đúng danh sách này): (1) token phiên đăng nhập (mã hóa, NFR-06); (2) cờ “đã xem giới thiệu”; (3) thành phố đang xem; (4) nhóm đang chọn; (5) link đang chờ mở; (6) mốc thời gian ẩn banner (banner Premium, gợi ý cập nhật, nhắc bật thông báo); (7) mã thiết bị ngẫu nhiên do app tạo lần đầu (không phải mã phần cứng), gửi kèm khi đăng nhập để chống dò mật khẩu theo thiết bị (APP-03 BR-13); (8) bộ giao diện đã chọn (APP-42 BR-14, bổ sung 23/12/2026). App không lưu check-in, ảnh kép hay lượt nộp để gửi sau.
- Ngoại lệ duy nhất cho việc dùng khi mất mạng: người dùng bấm “Lưu vé về máy” ở APP-38 để lưu thẻ vé thành ảnh PNG/JPG trong Thư viện ảnh, mở quét QR ở cửa sự kiện (QĐ-22).
- Màn khởi động và màn giới thiệu chạy được khi không có mạng vì nội dung đóng gói sẵn trong app.
- Mất mạng giữa chừng thì app hiện banner MSG-47-01 ở đầu màn hình, không khóa app, cho thử lại theo APP-47 và không mất dữ liệu người dùng đang nhập.
- Ảnh tải lên chạy nền, không chặn người dùng thao tác tiếp.
- Trong lúc chờ máy chủ, màn hình danh sách hiện khung xương chứ không để trắng.

### NFR-03 – Khả năng tiếp cận

- Mọi màn hình hỗ trợ trình đọc màn hình (VoiceOver / TalkBack): thành phần tương tác có nhãn đọc được, thông báo lỗi được đọc ngay khi xuất hiện.
- Độ tương phản màu chữ so với nền tối thiểu 4,5:1 (WCAG, NFR-08).
- Hỗ trợ cỡ chữ hệ thống lớn, bố cục không vỡ và không cắt mất chữ.
- Vùng chạm nhỏ nhất 44 × 44 điểm.
- Người dùng bật “giảm chuyển động” trên điện thoại thì app tắt hiệu ứng động, chỉ hiện kết quả cuối.
- Màn hình có ô nhập phải cuộn được khi bàn phím bật; nút chính không bị bàn phím che.

### NFR-04 – Hiển thị và thiết bị

- Hỗ trợ điện thoại màn hình từ 4,7 inch tới 6,9 inch, chỉ hướng dọc (mọi màn hình APP-01 tới APP-52).
- MVP dùng giao diện sáng theo bộ nhận diện, không đổi theo chế độ tối của điện thoại.
- Phông chữ hỗ trợ đủ dấu tiếng Việt và đóng gói sẵn trong app, không tải từ mạng.
- Hiệu ứng chuyển màn ngắn, không làm người dùng phải chờ; người dùng bật “giảm chuyển động” thì tắt hiệu ứng (NFR-03).

### NFR-05 – Ngôn ngữ và vùng

- MVP chỉ có tiếng Việt.
- Mọi mốc thời gian, hạn chót và đếm ngược tính theo giờ Việt Nam, kể cả khi điện thoại đặt múi giờ khác.
- Ngày tháng hiển thị theo định dạng ngày/tháng/năm; tiền tệ hiển thị theo đồng Việt Nam.

### NFR-06 – Bảo mật và riêng tư

- Mọi kết nối tới máy chủ dùng HTTPS, mã hóa đường truyền TLS 1.2 trở lên.
- Token phiên đăng nhập và dữ liệu nhạy cảm lưu trên máy được mã hóa AES-256 / iOS Keychain / Android Keystore; tuyệt đối không lưu dạng văn bản thường.
- Mã xác thực, mã voucher và mã vé không được ghi vào nhật ký của app hay hiện trong thông báo lỗi.
- Vị trí chỉ được lấy đúng lúc check-in, không theo dõi nền; dừng lấy vị trí ngay khi rời màn hình.
- Trong ứng dụng, Album nhóm chỉ hiện với thành viên hiện tại của nhóm; người đã rời nhóm vẫn giữ tem và xem được ảnh kép gắn với các tem đạt trước khi rời, không xem được ảnh nhóm phát sinh sau đó. Ngoài ứng dụng, mỗi thành viên có nút Chia sẻ để tự đăng ảnh lên mạng xã hội; app không chặn và không hỏi xác nhận thêm. Điều này được nêu rõ trong Chính sách quyền riêng tư để người dùng biết ảnh có thể được bạn cùng nhóm chia sẻ ra ngoài.
- (Áp dụng khi vận hành thật, QĐ-60) Hoàn tiền khi Ban tổ chức hủy sự kiện chung kết: hoàn đúng số tiền đã thanh toán về phương thức ban đầu trong 7–14 ngày làm việc, do đội vận hành xác nhận trên Web admin (ADM-13) và ghi nhật ký quản trị (BR-05 của APP-38, QĐ-39). Bản demo chỉ ghi nhận trạng thái hoàn tiền.
- Phiên đăng nhập tự động hết hạn sau 90 ngày liên tục không hoạt động (không mở app); người dùng phải đăng nhập lại (BR-09 của APP-03, GT-065).
- Thời hạn lưu trữ (GT-033): tọa độ check-in, nhật ký đăng nhập có IP / thiết bị, nhật ký gửi mã OTP lưu 90 ngày (tham số thời hạn lưu ở ADM-22) rồi xóa hoặc ẩn danh hóa khi admin chạy “Dọn dữ liệu đến hạn” (ADM-22, ít nhất mỗi tuần, QĐ-82) (tọa độ chỉ còn mức thành phố để thống kê). Ngày sinh lưu dạng mã hóa cấp trường, chỉ dùng để kiểm tra tuổi; thống kê chỉ dùng năm sinh. Bản ghi đồng ý điều khoản giữ suốt thời gian tài khoản tồn tại và 5 năm sau khi xóa để chứng minh sự đồng ý, ở dạng ẩn danh.
- Dữ liệu khuôn mặt (GT-076): AI đếm khuôn mặt ở APP-18 chạy cục bộ trên máy, ở MVP máy chủ chưa đếm lại, chỉ lưu số khuôn mặt app gửi lên (QĐ-68; khi bổ sung đếm lại ở máy chủ thì áp dụng cùng nguyên tắc dưới đây); cả hai chỉ đếm số khuôn mặt, không nhận dạng danh tính, không trích xuất hay lưu đặc trưng / dữ liệu sinh trắc học. Chỉ lưu ảnh kép và con số đếm được.
- Yêu cầu gỡ ảnh có mặt mình (GT-033): người dùng (kể cả người đã xóa tài khoản, qua trang ADM-24) gửi yêu cầu qua APP-43 danh mục “Khác” (nội dung không phù hợp), chỉ rõ ảnh kép; đội vận hành xem ở ADM-15 và ẩn ảnh đó khỏi Album, Chi tiết tem của mọi thành viên trong tối đa 7 ngày làm việc (tem vẫn giữ). Kết quả gửi về người yêu cầu qua thông báo luôn gửi (APP-39).
- Người dưới 16 tuổi (QĐ-48): máy chủ kiểm tra lại tuổi; chưa đủ tuổi thì khóa tài khoản, xóa ngay dữ liệu đã thu thập (email, mã Google / Apple...), chỉ giữ nhật ký ẩn danh (BR-11 của APP-05, NĐ 13/2023).
- Xóa tài khoản và ẩn danh hóa (chốt N-03, QĐ-30), tách 3 nhóm dữ liệu: (1) Dữ liệu định danh cá nhân (PII: tên hiển thị, tên đăng nhập, email, mật khẩu đã băm, mã Google / Apple ID, ngày sinh, giới tính, ảnh đại diện, lịch sử tọa độ check-in, nhật ký đăng nhập) xóa vĩnh viễn sau 30 ngày kể từ lúc xác nhận xóa; đăng nhập lại trong 30 ngày thì hủy lệnh xóa và khôi phục tài khoản. (2) Dữ liệu giao dịch và chứng từ kế toán (đơn vé APP-35, giao dịch Premium APP-34, mã giao dịch cổng thanh toán, số tiền, thời gian) lưu tối thiểu 5 năm theo Luật Kế toán / Thuế (Áp dụng khi vận hành thật với vé, QĐ-60), nhưng ẩn danh hóa sau 30 ngày: gỡ hẳn liên kết với User ID thật, gán mã ẩn danh “Deleted_User_#xxxx”; riêng vé chưa dùng và hoàn tiền đang chờ thì giữ liên kết tới khi xử lý xong (BR-08 của APP-38). (3) Kỷ niệm chung của nhóm (ảnh kép, tem của nhóm) giữ nguyên trong Album / Hộ chiếu của thành viên còn lại; tên người đã xóa hiện là “Người dùng đã rời đi” (BR-03 của APP-42).

### NFR-07 – Tuân thủ cửa hàng ứng dụng

- Có chức năng xóa tài khoản ngay trong app theo yêu cầu của App Store và Google Play (APP-42).
- Có trang web công khai để yêu cầu xóa tài khoản và dữ liệu mà không cần cài app (ADM-24, xác thực bằng OTP email), theo yêu cầu khai báo Data deletion của Google Play (GT-003).
- App có đăng nhập Google nên trên iOS phải có Đăng nhập bằng Apple (Guideline 4.8 của App Store); chấp nhận email ẩn …@privaterelay.appleid.com (QĐ-46).
- Premium bán bằng In-App Purchase của App Store / Google Play, có nút “Khôi phục giao dịch” (QĐ-54).
- Mọi quyền truy cập phải khai báo câu giải thích trong cấu hình app; thiếu câu giải thích có thể bị App Store từ chối.
- Có đường dẫn tới điều khoản sử dụng và chính sách quyền riêng tư ngay trong app.
- App có nội dung do người dùng tạo (tên nhóm, ảnh nhóm, ảnh đại diện, ảnh kép) nên phải có kênh để người dùng báo cáo nội dung không phù hợp: APP-43 Báo cáo sự cố và Hỗ trợ, mở từ Cài đặt. Quản trị viên xử lý báo cáo trên Admin Portal và có quyền khóa tài khoản vi phạm.

### NFR-08 – Bộ chỉ số tiêu chuẩn MVP (mốc nghiệm thu UAT, quy mô 10.000–50.000 người dùng)

- Hệ điều hành tối thiểu: iOS 15.0+ và Android 9.0+ (API 28), bảo đảm hỗ trợ tốt camera kép và GPS.
- Tỷ lệ không sập app (crash-free rate): ≥ 99,5% phiên người dùng, giám sát qua Firebase Crashlytics.
- Độ sẵn sàng hệ thống (uptime): ≥ 99,0%, không tính thời gian bảo trì định kỳ có thông báo trước (MSG-47 của APP-47).
- Chịu tải đồng thời: 1.000 CCU ở trạng thái bình thường; (Áp dụng khi vận hành thật, QĐ-60) 3.000 CCU lúc mở bán vé (APP-36 → APP-35), có khóa giữ chỗ vé 5 phút tính từ lúc bấm “Mua vé” tạo đơn, để chống bán lố số vé (BR-09 của APP-35). Bảng xếp hạng chịu tải hiển thị 100 nhóm (BR-05 của APP-27).
- Sao lưu và khôi phục: sao lưu dữ liệu tự động tối thiểu 1 lần/ngày; RPO ≤ 24 giờ, RTO ≤ 4 giờ.
- Bảo mật và mã hóa: TLS 1.2+ cho đường truyền; token phiên đăng nhập và dữ liệu nhạy cảm lưu cục bộ mã hóa bằng AES-256 / iOS Keychain / Android Keystore, không lưu văn bản thường (NFR-06).
- Nhật ký quản trị (audit log): bắt buộc ghi Admin ID, thời gian, đối tượng, giá trị cũ → giá trị mới cho 8 thao tác nhạy cảm: (1) khóa / mở khóa tài khoản người dùng; (2) hủy tem, hủy lượt hoàn thành hoặc ẩn ảnh vi phạm; (3) chốt mùa (chốt bảng xếp hạng cuối mùa và mở poster, ADM-19); (4) thay đổi tham số hệ thống ADM-22; (5) hủy hoặc dời lịch sự kiện chung kết (ADM-12); (6) xác nhận hoàn tiền vé (ADM-13); (7) thay đổi giá vé, số giờ mua sớm, mức giảm cho Premium ở ADM-12 (GT-055); (8) dọn dữ liệu đến hạn ở ADM-22 (chỉ ghi số lượng từng loại, QĐ-82).
- Khả năng tiếp cận (WCAG): độ tương phản màu chữ so với nền ≥ 4,5:1; hỗ trợ đầy đủ trình đọc màn hình VoiceOver / TalkBack cho các nút điều hướng và ô nhập liệu chính (NFR-03).

## 10. Quyết định đã chốt (QĐ)

| Mã | Ngày | Quyết định | Nội dung | Ảnh hưởng |
| --- | --- | --- | --- | --- |
| QĐ-82 | 22/12/2026 | Máy chủ không có tác vụ tự chạy theo giờ (thay QĐ-79) | Mọi việc chạy khi người dùng hoặc admin thao tác, để máy chủ được phép tắt khi không có người dùng (chạy được trên gói máy chủ miễn phí). (1) Chốt mùa: admin bấm “Chốt mùa” ở ADM-19 khi mùa đã kết thúc đủ 1 ngày; một lần bấm chốt bảng xếp hạng và mở poster; nhật ký ghi tên admin; chưa chốt thì APP-27 vẫn hiện “Đang chốt kết quả”. (2) Dọn dữ liệu đến hạn: admin bấm ở ADM-22, ít nhất 1 lần mỗi tuần theo quy trình vận hành: xóa vĩnh viễn tài khoản đã chờ xóa đủ 30 ngày; xóa tọa độ check-in, nhật ký đăng nhập, mã OTP quá thời hạn lưu; xóa phiên xác thực email hết hạn; xóa thông báo quá 90 ngày. Tài khoản hết 30 ngày coi như đã xóa ngay (không đăng nhập, không khôi phục được); đăng ký lại bằng email đó thì máy chủ xóa tài khoản cũ ngay trong lần đăng ký. (3) ADM-02 có ô “Việc cần làm” cho Quản trị; số liệu thống kê tính khi mở dashboard, không tổng hợp theo giờ. (4) ADM-21 bỏ tab Lịch tự động và hẹn giờ, chỉ gửi ngay. (5) Nhắc nhiệm vụ tuần mới (07:00 ngày đầu tuần, MSG-39-03) và nhắc hạn (18:00 ngày cuối tuần, MSG-39-04 đổi thành nhắc chung) do app tự đặt lịch trên máy, không qua máy chủ, không lưu trong APP-39. (6) Thông báo theo giờ của phần phát triển sau (voucher sắp hết hạn, nhắc trước giờ sự kiện, Premium sắp hết hạn) chốt cách làm khi phát triển, theo cùng nguyên tắc. | ADM-02, ADM-05, ADM-19, ADM-21, ADM-22, APP-03, APP-25, APP-27, APP-39, APP-42, APP-49, NFR-06, NFR-08 |
| QĐ-81 | 22/12/2026 | Công cụ đo lường và giám sát lỗi (KAN-20) | (1) Sự kiện ở mục “Sự kiện đo lường” xảy ra trên app gửi Firebase Analytics; sự kiện xảy ra trên máy chủ (thao tác Web admin như admin_login, schedule_save, proposal_decision, terms_publish; group_join khi trưởng nhóm duyệt; badge_earned khi trao huy hiệu) ghi log máy chủ `event=<tên> …`. Web admin không gắn công cụ đo lường trên trình duyệt. (2) Crash app giám sát bằng Firebase Crashlytics (NFR-08); lỗi API 5xx ghi log mức ERROR kèm requestId, cảnh báo theo log. (3) Không gửi dữ liệu cá nhân, không đặt user id, tắt thu mã quảng cáo; bản debug không gửi. (4) Tên sự kiện theo quy định của Firebase: không bắt đầu bằng `google_`, `firebase_`, `ga_`; vì vậy APP-42 đổi `google_link` → `link_google`, `apple_link` → `link_apple`. | APP-42, ADM-01, ADM-05, ADM-07, ADM-26, APP-14, APP-26; NFR-08 |
| QĐ-80 | 17/12/2026 | Album ảnh nhóm: ảnh không có tem, ô ảnh, tải cả mùa | (1) Ảnh có tem của người xem mở APP-23. Ảnh không có tem (người vào nhóm sau khi ảnh chụp, hoặc không nằm trong danh sách người nhận tem) mở màn xem ảnh toàn màn hình trong APP-24, chỉ có “Đóng” và “Tải ảnh”, không chia sẻ; không trao thêm tem. (2) Ô ảnh trong lưới không chồng ảnh camera trước nhỏ vì ảnh kép đã ghép sẵn; con tem nhỏ ở góc theo độ khó. (3) MVP chưa làm dịch vụ tải nền: “Tải cả mùa” chạy tiếp khi sang màn khác, khi app xuống nền chạy tới khi hệ điều hành tạm dừng và tiếp tục khi mở lại; app bị tắt hẳn thì tải lại từ đầu. Dịch vụ tải nền để phát triển sau. | APP-24, APP-23 |
| QĐ-79 | 14/12/2026 | (đã thay thế bởi QĐ-82) Tự chốt bảng xếp hạng và mở poster | Bỏ thao tác tay “Chốt bảng xếp hạng” và “Mở poster”. Mùa kết thúc đủ 1 ngày thì hệ thống tự chốt và mở poster; 1 ngày đó để xử lý báo cáo, hủy lượt sai. Web admin gộp “Chờ chốt”, “Đã chốt” thành “Đã kết thúc”; bỏ email nhắc chốt. | ADM-19, APP-27, APP-25 |
| QĐ-78 | 14/12/2026 | Mùa Nháp và bù nhiệm vụ cho tuần đang chạy | (1) Biểu mẫu mùa có ô Trạng thái để chọn Nháp, công bố hoặc hủy. Mùa Nháp app không thấy, admin sửa tên / ngày / số tuần, hủy (mùa ở lại danh sách là Đã hủy) và xếp lịch thoải mái; bấm “Công bố” mới chạy, không đưa về Nháp được. Mùa đã có coi như đã công bố. (2) Tuần đang chạy còn ô trống thì xếp thêm được (hỏi xác nhận, hiện ngay trên app); ô đã có nhiệm vụ không đổi, không gỡ; tuần đã qua chỉ xem. Hạn làm vẫn là cuối tuần đó. | ADM-19, ADM-05 |
| QĐ-77 | 13/12/2026 | Mỗi thành phố có mùa riêng (thay phần (2) của QĐ-74) | Mỗi mùa thuộc một thành phố, có ngày bắt đầu và số tuần riêng. Chỉ các mùa của cùng một thành phố không được trùng thời gian. Tuần chơi, lịch nhiệm vụ, bảng xếp hạng, hạn đổi nhóm, chốt bảng và mở poster tính theo mùa của thành phố. Lý do: bảng xếp hạng chỉ xếp trong từng thành phố, nên không cần các thành phố cùng chu kỳ. Mùa chung đã có được tách thành mùa riêng cho từng thành phố. | ADM-19, ADM-05, APP-07, APP-27, APP-28, APP-22, APP-26 |
| QĐ-76 | 13/12/2026 | Chỉ mời vào nhóm bằng mã (bỏ link mời và QR) | Người được mời tự nhập mã nhóm 6 ký tự ở APP-14. APP-13 chỉ còn mã và nút “Sao chép mã”. Bỏ link mời, QR, nút chia sẻ, chế độ mở APP-14 từ link và MSG-14-03. Lý do: quét QR hoặc bấm link cần tên miền và app trên cửa hàng, khó dùng ở MVP; nhập mã đủ đơn giản. Mã QR của voucher và vé không đổi. | APP-12, APP-13, APP-14, APP-01 |
| QĐ-75 | 08/12/2026 | Tuần chơi tính theo ngày bắt đầu mùa (thay mốc Thứ Hai – Chủ nhật của QĐ-50, QĐ-56) | Mùa bắt đầu ngày nào cũng được. Tuần chơi là 7 ngày liên tiếp tính từ ngày bắt đầu mùa, từ 00:00:00 ngày đầu tới 23:59:59 ngày thứ 7 (giờ Việt Nam). Các mùa không trùng thời gian nhưng được sát nhau, bỏ khoảng nghỉ 6–8 ngày. Chỗ nào trong SRS ghi “Thứ Hai” / “Chủ nhật” cho mốc tuần chơi thì hiểu là ngày đầu / ngày cuối của tuần chơi. | ADM-05, ADM-19, APP-07, APP-17, APP-22, APP-27 |
| QĐ-74 | 08/12/2026 | Độ dài mùa thay đổi được (thay phần “12 tuần” của QĐ-02, QĐ-56) | (1) Mỗi mùa 4–52 tuần liên tiếp, chọn khi tạo ở ADM-19, điền sẵn theo tham số “Số tuần mặc định của mùa” ở ADM-22 (mặc định 12). Ngày bắt đầu và khoảng cách giữa 2 mùa: xem QĐ-75. (2) (đã thay thế bởi QĐ-77) Mùa dùng chung cho mọi thành phố. (3) Hộ chiếu, biểu đồ điểm theo tuần, lịch nhiệm vụ, huy hiệu “Đủ mùa” và poster tính theo số tuần thật của mùa; chỗ nào trong SRS hoặc mockup còn ghi 12 tuần / 36 ô thì hiểu là ví dụ cho mùa 12 tuần. (4) Admin sửa / xóa được mùa Sắp tới; mùa Đang chạy chỉ đổi tên hoặc kết thúc sớm (ADM-19 AC-04). (5) Thành phố mở giữa mùa (tuần 1 của mùa chưa có nhiệm vụ) không cấp huy hiệu “Đủ mùa” trong mùa đó. | ADM-05, ADM-19, ADM-22, APP-22, APP-25, APP-26, APP-28, APP-45 |
| QĐ-73 | 03/12/2026 | Đăng ký bằng email (APP-49): độ dài email, đọc điều khoản trong app, giới hạn gửi mã | (1) Email và ô “Tên đăng nhập hoặc Email” tối đa 100 ký tự ở mọi nơi nhập (APP-03, APP-48, APP-49, ADM-01); tên đăng nhập giữ 4–20 ký tự (BR-02 của APP-52). (2) (sửa 04/12/2026) Bấm cụm gạch chân Điều khoản / Chính sách thì app mở trang web công khai `/terms`, `/sensitive-data-policy` của phiên bản đang hiệu lực bằng trình duyệt trong app; áp dụng cho APP-49 và bảng đồng ý của APP-03. (3) Khi đăng ký bằng email, app chỉ gửi trạng thái 2 ô tích; máy chủ ghi phiên bản đang hiệu lực và thời điểm nhận yêu cầu (giờ máy chủ). (4) Giới hạn gửi mã OTP thêm theo IP (20) và theo thiết bị (10) trong cùng cửa sổ, chỉnh ở ADM-22, dùng chung thông báo giới hạn; kiểm tra mã xác thực ứng dụng khi gửi mã áp dụng khi vận hành thật (QĐ-60). (5) Không chặn email dùng một lần ở MVP. | APP-03, APP-04, APP-48, APP-49, ADM-01, ADM-22, ADM-26 |
| QĐ-72 | 02/12/2026 | Màn hình chờ APP-01 là màn khởi động của app (thay một phần QĐ-71; sửa cách ghi 22/12/2026) | (1) APP-01 Màn hình chờ là màn khởi động gốc của hệ điều hành do app cấu hình: nền kem #FFF8EE, logo, tên app GoTogether, khẩu hiệu “Tuần này mình đi đâu?” (ảnh xuất từ logo và font của bộ nhận diện). Mọi nền tảng hiện tên app và khẩu hiệu ngay dưới logo, ở giữa màn hình (Android 12 trở lên gộp cả 3 vào ảnh icon màn khởi động, nằm trong vòng tròn 192dp hệ thống cắt). (2) Trong lúc APP-01 còn hiện, app đọc dữ liệu trên máy (giữ phần (2) của QĐ-71: phiên, cờ đã xem giới thiệu, link đang chờ) rồi mở thẳng màn hình đầu tiên (APP-02, APP-03, APP-07 hoặc màn hình của link), không chờ thêm. (3) Bỏ tham số system.splash.min_display_ms, system.splash.max_wait_ms (ADM-22) và trường splash của /public/app-config. (4) /public/app-config gọi ngầm sau khi màn hình đầu tiên đã hiện (APP-47 BR-11). (5) Giá trị nguồn mở của sự kiện login_view, onboarding_view đổi từ splash thành launch. MSG-01-04, MSG-01-05 hiện ở APP-03. | APP-01, APP-02, APP-03, APP-07, APP-47, ADM-22; QĐ-71 |
| QĐ-71 | 02/12/2026 | Màn hình chờ APP-01 theo hướng Local-first, không gọi API trên Splash (CR-01) (đã cập nhật bởi QĐ-72: phần (1) thay bằng màn khởi động của app; phần (2), (3), (4) vẫn áp dụng) | Theo quy trình Change Request (QĐ-64). (1) APP-01 không gọi bất kỳ API nào kể cả khi đã có phiên (giao diện theo QĐ-72). (2) APP-01 chỉ đọc TokenStorage, hasSeenOnboarding, pendingDeepLink; Bảng điều hướng còn 4 dòng: chưa có phiên + chưa xem giới thiệu → APP-02; chưa có phiên + đã xem → APP-03; có phiên + có link đang chờ → màn hình đích; có phiên → APP-07. (3) Xác nhận phiên (GET /app/auth/session), tài khoản LOCKED / PENDING_DELETION, điều khoản mới (consentRequired), hồ sơ chưa hoàn tất (profileCompleted) và lỗi mạng / 5xx chuyển sang APP-07 hoặc màn hình đích ngay khi vào (BR-14, BR-15 của APP-07); 401 / LOCKED ở mọi API sau đó do AuthInterceptor xử lý. (4) /public/app-config vẫn gọi ngầm sau khi rời APP-01 (BR-11, APP-47). Lý do: mở app nhanh và ổn định, không phụ thuộc mạng ở màn chờ; chấp nhận người dùng có phiên đã hết hạn thấy Trang chủ (khung chờ) một thoáng rồi mới về APP-03. Mã thêm ở APP-07: A7–A9, E4, E5, BR-14, BR-15, V-04–V-07, AT-01–07, session_check_error. | APP-01, APP-03, APP-05, APP-07, ADM-26; QĐ-45 (nơi kiểm tra đồng ý lại) |
| QĐ-01 | 26/11/2026 | Một nhóm gắn với đúng một thành phố | Bỏ mô hình cũ cho phép một nhóm hoạt động ở nhiều thành phố và bỏ loại nhóm “câu lạc bộ”. Câu lạc bộ chỉ là một cách đặt tên nhóm. Mỗi người tham gia tối đa một nhóm trong mỗi thành phố; muốn sang nhóm khác thì phải rời nhóm hiện tại trước. Mỗi thành phố có hộ chiếu và bảng xếp hạng riêng. | Ảnh hưởng APP-05, 07, 08, 09, 11, 12, 14, 15, 16, 19, 22, 25, 27, 34, 36 |
| QĐ-02 | 26/11/2026 | Một mùa kéo dài 12 tuần (đã sửa đổi bởi QĐ-56, QĐ-74) | Ban đầu ghi “3 tháng = 1 quý = 12 tuần”; QĐ-56 chốt lại 1 mùa = 12 tuần liên tiếp (84 ngày), 6–8 ngày giữa 2 mùa cho chốt bảng và chung kết. Mỗi tuần 3 nhiệm vụ thường nên một mùa có 36 ô thường, cộng tối đa 12 ô tem hiếm (QĐ-57). | Ảnh hưởng APP-22, 25, 27, 34, 36 |
| QĐ-03 | (đã thay thế) | Không xác minh nhiều người cùng có mặt | Quyết định cũ chấp nhận rủi ro một người đi một mình. Đã được thay bằng QĐ-18 ngày 27/11/2026. | Xem QĐ-18. |
| QĐ-18 | (đã thay thế) | Xác minh nhóm cùng tham gia bằng check-in đồng thời | Thay QĐ-03. Người đại diện check-in ở APP-17, các thành viên đi cùng bấm “Xác nhận có mặt” ở màn hình mới APP-48 trong 3 phút; máy chủ đọc GPS của người xác nhận đúng 1 lần, kiểm tra cùng bán kính và cùng mức sai số 50 m. Lượt làm nhiệm vụ chỉ hợp lệ khi có tối thiểu 2 người xác nhận, tính cả người đại diện. Ảnh kép bắt buộc chụp trực tiếp trong app, trong 2 phút, và phải thấy tối thiểu 2 khuôn mặt tính chung cả 2 khung hình. | Thêm APP-48 (8 trường, 4 hành động, 5 điều kiện, 8 thông báo, 3 mockup), khung chờ xác nhận ở APP-17 (BR-09 tới BR-12, trường 8 tới 11, AC-06, AC-07, V-08), BR-07 và MSG-18-04 ở APP-18, lý do thất bại MSG-21-11 ở APP-21. Đồng hồ 2 phút nay chỉ chạy sau khi đã đủ người xác nhận. Đã được thay bằng QĐ-19. |
| QĐ-19 | 27/11/2026 | Bỏ màn hình Xác nhận có mặt (APP-48), chống đi một mình bằng đếm khuôn mặt (đã cập nhật bởi QĐ-40: mã APP-48 dùng lại cho Quên mật khẩu) | Thay QĐ-18. Gỡ hoàn toàn APP-48 khỏi danh mục, điều hướng, SRS và prototype, không giữ mã trống; app còn đúng 47 màn hình APP-01 tới APP-47. Check-in GPS hợp lệ ở APP-17 là chuyển thẳng sang APP-18 và bắt đầu đồng hồ 2 phút. Ở APP-18, AI trên thiết bị đếm khuôn mặt trong ảnh kép trước–sau, phải có tối thiểu 2 khuôn mặt mới cho sang bước gửi (MSG-18-04). Gửi trong hạn 2 phút là hoàn thành cho mọi thành viên hiện tại của nhóm. | APP-17 (bỏ BR-09 tới BR-12, trường 8 tới 11, AC-06, AC-07, MSG-17-05, MSG-17-06), APP-18, APP-19, APP-21 (MSG-21-11 đã bỏ), luồng màn hình. |
| QĐ-20 | 27/11/2026 | Quy mô nhóm 1–10 thành viên, tối thiểu 2 để làm nhiệm vụ (đã sửa theo GT-036) | Mỗi nhóm có 1–10 thành viên; nhóm khởi tạo với 1 người và cần tối thiểu 2 thành viên để bắt đầu làm nhiệm vụ. Tinh thần là “cùng nhóm bạn đi cùng nhau” (GT-008), không phải “tất cả thành viên phải có mặt”. Áp dụng đồng nhất cho mọi nhóm, bỏ mọi chỗ ghi “không giới hạn số thành viên”. Nhóm đủ 10 người thì mã mời tạm ngừng nhận yêu cầu (MSG-14-11), trưởng nhóm không duyệt thêm được (MSG-16-11). | APP-11 tới APP-16, APP-19 |
| QĐ-21 | 27/11/2026 | Hộ chiếu cá nhân theo thành phố | APP-22 đổi từ “Hộ chiếu nhóm” thành “Hộ chiếu của tôi”: gắn với User ID, mỗi thành phố 1 cuốn, gom toàn bộ tem người dùng đạt được ở thành phố đó qua mọi nhóm. Người rời nhóm vẫn giữ 100% tem và xem lại được ảnh kép của các tem đạt trước khi rời; chỉ mất quyền xem Album nhóm cũ và quyền dùng voucher chưa dùng của nhóm đó (cập nhật theo QĐ-24). | APP-16, APP-19, APP-20, APP-22, APP-23, APP-24, APP-25, APP-32 |
| QĐ-22 | 27/11/2026 | Lỗi mạng hiện dạng banner, không khóa app; ngoại lệ lưu vé thành ảnh | MSG-47-01 (và MSG-47-08) hiện dạng banner / toast ở đầu màn hình, không có nền tối, người dùng vẫn chuyển tab được. Ngoại lệ duy nhất cho việc dùng khi mất mạng: ở APP-38 người dùng tự lưu thẻ vé thành ảnh PNG/JPG vào Thư viện ảnh để quét QR ở cửa sự kiện. | APP-47 và mọi màn hình gọi máy chủ; APP-38 |
| QĐ-70 | 01/12/2026 | Quy tắc mật khẩu chung cho app và Web admin (PO chốt): 8–20 ký tự, có chữ hoa, chữ thường, số và ký tự đặc biệt | Thay phần (2) của QĐ-69 và quy tắc mật khẩu cũ (8–64 ký tự, có chữ và số). Mọi mật khẩu (đăng ký APP-52, đặt lại APP-50, đổi APP-51, mật khẩu quản trị ADM-01): 8–20 ký tự, có ít nhất 1 chữ hoa, 1 chữ thường, 1 chữ số và 1 ký tự đặc biệt (ký tự không phải chữ cái, chữ số, ví dụ ! @ # $ % & *; chữ có dấu tính là chữ cái), không chứa dấu cách, phân biệt hoa thường. Mọi ô nhập mật khẩu ở app và Web admin (đăng nhập, mật khẩu hiện tại, mật khẩu mới, xác nhận) nhận tối đa 20 ký tự; danh sách điều kiện dưới ô: “8–20 ký tự”, “Chữ hoa, chữ thường, số, ký tự đặc biệt”. Nội dung mới của MSG-52-05, MSG-50-02, MSG-51-02: “Mật khẩu cần 8–20 ký tự, có chữ hoa, chữ thường, số và ký tự đặc biệt, không chứa dấu cách.” Máy chủ kiểm tra lại toàn bộ quy tắc. Sản phẩm chưa phát hành nên không có tài khoản đặt mật khẩu theo quy tắc cũ cần chuyển đổi. | APP-52, APP-50, APP-51, APP-03, ADM-01 |
| QĐ-69 | 01/12/2026 | Bổ sung bảng vai trò Web admin và độ dài tối đa mật khẩu quản trị (phát hiện khi code KAN-15; phần mật khẩu đã cập nhật bởi QĐ-70) | (1) Bảng vai trò ở ADM-23 ghi rõ ADM-25, ADM-26 chỉ Quản trị dùng (khớp mục Vai trò được phép truy cập của 2 màn hình); ADM-24 là trang công khai, không thuộc bảng vai trò. (2) Mật khẩu quản trị 12–64 ký tự (trước đây chưa có tối đa), cùng mức tối đa với mật khẩu app (BR-04 của APP-52). Mật khẩu được phép có chữ có dấu và ký tự đặc biệt nên có thể dài hơn 72 byte; máy chủ phải băm được toàn bộ mật khẩu, không cắt bớt. Phần (2) đã được QĐ-70 thay. | ADM-01, ADM-23, APP-52 |
| QĐ-68 | 30/11/2026 | MVP chỉ đếm khuôn mặt trên app; máy chủ đếm lại để phát triển sau | Thay đổi theo quy trình Change Request (QĐ-64), cập nhật QĐ-49. (1) Ảnh kép chỉ được đếm khuôn mặt trên điện thoại (APP-18, BR-07); không đủ 2 khuôn mặt thì không cho gửi. (2) App gửi kèm số khuôn mặt đếm được; máy chủ lưu để đối chiếu, không đếm lại, không tự gắn cờ nghi ngờ. (3) Ảnh gian lận được xử lý qua báo cáo của người chơi (APP-43, danh mục “Khác”) và admin hủy lượt ở ADM-15; tab “Ảnh nghi ngờ” của ADM-15 ẩn ở MVP. (4) Máy chủ đếm lại khuôn mặt (service đếm khuôn mặt riêng) bổ sung khi cần, không phải sửa app. | APP-18, APP-19, ADM-15, NFR-06, QĐ-49, HOAN X-17 |
| QĐ-67 | 30/11/2026 | Bổ sung để Web admin hoàn chỉnh trước khi code | Thêm ADM-25 Nhật ký quản trị (tra cứu nhật ký bắt buộc ở NFR-08) và ADM-26 Điều khoản và chính sách (đăng phiên bản, bắt đồng ý lại theo QĐ-45). Bổ sung vào màn hình có sẵn: đổi mật khẩu của tài khoản admin (ADM-01), tab Huy hiệu (ADM-20), khối Bảo trì và phiên bản app (ADM-22), yêu cầu bản sao dữ liệu cá nhân (ADM-24, ADM-16). Web admin còn 26 mã ADM-01 tới ADM-26. | ADM-01, 16, 20, 22, 24, 25, 26 |
| QĐ-66 | 30/11/2026 | Hoàn thiện SRS Web admin và trang web công khai (ADM-01 tới ADM-24) | Viết SRS đầy đủ cho 24 màn hình Web admin theo cùng cấu trúc với app (thông tin, luồng, quy tắc, thành phần, hành động, kiểm tra dữ liệu, thông báo mã MSG-Axx-yy, tiêu chí nghiệm thu AT, dữ liệu, NFR, sự kiện). Đăng nhập quản trị chỉ bằng tài khoản tạo ở ADM-23, khóa tạm 15 phút sau 5 lần sai, xác thực 2 bước. Dashboard ngưỡng ≥ 40% nhóm hoạt động hoàn thành ≥ 2 nhiệm vụ / tháng. Mọi ô email ở Web admin và trang công khai chấp nhận mọi định dạng hợp lệ (QĐ-43, GT-005, GT-031). ADM-11 tới ADM-14 giữ nhãn “Phát triển sau” theo QĐ-65. | ADM-01 tới ADM-24 |
| QĐ-65 | 30/11/2026 | Tạm hoãn các chức năng liên quan đến tiền sang giai đoạn sau (chỉ đạo của sếp) | MVP chưa làm các chức năng có thu tiền hoặc hoàn tiền: gói Premium (APP-34, ADM-11) và các quyền lợi chỉ có qua Premium (nhiệm vụ bí mật APP-10, tem hiếm, mẫu poster Premium, avatar viền vàng, ưu đãi vé); bán vé chung kết và hoàn tiền (APP-35, APP-36, APP-38, ADM-12, ADM-13, ADM-14). Đặc tả các màn hình và quy tắc này giữ nguyên, gắn nhãn “Phát triển sau”, không xóa. Các màn hình khác ẩn lối vào và phần hiển thị liên quan (ghi ở quy tắc “Phạm vi MVP (QĐ-65)” của từng màn hình). Voucher của nhà tài trợ (APP-32, APP-33, ADM-08 tới ADM-10) không thu tiền người dùng nên vẫn giữ trong MVP. | APP-07, 09, 10, 16, 17, 19, 21, 22, 25, 34, 35, 36, 38, 39, 40, 42, 43, 45; ADM-05, 11, 12, 13, 14, 23, 24 |
| QĐ-64 | 30/11/2026 | Đóng băng Baseline v1.2 và quy trình Change Request; SRS Web admin đợt 1 | (1) Sau khi sửa theo file review SRS & Prototype v1.0 (88 lỗi GT-001 tới GT-088), SRS được đóng băng thành Baseline v1.2. (2) Mọi thay đổi sau baseline đi qua Change Request (CR): mỗi CR có mã CR-xx, lý do, người yêu cầu, quyết định QĐ mới đi kèm, danh sách màn hình bị ảnh hưởng và danh sách mã BR / AC / V / MSG / AT bị thêm, sửa, bỏ (theo QĐ-07); được PO duyệt mới sửa SRS và ghi vào Lịch sử phiên bản. (3) SRS Web admin đợt 1 gồm 8 màn hình lõi ADM-05, 09, 12, 13, 14, 19, 22, 23 và trang web công khai ADM-24; các màn hình ADM còn lại viết ở đợt 2 (X-14). (4) Bổ sung mục Tiêu chí nghiệm thu Given / When / Then (mã AT) cho các quy tắc quan trọng (GT-022). | Toàn bộ tài liệu; ADM-05, 09, 12, 13, 14, 19, 22, 23, 24 |
| QĐ-63 | 30/11/2026 | Thêm 2 vai trò giới hạn quyền ở Web admin (PO chốt) | Nhân viên quán: chỉ quét / nhập mã voucher của đúng nhà tài trợ được gắn (ADM-09). Nhân viên soát vé: chỉ quét QR vé của sự kiện được phân công (ADM-14). Hai vai trò không xem được dữ liệu cá nhân người dùng. | ADM-09, ADM-14, ADM-23 (GT-060) |
| QĐ-62 | 30/11/2026 | Chỉ số hiệu năng đo được ở NFR-01 (PO chốt) | Mở app thấy nội dung đầu tiên ≤ 2,5 giây; khung xương ≤ 0,3 giây; dữ liệu ≤ 2 giây trên mạng 4G ổn định; cuộn danh sách 100 dòng ≥ 55 khung hình / giây. NFR riêng của màn hình dùng các mốc này. NFR của APP-07 sửa khớp A5 (tải lại sau 5 phút ở nền). | NFR-01, APP-07, APP-27 (GT-059) |
| QĐ-61 | 30/11/2026 | Sự kiện thay thế, giữ chỗ vé và công thức bảo lưu ưu đãi (PO chốt) | (1) Mỗi thành phố tối đa 1 sự kiện chính thức đang hiệu lực mỗi mùa, cộng tối đa 1 sự kiện thay thế nếu sự kiện chính bị hủy; 24 giờ mở bán ưu tiên đầu tiên cho tài khoản có vé bị hủy. (2) Giữ chỗ 5 phút tính từ lúc bấm “Mua vé” tạo đơn ở APP-35; quyền mua sớm và mức giảm khóa theo trạng thái Premium lúc tạo đơn; (Áp dụng khi vận hành thật) ví ngoài trả trễ sau 5 phút mà hết vé thì tự hoàn tiền. (3) Mua lại cho sự kiện thay thế: áp dụng mức giảm % cao hơn giữa cờ bảo lưu (đúng % đã hưởng) và Premium hiện tại, tính trên giá vé của sự kiện thay thế. Thay phần “cố định 79.200đ” của QĐ-39. | APP-35, APP-36, APP-38, ADM-12 (GT-018, GT-051, GT-052) |
| QĐ-60 | 30/11/2026 | Phạm vi thanh toán vé của MVP: giả lập (PO chốt) | Bản demo / MVP giữ thanh toán vé giả lập ở APP-35. Các yêu cầu chỉ có khi tích hợp cổng thanh toán thật được gắn nhãn “(Áp dụng khi vận hành thật)”: đặc tả tích hợp cổng (MoMo, ZaloPay, thẻ), webhook, đối soát hằng ngày, hoàn tiền 7–14 ngày làm việc, hóa đơn VAT, lưu chứng từ 5 năm, chịu tải 3.000 CCU lúc mở bán. Khi PO quyết định vận hành thật thì mở CR để bỏ nhãn và chốt cổng thanh toán. | APP-35, APP-38, NFR-06, NFR-08, ADM-13 (GT-017) |
| QĐ-59 | 30/11/2026 | Tiêu chí xếp hạng khi bằng điểm và nhóm giải tán | Thứ tự: tổng điểm mùa → đạt tới số điểm đó sớm hơn → nhiều nhiệm vụ Khó hơn → nhóm tạo sớm hơn. Nhóm giải tán bị ẩn khỏi bảng đang chạy; bảng đã chốt giữ nguyên để đối chiếu giải thưởng. | APP-27, APP-22 (GT-013) |
| QĐ-58 | 30/11/2026 | Một bảng trạng thái đề xuất dùng chung | 4 trạng thái (sửa 19/12/2026, bỏ “Đã lên lịch”): Đã gửi (cho Rút), Cần bổ sung (cho Sửa và gửi lại), Đã duyệt, Từ chối (khóa). Đề xuất chỉ để admin tham khảo, duyệt không tạo nhiệm vụ. Bỏ “Đang xem xét”. Chỉ gửi lại “Cần bổ sung” được miễn giới hạn 3 đề xuất / tuần; đề xuất đã rút vẫn tính; chặn trùng cùng tài khoản, cùng tên, cùng thành phố. Đã duyệt tính vào mốc huy hiệu. | APP-29, APP-31, APP-44, ADM-05, ADM-07 (GT-014, GT-046) |
| QĐ-57 | 30/11/2026 | Bố cục hộ chiếu 4 cột, tối đa 48 ô mỗi mùa | Mỗi tuần 3 ô nhiệm vụ thường Dễ / Vừa / Khó và 1 cột riêng bên phải cho tem hiếm của nhiệm vụ bí mật (tem thêm, không thay ô thường). Người chưa Premium thấy ô khóa “Premium” thay cho ô nét đứt. | APP-22, APP-45, APP-19 (GT-077, GT-078) |
| QĐ-56 | 30/11/2026 | Định nghĩa mùa chơi (PO chốt) và đổi tên gói Premium (độ dài mùa đã thay bởi QĐ-74) | 1 mùa = 12 tuần liên tiếp (84 ngày), bắt đầu Thứ Hai, ngày bắt đầu và kết thúc đặt ở ADM-19. 6–8 ngày giữa 2 mùa dành cho chốt bảng xếp hạng và chung kết. Gói Premium dài hạn đổi tên thành “Gói 3 tháng (90 ngày)”, không gắn với mùa. Sửa đổi QĐ-02. | QĐ-02, APP-22, APP-27, APP-34, ADM-19 (GT-044) |
| QĐ-55 | 30/11/2026 | Quyền dùng voucher của nhóm | Người có quyền = thành viên trong danh sách chụp lại lúc hoàn thành nhiệm vụ và vẫn còn trong nhóm; người vào sau không thấy voucher. Nhóm giải tán: voucher chưa dùng bị thu hồi (“Thu hồi do nhóm giải tán” ở ADM-09), popup giải tán cảnh báo trước. | APP-16, APP-32, ADM-09 (GT-047) |
| QĐ-54 | 30/11/2026 | Premium bán bằng In-App Purchase thật, vòng đời 6 trạng thái (PO chốt) | Premium mua qua App Store / Google Play thật, tách khỏi APP-35; máy chủ xác thực biên nhận với Apple / Google và nhận thông báo máy chủ của cửa hàng. Có nút “Khôi phục giao dịch” ở APP-34 và APP-42. Vòng đời: Dùng thử, Hiệu lực, Đã hủy còn hạn, Gia hạn lỗi, Hết hạn, Hoàn tiền. Dùng thử vẫn được ưu đãi vé; hủy dùng thử sau khi mua vé ưu đãi thì không thu hồi chênh lệch nhưng các lần dùng thử sau không còn ưu đãi vé. | APP-10, APP-34, APP-35, APP-40, APP-42, ADM-11, ADM-13 (GT-015, GT-016, GT-050) |
| QĐ-53 | 30/11/2026 | Giới hạn nhiệm vụ bí mật (PO chốt) | Mỗi nhóm hoàn thành tối đa 1 nhiệm vụ bí mật mỗi tuần; mỗi tài khoản Premium mở tối đa 1 nhiệm vụ bí mật mỗi tuần cho mỗi thành phố. | APP-10, APP-16 (GT-049) |
| QĐ-52 | 30/11/2026 | Tem theo mã nhiệm vụ, giới hạn đổi nhóm | Mỗi người tối đa 1 tem cho mỗi mã nhiệm vụ, kể cả khi đổi nhóm. Đổi nhóm trong cùng thành phố tối đa 1 lần mỗi tuần chơi. | APP-09, APP-12, APP-14, APP-19, APP-22, ADM-05 (GT-011) |
| QĐ-51 | 30/11/2026 | Kiểm tra Premium khi làm nhiệm vụ bí mật | Máy chủ kiểm tra Premium còn hiệu lực ở APP-17 (check-in) và APP-19 (gửi); thiếu thì APP-21 MSG-21-13. Premium hết hạn sau khi check-in hợp lệ vẫn hoàn thành lượt đó. | APP-09, APP-17, APP-19, APP-21 (GT-012) |
| QĐ-50 | 30/11/2026 | Mốc thời gian tuần chơi và đồng hồ làm nhiệm vụ | Tuần chơi từ 00:00:00 Thứ Hai tới 23:59:59 Chủ nhật (giờ máy chủ), không còn khoảng hở 1 phút. Đồng hồ = min(2 phút, thời gian còn tới hạn chót); chặn check-in khi còn dưới 2 phút. Thời điểm hoàn thành theo giờ máy chủ lúc bắt đầu nhận ảnh, gia hạn 10 giây. | APP-07, APP-17, APP-18, APP-19, APP-21, APP-29, ADM-05 (GT-010, GT-040, GT-086) |
| QĐ-49 | 30/11/2026 | Chấp nhận rủi ro gian lận ảnh kép cho MVP, kèm hậu kiểm (đã cập nhật bởi QĐ-68) | AI đếm khuôn mặt chưa phân biệt mặt thật với ảnh in / màn hình. Máy chủ đếm lại khuôn mặt, đánh dấu ảnh nghi ngờ cho admin xem ở ADM-15 và hủy được lượt hoàn thành (QĐ-68: phần máy chủ đếm lại để phát triển sau; MVP hậu kiểm qua báo cáo của người chơi). Không lưu dữ liệu sinh trắc học. | APP-18, APP-19, ADM-15, NFR-06 (GT-009) |
| QĐ-48 | 30/11/2026 | Kiểm tra tuổi phía máy chủ (NĐ 13/2023) | Máy chủ tính lại tuổi từ ngày sinh; dưới 16 tuổi thì khóa tài khoản, xóa ngay dữ liệu đã thu thập (email, mã Google / Apple…), chỉ giữ nhật ký ẩn danh. Ngày sinh khóa sau khi lưu, sửa qua APP-43. Bổ sung QĐ-09. | APP-05, APP-41, NFR-06 (GT-006) |
| QĐ-47 | 30/11/2026 | Tham số chống dò và thông báo theo tham số | Mặc định ở ADM-22: 10 lần thất bại / 15 phút / thiết bị, 50 lần / 15 phút / IP (đổi 30/12/2026, trước là 10 lần / IP); 5 lần kiểm tra tên đăng nhập / phút; 1 email cảnh báo khóa / giờ. Số lần thử còn lại chỉ hiện với tài khoản có thật, từ lần sai thứ 3 (tham số ADM-22, bổ sung 02/12/2026); giới hạn theo thiết bị / IP áp dụng như nhau. Thiết bị không hỗ trợ App Attest / Play Integrity vẫn đăng nhập được với ngưỡng thấp hơn; thiết bị root / máy ảo bị chặn (MSG-03-11). Mọi con số trong MSG lấy theo tham số, không ghi cứng. | APP-03, APP-04, APP-51, APP-52, ADM-22 (GT-026, GT-027, GT-029, GT-068) |
| QĐ-46 | 30/11/2026 | Đăng nhập bằng Apple trên iOS (PO chốt) | Theo Guideline 4.8 của App Store. Chấp nhận mọi định dạng email (email thật thuộc bất kỳ tên miền nào và email ẩn …@privaterelay.appleid.com), thống nhất với QĐ-43. Tài khoản Apple không có mật khẩu, tạo mật khẩu qua APP-42. | APP-03, APP-42, NFR-07 (GT-005) |
| QĐ-45 | 30/11/2026 | Đồng ý chủ động và đồng ý lại | 2 ô tích riêng, không chọn sẵn: Điều khoản và Chính sách quyền riêng tư; Chính sách dữ liệu nhạy cảm (vị trí GPS, ảnh khuôn mặt). Tài khoản Google / Apple mới tích ở bảng đồng ý. Điều khoản có phiên bản mới thì hiện bảng đồng ý lại, chưa đồng ý không dùng tiếp được. | APP-01, APP-03, APP-49 (GT-007) |
| QĐ-44 | 30/11/2026 | Chuẩn hóa email khi kiểm tra trùng | Với gmail.com / googlemail.com: bỏ dấu chấm, bỏ phần từ dấu + trở đi ở phần trước @, googlemail.com = gmail.com. Google / Apple đăng nhập với email trùng tài khoản đang hoạt động thì tự liên kết. | APP-03, APP-48, APP-49 (GT-002, GT-028) |
| QĐ-43 | 30/11/2026 | Nhận mọi email hợp lệ; tạo mật khẩu cho tài khoản Google / Apple (PO chốt) | Bỏ giới hạn chỉ nhận Gmail của QĐ-40: mọi nơi nhận email (đăng ký APP-49, quên mật khẩu APP-48, đăng nhập APP-03, Google, Apple, trang ADM-24) chấp nhận mọi định dạng email hợp lệ, chỉ kiểm tra dạng ten@tenmien.duoi. Mục “Tạo mật khẩu” ở APP-42 đã bỏ (12/12/2026): tài khoản chưa có mật khẩu đặt mật khẩu qua “Quên mật khẩu?” ở APP-03 (APP-48 → APP-04 → APP-50, không đăng xuất). | APP-03, APP-42, APP-48, APP-49, APP-50 (GT-031) |
| QĐ-42 | 30/11/2026 | Xác thực email trước, tạo tài khoản sau | Đăng ký 2 bước: APP-49 nhập email + đồng ý → APP-04 OTP → APP-52 (màn hình mới) tạo Tên đăng nhập và Mật khẩu; tài khoản chỉ được tạo ở APP-52. Bỏ trạng thái “Chưa kích hoạt”, bỏ bản đăng ký giữ 24 giờ và đăng ký đè (A3 cũ), bỏ A4 của APP-03, MSG-03-09, MSG-04-06, MSG-48-06. Email vừa xóa tài khoản bị khóa đăng ký 30 ngày; tài khoản chờ xóa đăng nhập lại được hỏi khôi phục. | APP-03, APP-04, APP-48, APP-49, APP-52, APP-42 (GT-001, GT-004) |
| QĐ-41 | 30/11/2026 | Nguồn cấu hình giá Premium, giá vé và ưu đãi vé cho Premium (bổ sung bởi QĐ-54, QĐ-56, QĐ-61) | (1) Giá Premium (tháng, mùa) và thời gian dùng thử lấy App Store / Google Play làm gốc vì Premium là gói dịch vụ số bắt buộc thanh toán qua cửa hàng; đổi giá trên App Store Connect / Google Play Console. App đọc giá từ cửa hàng; ADM-11 chỉ hiển thị lại để tham chiếu, chỉ sửa được danh sách quyền lợi. (2) Giá vé chung kết do admin đặt cho từng sự kiện ở ADM-12 vì vé là dịch vụ ngoài đời thanh toán qua ví điện tử, thẻ. (3) Ưu đãi vé cho Premium (số giờ mua sớm, mức giảm %) cấu hình theo từng sự kiện ở ADM-12, mặc định 48 giờ và 20%. (4) Giá vé, số giờ mua sớm và mức giảm bị khóa kể từ khi mở bán sớm. (5) Mọi con số giá và ưu đãi trong SRS phía app là giá trị hiện tại để minh họa, không phải giá trị ghi cứng; app luôn lấy từ cửa hàng ứng dụng hoặc máy chủ. Prototype và video giới thiệu dùng đúng các giá trị hiện tại này. | APP-34, APP-35, APP-36, APP-38, ADM-11, ADM-12 |
| QĐ-40 | 30/11/2026 | Chuyển sang xác thực bằng Tên đăng nhập, Email, Mật khẩu và OTP qua Email (đã cập nhật bởi QĐ-42: xác thực email trước; QĐ-43: nhận mọi email) | (1) Bỏ đăng nhập không mật khẩu bằng số điện thoại / email và bỏ hoàn toàn kênh OTP qua Zalo ZNS, SMS; app không còn thu thập số điện thoại. (2) APP-03 thành màn hình Đăng nhập truyền thống: Tên đăng nhập hoặc Email + Mật khẩu (có ẩn / hiện), “Quên mật khẩu?”, “Tiếp tục với Google”, “Chưa có tài khoản? Đăng ký ngay”; sai mật khẩu 5 lần liên tiếp thì khóa đăng nhập bằng mật khẩu 15 phút. (3) Thêm APP-49 Đăng ký tài khoản (Tên đăng nhập 4–20 ký tự a–z, 0–9, _; chỉ nhận Gmail; mật khẩu tối thiểu 8 ký tự có chữ và số, quy tắc mật khẩu đã được QĐ-70 thay); tài khoản chỉ kích hoạt sau khi xác thực OTP, bản chưa kích hoạt giữ 24 giờ. (4) APP-04 chỉ xác thực qua Email, dùng chung cho kích hoạt tài khoản (→ APP-05) và đặt lại mật khẩu (→ APP-50). (5) Thêm APP-48 Quên mật khẩu, APP-50 Đặt mật khẩu mới, APP-51 Đổi mật khẩu; APP-42 bỏ liên kết số điện thoại, thêm mục Đổi mật khẩu (chỉ hiện với tài khoản có mật khẩu). (6) Dùng lại mã APP-48 cho Quên mật khẩu: các ghi chú cũ về APP-48 ở QĐ-18, QĐ-19 là màn hình Xác nhận có mặt đã gỡ. (7) APP-03, APP-04 viết lại toàn bộ nên đánh lại mã BR, AC, V, MSG từ đầu (ngoại lệ của QĐ-07); MSG-01-04, MSG-01-05 giữ nguyên. (8) APP-48 báo rõ email chưa đăng ký; rủi ro dò email được chấp nhận vì APP-49 cũng báo email đã có tài khoản, có giới hạn gửi mã theo email, thiết bị, IP. | APP-03, APP-04, APP-05, APP-41, APP-42, APP-48, APP-49, APP-50, APP-51, ADM-22 |
| QĐ-39 | 28/11/2026 | Xử lý vé khi Ban tổ chức hủy sự kiện và mua lại cho sự kiện thay thế | (1) Hoàn đúng số tiền đã thanh toán (sau giảm giá nếu có, ví dụ 79.200đ), hoàn 100% về phương thức ban đầu trong 7–14 ngày làm việc; thẻ vé ghi “Số tiền hoàn”. (2) Trả lại suất mua 01 vé của mùa, thành phố đó. Vé bị hủy từng mua giá ưu đãi Premium thì bảo lưu 01 lần giảm 20% cho đúng mùa, thành phố đó: mua lại vẫn 79.200đ dù Premium đã hết hạn, kèm dòng “Áp dụng lại ưu đãi giảm 20% từ vé sự kiện trước bị hủy (−19.800đ)”. Vé bị hủy mua giá thường thì giá mua lại theo trạng thái Premium hiện tại. Quyền bảo lưu hết hiệu lực khi mùa kết thúc, không cộng dồn sang mùa sau. (3) Mua lại dùng đúng luồng APP-36 → APP-35 → APP-38, không thêm màn hình; vé cũ giữ trạng thái “Sự kiện đã hủy”. Thông báo “Sự kiện chung kết có lịch thay thế” thuộc công tắc “Sự kiện và vé”, bấm vào mở APP-36. (4) Hủy sự kiện và hoàn tiền do đội vận hành làm thủ công trên Web admin (ADM-12, ADM-13), có ghi nhật ký quản trị; chi tiết phía admin viết cùng SRS Web admin (X-14). | APP-35, APP-36, APP-38, APP-39, APP-42, NFR-06 |
| QĐ-38 | 28/11/2026 | Bỏ hoàn toàn avatar thành viên xếp chồng | (1) Thẻ nhóm ở trang chủ APP-07 dùng ảnh nhóm, chưa có ảnh thì avatar mặc định của nhóm. (2) APP-19 bỏ dòng “Cả nhóm x người”, dãy avatar và tên thành viên, không thay bằng nội dung khác. (3) Thẻ ảnh kép ở APP-20 và (4) phần thông tin ở APP-23 thay hàng avatar bằng dòng Nhóm “{tên nhóm}” đã hoàn thành nhiệm vụ (tem của nhóm đã rời dùng tên nhóm cũ). (5) Thẻ xem trước nhóm ở APP-14 chỉ hiện ảnh nhóm, tên, số thành viên, thành phố và tên trưởng nhóm. Từ nay app không có cụm avatar xếp chồng ở bất kỳ màn hình nào nên không cần quy ước viền vàng cho cụm xếp chồng. Luôn ghi chữ “Nhóm” rồi tên nhóm trong nháy kép, kể cả khi tên nhóm đã có chữ “Nhóm”. | APP-07, APP-14, APP-19, APP-20, APP-23 |
| QĐ-37 | 28/11/2026 | Chuẩn hóa nhận diện Premium trên avatar | Quy chuẩn avatar Premium (QĐ-37): viền ngoài màu vàng #FFC83A dày 2–2,5px kèm vòng sáng nhẹ bao quanh hình tròn avatar; huy hiệu tròn nhỏ nền #FFC83A, viền trắng 1,5px, chứa biểu tượng vương miện màu mực #1E2A4A, đè nhẹ lên góc trên bên phải của khung avatar. Không đặt vương miện dạng ký tự cạnh tên. Bắt buộc hiển thị ở avatar lớn tab Tôi (APP-40) và danh sách thành viên ở Chi tiết nhóm (APP-15), Quản lý nhóm (APP-16, kể cả hộp chọn trưởng nhóm kế nhiệm). Nhóm không có nhãn Premium vì gói là của cá nhân. | APP-10, APP-15, APP-16, APP-34, APP-35, APP-40 |
| QĐ-32 | 27/11/2026 | Chấp nhận rủi ro: người vừa vào nhóm cũng nhận tem (review X-06) | Mọi thành viên hiện tại của nhóm đều nhận tem khi nhóm hoàn thành, kể cả người vừa được duyệt vào nhóm ngay trước đó (BR-02 của APP-19). Không thêm giới hạn theo thời điểm vào nhóm. Lý do: sản phẩm đặt trải nghiệm vui là chính; bước đếm tối thiểu 2 khuôn mặt (APP-18) và bước trưởng nhóm duyệt thành viên đã đủ cho MVP. | APP-14, APP-18, APP-19, APP-27 |
| QĐ-33 | 27/11/2026 | Chấp nhận rủi ro: chưa phát hiện vị trí giả trên iOS (review X-07, M4-03) | Chỉ phát hiện ứng dụng giả lập vị trí trên Android (BR-05 của APP-17); iOS và phía máy chủ chưa có kiểm tra thêm (ví dụ tốc độ di chuyển bất thường). Lý do: vui là chính, không đáng chi phí kỹ thuật ở bản MVP. | APP-17, APP-21 |
| QĐ-34 | 27/11/2026 | Premium được cộng điểm đua top là chủ ý (review M2-01) | Nhiệm vụ bí mật của Premium tính điểm xếp hạng như nhiệm vụ thường (tối đa +3 điểm mỗi tuần), cộng quyền mua vé chung kết sớm 48 giờ và giảm 20%. Đây là quyết định sản phẩm có chủ ý: người bỏ tiền mua Premium được lợi thế đua top là chính đáng, không coi là lỗi công bằng. | APP-10, APP-27, APP-34, APP-36 |
| QĐ-35 | 27/11/2026 | Không chặn chia sẻ ảnh ra ngoài app (review X-02) | Mỗi thành viên tự chia sẻ ảnh kép, tem, poster lên mạng xã hội; app không chặn, không hỏi ý các thành viên khác trong ảnh, không có cài đặt riêng tư cho việc này. Trong app, Album nhóm chỉ thành viên hiện tại xem được (NFR-06). Nội dung này được nêu rõ trong Chính sách quyền riêng tư. Quyết định do chủ sản phẩm chốt. | APP-20, APP-23, APP-25, NFR-06 |
| QĐ-36 | 27/11/2026 | Xác nhận nút Back ở APP-03 luôn thoát app (review M1-11) | Bấm Back (Android) ở APP-03 luôn thoát app như AC-10 hiện tại, kể cả khi người dùng vừa quay lại APP-03 từ một màn hình khác của luồng đăng nhập (APP-48, APP-49; trước QĐ-40 là “Đổi số” ở APP-04). Giữ nguyên hành vi này. | APP-03 |
| QĐ-31 | 27/11/2026 | Gỡ chuyển vé và vé mời top 3; nhiều vé chỉ khi mua ở nhiều thành phố | Gỡ hoàn toàn chức năng chuyển vé trong app (nút, popup MSG-38-01, MSG-38-02, thông báo “có người chuyển vé cho bạn”). Vé không hoàn tiền vì lý do cá nhân; muốn nhường vé thì người giữ lưu ảnh vé về máy và gửi mã QR cho người đi thay, mã QR chỉ quét vào cửa 01 lần. Bỏ vé mời miễn phí cho top 3 nhóm. Mỗi đơn chỉ có 01 vé; mỗi tài khoản mua tối đa 01 vé cho 1 thành phố trong 1 mùa, nên chỉ có từ 2 vé khi mua ở các thành phố khác nhau. Thẻ vé bỏ nhãn đếm “vé 1/n”, chân thẻ hiện trạng thái vé. | APP-35, APP-36, APP-37, APP-38, APP-39, APP-42, ADM-12 |
| QĐ-27 | 27/11/2026 | Gỡ video tổng kết và màn hình Chọn vé (APP-37) | Gỡ hoàn toàn tính năng video tổng kết 15 giây: poster cuối mùa (APP-25) chỉ xuất ảnh tĩnh khổ 9:16 và 1:1; bỏ dòng video khỏi bảng quyền lợi APP-34. Mỗi tài khoản chỉ mua duy nhất 01 vé đơn tiêu chuẩn 99.000đ cho sự kiện của 1 mùa tại 1 thành phố, không chọn số lượng, nên APP-37 đánh dấu “(đã bỏ)” (giữ mã để không gãy truy vết APP-38 → APP-47): bấm “Mua vé” ở APP-36 sang thẳng APP-35. Tài khoản Premium tự được giảm 20% (−19.800đ, còn 79.200đ), hiện ở APP-36 và trong tóm tắt đơn APP-35. | APP-10, APP-25, APP-34, APP-35, APP-36, APP-37, APP-38 |
| QĐ-28 | 27/11/2026 | Biên lai, hóa đơn VAT, không hoàn tiền, dời / hủy sự kiện (chốt M8-04) | Biên lai điện tử gửi qua email đăng ký; hóa đơn VAT công ty liên hệ hotro@gotogether.vn trong 24 giờ sau khi mua. Vé không hoàn tiền vì lý do cá nhân (cách nhường vé: xem QĐ-31). Sự kiện dời lịch: vé giữ hiệu lực, nhãn “Đã dời lịch”. Sự kiện hủy: QR khóa, hoàn 100% thủ công trong 7–14 ngày làm việc. Thông báo “Sự kiện chung kết dời lịch / bị hủy / hoàn tiền” chuyển sang nhóm luôn gửi kèm email (GT-020). Thời hạn hoàn 7–14 ngày, VAT: Áp dụng khi vận hành thật (QĐ-60). | APP-35, APP-36, APP-38, APP-39, APP-42 |
| QĐ-29 | 27/11/2026 | Bộ chỉ số phi chức năng tiêu chuẩn MVP (chốt N-02) | Thêm NFR-08 làm mốc nghiệm thu UAT cho quy mô 10.000–50.000 người dùng: iOS 15+ / Android 9+, crash-free ≥ 99,5%, uptime ≥ 99,0%, 1.000 CCU thường và 3.000 CCU lúc mở bán vé (giữ chỗ 5 phút), sao lưu hằng ngày RPO ≤ 24 giờ / RTO ≤ 4 giờ, TLS 1.2+ và AES-256 / Keychain / Keystore, audit log 4 thao tác nhạy cảm, tương phản ≥ 4,5:1 và hỗ trợ VoiceOver / TalkBack. | NFR-01, NFR-03, NFR-06, NFR-08, APP-35 |
| QĐ-30 | 27/11/2026 | Ẩn danh hóa dữ liệu khi xóa tài khoản (chốt N-03) | Tách 3 nhóm dữ liệu: PII xóa vĩnh viễn sau 30 ngày (đăng nhập lại trong 30 ngày thì khôi phục); dữ liệu giao dịch lưu tối thiểu 5 năm theo Luật Kế toán / Thuế nhưng ẩn danh hóa sau 30 ngày (mã Deleted_User_#xxxx); ảnh kép và tem của nhóm giữ nguyên cho thành viên còn lại, tên người đã xóa hiện là “Người dùng đã rời đi”. Cập nhật nội dung MSG-42-04. | APP-23, APP-42, NFR-06 |
| QĐ-24 | 27/11/2026 | Ảnh kép đi theo tem, người rời nhóm vẫn xem được | Chi tiết tem (APP-23) luôn hiện ảnh kép, không khóa ảnh kể cả khi người dùng đã rời nhóm, bị xóa hoặc nhóm giải tán. Người rời chỉ xem lại được ảnh của các tem đạt trước thời điểm rời (qua APP-22 → APP-23); không còn xem, tải Album nhóm (APP-24) và ảnh phát sinh sau khi rời. Popup rời nhóm, giải tán nhóm, chọn trưởng nhóm mới bỏ chữ “gói Premium” và bỏ câu nhắc tải ảnh về trước. | APP-12, APP-14, APP-16, APP-22, APP-23, APP-24, APP-25 |
| QĐ-25 | 27/11/2026 | Quyền lợi Premium và vé chung kết chốt lại | Liệt kê đủ 5 nhóm quyền lợi Premium thống nhất ở APP-10, APP-34, APP-35 (BR-02 của APP-34). Vé chung kết chỉ bán vé đơn, không có vé mùa. Phần số lượng vé đã cập nhật bởi QĐ-27: mỗi tài khoản chỉ mua 01 vé, Premium giảm 20% cho vé đó. | APP-10, APP-34, APP-35, APP-36, APP-37, APP-38 |
| QĐ-26 | 27/11/2026 | Sắp xếp lại phân hệ, giữ nguyên mã APP (đã cập nhật bởi QĐ-40, QĐ-42: thêm APP-48 tới APP-52) | APP-44 chuyển vào phân hệ Đề xuất nhiệm vụ; APP-45, APP-46 vào Hộ chiếu, tem và poster; APP-47 vào Trang chủ và nhiệm vụ. Không đổi số của bất kỳ mã APP-01 → APP-47 nào. | APP-44, APP-45, APP-46, APP-47 |
| QĐ-23 | 27/11/2026 | Trưởng nhóm rời nhóm phải chọn người kế nhiệm | Trưởng nhóm tự rời: bắt buộc chọn 1 thành viên làm trưởng nhóm mới (danh sách yêu cầu chờ duyệt chuyển theo). Rời tự động (trưởng nhóm bị khóa tài khoản hoặc tự xóa tài khoản): hệ thống tự chuyển quyền cho thành viên vào nhóm sớm nhất, không xét gói Premium (cập nhật 27/11/2026). | APP-12, APP-14, APP-16, APP-42 |
| QĐ-04 | 26/11/2026 | Bỏ hoàn toàn chế độ nộp ngoại tuyến | Check-in và gửi ảnh bắt buộc có mạng. Mất mạng ở bước nào thì kết nối lại và làm lại từ bước đó. Hệ thống không lưu check-in, ảnh hay lượt nộp ngoại tuyến trong 24 giờ như thiết kế cũ. Ngoại lệ duy nhất là người dùng tự lưu vé thành ảnh ở APP-38 (QĐ-22). Việc này đồng thời bỏ được rủi ro người dùng chỉnh giờ máy để nộp sau hạn, và bỏ được câu hỏi chốt điểm tuần khi còn lượt nộp treo. | Ảnh hưởng APP-07, 17, 19, 21, 27 |
| QĐ-05 | 27/11/2026 | Premium tính theo tài khoản cá nhân | Mỗi người tự mua gói cho mình, không mua chung theo nhóm. Gói đi theo tài khoản nên đổi nhóm vẫn giữ nguyên hiệu lực. Quyền lợi đầy đủ ở BR-02 của APP-34: 1 nhiệm vụ bí mật mỗi tuần (tối đa +3 điểm, cả nhóm nhận tem hiếm), tem hiếm độc quyền, avatar viền vàng có huy hiệu vương miện ở góc trên bên phải, toàn bộ mẫu poster (miễn phí chỉ 1 mẫu cơ bản), mua vé sớm 48 giờ và giảm 20% cho vé duy nhất mỗi mùa mỗi thành phố. | Ảnh hưởng APP-10, 16, 25, 34, 35, 36, 42 |
| QĐ-06 | 26/11/2026 | Mã QR voucher cố định — chấp nhận rủi ro | Ảnh chụp màn hình mã QR gửi ra ngoài nhóm vẫn quét được ở lần đầu tiên. Chấp nhận vì mỗi nhiệm vụ tài trợ chỉ sinh 1 voucher dùng 1 lần: người ngoài quét trước thì thành viên nhóm mở ra sẽ thấy trạng thái đã dùng và không dùng lại được, thiệt hại giới hạn trong một voucher. | Rà lại nếu nhà tài trợ phản ánh |
| QĐ-07 | 27/11/2026 | Quy ước đánh mã | Bản 1.0 đã chuẩn hóa lại một lần cho hết lỗ hổng và sai thứ tự mã (BR, AC, V, MSG) theo góp ý review, đồng thời cập nhật mọi tham chiếu chéo trong tài liệu. Từ bản 1.0 trở đi không đánh số lại nữa: mã bỏ thì ghi “(đã bỏ)” và mã mới lấy số tiếp theo, vì dev và tester đã tham chiếu theo mã. | Áp dụng cho toàn bộ tài liệu. |
| QĐ-08 | 26/11/2026 | Chưa viết SRS Web admin | Hoàn thiện toàn bộ SRS app người dùng trước, sau đó mới viết 23 màn admin. Các quy tắc phía admin mà app tham chiếu tới (hủy lượt hoàn thành, thu hồi voucher, chốt mùa, giới hạn tham số, soát vé) tạm ghi là phụ thuộc ADM và chưa khóa phạm vi. |  |
| QĐ-09 | 26/11/2026 | Chặn người dùng dưới 16 tuổi (bổ sung bởi QĐ-48: kiểm tra phía máy chủ) | Hệ thống kiểm tra ngày sinh ở APP-05; dưới 16 tuổi thì chặn hoàn tất hồ sơ và báo ứng dụng chỉ dành cho người từ đủ 16 tuổi. Chọn cách này để không phải xây luồng xin đồng ý của cha mẹ hoặc người giám hộ. | Ảnh hưởng APP-03, APP-05, APP-41 |
| QĐ-10 | 26/11/2026 | Poster cuối mùa là của cá nhân | Mỗi người tự chọn ảnh và mẫu cho poster của mình, chỉ mình xem được poster của mình, và tự chia sẻ cho bạn bè. Không còn poster chung của nhóm nên không có tranh chấp khi hai người cùng sửa. Tài khoản Premium mở khóa toàn bộ mẫu. | Ảnh hưởng APP-25 |
| QĐ-11 | 26/11/2026 | Báo cáo sự cố thay cho báo cáo vi phạm (đã cập nhật: thêm danh mục “Khác”, phản hồi của đội vận hành) | Bỏ nút báo cáo trên thẻ nhiệm vụ. APP-43 viết lại thành “Báo cáo sự cố và Hỗ trợ”, lối vào từ Cài đặt, nhận các nhóm vấn đề (nay là 5, thêm “Khác”, xem BR-01 của APP-43): sự cố an toàn tại địa điểm, lỗi thông tin hoặc GPS của nhiệm vụ, vấn đề thanh toán hoặc vé, lỗi kỹ thuật ứng dụng. | Ảnh hưởng APP-09, APP-23, APP-42, APP-43 |
| QĐ-17 | 27/11/2026 | Bỏ chức năng đổi mã mời | Mỗi nhóm được cấp đúng 1 mã mời 6 ký tự khi khởi tạo và giữ nguyên suốt vòng đời nhóm. Trước đây trưởng nhóm đổi mã để chặn người không mong muốn; nay việc đó do bước duyệt yêu cầu tham gia lo (A7 của APP-16), nên đổi mã không còn tác dụng mà chỉ làm hỏng mọi link và QR đã chia sẻ. | Gỡ khỏi APP-13 (luồng phụ A3, nút ở màn hình, AC, V, MSG-13-02, MSG-13-03, sự kiện invite_reset) và APP-16 (luồng phụ A3, dòng trong Thông tin nhóm, AC, MSG-16-02). MSG-14-04 “Link mời đã hết hiệu lực” cũng không còn xảy ra. |
| QĐ-16 | 27/11/2026 | Không có màn hình báo lỗi riêng, chỉ có popup và danh sách rỗng | Bỏ mọi khối báo lỗi giữa màn hình của từng màn hình (MSG-07-04, MSG-11-02, MSG-28-02, MSG-31-05, MSG-32-03, MSG-36-03, MSG-39-02, MSG-44-02, MSG-45-02 và các mã tương tự ghi “(đã bỏ)”). Lệnh gọi thất bại thì chỉ hiện banner của APP-47: lỗi mạng là MSG-47-01, máy chủ lỗi là MSG-47-08. Màn hình phía dưới vẫn dựng bình thường từ dữ liệu API; chưa có dữ liệu thì hiện danh sách rỗng theo trạng thái rỗng sẵn có của màn hình đó. | Nhờ vậy mỗi màn hình chỉ cần thiết kế 2 trạng thái là có dữ liệu và rỗng, không phải vẽ thêm trạng thái lỗi; dev cũng chỉ dựng 2 banner dùng chung (MSG-47-01, MSG-47-08) thay vì mỗi màn một khối lỗi. |
| QĐ-15 | 27/11/2026 | App không lưu dữ liệu nghiệp vụ trên máy | Mọi nội dung hiển thị đều gọi máy chủ mỗi lần mở màn hình, không cache. Bỏ hoàn toàn chế độ xem ngoại tuyến: 13 dải báo “đang xem dữ liệu đã lưu” ở các màn hình ghi “(đã bỏ)”, mất mạng thì hiện banner MSG-47-01 và màn hình phía dưới để danh sách rỗng. Đổi lại dữ liệu luôn đúng với máy chủ, không còn cảnh hai máy của cùng một người thấy hai con số khác nhau, và không phải xử lý việc dọn cache khi đổi nhóm hay sang mùa mới. | Danh sách dữ liệu lưu trên máy thống nhất ở NFR-02 (GT-058): token phiên, cờ đã xem giới thiệu, thành phố đang xem, nhóm đang chọn, link đang chờ mở, mốc ẩn banner, mã thiết bị ngẫu nhiên chống dò mật khẩu (bổ sung 02/12/2026 theo APP-03 BR-13). Chỉ số hiệu năng chốt ở QĐ-62. Mốc hiệu năng ở NFR-01 nới theo: mở app thấy nội dung đầu tiên trong 2,5 giây, màn hình danh sách hiện khung xương trong 0,3 giây và dữ liệu thật trong 2 giây. |
| QĐ-14 | 27/11/2026 | Tách trạng thái hệ thống thành chức năng riêng APP-47 (đã cập nhật bởi QĐ-15, QĐ-16) | Lỗi mạng, bảo trì, bắt buộc cập nhật và gợi ý cập nhật trước đây nằm rải trong SRS của từng màn hình nên mỗi nơi mô tả một kiểu. Nay gom vào APP-47 Trạng thái hệ thống: một bộ thông báo MSG-47-01 tới MSG-47-07, thứ tự ưu tiên khi nhiều trạng thái cùng đúng, quy định đóng được hay không, lịch gọi cấu hình và cách xử lý khi bấm Thử lại. | Các MSG cũ của APP-01 (MSG-01-01, 02, 03, 06, 07, 08) ghi “(đã chuyển)” và trỏ sang APP-47 theo QĐ-07. Dải báo ngoại tuyến MSG-47-05 đã bỏ theo QĐ-15: mất mạng thì banner MSG-47-01 và danh sách rỗng, kể cả APP-08 (GT-035). |
| QĐ-13 | 27/11/2026 | Thông báo lỗi mạng chỉ hiện khi có lệnh gọi máy chủ thất bại | App không kiểm tra trạng thái mạng trước rồi chặn người dùng. Màn hình nào không gọi máy chủ thì không hiện thông báo mất mạng, kể cả khi máy đang ngoại tuyến. Khi lệnh gọi thất bại thì chỉ hiện banner MSG-47-01 của APP-47, không màn hình nào có màn báo lỗi riêng; màn hình phía dưới hiện danh sách rỗng (BR-02 của APP-47). | App không khóa khi mất mạng: đóng thông báo là dùng tiếp được mọi thao tác không cần máy chủ (BR-14 của APP-47). Áp dụng cho toàn bộ app. |
| QĐ-12 | 26/11/2026 | Tạm chưa xử lý hóa đơn và hoàn tiền vé (đã thay bằng QĐ-28, QĐ-30) | Việc xuất hóa đơn điện tử, hủy sự kiện, hoàn tiền và thời hạn lưu chứng từ kế toán chờ pháp chế và kế toán xác nhận. Ngày 27/11/2026 đã chốt gọn cho MVP ở QĐ-28 (biên lai, VAT, không hoàn tiền, dời / hủy sự kiện) và QĐ-30 (lưu chứng từ 5 năm, ẩn danh hóa). | Đã chốt |

## 11. Hạng mục hoãn

| Mã | Hạng mục | Nội dung | Trạng thái |
| --- | --- | --- | --- |
| X-14 | (Đã xong) SRS Web admin đợt 2 | Đã viết SRS đầy đủ cho ADM-01 tới ADM-24 ngày 30/11/2026 (QĐ-66). | Đã xong |
| X-17 | Máy chủ đếm lại khuôn mặt trên ảnh kép (QĐ-68) | Service đếm khuôn mặt phía máy chủ, gắn cờ “Ảnh nghi ngờ” và mở tab tương ứng ở ADM-15. Bổ sung khi số lượt gian lận bị báo cáo tăng. | Giai đoạn sau MVP |
| X-16 | Chức năng liên quan đến tiền (QĐ-65) | Premium, nhiệm vụ bí mật và quyền lợi Premium, bán vé chung kết, hoàn tiền, soát vé. Đặc tả đã có, gắn nhãn “Phát triển sau”. | Giai đoạn sau MVP |
| X-15 | (Tạm bỏ qua) Kiểm tra pháp lý thương hiệu “GoTogether” (GT-062) | Tạm bỏ qua theo chỉ đạo ngày 30/11/2026, xem lại khi chuẩn bị phát hành. Nội dung: PO / Pháp chế kiểm tra tên trùng trên App Store và Google Play, đăng ký tên miền gotogether.vn (đang dùng ở email hỗ trợ, no-reply) và tra cứu khả năng bảo hộ nhãn hiệu, trước khi làm bộ nhận diện chính thức và phát hành. | Trước khi phát hành chính thức |

## Lỗi kỹ thuật không có MSG (chốt 10/12/2026)

Dữ liệu sai định dạng, không có quyền, không tìm thấy, xung đột, lỗi hệ thống trả mã `ERR_BAD_REQUEST`, `ERR_VALIDATION`, `ERR_FORBIDDEN`, `ERR_NOT_FOUND`, `ERR_CONFLICT`, `ERR_INTERNAL`; app / web hiện nội dung `detail` của máy chủ. Không gán mã MSG riêng.

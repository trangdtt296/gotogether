--liquibase formatted sql

--changeset gotogether:202612281700-seed-one-photo-missions context:dev
--comment: Nhiệm vụ mẫu đòi đi nhiều nơi không khớp cách chơi một lượt check-in, một ảnh (ADM-04 BR-10); chỉ đổi khi còn tên cũ
UPDATE mission m SET title = v.new_title, description = v.new_description, updated_at = now()
FROM (VALUES
  ('QT-0003', 'Ăn 4 món Quảng Trị trong một ngày', 'Ăn 4 món Quảng Trị trong một quán',
   'Cả nhóm gọi 4 món địa phương khác nhau trong cùng một quán rồi chụp ảnh chung với đủ 4 món trên bàn.'),
  ('QT-0012', 'Thăm 3 di tích trong một ngày', 'Mặc áo dài thăm một di tích',
   'Cả nhóm mặc áo dài, cùng thăm một di tích lịch sử và chụp ảnh trước di tích.'),
  ('HN-0011', 'Thăm 5 di tích trong một ngày', 'Mặc áo dài thăm di tích Hà Nội',
   'Cả nhóm mặc áo dài, cùng thăm một di tích lịch sử của Hà Nội và chụp ảnh trước di tích.'),
  ('HN-0012', 'Ăn 4 món Hà Nội trong một ngày', 'Ăn 4 món Hà Nội trong một quán',
   'Cả nhóm gọi 4 món Hà Nội khác nhau trong cùng một quán rồi chụp ảnh chung với đủ 4 món trên bàn.'),
  ('HCM-0003', 'Đi bộ qua 3 cây cầu', 'Đón bình minh trên một cây cầu',
   'Cả nhóm dậy sớm, đi bộ lên một cây cầu trong thành phố và chụp ảnh lúc mặt trời mọc.'),
  ('HCM-0010', 'Ăn 4 món đường phố trong một tối', 'Ăn 4 món đường phố trong một quán',
   'Cả nhóm gọi 4 món ăn đường phố khác nhau trong cùng một quán rồi chụp ảnh chung với đủ 4 món trên bàn.'),
  ('HCM-0011', 'Chụp ảnh 5 điểm Quận 1 trong buổi', 'Tái hiện một bức ảnh Sài Gòn xưa',
   'Cả nhóm chọn một bức ảnh Sài Gòn xưa, tới đúng nơi đó và chụp lại với dáng đứng giống trong ảnh.'),
  ('DN-0012', 'Ăn hải sản ở 3 quán khác nhau', 'Ăn 3 món hải sản trong một quán',
   'Cả nhóm gọi 3 món hải sản khác nhau trong cùng một quán rồi chụp ảnh chung với đủ 3 món trên bàn.')
) AS v (code, old_title, new_title, new_description)
WHERE m.code = v.code AND m.title = v.old_title AND NOT m.deleted;
--rollback empty

--liquibase formatted sql

--changeset gotogether:202612011310-seed-dev-legal context:dev
--comment: Phiên bản điều khoản mẫu cho dev (nội dung thật đăng ở ADM-26).
INSERT INTO legal_document_version (doc_type, version_no, content, change_summary, effective_at, published_by) VALUES
('TERMS_PRIVACY',  1, 'Điều khoản sử dụng và Chính sách quyền riêng tư (bản mẫu dev).', 'Phiên bản đầu tiên', '2026-11-30 00:00:00+07', 'seed'),
('SENSITIVE_DATA', 1, 'Chính sách dữ liệu nhạy cảm: vị trí GPS và ảnh có khuôn mặt (bản mẫu dev).', 'Phiên bản đầu tiên', '2026-11-30 00:00:00+07', 'seed');
--rollback DELETE FROM legal_document_version WHERE published_by = 'seed';

--changeset gotogether:202612011311-seed-dev-poster context:dev
--comment: Mẫu poster Cơ bản (BR-01 của ADM-20: luôn có ít nhất 1 mẫu Cơ bản).
INSERT INTO poster_template (name, tier, file_url_9x16, file_url_1x1, sort_order, created_by) VALUES
('Cơ bản', 'BASIC', 'templates/poster/basic-9x16.png', 'templates/poster/basic-1x1.png', 1, 'seed');
--rollback DELETE FROM poster_template WHERE created_by = 'seed';

--changeset gotogether:202612011312-seed-dev-season context:dev
--comment: Mùa 1 bắt đầu Thứ Hai 30/11/2026, 12 tuần, giờ Việt Nam.
INSERT INTO season (name, start_date, end_date, created_by) VALUES ('Mùa 1', DATE '2026-11-30', DATE '2026-11-30' + 83, 'seed');
INSERT INTO season_week (season_id, week_no, start_at, end_at)
SELECT s.id,
       w,
       ((s.start_date + (w - 1) * 7)::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh'),
       ((s.start_date + (w - 1) * 7 + 7)::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh') - INTERVAL '1 second'
FROM season s
CROSS JOIN generate_series(1, 12) AS w
WHERE s.created_by = 'seed';
--rollback DELETE FROM season_week WHERE season_id IN (SELECT id FROM season WHERE created_by = 'seed');
--rollback DELETE FROM season WHERE created_by = 'seed';

--changeset gotogether:202612011313-seed-dev-missions context:dev
--comment: 3 nhiệm vụ mẫu (Dễ / Vừa / Khó) mỗi thành phố, xếp vào tuần 1 của Mùa 1.
INSERT INTO mission (code, city_id, title, description, mission_type, latitude, longitude, radius_m, address, difficulty, cost_range, status, created_by)
SELECT v.code, c.id, v.title, v.description, v.mission_type, v.lat, v.lng, v.radius, v.address, v.difficulty, v.cost, 'READY', 'seed'
FROM (VALUES
  ('HN-0001', 'HN',  'Check-in Hồ Gươm',            'Cả nhóm cùng chụp ảnh bên Tháp Rùa vào buổi sáng sớm.',                  'SINGLE_POINT', 21.028511, 105.852180, 100, 'Hồ Hoàn Kiếm, Hà Nội',           'EASY',   'FREE'),
  ('HN-0002', 'HN',  'Ăn phở gánh Hàng Chiếu',       'Cùng nhau thưởng thức một bát phở gánh ở phố cổ.',                        'SINGLE_POINT', 21.037760, 105.849900, 100, 'Hàng Chiếu, Hoàn Kiếm, Hà Nội',   'MEDIUM', 'UNDER_50K'),
  ('HN-0003', 'HN',  'Đạp xe quanh Hồ Tây',          'Thuê xe đạp và hoàn thành một vòng quanh Hồ Tây cùng nhóm.',              'CITY_FREE',    NULL,      NULL,       NULL, NULL,                             'HARD',   'UNDER_50K'),
  ('HCM-0001','HCM', 'Chụp ảnh Nhà thờ Đức Bà',      'Cả nhóm chụp ảnh trước Nhà thờ Đức Bà Sài Gòn.',                         'SINGLE_POINT', 10.779783, 106.699018, 100, 'Công xã Paris, Quận 1, TP.HCM',   'EASY',   'FREE'),
  ('HCM-0002','HCM', 'Cà phê bệt Hàn Thuyên',        'Ngồi cà phê bệt và trò chuyện cùng nhau ở đường sách.',                   'SINGLE_POINT', 10.780430, 106.700390, 100, 'Đường Hàn Thuyên, Quận 1, TP.HCM','MEDIUM', 'UNDER_50K'),
  ('HCM-0003','HCM', 'Đi bộ qua 3 cây cầu',          'Đi bộ qua 3 cây cầu bất kỳ trong thành phố trong cùng một buổi.',         'CITY_FREE',    NULL,      NULL,       NULL, NULL,                             'HARD',   'FREE'),
  ('DN-0001', 'DN',  'Ngắm Cầu Rồng',                'Cả nhóm chụp ảnh với Cầu Rồng bên sông Hàn.',                             'SINGLE_POINT', 16.061230, 108.227440, 100, 'Cầu Rồng, Đà Nẵng',               'EASY',   'FREE'),
  ('DN-0002', 'DN',  'Bánh tráng cuốn thịt heo',     'Thưởng thức bánh tráng cuốn thịt heo ở một quán địa phương.',             'CITY_FREE',    NULL,      NULL,       NULL, NULL,                             'MEDIUM', 'FROM_50K_TO_100K'),
  ('DN-0003', 'DN',  'Leo bán đảo Sơn Trà',          'Cùng nhau lên đỉnh Bàn Cờ trên bán đảo Sơn Trà.',                         'SINGLE_POINT', 16.119990, 108.276620, 200, 'Đỉnh Bàn Cờ, Sơn Trà, Đà Nẵng',  'HARD',   'FREE')
) AS v(code, city_code, title, description, mission_type, lat, lng, radius, address, difficulty, cost)
JOIN city c ON c.code = v.city_code;

INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id, created_by)
SELECT sw.season_id, sw.id, m.city_id, m.difficulty, m.id, 'seed'
FROM mission m
JOIN season s ON s.created_by = 'seed'
JOIN season_week sw ON sw.season_id = s.id AND sw.week_no = 1
WHERE m.created_by = 'seed';
--rollback DELETE FROM mission_schedule WHERE created_by = 'seed';
--rollback DELETE FROM mission WHERE created_by = 'seed';

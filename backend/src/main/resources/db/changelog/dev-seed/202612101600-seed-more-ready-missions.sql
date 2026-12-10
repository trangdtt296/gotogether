--liquibase formatted sql

--changeset gotogether:202612101600-seed-more-ready-missions context:dev
--comment: Thêm 27 nhiệm vụ Sẵn sàng (3 thành phố × 3 độ khó × 3) chưa xếp lịch, để thử Lịch nhiệm vụ (ADM-05). Chạy lại không trùng nhờ ON CONFLICT theo mã.
INSERT INTO mission (code, city_id, title, description, mission_type, latitude, longitude, radius_m, address, difficulty, status, created_by)
SELECT v.code, c.id, v.title, v.description, v.mission_type, v.lat, v.lng, v.radius, v.address, v.difficulty, 'READY', 'seed-more'
FROM (VALUES
  -- Hà Nội
  ('HN-0004', 'HN', 'Cà phê trứng phố cổ',            'Cả nhóm cùng thử một ly cà phê trứng ở quán trong phố cổ và chụp ảnh chung.',        'SINGLE_POINT', 21.033800, 105.851700, 100, 'Nguyễn Hữu Huân, Hoàn Kiếm, Hà Nội',  'EASY'),
  ('HN-0005', 'HN', 'Dạo Văn Miếu - Quốc Tử Giám',     'Cùng nhau dạo một vòng Văn Miếu và chụp ảnh ở sân Thái Học.',                          'SINGLE_POINT', 21.028500, 105.835500, 150, 'Quốc Tử Giám, Đống Đa, Hà Nội',        'EASY'),
  ('HN-0006', 'HN', 'Chụp ảnh cầu Long Biên',          'Cả nhóm chụp ảnh với cầu Long Biên từ phía chân cầu.',                                  'SINGLE_POINT', 21.044300, 105.859000, 150, 'Cầu Long Biên, Hà Nội',                'EASY'),
  ('HN-0007', 'HN', 'Xem múa rối nước Thăng Long',     'Cả nhóm cùng xem một suất múa rối nước và chụp ảnh trước nhà hát.',                    'SINGLE_POINT', 21.033400, 105.852300, 100, 'Đinh Tiên Hoàng, Hoàn Kiếm, Hà Nội',   'MEDIUM'),
  ('HN-0008', 'HN', 'Dạo phố sách Đinh Lễ',            'Ghé phố sách, mỗi người chọn một cuốn sách yêu thích và chụp ảnh cùng nhau.',          'SINGLE_POINT', 21.026200, 105.857000, 100, 'Phố Đinh Lễ, Hoàn Kiếm, Hà Nội',       'MEDIUM'),
  ('HN-0009', 'HN', 'Ăn bún chả phố cổ',               'Cùng nhau thưởng thức bún chả ở một quán nổi tiếng trong phố cổ.',                      'CITY_FREE',    NULL,      NULL,       NULL, NULL,                                  'MEDIUM'),
  ('HN-0010', 'HN', 'Chạy bộ 3 vòng Hồ Gươm',          'Cả nhóm cùng chạy hoặc đi bộ nhanh 3 vòng quanh hồ Hoàn Kiếm.',                         'CITY_FREE',    NULL,      NULL,       NULL, NULL,                                  'HARD'),
  ('HN-0011', 'HN', 'Thăm 5 di tích trong một ngày',   'Cùng nhau ghé 5 di tích lịch sử khác nhau của Hà Nội trong cùng một ngày.',             'CITY_FREE',    NULL,      NULL,       NULL, NULL,                                  'HARD'),
  ('HN-0012', 'HN', 'Ăn 4 món Hà Nội trong một ngày',  'Thử 4 món đặc trưng của Hà Nội (phở, bún chả, chả cá, cà phê trứng) trong một ngày.',   'CITY_FREE',    NULL,      NULL,       NULL, NULL,                                  'HARD'),
  -- TP.HCM
  ('HCM-0004','HCM','Chụp ảnh Bưu điện Thành phố',     'Cả nhóm chụp ảnh trước Bưu điện Thành phố cạnh Nhà thờ Đức Bà.',                        'SINGLE_POINT', 10.779900, 106.699900, 100, 'Công xã Paris, Quận 1, TP.HCM',        'EASY'),
  ('HCM-0005','HCM','Dạo phố đi bộ Nguyễn Huệ',        'Cùng nhau dạo phố đi bộ Nguyễn Huệ và chụp ảnh ở đài phun nước.',                       'SINGLE_POINT', 10.774500, 106.703500, 150, 'Nguyễn Huệ, Quận 1, TP.HCM',           'EASY'),
  ('HCM-0006','HCM','Check-in chợ Bến Thành',          'Cả nhóm chụp ảnh trước cổng chính chợ Bến Thành.',                                      'SINGLE_POINT', 10.772500, 106.698000, 100, 'Lê Lợi, Quận 1, TP.HCM',               'EASY'),
  ('HCM-0007','HCM','Thăm Dinh Độc Lập',               'Cùng nhau tham quan Dinh Độc Lập và chụp ảnh ở sân trước.',                             'SINGLE_POINT', 10.777000, 106.695400, 150, 'Nam Kỳ Khởi Nghĩa, Quận 1, TP.HCM',    'MEDIUM'),
  ('HCM-0008','HCM','Cà phê chung cư Nguyễn Huệ',      'Cả nhóm ngồi cà phê ở một quán trong chung cư cũ và chụp ảnh ở ban công.',              'SINGLE_POINT', 10.774200, 106.704100, 100, '42 Nguyễn Huệ, Quận 1, TP.HCM',        'MEDIUM'),
  ('HCM-0009','HCM','Ăn bánh mì Sài Gòn',              'Cùng nhau thưởng thức bánh mì ở một tiệm bánh mì nổi tiếng của thành phố.',             'CITY_FREE',    NULL,      NULL,       NULL, NULL,                                  'MEDIUM'),
  ('HCM-0010','HCM','Ăn 4 món đường phố trong một tối','Thử 4 món ăn đường phố khác nhau ở Sài Gòn trong cùng một buổi tối.',                    'CITY_FREE',    NULL,      NULL,       NULL, NULL,                                  'HARD'),
  ('HCM-0011','HCM','Chụp ảnh 5 điểm Quận 1 trong buổi',  'Cùng nhau chụp ảnh ở 5 điểm nổi tiếng của Quận 1 trong một buổi.',                   'CITY_FREE',    NULL,      NULL,       NULL, NULL,                                  'HARD'),
  ('HCM-0012','HCM','Chinh phục Landmark 81',          'Cả nhóm lên đài quan sát Landmark 81 và chụp ảnh toàn cảnh thành phố.',                 'SINGLE_POINT', 10.795100, 106.721800, 200, 'Vinhomes Central Park, Bình Thạnh, TP.HCM', 'HARD'),
  -- Đà Nẵng
  ('DN-0004', 'DN', 'Check-in biển Mỹ Khê',            'Cả nhóm chụp ảnh trên bãi biển Mỹ Khê vào buổi sáng.',                                  'SINGLE_POINT', 16.054400, 108.247800, 200, 'Bãi biển Mỹ Khê, Sơn Trà, Đà Nẵng',    'EASY'),
  ('DN-0005', 'DN', 'Chụp ảnh Cầu Tình Yêu',           'Cả nhóm chụp ảnh ở Cầu Tình Yêu bên bờ sông Hàn.',                                      'SINGLE_POINT', 16.064300, 108.228200, 100, 'Đường Trần Hưng Đạo, Sơn Trà, Đà Nẵng','EASY'),
  ('DN-0006', 'DN', 'Dạo chợ Cồn',                     'Cùng nhau dạo chợ Cồn và thử một món ăn vặt ở đây.',                                    'SINGLE_POINT', 16.067900, 108.214000, 100, 'Ông Ích Khiêm, Hải Châu, Đà Nẵng',     'EASY'),
  ('DN-0007', 'DN', 'Thăm Bảo tàng Điêu khắc Chăm',    'Cùng nhau tham quan Bảo tàng Điêu khắc Chăm và chụp ảnh ở sân trước.',                  'SINGLE_POINT', 16.060500, 108.223600, 100, '2 Tháng 9, Hải Châu, Đà Nẵng',         'MEDIUM'),
  ('DN-0008', 'DN', 'Ngắm cầu quay sông Hàn',          'Cả nhóm đứng ở bờ sông ngắm cầu quay sông Hàn mở ra và chụp ảnh.',                      'SINGLE_POINT', 16.071700, 108.224500, 150, 'Bạch Đằng, Hải Châu, Đà Nẵng',         'MEDIUM'),
  ('DN-0009', 'DN', 'Ăn mì Quảng',                     'Cùng nhau ăn mì Quảng ở một quán địa phương.',                                          'CITY_FREE',    NULL,      NULL,       NULL, NULL,                                  'MEDIUM'),
  ('DN-0010', 'DN', 'Leo Ngũ Hành Sơn',                'Cả nhóm cùng leo lên các ngọn Ngũ Hành Sơn và chụp ảnh ở đài quan sát.',                'SINGLE_POINT', 16.003900, 108.263100, 300, 'Hòa Hải, Ngũ Hành Sơn, Đà Nẵng',       'HARD'),
  ('DN-0011', 'DN', 'Chinh phục Bà Nà Hills',          'Cùng nhau lên Bà Nà Hills và chụp ảnh chung ở Cầu Vàng.',                                'SINGLE_POINT', 15.997700, 107.988600, 500, 'Bà Nà Hills, Hòa Vang, Đà Nẵng',       'HARD'),
  ('DN-0012', 'DN', 'Ăn hải sản ở 3 quán khác nhau',   'Thử một món hải sản ở 3 quán khác nhau trong thành phố trong cùng một ngày.',            'CITY_FREE',    NULL,      NULL,       NULL, NULL,                                  'HARD')
) AS v(code, city_code, title, description, mission_type, lat, lng, radius, address, difficulty)
JOIN city c ON c.code = v.city_code
ON CONFLICT (code) DO NOTHING;
--rollback DELETE FROM mission WHERE created_by = 'seed-more';

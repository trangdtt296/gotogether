--liquibase formatted sql

--changeset gotogether:202612011300-seed-system-parameter
--comment: Giá trị mặc định tham số hệ thống theo bảng ở ADM-22 (QĐ-47) và khối Bảo trì, phiên bản app (APP-01, APP-47). Chạy ở mọi môi trường.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
-- Xác thực
('auth.password.max_failures',          '5',     'INT',     'AUTH', 'Số lần sai mật khẩu tối đa trước khi khóa tạm (app và admin)', 3, 10),
('auth.password.lock_minutes',          '15',    'INT',     'AUTH', 'Thời gian khóa tạm sau khi sai mật khẩu quá số lần (phút)', 5, 60),
('auth.ip.max_failures',                '10',    'INT',     'AUTH', 'Số lần đăng nhập thất bại tối đa mỗi IP trong cửa sổ', 5, 50),
('auth.ip.window_minutes',              '15',    'INT',     'AUTH', 'Cửa sổ đếm đăng nhập thất bại theo IP (phút)', 5, 60),
('auth.unattested.max_failures',        '5',     'INT',     'AUTH', 'Ngưỡng thất bại cho thiết bị không hỗ trợ xác thực ứng dụng (trong cửa sổ theo IP)', 3, 10),
('auth.username_check.per_minute',      '5',     'INT',     'AUTH', 'Số lần kiểm tra tên đăng nhập mỗi phút mỗi thiết bị', 3, 20),
('auth.lock_email.per_hour',            '1',     'INT',     'AUTH', 'Số email cảnh báo khóa tạm tối đa mỗi giờ', 1, 3),
('auth.otp.ttl_minutes',                '5',     'INT',     'AUTH', 'Thời hạn mã OTP (phút)', 1, 30),
('auth.otp.max_attempts',               '5',     'INT',     'AUTH', 'Số lần nhập sai tối đa cho một mã OTP', 3, 10),
('auth.otp.resend_seconds',             '60',    'INT',     'AUTH', 'Thời gian chờ trước khi gửi lại mã (giây)', 30, 300),
('auth.otp.send_limit',                 '5',     'INT',     'AUTH', 'Số lần gửi mã tối đa mỗi email trong cửa sổ', 1, 20),
('auth.otp.send_window_minutes',        '60',    'INT',     'AUTH', 'Cửa sổ trượt đếm số lần gửi mã (phút)', 10, 1440),
('auth.reset_session.minutes',          '10',    'INT',     'AUTH', 'Hiệu lực phiên đặt lại mật khẩu sau khi mã đúng (phút)', 5, 60),
('auth.register_session.minutes',       '30',    'INT',     'AUTH', 'Hiệu lực phiên đăng ký sau khi mã đúng (phút)', 10, 120),
('auth.session.idle_days',              '90',    'INT',     'AUTH', 'Phiên đăng nhập app hết hạn sau số ngày không hoạt động', 7, 365),
-- Nhiệm vụ
('mission.default_radius_m',            '100',   'INT',     'MISSION', 'Bán kính check-in mặc định {ban_kinh} (m)', 30, 500),
('mission.capture_seconds',             '120',   'INT',     'MISSION', 'Thời gian chụp và gửi ảnh kép (giây)', 60, 600),
('mission.upload_grace_seconds',        '10',    'INT',     'MISSION', 'Gia hạn nhận ảnh (giây)', 0, 60),
('mission.min_faces',                   '2',     'INT',     'MISSION', 'Số khuôn mặt tối thiểu trong ảnh kép', 1, 10),
('mission.points.easy',                 '1',     'INT',     'MISSION', 'Điểm nhiệm vụ Dễ', 1, 10),
('mission.points.medium',               '2',     'INT',     'MISSION', 'Điểm nhiệm vụ Vừa', 1, 10),
('mission.points.hard',                 '3',     'INT',     'MISSION', 'Điểm nhiệm vụ Khó', 1, 10),
-- Nhóm
('group.max_members',                   '10',    'INT',     'GROUP', 'Số thành viên tối đa mỗi nhóm', 2, 50),
('group.min_members_for_mission',       '2',     'INT',     'GROUP', 'Số thành viên tối thiểu để làm nhiệm vụ', 1, 10),
('group.switch_per_week',               '1',     'INT',     'GROUP', 'Số lần đổi nhóm mỗi tuần mỗi thành phố', 1, 5),
-- Cộng đồng
('community.proposals_per_week',        '3',     'INT',     'COMMUNITY', 'Số đề xuất nhiệm vụ tối đa mỗi tuần', 1, 20),
('community.reports_per_24h',           '5',     'INT',     'COMMUNITY', 'Số báo cáo APP-43 tối đa mỗi 24 giờ', 1, 20),
('community.poster_min_stamps',         '2',     'INT',     'COMMUNITY', 'Số tem tối thiểu trong mùa để mở poster', 1, 12),
-- Hệ thống
('system.splash.min_display_ms',        '1000',  'INT',     'SYSTEM', 'Thời gian hiển thị tối thiểu màn hình chờ APP-01 (ms)', 0, 5000),
('system.splash.max_wait_ms',           '5000',  'INT',     'SYSTEM', 'Thời gian chờ tối đa lần gọi xác nhận phiên ở APP-01 (ms)', 1000, 15000),
('system.config.refresh_minutes',       '30',    'INT',     'SYSTEM', 'Chu kỳ app gọi lại cấu hình khi đang mở (phút)', 5, 120),
('system.data_retention_days',          '90',    'INT',     'SYSTEM', 'Thời hạn lưu tọa độ check-in, nhật ký đăng nhập, nhật ký gửi OTP (ngày)', 30, 365),
-- Bảo trì và phiên bản app (APP-47)
('app.maintenance.enabled',             'false', 'BOOLEAN', 'APP_VERSION', 'Bật chế độ bảo trì', NULL, NULL),
('app.maintenance.end_at',              '',      'TIMESTAMP','APP_VERSION', 'Giờ kết thúc bảo trì dự kiến (ISO-8601)', NULL, NULL),
('app.ios.min_version',                 '0.1.0', 'STRING',  'APP_VERSION', 'Phiên bản iOS tối thiểu bắt buộc', NULL, NULL),
('app.ios.latest_version',              '0.1.0', 'STRING',  'APP_VERSION', 'Phiên bản iOS mới nhất', NULL, NULL),
('app.ios.store_url',                   '',      'STRING',  'APP_VERSION', 'Đường dẫn App Store', NULL, NULL),
('app.android.min_version',             '0.1.0', 'STRING',  'APP_VERSION', 'Phiên bản Android tối thiểu bắt buộc', NULL, NULL),
('app.android.latest_version',          '0.1.0', 'STRING',  'APP_VERSION', 'Phiên bản Android mới nhất', NULL, NULL),
('app.android.store_url',               '',      'STRING',  'APP_VERSION', 'Đường dẫn Google Play', NULL, NULL);
--rollback DELETE FROM system_parameter;

--changeset gotogether:202612011301-seed-word-list
--comment: Tên đăng nhập dành riêng mặc định (ADM-22). Danh sách từ cấm do team nội dung nhập ở ADM-22.
INSERT INTO word_list_entry (list_type, word, created_by) VALUES
('RESERVED_USERNAME', 'admin', 'seed'),
('RESERVED_USERNAME', 'administrator', 'seed'),
('RESERVED_USERNAME', 'gotogether', 'seed'),
('RESERVED_USERNAME', 'hotro', 'seed'),
('RESERVED_USERNAME', 'support', 'seed'),
('RESERVED_USERNAME', 'system', 'seed'),
('RESERVED_USERNAME', 'root', 'seed'),
('RESERVED_USERNAME', 'moderator', 'seed');
--rollback DELETE FROM word_list_entry WHERE created_by = 'seed';

--changeset gotogether:202612011302-seed-badge
--comment: 8 huy hiệu MVP (BR-02 của APP-26). "Săn tem hiếm" tắt vì tem hiếm phát triển sau (QĐ-65).
INSERT INTO badge (code, name, description, rule_type, rule_threshold, enabled, sort_order, created_by) VALUES
('FIRST_TRIP',      'Chuyến đi đầu tiên', 'Nhận tem đầu tiên',                         'STAMP_COUNT',          1, TRUE,  1, 'seed'),
('PATHFINDER',      'Người dẫn đường',    'Có 5 đề xuất nhiệm vụ được duyệt',          'APPROVED_PROPOSALS',   5, TRUE,  2, 'seed'),
('BACKPACKER',      'Dân phượt',          'Có tem ở 2 thành phố',                      'CITY_COUNT',           2, TRUE,  3, 'seed'),
('RARE_HUNTER',     'Săn tem hiếm',       'Có 1 tem hiếm',                             'RARE_STAMP_COUNT',     1, FALSE, 4, 'seed'),
('FOUR_WEEK_STREAK','Chăm chỉ 4 tuần',    'Có tem 4 tuần liên tiếp',                   'CONSECUTIVE_WEEKS',    4, TRUE,  5, 'seed'),
('THREE_CITIES',    'Ba thành phố',       'Có tem ở 3 thành phố',                      'CITY_COUNT',           3, TRUE,  6, 'seed'),
('HARD_GOER',       'Khó mà vẫn đi',      'Hoàn thành 5 nhiệm vụ Khó',                 'HARD_STAMP_COUNT',     5, TRUE,  7, 'seed'),
('FULL_SEASON',     'Đủ mùa',             'Có tem tất cả các tuần của 1 mùa',          'FULL_SEASON_WEEKS',   12, TRUE,  8, 'seed');
--rollback DELETE FROM badge WHERE created_by = 'seed';

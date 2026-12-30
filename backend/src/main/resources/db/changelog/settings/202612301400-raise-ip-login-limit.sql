--liquibase formatted sql

--changeset gotogether:202612301400-add-device-login-limit
--comment: APP-03 BR-13, QĐ-47 (chốt 30/12/2026). Tách ngưỡng theo thiết bị khỏi ngưỡng theo IP; admin chỉnh ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('auth.device.max_failures', '10', 'INT', 'AUTH', 'Số lần đăng nhập thất bại tối đa mỗi thiết bị trong cửa sổ', 5, 50);
--rollback DELETE FROM system_parameter WHERE param_key = 'auth.device.max_failures';

--changeset gotogether:202612301400-raise-ip-login-limit
--comment: Nhiều người dùng chung một IP (wifi, 4G): ngưỡng theo IP 10 -> 50. Giữ nguyên nếu admin đã chỉnh.
UPDATE system_parameter SET max_value = 200 WHERE param_key = 'auth.ip.max_failures';
UPDATE system_parameter SET param_value = '50' WHERE param_key = 'auth.ip.max_failures' AND param_value = '10';
UPDATE system_parameter SET description = 'Cửa sổ đếm đăng nhập thất bại theo IP và theo thiết bị (phút)' WHERE param_key = 'auth.ip.window_minutes';
UPDATE system_parameter SET description = 'Số lần đăng nhập thất bại tối đa của thiết bị không hỗ trợ xác thực ứng dụng trong cửa sổ' WHERE param_key = 'auth.unattested.max_failures';
--rollback UPDATE system_parameter SET param_value = '10' WHERE param_key = 'auth.ip.max_failures' AND param_value::int >= 50;
--rollback UPDATE system_parameter SET max_value = 50 WHERE param_key = 'auth.ip.max_failures';
--rollback UPDATE system_parameter SET description = 'Cửa sổ đếm đăng nhập thất bại theo IP (phút)' WHERE param_key = 'auth.ip.window_minutes';
--rollback UPDATE system_parameter SET description = 'Ngưỡng thất bại cho thiết bị không hỗ trợ xác thực ứng dụng (trong cửa sổ theo IP)' WHERE param_key = 'auth.unattested.max_failures';

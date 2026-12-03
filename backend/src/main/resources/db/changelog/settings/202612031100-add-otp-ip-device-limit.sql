--liquibase formatted sql

--changeset gotogether:202612031100-add-otp-ip-device-limit
--comment: KAN-25, QĐ-73. Giới hạn gửi mã OTP theo IP và theo thiết bị (BR-03 của APP-04), cùng cửa sổ auth.otp.send_window_minutes; admin chỉnh ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('auth.otp.ip_send_limit',     '20', 'INT', 'AUTH', 'Số lần gửi mã OTP tối đa mỗi địa chỉ IP trong cửa sổ (APP-04 BR-03)', 5, 100),
('auth.otp.device_send_limit', '10', 'INT', 'AUTH', 'Số lần gửi mã OTP tối đa mỗi thiết bị trong cửa sổ (APP-04 BR-03)', 3, 50);
--rollback DELETE FROM system_parameter WHERE param_key IN ('auth.otp.ip_send_limit', 'auth.otp.device_send_limit');

--changeset gotogether:202612031101-add-email-otp-ip-device-index
--comment: KAN-25. Đếm số lần gửi mã theo IP / thiết bị trong cửa sổ.
CREATE INDEX idx_email_otp_ip_sent ON email_otp (ip_address, sent_at);
CREATE INDEX idx_email_otp_device_sent ON email_otp (device_id, sent_at);
--rollback DROP INDEX idx_email_otp_device_sent;
--rollback DROP INDEX idx_email_otp_ip_sent;

--liquibase formatted sql

--changeset gotogether:202612021700-add-password-warn-param
--comment: KAN-24. APP-03 E2: từ lần sai mật khẩu thứ mấy thì báo số lần thử còn lại (MSG-03-05); admin chỉnh được ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('auth.password.warn_from', '3', 'INT', 'AUTH', 'Từ lần sai mật khẩu thứ mấy thì báo số lần thử còn lại (APP-03 E2, MSG-03-05)', 1, 10);
--rollback DELETE FROM system_parameter WHERE param_key = 'auth.password.warn_from';

--liquibase formatted sql

--changeset gotogether:202612131401-add-group-code-params
--comment: KAN-49. Giới hạn thử sai mã nhóm (APP-14 BR-07); admin chỉnh ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('group.code.max_attempts', '10', 'INT', 'GROUP', 'Số lần nhập sai mã nhóm tối đa trong cửa sổ', 3, 30),
('group.code.lock_minutes', '10', 'INT', 'GROUP', 'Cửa sổ đếm và thời gian khóa nhập mã nhóm (phút)', 1, 60);
--rollback DELETE FROM system_parameter WHERE param_key IN ('group.code.max_attempts', 'group.code.lock_minutes');

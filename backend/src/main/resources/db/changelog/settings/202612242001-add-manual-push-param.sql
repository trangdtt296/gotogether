--liquibase formatted sql

--changeset gotogether:202612242001-add-manual-push-param
--comment: Giới hạn thông báo thủ công mỗi người (ADM-21 BR-03); admin chỉnh ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('system.manual_push_per_week', '2', 'INT', 'SYSTEM', 'Số thông báo thủ công tối đa mỗi người nhận trong 7 ngày', 1, 7);
--rollback DELETE FROM system_parameter WHERE param_key = 'system.manual_push_per_week';

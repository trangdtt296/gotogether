--liquibase formatted sql

--changeset gotogether:202612241700-add-go-kill-param
--comment: KAN-84. Ngưỡng tiếp tục của tỷ lệ go/kill (ADM-02 BR-01); admin chỉnh ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('system.go_kill_target_percent', '40', 'INT', 'SYSTEM', 'Ngưỡng tiếp tục của tỷ lệ go/kill ở Dashboard (%)', 1, 100);
--rollback DELETE FROM system_parameter WHERE param_key = 'system.go_kill_target_percent';

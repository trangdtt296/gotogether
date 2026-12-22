--liquibase formatted sql

--changeset gotogether:202612081701-add-season-default-weeks-param
--comment: KAN-36. Số tuần điền sẵn khi tạo mùa (ADM-19); admin chỉnh ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('season.default_weeks', '12', 'INT', 'SYSTEM', 'Số tuần điền sẵn khi tạo mùa mới (ADM-19)', 4, 26);
--rollback DELETE FROM system_parameter WHERE param_key = 'season.default_weeks';

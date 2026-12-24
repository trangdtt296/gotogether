--liquibase formatted sql

--changeset gotogether:202612241502-add-data-export-params
--comment: KAN-89. Hạn xử lý yêu cầu bản sao dữ liệu và hạn của link tải (ADM-24 BR-08, BR-09); admin chỉnh ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('system.data_export_due_days', '10', 'INT', 'SYSTEM', 'Hạn xử lý yêu cầu bản sao dữ liệu cá nhân (ngày)', 1, 30),
('system.data_export_link_days', '7', 'INT', 'SYSTEM', 'Hạn của link tải bản sao dữ liệu cá nhân (ngày)', 1, 30);
--rollback DELETE FROM system_parameter WHERE param_key IN ('system.data_export_due_days', 'system.data_export_link_days');

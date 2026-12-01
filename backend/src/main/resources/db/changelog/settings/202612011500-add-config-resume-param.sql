--liquibase formatted sql

--changeset gotogether:202612011500-add-config-resume-param
--comment: KAN-17. APP-47 BR-08: app quay lại màn hình trước mặt sau hơn 5 phút thì gọi lại cấu hình; admin chỉnh được ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('system.config.resume_minutes', '5', 'INT', 'SYSTEM', 'App quay lại màn hình trước mặt sau quá số phút này thì gọi lại cấu hình (APP-47 BR-08)', 1, 60);
--rollback DELETE FROM system_parameter WHERE param_key = 'system.config.resume_minutes';

--liquibase formatted sql

--changeset gotogether:202612151400-add-checkin-accuracy-param
--comment: KAN-53. Sai số vị trí tối đa khi check-in (APP-17 V-02, BR-03); admin chỉnh ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('mission.checkin_max_accuracy_m', '50', 'INT', 'MISSION', 'Sai số vị trí tối đa khi check-in (m)', 10, 200);
--rollback DELETE FROM system_parameter WHERE param_key = 'mission.checkin_max_accuracy_m';

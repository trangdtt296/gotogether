--liquibase formatted sql

--changeset gotogether:202612022100-drop-splash-params
--comment: QĐ-72: bỏ màn hình chờ APP-01, app mở thẳng màn hình đích sau màn khởi động của hệ thống nên không còn thời gian chờ tối thiểu / tối đa.
DELETE FROM system_parameter WHERE param_key IN ('system.splash.min_display_ms', 'system.splash.max_wait_ms');
--rollback INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES ('system.splash.min_display_ms', '1500', 'INT', 'SYSTEM', 'Thời gian hiển thị tối thiểu màn hình chờ APP-01 (ms)', 0, 5000), ('system.splash.max_wait_ms', '5000', 'INT', 'SYSTEM', 'Thời gian chờ tối đa lần gọi xác nhận phiên ở APP-01 (ms)', 1000, 15000);

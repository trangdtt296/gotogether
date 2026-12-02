--liquibase formatted sql

--changeset gotogether:202612021248-update-splash-min-display-ms
--comment: KAN-22 (APP-01 BR-02): tăng thời gian hiển thị tối thiểu màn hình chờ lên 1500 ms.
UPDATE system_parameter SET param_value = '1500' WHERE param_key = 'system.splash.min_display_ms';
--rollback UPDATE system_parameter SET param_value = '1000' WHERE param_key = 'system.splash.min_display_ms';

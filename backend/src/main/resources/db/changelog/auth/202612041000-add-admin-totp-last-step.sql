--liquibase formatted sql

--changeset gotogether:202612041000-add-admin-totp-last-step
--comment: Bước thời gian (30 giây) của mã xác thực 2 bước đã dùng gần nhất, để một mã không dùng lại được (V-04 của ADM-01).
ALTER TABLE admin_account ADD COLUMN totp_last_step BIGINT;
--rollback ALTER TABLE admin_account DROP COLUMN totp_last_step;

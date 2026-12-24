--liquibase formatted sql

--changeset gotogether:202612241501-add-export-otp-purpose
--comment: KAN-89. Mã xác nhận khi yêu cầu bản sao dữ liệu cá nhân (ADM-24 A2).
ALTER TABLE email_otp DROP CONSTRAINT email_otp_purpose_check;
ALTER TABLE email_otp ADD CONSTRAINT email_otp_purpose_check CHECK (purpose IN ('REGISTER', 'RESET_PASSWORD', 'DELETE_ACCOUNT', 'CREATE_PASSWORD', 'EXPORT_DATA'));
--rollback DELETE FROM email_otp WHERE purpose = 'EXPORT_DATA';
--rollback ALTER TABLE email_otp DROP CONSTRAINT email_otp_purpose_check;
--rollback ALTER TABLE email_otp ADD CONSTRAINT email_otp_purpose_check CHECK (purpose IN ('REGISTER', 'RESET_PASSWORD', 'DELETE_ACCOUNT', 'CREATE_PASSWORD'));

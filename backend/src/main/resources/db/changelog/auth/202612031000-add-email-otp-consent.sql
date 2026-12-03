--liquibase formatted sql

--changeset gotogether:202612031000-add-email-otp-consent
--comment: Phiên xác thực email đăng ký giữ phiên bản điều khoản và thời điểm người dùng tích 2 ô đồng ý (BR-09, BR-10 của APP-49), để APP-04 chép sang verification_session và APP-52 lưu vào tài khoản. Mã mục đích khác để trống.
ALTER TABLE email_otp
    ADD COLUMN terms_version_id     BIGINT REFERENCES legal_document_version (id),
    ADD COLUMN sensitive_version_id BIGINT REFERENCES legal_document_version (id),
    ADD COLUMN consented_at         TIMESTAMPTZ;
--rollback ALTER TABLE email_otp DROP COLUMN consented_at, DROP COLUMN sensitive_version_id, DROP COLUMN terms_version_id;

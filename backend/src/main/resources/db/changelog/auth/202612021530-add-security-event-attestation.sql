--liquibase formatted sql

--changeset gotogether:202612021530-add-security-event-attestation
--comment: Cờ xác thực ứng dụng trong nhật ký đăng nhập (BR-13 của APP-03): VALID, UNSUPPORTED (thiết bị không tạo được mã, áp ngưỡng giảm), INVALID (bị từ chối).
ALTER TABLE security_event_log
    ADD COLUMN attestation_status VARCHAR(15) CHECK (attestation_status IN ('VALID', 'UNSUPPORTED', 'INVALID'));
-- Đếm đăng nhập thất bại theo thiết bị trong cửa sổ (BR-13 của APP-03)
CREATE INDEX idx_security_event_log_device ON security_event_log (device_id, occurred_at);
--rollback DROP INDEX idx_security_event_log_device;
--rollback ALTER TABLE security_event_log DROP COLUMN attestation_status;

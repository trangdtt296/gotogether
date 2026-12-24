--liquibase formatted sql

--changeset gotogether:202612241500-extend-data-export-request
--comment: KAN-89. Yêu cầu bản sao dữ liệu cá nhân (ADM-24 A2, ADM-16 luồng chính 4): hạn xử lý, link tải (chỉ lưu mã đã băm), người gửi. Mỗi tài khoản tối đa một yêu cầu đang chờ.
ALTER TABLE data_export_request ADD COLUMN due_at TIMESTAMPTZ;
UPDATE data_export_request SET due_at = requested_at + interval '10 days';
ALTER TABLE data_export_request ALTER COLUMN due_at SET NOT NULL;
ALTER TABLE data_export_request ADD COLUMN token_hash VARCHAR(100);
ALTER TABLE data_export_request ADD COLUMN sent_by_admin_id BIGINT REFERENCES admin_account (id);
CREATE UNIQUE INDEX uq_data_export_request_pending ON data_export_request (user_id) WHERE status = 'PENDING';
CREATE UNIQUE INDEX uq_data_export_request_token ON data_export_request (token_hash);
CREATE INDEX idx_data_export_request_due ON data_export_request (status, due_at);
--rollback DROP INDEX idx_data_export_request_due;
--rollback DROP INDEX uq_data_export_request_token;
--rollback DROP INDEX uq_data_export_request_pending;
--rollback ALTER TABLE data_export_request DROP COLUMN sent_by_admin_id;
--rollback ALTER TABLE data_export_request DROP COLUMN token_hash;
--rollback ALTER TABLE data_export_request DROP COLUMN due_at;

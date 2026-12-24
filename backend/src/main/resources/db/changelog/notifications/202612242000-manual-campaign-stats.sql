--liquibase formatted sql

--changeset gotogether:202612242000-manual-campaign-stats
--comment: Gửi thông báo thủ công (ADM-21): số người nhận đẩy, số người mở, mã lần bấm để gửi lại không trùng. Số đếm lưu ở lần gửi vì thông báo bị xóa sau 90 ngày.
ALTER TABLE notification_campaign ADD COLUMN pushed_count INT NOT NULL DEFAULT 0;
ALTER TABLE notification_campaign ADD COLUMN opened_count INT NOT NULL DEFAULT 0;
ALTER TABLE notification_campaign ADD COLUMN client_request_id UUID;
CREATE UNIQUE INDEX uq_notification_campaign_client_request ON notification_campaign (client_request_id);
-- Bấm mở thông báo; khác read_at (cả "Đọc hết")
ALTER TABLE notification ADD COLUMN opened_at TIMESTAMPTZ;
CREATE INDEX idx_notification_campaign ON notification (campaign_id, id) WHERE campaign_id IS NOT NULL;
--rollback DROP INDEX idx_notification_campaign;
--rollback ALTER TABLE notification DROP COLUMN opened_at;
--rollback DROP INDEX uq_notification_campaign_client_request;
--rollback ALTER TABLE notification_campaign DROP COLUMN client_request_id;
--rollback ALTER TABLE notification_campaign DROP COLUMN opened_count;
--rollback ALTER TABLE notification_campaign DROP COLUMN pushed_count;

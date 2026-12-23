--liquibase formatted sql

--changeset gotogether:202612231100-add-client-request-id
--comment: KAN-83. Mã lần gửi do app sinh (APP-43 E2): gửi lại sau khi hết giờ chờ không tạo báo cáo thứ hai.
ALTER TABLE moderation_item ADD COLUMN client_request_id UUID;
CREATE UNIQUE INDEX uq_moderation_item_client_request ON moderation_item (reporter_user_id, client_request_id)
    WHERE client_request_id IS NOT NULL;
--rollback DROP INDEX uq_moderation_item_client_request;
--rollback ALTER TABLE moderation_item DROP COLUMN client_request_id;

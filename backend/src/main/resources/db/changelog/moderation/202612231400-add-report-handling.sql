--liquibase formatted sql

--changeset gotogether:202612231400-add-report-handling
--comment: KAN-85. Lần cuối admin báo còn đang mở mục (ADM-15 E1): quá 2 phút không báo thì người khác xử lý được. Người đang mở là assigned_admin_id.
ALTER TABLE moderation_item ADD COLUMN handling_since TIMESTAMPTZ;
--rollback ALTER TABLE moderation_item DROP COLUMN handling_since;

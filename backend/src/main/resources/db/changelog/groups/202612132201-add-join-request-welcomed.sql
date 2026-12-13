--liquibase formatted sql

--changeset gotogether:202612132201-add-join-request-welcomed
--comment: KAN-51. Đã hiện lời chào MSG-14-01 cho người được duyệt ở APP-15 hay chưa.
ALTER TABLE group_join_request ADD COLUMN welcomed_at TIMESTAMPTZ;
--rollback ALTER TABLE group_join_request DROP COLUMN welcomed_at;

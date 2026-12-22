--liquibase formatted sql

--changeset gotogether:202612081500-season-finalize-reminder
--comment: Lần gần nhất email nhắc chốt bảng xếp hạng (ADM-19 BR-04, mỗi 6 giờ).
ALTER TABLE season ADD COLUMN finalize_reminded_at TIMESTAMPTZ;
--rollback ALTER TABLE season DROP COLUMN finalize_reminded_at;

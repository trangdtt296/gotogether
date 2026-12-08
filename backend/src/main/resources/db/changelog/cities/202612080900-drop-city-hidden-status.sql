--liquibase formatted sql

--changeset gotogether:202612080900-city-always-active
--comment: Quyết định 08/12/2026: bỏ "Tạm ẩn", mọi thành phố đều chọn được. Cột status giữ lại, không dùng.
UPDATE city SET status = 'ACTIVE' WHERE status <> 'ACTIVE';
ALTER TABLE city ALTER COLUMN status SET DEFAULT 'ACTIVE';
--rollback ALTER TABLE city ALTER COLUMN status DROP DEFAULT;

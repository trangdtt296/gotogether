--liquibase formatted sql

--changeset gotogether:202612281800-badge-stamp-icon
--comment: Hình của huy hiệu chọn từ danh sách hình tem (ADM-20 BR-09); trống thì app dùng biểu tượng theo mã
ALTER TABLE badge ADD COLUMN stamp_icon_id BIGINT REFERENCES stamp_icon (id);
--rollback ALTER TABLE badge DROP COLUMN stamp_icon_id;

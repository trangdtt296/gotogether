--liquibase formatted sql

--changeset gotogether:202612071100-city-status-check
--comment: ADM-18: trạng thái thành phố chỉ có Đang hoạt động (ACTIVE) và Tạm ẩn (HIDDEN), BR-02.
ALTER TABLE city ADD CONSTRAINT ck_city_status CHECK (status IN ('ACTIVE', 'HIDDEN'));
--rollback ALTER TABLE city DROP CONSTRAINT ck_city_status;

--changeset gotogether:202612071101-city-name-unique
--comment: ADM-18 V-02: tên thành phố không trùng (không phân biệt hoa thường), bỏ qua thành phố đã xóa.
CREATE UNIQUE INDEX uq_city_name ON city (lower(name)) WHERE deleted = FALSE;
--rollback DROP INDEX uq_city_name;

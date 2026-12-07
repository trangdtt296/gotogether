--liquibase formatted sql

--changeset gotogether:202612072340-add-city-province
--comment: ADM-18: vùng địa lý là ranh giới tỉnh sau sáp nhập (nạp sẵn trong backend), thành phố chỉ lưu mã tỉnh. Cột boundary_geojson không còn dùng. Mỗi tỉnh thuộc tối đa 1 thành phố (BR-01).
ALTER TABLE city ADD COLUMN province_code VARCHAR(2);
CREATE UNIQUE INDEX uq_city_province ON city (province_code) WHERE deleted = FALSE;
UPDATE city SET province_code = CASE code WHEN 'HN' THEN '01' WHEN 'DN' THEN '48' WHEN 'HCM' THEN '79' END
WHERE code IN ('HN', 'DN', 'HCM') AND deleted = FALSE;
--rollback DROP INDEX uq_city_province;
--rollback ALTER TABLE city DROP COLUMN province_code;

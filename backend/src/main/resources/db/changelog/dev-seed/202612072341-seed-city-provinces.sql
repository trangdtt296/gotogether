--liquibase formatted sql

--changeset gotogether:202612072341-seed-city-provinces context:dev
--comment: Gán tỉnh cho 3 thành phố mẫu khi dựng database mới (dữ liệu mẫu chạy sau migration).
UPDATE city SET province_code = CASE code WHEN 'HN' THEN '01' WHEN 'DN' THEN '48' WHEN 'HCM' THEN '79' END
WHERE code IN ('HN', 'DN', 'HCM') AND province_code IS NULL AND deleted = FALSE;
--rollback UPDATE city SET province_code = NULL WHERE code IN ('HN', 'DN', 'HCM');

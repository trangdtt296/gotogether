--liquibase formatted sql

--changeset gotogether:202612091000-mission-draft-location-code
--comment: ADM-03 A1: bản nhân bản (Nháp) để trống địa điểm, chỉ bắt buộc khi Sẵn sàng; mã nhiệm vụ mới dạng NV-0001.
ALTER TABLE mission DROP CONSTRAINT ck_mission_single_point_location;
ALTER TABLE mission ADD CONSTRAINT ck_mission_single_point_location CHECK (
    mission_type <> 'SINGLE_POINT' OR status <> 'READY'
    OR (latitude IS NOT NULL AND longitude IS NOT NULL AND radius_m IS NOT NULL));
CREATE SEQUENCE mission_code_seq;
--rollback DROP SEQUENCE mission_code_seq;
--rollback ALTER TABLE mission DROP CONSTRAINT ck_mission_single_point_location;
--rollback ALTER TABLE mission ADD CONSTRAINT ck_mission_single_point_location CHECK (mission_type <> 'SINGLE_POINT' OR (latitude IS NOT NULL AND longitude IS NOT NULL AND radius_m IS NOT NULL));

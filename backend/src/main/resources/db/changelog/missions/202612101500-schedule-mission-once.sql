--liquibase formatted sql

--changeset gotogether:202612101500-schedule-mission-once
--comment: ADM-05 BR-04: một nhiệm vụ chỉ xếp một lần trong toàn bộ các mùa (thay cho một lần trong mỗi mùa)
ALTER TABLE mission_schedule DROP CONSTRAINT uq_mission_schedule_mission_season;
ALTER TABLE mission_schedule ADD CONSTRAINT uq_mission_schedule_mission UNIQUE (mission_id);
--rollback ALTER TABLE mission_schedule DROP CONSTRAINT uq_mission_schedule_mission;
--rollback ALTER TABLE mission_schedule ADD CONSTRAINT uq_mission_schedule_mission_season UNIQUE (season_id, mission_id);

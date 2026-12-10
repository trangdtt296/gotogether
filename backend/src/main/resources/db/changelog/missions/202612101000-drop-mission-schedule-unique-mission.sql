--liquibase formatted sql

--changeset gotogether:202612101000-drop-mission-schedule-unique-mission
--comment: ADM-05 (quyết định 10/12/2026): bỏ BR-04, một nhiệm vụ được xếp nhiều lần trong cùng mùa (admin tự sắp lịch).
ALTER TABLE mission_schedule DROP CONSTRAINT uq_mission_schedule_mission_season;
--rollback ALTER TABLE mission_schedule ADD CONSTRAINT uq_mission_schedule_mission_season UNIQUE (season_id, mission_id);

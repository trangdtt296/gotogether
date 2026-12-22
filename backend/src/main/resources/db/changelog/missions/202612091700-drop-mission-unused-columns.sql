--liquibase formatted sql

--changeset gotogether:202612091700-drop-mission-unused-columns
--comment: ADM-04 (quyết định 09/12/2026): bỏ ô chi phí, ảnh minh họa, "yêu cầu app không kiểm tra được"; xóa 4 cột không còn dùng của mission.
ALTER TABLE mission DROP CONSTRAINT ck_mission_unverifiable_easy;
ALTER TABLE mission DROP COLUMN has_unverifiable_rule;
ALTER TABLE mission DROP COLUMN unverifiable_note;
ALTER TABLE mission DROP COLUMN cost_range;
ALTER TABLE mission DROP COLUMN image_url;
--rollback ALTER TABLE mission ADD COLUMN image_url VARCHAR(500);
--rollback ALTER TABLE mission ADD COLUMN cost_range VARCHAR(20) CHECK (cost_range IN ('FREE', 'UNDER_50K', 'FROM_50K_TO_100K', 'FROM_100K_TO_200K', 'OVER_200K'));
--rollback ALTER TABLE mission ADD COLUMN unverifiable_note VARCHAR(300);
--rollback ALTER TABLE mission ADD COLUMN has_unverifiable_rule BOOLEAN NOT NULL DEFAULT FALSE;
--rollback ALTER TABLE mission ADD CONSTRAINT ck_mission_unverifiable_easy CHECK (NOT has_unverifiable_rule OR difficulty = 'EASY');

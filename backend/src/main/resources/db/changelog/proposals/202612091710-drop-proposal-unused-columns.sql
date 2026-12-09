--liquibase formatted sql

--changeset gotogether:202612091710-drop-proposal-unused-columns
--comment: APP-29 (quyết định 09/12/2026): bỏ chi phí ước tính và ảnh minh họa của đề xuất; xóa 2 cột không còn dùng của mission_proposal.
ALTER TABLE mission_proposal DROP COLUMN cost_range;
ALTER TABLE mission_proposal DROP COLUMN image_url;
--rollback ALTER TABLE mission_proposal ADD COLUMN image_url VARCHAR(500);
--rollback ALTER TABLE mission_proposal ADD COLUMN cost_range VARCHAR(20) CHECK (cost_range IN ('FREE', 'UNDER_50K', 'FROM_50K_TO_100K', 'FROM_100K_TO_200K', 'OVER_200K'));

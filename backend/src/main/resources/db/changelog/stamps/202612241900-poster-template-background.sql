--liquibase formatted sql

--changeset gotogether:202612241900-poster-template-background
--comment: Mẫu poster là ảnh nền (ADM-20). Mẫu "Cơ bản" có sẵn không có ảnh nền, app vẽ theo bộ giao diện.
ALTER TABLE poster_template ALTER COLUMN file_url_9x16 DROP NOT NULL;
ALTER TABLE poster_template ALTER COLUMN file_url_1x1 DROP NOT NULL;
-- Màu chữ trên ảnh nền: DARK cho nền sáng, LIGHT cho nền tối
ALTER TABLE poster_template
    ADD COLUMN text_tone VARCHAR(5) NOT NULL DEFAULT 'DARK' CHECK (text_tone IN ('DARK', 'LIGHT'));
UPDATE poster_template SET file_url_9x16 = NULL, file_url_1x1 = NULL
WHERE file_url_9x16 = 'templates/poster/basic-9x16.png';
ALTER TABLE poster_template ADD CONSTRAINT ck_poster_template_files
    CHECK ((file_url_9x16 IS NULL) = (file_url_1x1 IS NULL));
-- BR-01: mọi môi trường đều có mẫu "Cơ bản"
INSERT INTO poster_template (name, tier, sort_order, created_by)
SELECT 'Cơ bản', 'BASIC', 0, 'system'
WHERE NOT EXISTS (SELECT 1 FROM poster_template WHERE file_url_9x16 IS NULL);
--rollback DELETE FROM user_poster_setting WHERE template_id IN (SELECT id FROM poster_template WHERE created_by = 'system');
--rollback DELETE FROM poster_template WHERE created_by = 'system';
--rollback ALTER TABLE poster_template DROP CONSTRAINT ck_poster_template_files;
--rollback UPDATE poster_template SET file_url_9x16 = 'templates/poster/basic-9x16.png', file_url_1x1 = 'templates/poster/basic-1x1.png' WHERE file_url_9x16 IS NULL;
--rollback ALTER TABLE poster_template DROP COLUMN text_tone;
--rollback ALTER TABLE poster_template ALTER COLUMN file_url_9x16 SET NOT NULL;
--rollback ALTER TABLE poster_template ALTER COLUMN file_url_1x1 SET NOT NULL;

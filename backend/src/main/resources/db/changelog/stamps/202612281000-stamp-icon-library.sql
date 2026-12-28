--liquibase formatted sql

--changeset gotogether:202612281000-stamp-icon-library
--comment: Danh sách hình tem (ADM-20 BR-06, BR-07) và hình tem của nhiệm vụ (ADM-04 BR-09)
-- Hình có sẵn không có tệp: app và web vẽ theo icon_key (contracts/design/stamps)
ALTER TABLE stamp_icon ALTER COLUMN file_url DROP NOT NULL;
ALTER TABLE stamp_icon ADD COLUMN sort_order INT NOT NULL DEFAULT 0;
ALTER TABLE stamp_icon ADD COLUMN created_at TIMESTAMPTZ NOT NULL DEFAULT now();
ALTER TABLE stamp_icon ADD COLUMN created_by VARCHAR(100);
INSERT INTO stamp_icon (icon_key, name, sort_order, created_by) VALUES
    ('bowl', 'Tô mì', 1, 'system'),
    ('coffee', 'Cà phê', 2, 'system'),
    ('market', 'Chợ', 3, 'system'),
    ('sea', 'Biển', 4, 'system'),
    ('mountain', 'Núi', 5, 'system'),
    ('park', 'Công viên', 6, 'system'),
    ('tower', 'Tháp', 7, 'system'),
    ('pagoda', 'Chùa', 8, 'system'),
    ('citadel', 'Thành cổ', 9, 'system'),
    ('museum', 'Bảo tàng', 10, 'system'),
    ('walking-street', 'Phố đi bộ', 11, 'system'),
    ('dragon-bridge', 'Cầu Rồng', 12, 'system');
-- Trống: tem dùng hình theo độ khó
ALTER TABLE mission ADD COLUMN stamp_icon_id BIGINT REFERENCES stamp_icon (id);
CREATE INDEX ix_mission_stamp_icon ON mission (stamp_icon_id);
--rollback DROP INDEX ix_mission_stamp_icon;
--rollback ALTER TABLE mission DROP COLUMN stamp_icon_id;
--rollback DELETE FROM stamp_icon WHERE file_url IS NULL;
--rollback ALTER TABLE stamp_icon DROP COLUMN created_by;
--rollback ALTER TABLE stamp_icon DROP COLUMN created_at;
--rollback ALTER TABLE stamp_icon DROP COLUMN sort_order;
--rollback ALTER TABLE stamp_icon ALTER COLUMN file_url SET NOT NULL;

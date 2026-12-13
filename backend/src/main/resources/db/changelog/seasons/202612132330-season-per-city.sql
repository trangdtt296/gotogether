--liquibase formatted sql

--changeset gotogether:202612132330-season-per-city
--comment: Mỗi thành phố có mùa riêng (QĐ-77). Mùa chung đã có được nhân cho từng thành phố, lịch nhiệm vụ, lượt hoàn thành, tem và bảng đã chốt trỏ sang mùa của đúng thành phố.
ALTER TABLE season ADD COLUMN city_id BIGINT REFERENCES city (id);
ALTER TABLE season ADD COLUMN source_id BIGINT;

INSERT INTO season (name, start_date, end_date, finalized_at, finalized_by, poster_opened_at, finalize_reminded_at,
                    created_at, created_by, updated_at, updated_by, deleted, city_id, source_id)
SELECT s.name, s.start_date, s.end_date, s.finalized_at, s.finalized_by, s.poster_opened_at, s.finalize_reminded_at,
       s.created_at, s.created_by, s.updated_at, s.updated_by, s.deleted, c.id, s.id
FROM season s
CROSS JOIN city c
WHERE NOT c.deleted AND c.id <> (SELECT MIN(id) FROM city WHERE NOT deleted);

UPDATE season SET city_id = (SELECT MIN(id) FROM city WHERE NOT deleted) WHERE city_id IS NULL;

INSERT INTO season_week (season_id, week_no, start_at, end_at)
SELECT n.id, w.week_no, w.start_at, w.end_at
FROM season n
JOIN season_week w ON w.season_id = n.source_id;

UPDATE mission_schedule t SET season_id = n.id, season_week_id = nw.id
FROM season n, season_week ow, season_week nw
WHERE n.source_id = t.season_id AND n.city_id = t.city_id
  AND ow.id = t.season_week_id AND nw.season_id = n.id AND nw.week_no = ow.week_no;

UPDATE mission_completion t SET season_id = n.id, season_week_id = nw.id
FROM season n, season_week ow, season_week nw
WHERE n.source_id = t.season_id AND n.city_id = t.city_id
  AND ow.id = t.season_week_id AND nw.season_id = n.id AND nw.week_no = ow.week_no;

UPDATE stamp t SET season_id = n.id, season_week_id = nw.id
FROM season n, season_week ow, season_week nw
WHERE n.source_id = t.season_id AND n.city_id = t.city_id
  AND ow.id = t.season_week_id AND nw.season_id = n.id AND nw.week_no = ow.week_no;

UPDATE leaderboard_snapshot t SET season_id = n.id
FROM season n WHERE n.source_id = t.season_id AND n.city_id = t.city_id;

UPDATE final_event t SET season_id = n.id
FROM season n WHERE n.source_id = t.season_id AND n.city_id = t.city_id;

UPDATE user_poster_setting t SET season_id = n.id
FROM season n WHERE n.source_id = t.season_id AND n.city_id = t.city_id;

ALTER TABLE season DROP COLUMN source_id;
ALTER TABLE season ALTER COLUMN city_id SET NOT NULL;
CREATE INDEX idx_season_city ON season (city_id, start_date);
--rollback DROP INDEX idx_season_city;
--rollback ALTER TABLE season ALTER COLUMN city_id DROP NOT NULL;

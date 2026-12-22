--liquibase formatted sql

--changeset gotogether:202612161000-backfill-stamps
--comment: APP-22: trao tem cho các lượt hoàn thành đã ghi trước khi có hộ chiếu (BR-06, QĐ-52: mỗi người 1 tem / nhiệm vụ).
INSERT INTO stamp (user_id, mission_id, completion_id, city_id, season_id, season_week_id,
                   group_name_snapshot, awarded_at)
SELECT p.user_id, c.mission_id, c.id, c.city_id, c.season_id, c.season_week_id, g.name,
       c.completed_at
FROM mission_completion c
JOIN completion_participant p ON p.completion_id = c.id
JOIN player_group g ON g.id = c.group_id
WHERE c.status = 'VALID'
ORDER BY c.completed_at
ON CONFLICT DO NOTHING;
--rollback DELETE FROM stamp;

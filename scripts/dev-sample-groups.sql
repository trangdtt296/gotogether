-- Nhóm mẫu cho máy dev, dùng khi chưa có màn Tạo nhóm (APP-12). Không phải migration.
--   Tạo:  psql -h localhost -U gotogether -d gotogether_dev -v username=TEN_DANG_NHAP -f scripts/dev-sample-groups.sql
--   Xóa:  psql -h localhost -U gotogether -d gotogether_dev -v username=TEN_DANG_NHAP -v remove=1 -f scripts/dev-sample-groups.sql
-- Tạo 2 nhóm (Hà Nội: bạn là trưởng nhóm, đã xong 1 nhiệm vụ tuần này; TP.HCM: bạn là thành viên,
-- chưa có điểm). Người chơi đang có nhóm ở 2 thành phố này thì script báo lỗi và không đổi gì.
\set ON_ERROR_STOP on
BEGIN;

-- Dọn dữ liệu mẫu cũ (chạy lại nhiều lần được)
CREATE TEMP TABLE sample_group ON COMMIT DROP AS
    SELECT id FROM player_group WHERE created_by = 'dev-sample';
DELETE FROM stamp WHERE completion_id IN
    (SELECT id FROM mission_completion WHERE group_id IN (SELECT id FROM sample_group));
DELETE FROM completion_participant WHERE completion_id IN
    (SELECT id FROM mission_completion WHERE group_id IN (SELECT id FROM sample_group));
DELETE FROM mission_completion WHERE group_id IN (SELECT id FROM sample_group);
DELETE FROM mission_attempt WHERE group_id IN (SELECT id FROM sample_group);
DELETE FROM group_member WHERE group_id IN (SELECT id FROM sample_group);
DELETE FROM player_group WHERE id IN (SELECT id FROM sample_group);
DELETE FROM app_user WHERE created_by = 'dev-sample';

\if :{?remove}
\else
SELECT set_config('dev.username', :'username', true);

DO $$
DECLARE
    me BIGINT;
    friend BIGINT;
    hn BIGINT := (SELECT id FROM city WHERE code = 'HN');
    hcm BIGINT := (SELECT id FROM city WHERE code = 'HCM');
    hn_group BIGINT;
    hcm_group BIGINT;
    attempt BIGINT;
    completion BIGINT;
    s RECORD;
BEGIN
    SELECT id INTO me FROM app_user
     WHERE username = current_setting('dev.username') AND status = 'ACTIVE';
    IF me IS NULL THEN
        RAISE EXCEPTION 'Không có người chơi đang hoạt động tên %', current_setting('dev.username');
    END IF;

    INSERT INTO app_user (display_name, created_by) VALUES ('Bạn mẫu', 'dev-sample')
    RETURNING id INTO friend;

    INSERT INTO player_group (city_id, name, invite_code, leader_user_id, created_by)
    VALUES (hn, 'Nhóm Đi Đâu Đó', 'DEVHN2', me, 'dev-sample') RETURNING id INTO hn_group;
    INSERT INTO group_member (group_id, user_id, city_id, role)
    VALUES (hn_group, me, hn, 'LEADER'), (hn_group, friend, hn, 'MEMBER');

    INSERT INTO player_group (city_id, name, invite_code, leader_user_id, created_by)
    VALUES (hcm, 'Hội Chè Cuối Tuần', 'DEVHC2', friend, 'dev-sample') RETURNING id INTO hcm_group;
    INSERT INTO group_member (group_id, user_id, city_id, role, joined_at)
    VALUES (hcm_group, friend, hcm, 'LEADER', now() - INTERVAL '2 days'),
           (hcm_group, me, hcm, 'MEMBER', now() - INTERVAL '1 day');

    -- 1 lượt hoàn thành tính vào tuần hiện tại (bỏ qua khi đang ngoài mùa hoặc Hà Nội chưa xếp
    -- nhiệm vụ nào trong mùa). Tuần này chưa xếp lịch thì mượn lịch của tuần trước.
    SELECT ms.id AS schedule_id, ms.mission_id, w.season_id, w.id AS season_week_id, ms.slot
      INTO s
      FROM season_week w JOIN mission_schedule ms ON ms.season_id = w.season_id
     WHERE ms.city_id = hn AND now() BETWEEN w.start_at AND w.end_at
     ORDER BY ms.season_week_id DESC, ms.id LIMIT 1;
    IF FOUND THEN
        INSERT INTO mission_attempt
            (mission_schedule_id, mission_id, group_id, user_id, submit_deadline_at, status, finished_at)
        VALUES (s.schedule_id, s.mission_id, hn_group, me, now(), 'COMPLETED', now())
        RETURNING id INTO attempt;
        INSERT INTO mission_completion
            (attempt_id, mission_schedule_id, mission_id, season_id, season_week_id, city_id,
             group_id, submitted_by, completed_at, difficulty, points, back_photo_url,
             front_photo_url, face_count)
        VALUES (attempt, s.schedule_id, s.mission_id, s.season_id, s.season_week_id, hn,
                hn_group, me, now(), s.slot,
                CASE s.slot WHEN 'EASY' THEN 1 WHEN 'MEDIUM' THEN 2 ELSE 3 END,
                'dev-sample/back.jpg', 'dev-sample/front.jpg', 2)
        RETURNING id INTO completion;
        -- Như lượt thật (APP-19 BR-02, BR-03): cả nhóm có tên trong lượt và nhận tem
        INSERT INTO completion_participant (completion_id, user_id)
        VALUES (completion, me), (completion, friend);
        INSERT INTO stamp (user_id, mission_id, completion_id, city_id, season_id, season_week_id,
                           group_name_snapshot, awarded_at)
        SELECT u, s.mission_id, completion, hn, s.season_id, s.season_week_id, 'Nhóm Đi Đâu Đó', now()
          FROM unnest(ARRAY[me, friend]) u
        ON CONFLICT DO NOTHING;
    END IF;
END $$;
\endif

COMMIT;

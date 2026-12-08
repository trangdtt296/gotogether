--liquibase formatted sql

--changeset gotogether:202612082345-season-max-52-weeks
--comment: KAN-36, QĐ-74. Mùa dài 4-52 tuần (tối đa 1 năm).
ALTER TABLE season DROP CONSTRAINT ck_season_length;
ALTER TABLE season ADD CONSTRAINT ck_season_length
    CHECK ((end_date - start_date + 1) % 7 = 0 AND end_date - start_date + 1 BETWEEN 28 AND 364);
ALTER TABLE season_week DROP CONSTRAINT season_week_week_no_check;
ALTER TABLE season_week ADD CONSTRAINT season_week_week_no_check CHECK (week_no BETWEEN 1 AND 52);
UPDATE system_parameter SET max_value = 52 WHERE param_key = 'season.default_weeks';
--rollback UPDATE system_parameter SET max_value = 26 WHERE param_key = 'season.default_weeks';
--rollback ALTER TABLE season_week DROP CONSTRAINT season_week_week_no_check;
--rollback ALTER TABLE season_week ADD CONSTRAINT season_week_week_no_check CHECK (week_no BETWEEN 1 AND 26);
--rollback ALTER TABLE season DROP CONSTRAINT ck_season_length;
--rollback ALTER TABLE season ADD CONSTRAINT ck_season_length CHECK ((end_date - start_date + 1) % 7 = 0 AND end_date - start_date + 1 BETWEEN 28 AND 182);

--liquibase formatted sql

--changeset gotogether:202612081700-season-flexible-length
--comment: KAN-36. Mùa dài 4-26 tuần thay vì cố định 12 tuần (ba-notes 08/12/2026, thay QĐ-56).
ALTER TABLE season DROP CONSTRAINT ck_season_length;
ALTER TABLE season ADD CONSTRAINT ck_season_length
    CHECK ((end_date - start_date + 1) % 7 = 0 AND end_date - start_date + 1 BETWEEN 28 AND 182);
ALTER TABLE season_week DROP CONSTRAINT season_week_week_no_check;
ALTER TABLE season_week ADD CONSTRAINT season_week_week_no_check CHECK (week_no BETWEEN 1 AND 26);
--rollback ALTER TABLE season_week DROP CONSTRAINT season_week_week_no_check;
--rollback ALTER TABLE season_week ADD CONSTRAINT season_week_week_no_check CHECK (week_no BETWEEN 1 AND 12);
--rollback ALTER TABLE season DROP CONSTRAINT ck_season_length;
--rollback ALTER TABLE season ADD CONSTRAINT ck_season_length CHECK (end_date = start_date + 83);

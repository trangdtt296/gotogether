--liquibase formatted sql

--changeset gotogether:202612082230-season-any-start-day
--comment: KAN-36, QĐ-75. Mùa bắt đầu ngày nào cũng được; tuần của mùa là 7 ngày tính từ ngày bắt đầu.
ALTER TABLE season DROP CONSTRAINT ck_season_start_monday;
--rollback ALTER TABLE season ADD CONSTRAINT ck_season_start_monday CHECK (EXTRACT(ISODOW FROM start_date) = 1);

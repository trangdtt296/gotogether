--liquibase formatted sql

--changeset gotogether:202612101700-enable-unaccent
--comment: Tìm kiếm không phân biệt dấu tiếng Việt (a tìm được â, ă, đ tìm được d): Kho nhiệm vụ ADM-03, Lịch nhiệm vụ ADM-05.
CREATE EXTENSION IF NOT EXISTS unaccent;
--rollback DROP EXTENSION IF EXISTS unaccent;

--liquibase formatted sql

--changeset gotogether:202612141600-season-cancel
--comment: ADM-19: hủy mùa Sắp diễn ra (QĐ-78). Mùa đã hủy không còn tuần, không tính trùng thời gian.
ALTER TABLE season ADD COLUMN cancelled_at TIMESTAMPTZ;
--rollback ALTER TABLE season DROP COLUMN cancelled_at;

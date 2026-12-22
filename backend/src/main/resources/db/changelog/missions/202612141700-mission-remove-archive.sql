--liquibase formatted sql

--changeset gotogether:202612141700-mission-remove-archive
--comment: ADM-03 bỏ Lưu trữ, chỉ còn Xóa. Bản lưu trữ chưa xếp lịch thì xóa, đã xếp lịch thì trở lại Sẵn sàng.
UPDATE mission m SET deleted = TRUE
WHERE m.status = 'ARCHIVED' AND NOT EXISTS (SELECT 1 FROM mission_schedule ms WHERE ms.mission_id = m.id);
UPDATE mission SET status = 'READY' WHERE status = 'ARCHIVED' AND NOT deleted;
--rollback SELECT 1;

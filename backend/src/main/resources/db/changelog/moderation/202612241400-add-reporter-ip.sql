--liquibase formatted sql

--changeset gotogether:202612241400-add-reporter-ip
--comment: KAN-89. IP của yêu cầu gỡ ảnh gửi từ trang công khai (ADM-24 mục 11), để giới hạn số lần gửi. Xóa cùng email sau thời hạn lưu nhật ký (BR-04).
ALTER TABLE moderation_item ADD COLUMN reporter_ip VARCHAR(45);
CREATE INDEX idx_moderation_item_reporter_email ON moderation_item (reporter_email, created_at) WHERE reporter_email IS NOT NULL;
CREATE INDEX idx_moderation_item_reporter_ip ON moderation_item (reporter_ip, created_at) WHERE reporter_ip IS NOT NULL;
--rollback DROP INDEX idx_moderation_item_reporter_ip;
--rollback DROP INDEX idx_moderation_item_reporter_email;
--rollback ALTER TABLE moderation_item DROP COLUMN reporter_ip;

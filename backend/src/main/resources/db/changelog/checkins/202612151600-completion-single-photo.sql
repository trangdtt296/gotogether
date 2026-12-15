--liquibase formatted sql

--changeset gotogether:202612151600-completion-single-photo
--comment: KAN-55. Ảnh kép được app ghép thành 1 ảnh (camera trước nhỏ ở góc) nên chỉ gửi 1 ảnh: lưu ở back_photo_url, front_photo_url để trống được.
ALTER TABLE mission_completion ALTER COLUMN front_photo_url DROP NOT NULL;
--rollback ALTER TABLE mission_completion ALTER COLUMN front_photo_url SET NOT NULL;

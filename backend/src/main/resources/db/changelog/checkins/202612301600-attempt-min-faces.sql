--liquibase formatted sql

--changeset gotogether:202612301600-attempt-min-faces
--comment: APP-18 BR-07, ADM-22 BR-02. Số khuôn mặt tối thiểu chụp lại lúc check-in, để đổi tham số không ảnh hưởng lượt đang diễn ra.
ALTER TABLE mission_attempt ADD COLUMN min_faces INTEGER NOT NULL DEFAULT 2;
--rollback ALTER TABLE mission_attempt DROP COLUMN min_faces;

--liquibase formatted sql

--changeset gotogether:202612222130-drop-shedlock
--comment: QĐ-82: máy chủ không còn tác vụ theo giờ, bỏ bảng khóa job ShedLock.
DROP TABLE shedlock;
--rollback CREATE TABLE shedlock (name VARCHAR(64) NOT NULL PRIMARY KEY, lock_until TIMESTAMP NOT NULL, locked_at TIMESTAMP NOT NULL, locked_by VARCHAR(255) NOT NULL);

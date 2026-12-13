--liquibase formatted sql

--changeset gotogether:202612132200-add-join-request-expire-param
--comment: KAN-51. Hạn chờ duyệt của yêu cầu vào nhóm (APP-16 BR-10); admin chỉnh ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('group.join_request.expire_days', '14', 'INT', 'GROUP', 'Số ngày yêu cầu vào nhóm chờ duyệt trước khi hết hạn', 1, 60);
--rollback DELETE FROM system_parameter WHERE param_key = 'group.join_request.expire_days';

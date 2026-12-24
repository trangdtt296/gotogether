--liquibase formatted sql

--changeset gotogether:202612241401-add-web-photo-removal-param
--comment: KAN-89. Giới hạn yêu cầu gỡ ảnh gửi từ trang công khai theo địa chỉ IP (ADM-24 BR-06); admin chỉnh ở ADM-22.
INSERT INTO system_parameter (param_key, param_value, value_type, group_code, description, min_value, max_value) VALUES
('community.web_photo_removal_ip_per_24h', '20', 'INT', 'COMMUNITY', 'Số yêu cầu gỡ ảnh từ trang web tối đa mỗi 24 giờ theo địa chỉ IP', 1, 200);
--rollback DELETE FROM system_parameter WHERE param_key = 'community.web_photo_removal_ip_per_24h';

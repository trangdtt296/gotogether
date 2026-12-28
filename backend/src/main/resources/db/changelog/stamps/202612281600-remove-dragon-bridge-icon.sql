--liquibase formatted sql

--changeset gotogether:202612281600-remove-dragon-bridge-icon
--comment: Bộ hình tem có sẵn chỉ gồm hình dùng chung cho mọi thành phố; Cầu Rồng là của riêng Đà Nẵng (ADM-20 BR-06)
UPDATE mission SET stamp_icon_id = (SELECT id FROM stamp_icon WHERE icon_key = 'bridge')
WHERE stamp_icon_id = (SELECT id FROM stamp_icon WHERE icon_key = 'dragon-bridge');
DELETE FROM stamp_icon WHERE icon_key = 'dragon-bridge';
--rollback INSERT INTO stamp_icon (icon_key, name, sort_order, created_by) VALUES ('dragon-bridge', 'Cầu Rồng', 18, 'system');

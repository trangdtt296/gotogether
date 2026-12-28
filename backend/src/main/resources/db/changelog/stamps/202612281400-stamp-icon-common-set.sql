--liquibase formatted sql

--changeset gotogether:202612281400-stamp-icon-common-set
--comment: Thêm 18 hình tem dùng chung theo chủ đề, xếp theo nhóm món ăn, nơi chơi, công trình, hoạt động (ADM-20 BR-06)
INSERT INTO stamp_icon (icon_key, name, sort_order, created_by) VALUES
    ('food', 'Đồ ăn', 1, 'system'),
    ('banh-mi', 'Bánh mì', 2, 'system'),
    ('seafood', 'Hải sản', 4, 'system'),
    ('dessert', 'Kem, món ngọt', 5, 'system'),
    ('drink', 'Trà sữa, đồ uống', 7, 'system'),
    ('shopping', 'Mua sắm', 9, 'system'),
    ('flower', 'Hoa, vườn', 14, 'system'),
    ('camping', 'Cắm trại', 15, 'system'),
    ('boat', 'Thuyền', 16, 'system'),
    ('bridge', 'Cầu', 17, 'system'),
    ('skyscraper', 'Tòa nhà cao', 19, 'system'),
    ('church', 'Nhà thờ', 24, 'system'),
    ('lantern', 'Đèn lồng', 25, 'system'),
    ('music', 'Âm nhạc', 26, 'system'),
    ('book', 'Sách', 27, 'system'),
    ('camera', 'Chụp ảnh', 28, 'system'),
    ('bicycle', 'Đạp xe', 29, 'system'),
    ('running', 'Chạy bộ', 30, 'system');
UPDATE stamp_icon i SET sort_order = v.pos
FROM (VALUES
    ('bowl', 3),
    ('coffee', 6),
    ('market', 8),
    ('walking-street', 10),
    ('sea', 11),
    ('mountain', 12),
    ('park', 13),
    ('dragon-bridge', 18),
    ('tower', 20),
    ('citadel', 21),
    ('museum', 22),
    ('pagoda', 23)
) AS v (icon_key, pos)
WHERE i.icon_key = v.icon_key;
--rollback UPDATE mission SET stamp_icon_id = NULL WHERE stamp_icon_id IN (SELECT id FROM stamp_icon WHERE icon_key IN ('food', 'banh-mi', 'seafood', 'dessert', 'drink', 'shopping', 'flower', 'camping', 'boat', 'bridge', 'skyscraper', 'church', 'lantern', 'music', 'book', 'camera', 'bicycle', 'running'));
--rollback DELETE FROM stamp_icon WHERE icon_key IN ('food', 'banh-mi', 'seafood', 'dessert', 'drink', 'shopping', 'flower', 'camping', 'boat', 'bridge', 'skyscraper', 'church', 'lantern', 'music', 'book', 'camera', 'bicycle', 'running');

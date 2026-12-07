--liquibase formatted sql

--changeset gotogether:202612071110-seed-city-boundaries context:dev
--comment: Vùng địa lý mẫu (hình chữ nhật thô) cho 3 thành phố dev, để thử ADM-18 và APP-08. Không dùng cho môi trường thật.
UPDATE city SET boundary_geojson = '{"type":"MultiPolygon","coordinates":[[[[105.28,20.56],[106.02,20.56],[106.02,21.39],[105.28,21.39],[105.28,20.56]]]]}'::jsonb
WHERE code = 'HN' AND boundary_geojson IS NULL;
UPDATE city SET boundary_geojson = '{"type":"MultiPolygon","coordinates":[[[[106.36,10.37],[107.03,10.37],[107.03,11.16],[106.36,11.16],[106.36,10.37]]]]}'::jsonb
WHERE code = 'HCM' AND boundary_geojson IS NULL;
UPDATE city SET boundary_geojson = '{"type":"MultiPolygon","coordinates":[[[[107.82,15.91],[108.35,15.91],[108.35,16.20],[107.82,16.20],[107.82,15.91]]]]}'::jsonb
WHERE code = 'DN' AND boundary_geojson IS NULL;
--rollback UPDATE city SET boundary_geojson = NULL WHERE code IN ('HN', 'HCM', 'DN');

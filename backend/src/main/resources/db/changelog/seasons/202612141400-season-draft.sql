--liquibase formatted sql

--changeset gotogether:202612141400-season-draft
--comment: ADM-19: mùa mới là Nháp tới khi Công bố (published_at trống). Mùa đã có coi như đã công bố. Mặc định now() để dữ liệu chèn thẳng bằng SQL (dev-seed, test) vẫn là mùa đã công bố.
ALTER TABLE season ADD COLUMN published_at TIMESTAMPTZ DEFAULT now();
UPDATE season SET published_at = created_at;
--rollback ALTER TABLE season DROP COLUMN published_at;

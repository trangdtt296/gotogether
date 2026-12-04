--liquibase formatted sql

--changeset gotogether:202612041101-add-user-consent-version-index
--comment: ADM-26: đếm số người đã đồng ý theo từng phiên bản văn bản.
CREATE INDEX idx_user_consent_document_version ON user_consent (document_version_id);
--rollback DROP INDEX idx_user_consent_document_version;

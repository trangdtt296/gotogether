--liquibase formatted sql

--changeset gotogether:202612041100-add-legal-document-version-minor
--comment: ADM-26 A1: phiên bản phụ (vd 2.1) khi sửa nhỏ không bắt đồng ý lại. Số hiển thị = version_no.version_minor; version_no là số chính (bắt đồng ý lại thì tăng số chính).
ALTER TABLE legal_document_version ADD COLUMN version_minor INT NOT NULL DEFAULT 0 CHECK (version_minor >= 0);
ALTER TABLE legal_document_version DROP CONSTRAINT uq_legal_document_version;
ALTER TABLE legal_document_version ADD CONSTRAINT uq_legal_document_version UNIQUE (doc_type, version_no, version_minor);
--rollback ALTER TABLE legal_document_version DROP CONSTRAINT uq_legal_document_version;
--rollback ALTER TABLE legal_document_version ADD CONSTRAINT uq_legal_document_version UNIQUE (doc_type, version_no);
--rollback ALTER TABLE legal_document_version DROP COLUMN version_minor;

--liquibase formatted sql

--changeset gotogether:202612301500-admin-email-unique-active-only
--comment: ADM-23 A3. Tài khoản quản trị đã kích hoạt chỉ đánh dấu xóa (giữ tên trong nhật ký), nên email của nó phải mời lại được.
DROP INDEX uq_admin_account_email;
CREATE UNIQUE INDEX uq_admin_account_email ON admin_account (lower(email)) WHERE deleted = false;
--rollback DROP INDEX uq_admin_account_email;
--rollback CREATE UNIQUE INDEX uq_admin_account_email ON admin_account (lower(email));

--liquibase formatted sql

--changeset gotogether:202612041010-seed-admin-accounts context:dev
--comment: Tài khoản Web admin mẫu cho máy dev (ADM-01). Mật khẩu chung: Admin@123. Chưa cài xác thực 2 bước: lần đăng nhập đầu sẽ được yêu cầu cài (A2 của ADM-01).
INSERT INTO admin_account (email, full_name, password_hash, role, status, password_changed_at, created_by)
VALUES
    ('admin@gotogether.local', 'Quản trị Dev', '$2a$10$Dut6Zc45zibhjmi50MJIgOCk1GOCDFwhD3kaXZ9rANL1wIpdLkYfK', 'ADMIN', 'ACTIVE', now(), 'dev-seed'),
    ('content@gotogether.local', 'Nội dung Dev', '$2a$10$Dut6Zc45zibhjmi50MJIgOCk1GOCDFwhD3kaXZ9rANL1wIpdLkYfK', 'CONTENT', 'ACTIVE', now(), 'dev-seed'),
    ('moderator@gotogether.local', 'Kiểm duyệt Dev', '$2a$10$Dut6Zc45zibhjmi50MJIgOCk1GOCDFwhD3kaXZ9rANL1wIpdLkYfK', 'MODERATOR', 'ACTIVE', now(), 'dev-seed')
ON CONFLICT DO NOTHING;
--rollback DELETE FROM admin_account WHERE created_by = 'dev-seed' AND email LIKE '%@gotogether.local';

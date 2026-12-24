--liquibase formatted sql

--changeset gotogether:202612242100-rename-go-kill-param
--comment: ADM-02 bỏ chữ "go/kill" trên giao diện; chỉ đổi mô tả hiện ở ADM-22, giữ khóa.
UPDATE system_parameter SET description = 'Ngưỡng của tỷ lệ nhóm chơi đều ở Dashboard (%)' WHERE param_key = 'system.go_kill_target_percent';
--rollback UPDATE system_parameter SET description = 'Ngưỡng tiếp tục của tỷ lệ go/kill ở Dashboard (%)' WHERE param_key = 'system.go_kill_target_percent';

package vn.gotogether.users.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.gotogether.users.domain.UserNotificationSetting;

public interface UserNotificationSettingRepository
    extends JpaRepository<UserNotificationSetting, Long> {}

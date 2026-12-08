package vn.gotogether.auth.api;

import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import vn.gotogether.auth.domain.AdminAccountStatus;
import vn.gotogether.auth.repository.AdminAccountRepository;
import vn.gotogether.shared.security.AdminRole;

/** Cho module khác gửi email cho đội vận hành. */
@Service
@RequiredArgsConstructor
public class AdminDirectoryApi {

  private final AdminAccountRepository accounts;

  /** Email của các tài khoản vai trò Quản trị đang hoạt động (ADM-19 BR-04). */
  public List<String> activeAdministratorEmails() {
    return accounts.findEmails(AdminRole.ADMIN, AdminAccountStatus.ACTIVE);
  }
}

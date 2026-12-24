package vn.gotogether.moderation.service;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.api.AuthSessionApi;
import vn.gotogether.moderation.dto.response.AdminUserDetail;
import vn.gotogether.moderation.dto.response.AdminUserRow;
import vn.gotogether.moderation.repository.AdminUserRepository;
import vn.gotogether.moderation.repository.AdminUserRepository.LastLock;
import vn.gotogether.moderation.service.ModerationReviewService.Actor;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.security.AdminRole;
import vn.gotogether.shared.web.PageResponse;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.api.UserAdminApi;
import vn.gotogether.users.api.UserAdminApi.UserRecord;

/** ADM-16 Người dùng: tìm, xem hồ sơ, khóa / mở khóa, sửa ngày sinh. */
@Service
@RequiredArgsConstructor
public class AdminUserService {

  /** Mã tài khoản GT-000123 hoặc số; tối đa 18 chữ số để vừa kiểu long. */
  private static final Pattern ACCOUNT_CODE = Pattern.compile("(?i)(?:GT-)?(\\d{1,18})");

  private final AdminUserRepository repository;
  private final UserAdminApi users;
  private final AuthSessionApi auth;
  private final AccountLockService locks;
  private final AdminAuditLogger audit;
  private final Clock clock;

  /** Luồng chính 1: tên đăng nhập, tên hiển thị (một phần), email (chuẩn hóa) hoặc mã tài khoản. */
  @Transactional(readOnly = true)
  public PageResponse<AdminUserRow> search(String q, int page, int size) {
    String keyword = q == null ? "" : q.strip();
    // Màn hình ghi tên đăng nhập dạng @ten
    if (keyword.startsWith("@")) {
      keyword = keyword.substring(1);
    }
    if (keyword.isEmpty()) {
      return new PageResponse<>(List.of(), 1, size, 0, 0);
    }
    String text = keyword;
    Matcher code = ACCOUNT_CODE.matcher(text);
    Long accountId = code.matches() ? Long.valueOf(code.group(1)) : null;
    // AT-01
    String email = text.contains("@") ? auth.normalizeEmail(text) : null;
    Instant now = Instant.now(clock);
    return AdminUserHistoryService.toPage(
        page, size, (p, n) -> repository.search(text, accountId, email, now, p, n));
  }

  @Transactional(readOnly = true)
  public AdminUserDetail detail(long userId, Actor actor) {
    UserRecord u =
        users.find(userId).orElseThrow(() -> new NotFoundException("Người dùng không còn."));
    List<String> methods = new ArrayList<>();
    if (u.hasPassword()) {
      methods.add("PASSWORD");
    }
    if (u.google()) {
      methods.add("GOOGLE");
    }
    if (u.apple()) {
      methods.add("APPLE");
    }
    LastLock lock =
        u.status() == AccountStatus.LOCKED ? repository.lastLock(userId).orElse(null) : null;
    LocalDate birthDate = u.birthDate();
    return new AdminUserDetail(
        u.id(),
        AdminUserRepository.code(u.id()),
        u.username(),
        u.displayName(),
        u.email(),
        u.avatarUrl(),
        methods,
        u.mainCityId() == null ? null : repository.cityName(u.mainCityId()).orElse(null),
        birthDate == null ? null : birthDate.getYear(),
        // BR-03
        isAdmin(actor) ? birthDate : null,
        u.gender(),
        u.joinedAt(),
        u.status().name(),
        u.purgeAfter(),
        lock == null ? null : lock.reason(),
        lock == null ? null : lock.at());
  }

  @Transactional
  public AdminUserDetail lock(long userId, String reason, Actor actor) {
    locks.lock(userId, reason, null, actor);
    return detail(userId, actor);
  }

  @Transactional
  public AdminUserDetail unlock(long userId, String reason, Actor actor) {
    locks.unlock(userId, reason, actor);
    return detail(userId, actor);
  }

  /** AC-03, A2: chỉ Quản trị, theo một báo cáo APP-43 của chính người đó. */
  @Transactional
  public AdminUserDetail changeBirthDate(
      long userId, LocalDate birthDate, long reportId, Actor actor) {
    if (!isAdmin(actor)) {
      throw new ApiException(ErrorCode.FORBIDDEN);
    }
    if (!repository.hasReport(userId, reportId)) {
      throw new ApiException(ErrorCode.CONFLICT, "Báo cáo này không phải của người dùng.");
    }
    int before = users.changeBirthDate(userId, birthDate);
    // NFR-06: nhật ký không xóa được nên chỉ ghi năm sinh
    audit.logChange(
        actor.id(),
        actor.role(),
        actor.ipAddress(),
        "USER_BIRTH_DATE_UPDATE",
        "APP_USER",
        String.valueOf(userId),
        "Năm sinh " + before,
        "Năm sinh " + birthDate.getYear(),
        "Báo cáo #" + reportId);
    return detail(userId, actor);
  }

  private static boolean isAdmin(Actor actor) {
    return AdminRole.ADMIN.name().equals(actor.role());
  }
}

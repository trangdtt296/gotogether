package vn.gotogether.moderation.service;

import java.util.function.BiFunction;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserCompletionRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserConsentRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserGroupRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserProposalRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserReportRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserStampRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserViolationRow;
import vn.gotogether.moderation.repository.AdminUserRepository;
import vn.gotogether.moderation.repository.AdminUserRepository.Slice;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.web.PageResponse;
import vn.gotogether.users.api.UserAdminApi;

/** Các tab lịch sử của một người dùng (ADM-16 luồng chính 3). */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AdminUserHistoryService {

  private static final int PAGE_SIZE_MAX = 100;

  private final AdminUserRepository repository;
  private final UserAdminApi users;

  public PageResponse<UserGroupRow> groups(long userId, int page, int size) {
    return page(userId, page, size, repository::groups);
  }

  public PageResponse<UserCompletionRow> completions(long userId, int page, int size) {
    return page(userId, page, size, repository::completions);
  }

  public PageResponse<UserStampRow> stamps(long userId, int page, int size) {
    return page(userId, page, size, repository::stamps);
  }

  public PageResponse<UserProposalRow> proposals(long userId, int page, int size) {
    return page(userId, page, size, repository::proposals);
  }

  public PageResponse<UserReportRow> reports(long userId, int page, int size) {
    return page(userId, page, size, repository::reports);
  }

  public PageResponse<UserViolationRow> violations(long userId, int page, int size) {
    return page(userId, page, size, repository::violations);
  }

  public PageResponse<UserConsentRow> consents(long userId, int page, int size) {
    return page(userId, page, size, repository::consents);
  }

  private interface Tab<T> {
    Slice<T> load(long userId, int page, int size);
  }

  /** BR-04: tài khoản đã xóa thì không xem được lịch sử. */
  private <T> PageResponse<T> page(long userId, int page, int size, Tab<T> tab) {
    if (users.find(userId).isEmpty()) {
      throw new NotFoundException("Người dùng không còn.");
    }
    return toPage(page, size, (p, n) -> tab.load(userId, p, n));
  }

  /** Chặn số trang, cỡ trang sai rồi đóng gói kết quả. */
  static <T> PageResponse<T> toPage(
      int page, int size, BiFunction<Integer, Integer, Slice<T>> load) {
    int pageNo = Math.max(page, 1);
    int pageSize = Math.clamp(size, 1, PAGE_SIZE_MAX);
    Slice<T> slice = load.apply(pageNo, pageSize);
    int pages = (int) ((slice.total() + pageSize - 1) / pageSize);
    return new PageResponse<>(slice.items(), pageNo, pageSize, slice.total(), pages);
  }
}

package vn.gotogether.moderation.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.moderation.dto.request.ChangeBirthDateRequest;
import vn.gotogether.moderation.dto.request.LockUserRequest;
import vn.gotogether.moderation.dto.response.AdminUserDetail;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserCompletionRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserConsentRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserGroupRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserProposalRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserReportRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserStampRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserViolationRow;
import vn.gotogether.moderation.dto.response.AdminUserRow;
import vn.gotogether.moderation.service.AdminUserHistoryService;
import vn.gotogether.moderation.service.AdminUserService;
import vn.gotogether.moderation.service.ModerationReviewService.Actor;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.shared.web.PageResponse;

/** ADM-16 Người dùng. */
@Tag(name = "Admin – Người dùng")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-16")
public class AdminUserController {

  private static final String BASE = ApiPaths.ADMIN + "/users";
  private static final String USER = BASE + "/{userId}";

  private final AdminUserService service;
  private final AdminUserHistoryService history;

  @Operation(
      summary = "Danh sách người dùng, tìm theo tên, email, mã tài khoản (ADM-16 AT-01, AT-05)")
  @GetMapping(BASE)
  public PageResponse<AdminUserRow> search(
      @RequestParam(defaultValue = "") String q,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return service.search(q, page, size);
  }

  @Operation(summary = "Hồ sơ người dùng (ADM-16 luồng chính 2)")
  @GetMapping(USER)
  public AdminUserDetail detail(@PathVariable long userId, HttpServletRequest request) {
    return service.detail(userId, actor(request));
  }

  @Operation(summary = "Khóa tài khoản, đăng xuất mọi thiết bị (ADM-16 AC-01)")
  @PostMapping(USER + "/lock")
  public AdminUserDetail lock(
      @PathVariable long userId, @RequestBody LockUserRequest body, HttpServletRequest request) {
    return service.lock(userId, body.reason(), actor(request));
  }

  @Operation(summary = "Mở khóa tài khoản (ADM-16 AC-02)")
  @PostMapping(USER + "/unlock")
  public AdminUserDetail unlock(
      @PathVariable long userId, @RequestBody LockUserRequest body, HttpServletRequest request) {
    return service.unlock(userId, body.reason(), actor(request));
  }

  @Operation(summary = "Sửa ngày sinh theo báo cáo đã xác minh, chỉ Quản trị (ADM-16 AC-03)")
  @PutMapping(USER + "/birth-date")
  public AdminUserDetail changeBirthDate(
      @PathVariable long userId,
      @Valid @RequestBody ChangeBirthDateRequest body,
      HttpServletRequest request) {
    return service.changeBirthDate(userId, body.birthDate(), body.reportId(), actor(request));
  }

  @Operation(summary = "Tab Nhóm của người dùng (ADM-16 luồng chính 3)")
  @GetMapping(USER + "/groups")
  public PageResponse<UserGroupRow> groups(
      @PathVariable long userId,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return history.groups(userId, page, size);
  }

  @Operation(summary = "Tab Lịch sử nhiệm vụ của người dùng (ADM-16 luồng chính 3)")
  @GetMapping(USER + "/completions")
  public PageResponse<UserCompletionRow> completions(
      @PathVariable long userId,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return history.completions(userId, page, size);
  }

  @Operation(summary = "Tab Tem của người dùng (ADM-16 luồng chính 3)")
  @GetMapping(USER + "/stamps")
  public PageResponse<UserStampRow> stamps(
      @PathVariable long userId,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return history.stamps(userId, page, size);
  }

  @Operation(summary = "Tab Đề xuất của người dùng (ADM-16 luồng chính 3)")
  @GetMapping(USER + "/proposals")
  public PageResponse<UserProposalRow> proposals(
      @PathVariable long userId,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return history.proposals(userId, page, size);
  }

  @Operation(summary = "Tab Báo cáo đã gửi của người dùng (ADM-16 luồng chính 3)")
  @GetMapping(USER + "/reports")
  public PageResponse<UserReportRow> reports(
      @PathVariable long userId,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return history.reports(userId, page, size);
  }

  @Operation(summary = "Tab Vi phạm của người dùng (ADM-16 luồng chính 3)")
  @GetMapping(USER + "/violations")
  public PageResponse<UserViolationRow> violations(
      @PathVariable long userId,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return history.violations(userId, page, size);
  }

  @Operation(summary = "Tab Đồng ý điều khoản của người dùng (ADM-16 luồng chính 3)")
  @GetMapping(USER + "/consents")
  public PageResponse<UserConsentRow> consents(
      @PathVariable long userId,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return history.consents(userId, page, size);
  }

  static Actor actor(HttpServletRequest request) {
    return new Actor(
        CurrentPrincipal.accountId(),
        CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
        request.getRemoteAddr());
  }
}

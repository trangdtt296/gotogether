package vn.gotogether.moderation.dto.response;

import java.time.Instant;

/** Dòng của các tab lịch sử (ADM-16 luồng chính 3). */
public final class AdminUserHistory {

  private AdminUserHistory() {}

  public record UserGroupRow(
      long groupId,
      String groupName,
      String cityName,
      String role,
      Instant joinedAt,
      Instant leftAt) {}

  public record UserCompletionRow(
      long completionId,
      String missionCode,
      String missionTitle,
      String groupName,
      int points,
      Instant completedAt,
      String status) {}

  public record UserStampRow(
      long stampId,
      String missionTitle,
      String cityName,
      String seasonName,
      String groupName,
      Instant awardedAt,
      String status) {}

  public record UserProposalRow(
      long proposalId, String title, String cityName, Instant submittedAt, String status) {}

  public record UserReportRow(
      long reportId,
      String queue,
      String category,
      String description,
      Instant sentAt,
      String status) {}

  /** Ẩn ảnh, hủy lượt do người này gửi ảnh; khóa, mở khóa tài khoản. */
  public record UserViolationRow(
      long actionId,
      String action,
      String missionTitle,
      String note,
      String adminName,
      Instant occurredAt) {}

  public record UserConsentRow(
      long consentId, String documentType, String versionNo, String source, Instant consentedAt) {}
}

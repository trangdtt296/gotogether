package vn.gotogether.settings.api;

import java.time.Instant;
import java.util.List;

/** Quản lý phiên bản và bản nháp Điều khoản / Chính sách cho Web admin (ADM-26). */
public interface LegalDocumentAdminApi {

  /** Mọi phiên bản của một văn bản, mới nhất trước, kèm trạng thái tại thời điểm gọi. */
  List<VersionView> versions(LegalDocumentType type);

  /** Bản nháp của một văn bản, sửa gần nhất trước. */
  List<DraftView> drafts(LegalDocumentType type);

  /**
   * Lưu bản nháp: {@code draftId} null thì tạo mới, có thì cập nhật. Chưa kiểm tra V-01, V-02 (lưu
   * dở được); chỉ chặn tóm tắt quá 300 ký tự (MSG-A26-02). Nội dung HTML được lọc trước khi lưu.
   */
  DraftView saveDraft(Long draftId, DraftInput draft);

  /** Xóa hẳn bản nháp. */
  void deleteDraft(LegalDocumentType type, long draftId);

  /**
   * Đăng phiên bản mới (AC-01): kiểm tra V-01, V-02, cấp số phiên bản, ghi nhật ký quản trị
   * (BR-04). Đăng từ bản nháp ({@code draftId} khác null) thì xóa bản nháp đó.
   */
  VersionView publish(NewVersion version, Actor actor);

  /**
   * Hủy lịch một phiên bản: chỉ phiên bản mới nhất của văn bản và chưa tới giờ hiệu lực
   * (MSG-A26-07). Chưa ai đồng ý nên xóa phiên bản, số phiên bản được dùng lại; nội dung chuyển
   * thành bản nháp để sửa và đăng lại. Ghi nhật ký quản trị (BR-04).
   */
  CancelResult cancel(LegalDocumentType type, long versionId, Actor actor);

  /**
   * Số phiên bản kế tiếp: bắt đồng ý lại thì tăng số chính (vd 2.1 → 3.0), không thì tăng số phụ
   * (vd 2.1 → 2.2, A1). Văn bản chưa có phiên bản nào thì là 1.0.
   *
   * @return {số chính, số phụ}
   */
  static int[] nextVersion(Integer latestNo, Integer latestMinor, boolean requireReconsent) {
    if (latestNo == null) {
      return new int[] {1, 0};
    }
    return requireReconsent
        ? new int[] {latestNo + 1, 0}
        : new int[] {latestNo, (latestMinor == null ? 0 : latestMinor) + 1};
  }

  /** Trạng thái phiên bản (wireframe ADM-26). */
  enum VersionStatus {
    /** Chưa tới giờ hiệu lực. */
    SCHEDULED,
    /** Đang hiệu lực: đúng 1 phiên bản mỗi văn bản (BR-01). */
    ACTIVE,
    /** Đã có phiên bản mới hơn tới giờ hiệu lực. */
    EXPIRED
  }

  record VersionView(
      long id,
      LegalDocumentType type,
      int versionNo,
      int versionMinor,
      String versionLabel,
      Instant effectiveAt,
      boolean requireReconsent,
      String changeSummary,
      String content,
      LegalContentFormat contentFormat,
      VersionStatus status,
      Instant publishedAt) {}

  /**
   * Bản nháp phiên bản mới.
   *
   * @param content HTML đã lọc
   * @param effectiveAt thời điểm hiệu lực dự kiến, null khi chưa đặt
   */
  record DraftView(
      long id,
      LegalDocumentType type,
      String content,
      String changeSummary,
      Instant effectiveAt,
      boolean requireReconsent,
      Instant updatedAt) {}

  /**
   * Nội dung bản nháp cần lưu.
   *
   * @param content HTML từ trình soạn thảo, máy chủ lọc lại
   */
  record DraftInput(
      LegalDocumentType type,
      String content,
      String changeSummary,
      Instant effectiveAt,
      boolean requireReconsent) {}

  /**
   * @param content HTML từ trình soạn thảo, máy chủ lọc lại
   * @param changeSummary tóm tắt thay đổi, hiện trong bảng đồng ý MSG-03-13
   * @param requireReconsent bắt người dùng đồng ý lại (BR-02)
   * @param draftId bản nháp được đăng, null khi đăng thẳng không qua bản nháp
   */
  record NewVersion(
      LegalDocumentType type,
      String content,
      String changeSummary,
      Instant effectiveAt,
      boolean requireReconsent,
      Long draftId) {}

  /**
   * @param versionLabel số phiên bản đã hủy, vd {@code 2.0}
   * @param draftId bản nháp giữ nội dung phiên bản đã hủy
   */
  record CancelResult(String versionLabel, long draftId) {}

  /** Admin thực hiện, để ghi nhật ký quản trị (ADM-25). */
  record Actor(long accountId, String role, String ipAddress) {}
}

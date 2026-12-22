package vn.gotogether.settings.api;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.Set;

/** Phiên bản điều khoản đang có hiệu lực (ADM-26), dùng khi người dùng đồng ý (QĐ-45). */
public interface LegalDocumentApi {

  /**
   * Phiên bản mới nhất đã có hiệu lực của từng loại văn bản, theo thứ tự {@link LegalDocumentType}.
   *
   * @throws IllegalStateException nếu một loại văn bản chưa có phiên bản nào (ADM-26 chưa đăng)
   */
  List<LegalDocumentRef> currentVersions();

  /**
   * Nội dung phiên bản đang hiệu lực của một loại văn bản, cho trang công khai (ADM-26) mà app mở
   * (A5, AC-05 của APP-49; AC-08 của APP-03; QĐ-73 đã đổi).
   */
  Optional<LegalDocumentContent> currentContent(LegalDocumentType type);

  /**
   * Văn bản có phiên bản bắt đồng ý lại (ADM-26): người dùng phải đã đồng ý một trong {@code
   * acceptedIds}. Loại chưa từng bắt đồng ý lại thì không có trong danh sách.
   */
  List<ReconsentRequirement> reconsentRequirements();

  /**
   * @param current phiên bản đang hiệu lực, dùng để đồng ý
   * @param acceptedIds phiên bản từ lần bắt đồng ý lại gần nhất trở đi
   */
  record ReconsentRequirement(LegalDocumentRef current, Set<Long> acceptedIds) {}

  /**
   * Nội dung một phiên bản văn bản.
   *
   * @param versionLabel số phiên bản hiển thị, vd {@code 3.1} (ADM-26 A1)
   */
  record LegalDocumentContent(
      long id,
      LegalDocumentType type,
      int versionNo,
      String versionLabel,
      Instant effectiveAt,
      String content,
      LegalContentFormat contentFormat) {}

  /** Một phiên bản văn bản. */
  record LegalDocumentRef(
      long id, LegalDocumentType type, int versionNo, Instant effectiveAt, String changeSummary) {}
}

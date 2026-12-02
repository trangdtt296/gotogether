package vn.gotogether.settings.api;

import java.time.Instant;
import java.util.List;

/** Phiên bản điều khoản đang có hiệu lực (ADM-26), dùng khi người dùng đồng ý (QĐ-45). */
public interface LegalDocumentApi {

  /**
   * Phiên bản mới nhất đã có hiệu lực của từng loại văn bản, theo thứ tự {@link LegalDocumentType}.
   *
   * @throws IllegalStateException nếu một loại văn bản chưa có phiên bản nào (ADM-26 chưa đăng)
   */
  List<LegalDocumentRef> currentVersions();

  /** Một phiên bản văn bản. */
  record LegalDocumentRef(
      long id, LegalDocumentType type, int versionNo, Instant effectiveAt, String changeSummary) {}
}

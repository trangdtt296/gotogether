package vn.gotogether.missions.api;

/** Tạo nhiệm vụ Nháp từ đề xuất được duyệt (ADM-07 A1, BR-03). */
public interface MissionDraftApi {

  /**
   * @return mã số nhiệm vụ Nháp, nguồn "Đề xuất"
   */
  long createFromProposal(ProposalDraft draft, String actorId);

  /**
   * @param latitude, longitude, address {@code null} khi tự do trong thành phố
   * @param difficulty gợi ý của người gửi; {@code null} thì Dễ, admin đổi ở ADM-04
   */
  record ProposalDraft(
      long proposalId,
      long cityId,
      String title,
      String description,
      boolean free,
      Double latitude,
      Double longitude,
      String address,
      String difficulty,
      boolean showProposerName) {}
}

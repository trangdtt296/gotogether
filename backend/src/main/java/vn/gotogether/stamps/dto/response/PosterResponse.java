package vn.gotogether.stamps.dto.response;

import java.util.List;

/**
 * APP-25 Poster cuối mùa của riêng người dùng (BR-06).
 *
 * @param seasonId {@code null} khi thành phố chưa có mùa nào cho người dùng
 * @param finalized mùa đã chốt: poster ghi "Tổng kết mùa x", số liệu cố định (BR-02)
 * @param unlocked đủ số tem tối thiểu để mở poster (BR-01, V-01)
 * @param group nhóm đạt điểm cao nhất mà người dùng đã tham gia trong mùa (BR-04); {@code null} khi
 *     chưa có nhóm nào xếp hạng
 * @param aspect {@code 9x16} hoặc {@code 1x1}
 * @param autoStampIds ảnh app tự chọn theo thứ tự trên poster, tối đa 4 (BR-03)
 * @param selectedStampIds ảnh người dùng tự chọn; {@code null} là dùng ảnh app tự chọn
 * @param templateId mẫu đang dùng; mẫu đã chọn bị tắt thì về mẫu đầu tiên đang bật
 */
public record PosterResponse(
    long cityId,
    String cityName,
    Long seasonId,
    String seasonName,
    boolean finalized,
    String displayName,
    int stampCount,
    int rareStampCount,
    int minStamps,
    boolean unlocked,
    PosterGroup group,
    String aspect,
    List<Long> autoStampIds,
    List<Long> selectedStampIds,
    List<PosterPhoto> photos,
    List<PosterTemplate> templates,
    Long templateId) {

  public record PosterGroup(String name, int rank) {}

  /** Ảnh kép gắn với một tem của người dùng (BR-07); lấy ảnh qua {@code /app/poster/photos/id}. */
  public record PosterPhoto(long stampId, long missionId, String difficulty, int weekNo) {}

  /**
   * Mẫu poster đang bật (ADM-20). Hai địa chỉ ảnh nền cùng trống là mẫu có sẵn, app vẽ theo bộ giao
   * diện.
   *
   * @param textTone {@code DARK} chữ tối cho nền sáng, {@code LIGHT} chữ sáng cho nền tối
   */
  public record PosterTemplate(
      long id,
      String name,
      String textTone,
      String backgroundPortraitUrl,
      String backgroundSquareUrl) {}
}

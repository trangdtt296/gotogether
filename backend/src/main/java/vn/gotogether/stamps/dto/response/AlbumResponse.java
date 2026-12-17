package vn.gotogether.stamps.dto.response;

import java.time.Instant;
import java.util.List;

/**
 * Album ảnh kép của nhóm trong một mùa (APP-24).
 *
 * @param seasonId {@code null} khi thành phố của nhóm chưa có mùa nào để hiện
 * @param seasons mùa nhóm đã có ảnh, cộng mùa đang diễn ra; mới nhất đứng đầu (A1)
 * @param photoCount số ảnh đang hiện trong mùa, không tính ảnh bị ẩn (BR-01)
 * @param weeks mới nhất đứng đầu (luồng chính bước 1)
 */
public record AlbumResponse(
    long groupId,
    String groupName,
    Long seasonId,
    List<AlbumOption> seasons,
    int photoCount,
    List<AlbumWeek> weeks) {

  public record AlbumOption(long id, String name) {}

  /** BR-02: trong tuần, ảnh theo thời gian hoàn thành. */
  public record AlbumWeek(int weekNo, List<AlbumPhoto> photos) {}

  /**
   * @param difficulty EASY, MEDIUM, HARD
   * @param hasStamp người xem có tem của nhiệm vụ này nên mở được APP-23 (AC-01)
   */
  public record AlbumPhoto(
      long completionId,
      long missionId,
      String difficulty,
      Instant completedAt,
      boolean hasStamp) {}
}

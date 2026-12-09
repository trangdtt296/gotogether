package vn.gotogether.missions.dto.response;

/**
 * Một dòng của Kho nhiệm vụ (ADM-03 luồng chính bước 1).
 *
 * @param status DRAFT, READY, SCHEDULED (còn tuần chưa phát hành), PUBLISHED, ARCHIVED
 * @param address tên địa điểm (ADM-04 ô 10); null với nhiệm vụ Tự do hoặc chưa nhập
 * @param proposerName chỉ có khi người đề xuất bật "Hiện tên tôi" (BR-04)
 * @param releaseCount số tuần đã phát hành
 * @param points điểm theo độ khó (tham số ADM-22)
 */
public record AdminMissionResponse(
    long id,
    String code,
    String title,
    long cityId,
    String cityName,
    String address,
    String type,
    String difficulty,
    String source,
    String proposerName,
    String status,
    long releaseCount,
    int points) {

  public AdminMissionResponse withPoints(int value) {
    return new AdminMissionResponse(
        id,
        code,
        title,
        cityId,
        cityName,
        address,
        type,
        difficulty,
        source,
        proposerName,
        status,
        releaseCount,
        value);
  }
}

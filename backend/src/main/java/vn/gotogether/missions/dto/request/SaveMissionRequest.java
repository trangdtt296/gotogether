package vn.gotogether.missions.dto.request;

/**
 * ADM-04 AC-01, AC-02: nội dung nhiệm vụ. Kiểm tra nghiệp vụ làm ở service để trả đúng mã MSG
 * (V-01..V-04), nên các trường không gắn ràng buộc ở đây.
 *
 * @param type SINGLE_POINT hoặc CITY_FREE (không có SECRET, BR-06)
 * @param imageKey khóa ảnh do {@code POST /admin/missions/images} cấp; null = không có ảnh
 * @param status DRAFT (AC-01) hoặc READY (AC-02); nhiệm vụ đã lên lịch / phát hành giữ trạng thái
 *     cũ, bỏ qua trường này
 */
public record SaveMissionRequest(
    String title,
    String description,
    Long cityId,
    String type,
    Double latitude,
    Double longitude,
    Integer radiusM,
    String address,
    String difficulty,
    Boolean hasUnverifiableRule,
    String imageKey,
    String status) {}

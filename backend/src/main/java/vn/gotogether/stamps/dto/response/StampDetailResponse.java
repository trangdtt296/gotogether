package vn.gotogether.stamps.dto.response;

import java.time.Instant;
import vn.gotogether.missions.api.StampIcon;

/**
 * Chi tiết một con tem (APP-23). Không có tên hay avatar thành viên (BR-04).
 *
 * @param difficulty EASY, MEDIUM, HARD
 * @param groupName tên nhóm lúc hoàn thành
 * @param leftGroup người xem không còn trong nhóm đó (A4, MSG-23-04)
 * @param photoHidden ảnh bị ẩn do vi phạm (E2)
 * @param prevMissionId tem đạt trước đó trong hộ chiếu cùng thành phố; không có thì null
 * @param nextMissionId tem đạt sau đó
 * @param icon hình của nhiệm vụ (ADM-04 BR-09); {@code null} thì dùng hình theo độ khó
 */
public record StampDetailResponse(
    long missionId,
    String difficulty,
    int points,
    int weekNo,
    String missionTitle,
    String place,
    String cityName,
    Instant completedAt,
    String groupName,
    boolean leftGroup,
    boolean photoHidden,
    Long prevMissionId,
    Long nextMissionId,
    StampIcon icon) {}

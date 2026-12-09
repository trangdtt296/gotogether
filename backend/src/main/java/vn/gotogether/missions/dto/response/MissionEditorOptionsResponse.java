package vn.gotogether.missions.dto.response;

/**
 * Giá trị mặc định và giới hạn cho form ADM-04.
 *
 * @param pointsEasy điểm theo độ khó (ADM-22), hiện cạnh nhãn Dễ / Vừa / Khó
 * @param defaultRadiusM bán kính mặc định {ban_kinh} (ADM-22, BR-01)
 */
public record MissionEditorOptionsResponse(
    int defaultRadiusM,
    int minRadiusM,
    int maxRadiusM,
    int maxImageBytes,
    int pointsEasy,
    int pointsMedium,
    int pointsHard) {}

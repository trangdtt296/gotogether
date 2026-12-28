package vn.gotogether.missions.dto.response;

import java.util.List;
import vn.gotogether.missions.api.StampIconApi.StampIconOption;

/**
 * Giá trị mặc định và giới hạn cho form ADM-04.
 *
 * @param pointsEasy điểm theo độ khó (ADM-22), hiện cạnh nhãn Dễ / Vừa / Khó
 * @param defaultRadiusM bán kính mặc định {ban_kinh} (ADM-22, BR-01)
 * @param stampIcons các hình tem đang bật để chọn (BR-09, ADM-20)
 */
public record MissionEditorOptionsResponse(
    int defaultRadiusM,
    int minRadiusM,
    int maxRadiusM,
    int pointsEasy,
    int pointsMedium,
    int pointsHard,
    List<StampIconOption> stampIcons) {}

package vn.gotogether.groups.dto.response;

import java.util.List;

/**
 * Dữ liệu của màn Tạo nhóm (APP-12).
 *
 * @param minMembers số thành viên tối thiểu để làm nhiệm vụ (ADM-22)
 * @param maxMembers số thành viên tối đa (ADM-22)
 * @param freeCities thành phố người dùng chưa có nhóm, theo thứ tự hiển thị (BR-07)
 * @param occupiedCities thành phố đã có nhóm (A2)
 */
public record CreateGroupOptionsResponse(
    int minMembers, int maxMembers, List<FreeCity> freeCities, List<OccupiedCity> occupiedCities) {

  public record FreeCity(long id, String name) {}

  /**
   * @param groupId nhóm đang tham gia ở thành phố này
   */
  public record OccupiedCity(long id, String name, long groupId, String groupName) {}
}

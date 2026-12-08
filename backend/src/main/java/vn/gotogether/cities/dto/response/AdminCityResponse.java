package vn.gotogether.cities.dto.response;

/**
 * Một dòng bảng thành phố ADM-18.
 *
 * @param deletable xóa được không (BR-02: chưa có nhóm, nhiệm vụ, người chơi)
 */
public record AdminCityResponse(
    long id,
    String code,
    String name,
    String shortName,
    int sortOrder,
    String provinceCode,
    String provinceName,
    long missionCount,
    long groupCount,
    boolean deletable) {}

package vn.gotogether.cities.dto.response;

import vn.gotogether.cities.domain.CityStatus;

/**
 * Một dòng bảng thành phố ADM-18.
 *
 * @param deletable xóa được không (BR-02: chưa có nhóm, nhiệm vụ, người chơi); false thì chỉ Tạm ẩn
 */
public record AdminCityResponse(
    long id,
    String code,
    String name,
    String shortName,
    int sortOrder,
    CityStatus status,
    String provinceCode,
    String provinceName,
    long missionCount,
    long groupCount,
    boolean deletable) {}

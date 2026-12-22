package vn.gotogether.cities.dto.response;

/**
 * Một tỉnh / thành để gán cho thành phố (ADM-18).
 *
 * @param cityId thành phố đang giữ tỉnh này; null là còn chọn được
 */
public record ProvinceResponse(String code, String name, String shortName, Long cityId) {}

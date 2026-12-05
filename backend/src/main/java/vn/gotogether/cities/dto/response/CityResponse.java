package vn.gotogether.cities.dto.response;

/** Một thành phố đang hoạt động (ADM-18), dùng ở ô chọn thành phố của app. */
public record CityResponse(long id, String code, String name, String shortName) {}

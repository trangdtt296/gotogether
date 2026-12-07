import type { Schema } from "@/lib/api/client";

export type City = Schema<"AdminCityResponse">;
export type CityDetail = Schema<"AdminCityDetailResponse">;
export type Province = Schema<"ProvinceResponse">;
/** Tọa độ GeoJSON MultiPolygon: đa giác → vòng → điểm [kinh độ, vĩ độ]. */
export type MultiPolygonCoordinates = Schema<"MultiPolygonCoordinates">;

export const cityQueryKeys = {
  list: ["admin", "cities"] as const,
  provinces: ["admin", "provinces"] as const,
  detail: (id: number) => ["admin", "cities", id] as const,
};

/** V-02: tên 2–40 ký tự. */
export const CITY_NAME_MIN = 2;
export const CITY_NAME_MAX = 40;
/** Mã thành phố 2–10 chữ in hoa không dấu / số (độ dài cột `city.code`). */
export const CITY_CODE_PATTERN = /^[A-Z0-9]{2,10}$/;
export const CITY_CODE_MAX = 10;
export const CITY_SHORT_NAME_MAX = 20;
export const CITY_SORT_ORDER_MAX = 999;

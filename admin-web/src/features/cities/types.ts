import type { Schema } from "@/lib/api/client";
import type { Tone } from "@/components/ui";

export type City = Schema<"AdminCityResponse">;
export type CityDetail = Schema<"AdminCityDetailResponse">;
export type CityStatus = Schema<"CityStatus">;
export type Province = Schema<"ProvinceResponse">;
/** Tọa độ GeoJSON MultiPolygon: đa giác → vòng → điểm [kinh độ, vĩ độ]. */
export type MultiPolygonCoordinates = Schema<"MultiPolygonCoordinates">;

/** Trạng thái thành phố (ADM-18 BR-02). */
export const CITY_STATUS: Record<CityStatus, { label: string; tone: Tone }> = {
  ACTIVE: { label: "Đang hoạt động", tone: "success" },
  HIDDEN: { label: "Tạm ẩn", tone: "neutral" },
};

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

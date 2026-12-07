import type { MultiPolygonCoordinates } from "./types";

type Position = number[];
type Ring = Position[];
type PolygonCoordinates = Ring[];

/**
 * Đọc tệp GeoJSON tải lên (ADM-18 STT 3) thành tọa độ MultiPolygon: nhận Polygon, MultiPolygon,
 * Feature, FeatureCollection, GeometryCollection; gộp mọi đa giác. Không có đa giác nào thì trả
 * `null` (MSG-A18-12). Đa giác tự cắt / chồng vùng do máy chủ kiểm tra khi lưu (V-01, MSG-A18-02).
 */
export function parseBoundaryGeoJson(text: string): MultiPolygonCoordinates | null {
  let data: unknown;
  try {
    data = JSON.parse(text);
  } catch {
    return null;
  }
  const polygons: PolygonCoordinates[] = [];
  collect(data, polygons, 0);
  return polygons.length > 0 ? polygons : null;
}

function collect(node: unknown, out: PolygonCoordinates[], depth: number): void {
  if (!node || typeof node !== "object" || depth > 8) return;
  const obj = node as Record<string, unknown>;
  switch (obj.type) {
    case "FeatureCollection":
      if (Array.isArray(obj.features)) obj.features.forEach((f) => collect(f, out, depth + 1));
      return;
    case "Feature":
      collect(obj.geometry, out, depth + 1);
      return;
    case "GeometryCollection":
      if (Array.isArray(obj.geometries)) obj.geometries.forEach((g) => collect(g, out, depth + 1));
      return;
    case "Polygon": {
      const polygon = toPolygon(obj.coordinates);
      if (polygon) out.push(polygon);
      return;
    }
    case "MultiPolygon":
      if (Array.isArray(obj.coordinates)) {
        for (const p of obj.coordinates) {
          const polygon = toPolygon(p);
          if (polygon) out.push(polygon);
        }
      }
      return;
    default:
      return;
  }
}

function toPolygon(value: unknown): PolygonCoordinates | null {
  if (!Array.isArray(value) || value.length === 0) return null;
  const rings: Ring[] = [];
  for (const ring of value) {
    if (!Array.isArray(ring) || ring.length < 3) return null;
    const positions: Ring = [];
    for (const p of ring) {
      if (!Array.isArray(p) || typeof p[0] !== "number" || typeof p[1] !== "number") return null;
      // Bỏ độ cao (tọa độ thứ 3) nếu có
      positions.push([p[0], p[1]]);
    }
    rings.push(positions);
  }
  return rings;
}

/** Hình học GeoJSON (Polygon / MultiPolygon) của Leaflet `toGeoJSON()` → danh sách đa giác. */
export function geometryToPolygons(geometry: {
  type: string;
  coordinates: unknown;
}): PolygonCoordinates[] {
  const out: PolygonCoordinates[] = [];
  collect(geometry, out, 0);
  return out;
}

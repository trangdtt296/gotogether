"use client";

import "leaflet/dist/leaflet.css";
import "@geoman-io/leaflet-geoman-free/dist/leaflet-geoman.css";
import L from "leaflet";
import "@geoman-io/leaflet-geoman-free";
import { useEffect, useRef } from "react";
import { env } from "@/lib/env";
import { geometryToPolygons } from "@/features/cities/geojson";
import type { MultiPolygonCoordinates } from "@/features/cities/types";
import styles from "./cities.module.css";

/** Khung nhìn khi thành phố chưa có vùng: toàn Việt Nam. */
const VIETNAM_CENTER: L.LatLngExpression = [16.0, 106.5];
const VIETNAM_ZOOM = 5;

export interface CityBoundaryMapProps {
  /** Vùng hiển thị khi mở bản đồ (đổi vùng từ ngoài thì đổi `key` để dựng lại). */
  initial: MultiPolygonCoordinates | null;
  /** Vai trò chỉ xem (ADM-18:VIEW): không kéo đỉnh, không vẽ. */
  editable: boolean;
  /** Tăng số này để xóa vùng hiện tại và bắt đầu vẽ đa giác mới ("Vẽ lại đa giác"). */
  redrawSignal: number;
  /** Vùng sau mỗi lần vẽ / kéo đỉnh; `null` khi đang vẽ dở (chưa có đa giác nào). */
  onChange: (boundary: MultiPolygonCoordinates | null) => void;
  /** Nhãn cho trình đọc màn hình. */
  label: string;
}

/** Màu vùng lấy từ token (không ghi mã màu): viền nét đứt + nền nhạt như wireframe ADM-18. */
function boundaryStyle(): L.PathOptions {
  const css = getComputedStyle(document.documentElement);
  const color = css.getPropertyValue("--action").trim();
  return { color, weight: 2.5, dashArray: "6 4", fillColor: color, fillOpacity: 0.12 };
}

/**
 * Bản đồ vẽ / sửa vùng địa lý thành phố (ADM-18 STT 2): Leaflet + Geoman, nền bản đồ từ
 * `NEXT_PUBLIC_MAP_TILE_URL`. Kéo đỉnh để sửa, bấm cạnh để thêm đỉnh, chuột phải vào đỉnh để xóa.
 * Geoman chặn đa giác tự cắt khi vẽ / sửa; vùng tải từ tệp do máy chủ kiểm tra (V-01).
 */
export function CityBoundaryMap({
  initial,
  editable,
  redrawSignal,
  onChange,
  label,
}: CityBoundaryMapProps) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<L.Map | null>(null);
  const groupRef = useRef<L.FeatureGroup | null>(null);
  const onChangeRef = useRef(onChange);
  useEffect(() => {
    onChangeRef.current = onChange;
  }, [onChange]);

  // Dựng bản đồ một lần cho mỗi lần mount (component cha đổi `key` khi đổi thành phố / vùng).
  useEffect(() => {
    const container = containerRef.current;
    if (!container) return;
    const map = L.map(container, { zoomControl: true, attributionControl: true });
    L.tileLayer(env.mapTileUrl, { attribution: env.mapAttribution, maxZoom: 19 }).addTo(map);
    const group = L.featureGroup().addTo(map);
    mapRef.current = map;
    groupRef.current = group;
    const style = boundaryStyle();

    const emit = () => {
      const polygons = group.getLayers().flatMap((layer) =>
        geometryToPolygons(
          (layer as L.Polygon).toGeoJSON().geometry as GeoJSON.Geometry & {
            coordinates: unknown;
          },
        ),
      );
      onChangeRef.current(polygons.length > 0 ? polygons : null);
    };

    const makeEditable = (layer: L.Layer) => {
      if (!editable) return;
      layer.on("pm:edit pm:vertexremoved", emit);
      (layer as L.Polygon).pm.enable({ allowSelfIntersection: false, draggable: false });
    };

    if (initial && initial.length > 0) {
      // Mỗi đa giác con thành 1 lớp riêng để sửa từng phần. Đặt khung nhìn trước khi thêm lớp để
      // Geoman dựng được các đỉnh kéo.
      const parts = initial.map((polygon) =>
        polygon.map((ring) => ring.map(([lng, lat]) => L.latLng(lat!, lng!))),
      );
      map.fitBounds(L.latLngBounds(parts.flat(2)), { padding: [24, 24] });
      for (const part of parts) {
        makeEditable(L.polygon(part, style).addTo(group));
      }
    } else {
      map.setView(VIETNAM_CENTER, VIETNAM_ZOOM);
    }

    if (editable) {
      map.pm.setGlobalOptions({ allowSelfIntersection: false, pathOptions: style });
      map.on("pm:create", (e) => {
        map.removeLayer(e.layer);
        const p = L.polygon((e.layer as L.Polygon).getLatLngs() as L.LatLng[][], style).addTo(
          group,
        );
        makeEditable(p);
        emit();
      });
    }

    // Bản đồ nằm trong lưới co giãn: tính lại kích thước khi khung đổi cỡ
    const resize = new ResizeObserver(() => map.invalidateSize());
    resize.observe(container);

    return () => {
      resize.disconnect();
      map.remove();
      mapRef.current = null;
      groupRef.current = null;
    };
    // `initial`, `editable` chỉ đọc lúc dựng; cha đổi `key` để dựng lại
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // "Vẽ lại đa giác": xóa vùng cũ trên bản đồ, bật chế độ vẽ (bấm từng đỉnh, bấm đỉnh đầu để khép)
  useEffect(() => {
    if (redrawSignal === 0 || !editable) return;
    const map = mapRef.current;
    const group = groupRef.current;
    if (!map || !group) return;
    group.clearLayers();
    onChangeRef.current(null);
    map.pm.enableDraw("Polygon", { allowSelfIntersection: false });
  }, [redrawSignal, editable]);

  return <div ref={containerRef} className={styles.map} role="application" aria-label={label} />;
}

export default CityBoundaryMap;

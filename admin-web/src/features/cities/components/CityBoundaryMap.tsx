"use client";

import "leaflet/dist/leaflet.css";
import L from "leaflet";
import { useEffect, useRef } from "react";
import { env } from "@/lib/env";
import type { MultiPolygonCoordinates } from "@/features/cities/types";
import styles from "./cities.module.css";

/** Khung nhìn khi thành phố chưa gán tỉnh: toàn Việt Nam. */
const VIETNAM_CENTER: L.LatLngExpression = [16.0, 106.5];
const VIETNAM_ZOOM = 5;

/**
 * Bản đồ xem ranh giới tỉnh của thành phố (ADM-18), chỉ đọc: Leaflet, nền bản đồ từ
 * `NEXT_PUBLIC_MAP_TILE_URL`. Component cha đổi `key` khi đổi thành phố / tỉnh.
 */
export function CityBoundaryMap({
  boundary,
  label,
}: {
  boundary: MultiPolygonCoordinates | null;
  label: string;
}) {
  const containerRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const container = containerRef.current;
    if (!container) return;
    const map = L.map(container);
    L.tileLayer(env.mapTileUrl, { attribution: env.mapAttribution, maxZoom: 19 }).addTo(map);

    if (boundary && boundary.length > 0) {
      // Màu lấy từ token (không ghi mã màu): viền nét đứt + nền nhạt như wireframe ADM-18
      const color = getComputedStyle(document.documentElement).getPropertyValue("--action").trim();
      const parts = boundary.map((polygon) =>
        polygon.map((ring) => ring.map(([lng, lat]) => L.latLng(lat!, lng!))),
      );
      // Khung nhìn theo phần đất lớn nhất: đảo xa (Hoàng Sa, Trường Sa, Côn Đảo) vẫn được vẽ
      // nhưng không làm bản đồ thu nhỏ quá mức
      const main = parts.reduce((a, b) => ((b[0]?.length ?? 0) > (a[0]?.length ?? 0) ? b : a));
      map.fitBounds(L.latLngBounds(main.flat()), { padding: [24, 24] });
      L.polygon(parts, {
        color,
        weight: 2,
        dashArray: "6 4",
        fillColor: color,
        fillOpacity: 0.12,
        interactive: false,
      }).addTo(map);
    } else {
      map.setView(VIETNAM_CENTER, VIETNAM_ZOOM);
    }

    // Bản đồ nằm trong lưới co giãn: tính lại kích thước khi khung đổi cỡ
    const resize = new ResizeObserver(() => map.invalidateSize());
    resize.observe(container);
    return () => {
      resize.disconnect();
      map.remove();
    };
  }, [boundary]);

  return <div ref={containerRef} className={styles.map} role="application" aria-label={label} />;
}

export default CityBoundaryMap;

"use client";

import "leaflet/dist/leaflet.css";
import L from "leaflet";
import { useEffect, useRef } from "react";
import { env } from "@/lib/env";
import type { MultiPolygonCoordinates } from "@/features/cities/types";
import styles from "./missions.module.css";

const VIETNAM_CENTER: L.LatLngExpression = [16.0, 106.5];
const VIETNAM_ZOOM = 5;
const POINT_ZOOM = 16;

export interface MapPoint {
  latitude: number;
  longitude: number;
}

/**
 * Bản đồ chọn địa điểm nhiệm vụ (ADM-04 mục 5, V-02): hiện ranh giới tỉnh của thành phố, bấm để đặt
 * điểm, vòng tròn là bán kính check-in. Việc điểm có nằm trong vùng hay không do máy chủ kiểm tra.
 */
export default function MissionLocationMap({
  boundary,
  point,
  radiusM,
  disabled,
  onPick,
  focus,
  label,
}: {
  boundary: MultiPolygonCoordinates | null;
  point: MapPoint | null;
  radiusM: number;
  disabled?: boolean;
  onPick: (point: MapPoint) => void;
  /** Đổi `key` để bản đồ bay tới điểm này (vd khi chọn kết quả tìm kiếm). */
  focus?: { latitude: number; longitude: number; key: number } | null;
  label: string;
}) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<L.Map | null>(null);
  const markerRef = useRef<L.CircleMarker | null>(null);
  const circleRef = useRef<L.Circle | null>(null);
  const pickRef = useRef(onPick);
  const disabledRef = useRef(disabled);
  const initialPoint = useRef(point);
  // Cập nhật sau mỗi lần vẽ để handler của Leaflet luôn gọi bản mới nhất
  useEffect(() => {
    pickRef.current = onPick;
    disabledRef.current = disabled;
  });

  // Dựng bản đồ + ranh giới; dựng lại khi đổi thành phố
  useEffect(() => {
    const container = containerRef.current;
    if (!container) return;
    const map = L.map(container);
    mapRef.current = map;
    L.tileLayer(env.mapTileUrl, { attribution: env.mapAttribution, maxZoom: 19 }).addTo(map);
    const style = getComputedStyle(document.documentElement);
    const action = style.getPropertyValue("--action").trim();

    const start = initialPoint.current;
    if (boundary && boundary.length > 0) {
      const parts = boundary.map((polygon) =>
        polygon.map((ring) => ring.map(([lng, lat]) => L.latLng(lat!, lng!))),
      );
      const main = parts.reduce((a, b) => ((b[0]?.length ?? 0) > (a[0]?.length ?? 0) ? b : a));
      L.polygon(parts, {
        color: action,
        weight: 2,
        dashArray: "6 4",
        fillColor: action,
        fillOpacity: 0.08,
        interactive: false,
      }).addTo(map);
      if (!start) map.fitBounds(L.latLngBounds(main.flat()), { padding: [24, 24] });
    } else if (!start) {
      map.setView(VIETNAM_CENTER, VIETNAM_ZOOM);
    }
    if (start) map.setView([start.latitude, start.longitude], POINT_ZOOM);

    map.on("click", (e: L.LeafletMouseEvent) => {
      if (disabledRef.current) return;
      pickRef.current({ latitude: e.latlng.lat, longitude: e.latlng.lng });
    });
    const resize = new ResizeObserver(() => map.invalidateSize());
    resize.observe(container);
    return () => {
      resize.disconnect();
      markerRef.current = null;
      circleRef.current = null;
      mapRef.current = null;
      map.remove();
    };
  }, [boundary]);

  // Bay tới điểm vừa tìm được (không bay khi chỉ bấm lên bản đồ)
  useEffect(() => {
    if (focus) mapRef.current?.setView([focus.latitude, focus.longitude], POINT_ZOOM + 1);
  }, [focus]);

  // Điểm và vòng bán kính
  useEffect(() => {
    const map = mapRef.current;
    if (!map) return;
    markerRef.current?.remove();
    circleRef.current?.remove();
    markerRef.current = null;
    circleRef.current = null;
    if (!point) return;
    const style = getComputedStyle(document.documentElement);
    const ink = style.getPropertyValue("--action").trim();
    const surface = style.getPropertyValue("--surface-card").trim();
    const center = L.latLng(point.latitude, point.longitude);
    circleRef.current = L.circle(center, {
      radius: radiusM,
      color: ink,
      weight: 2,
      fillColor: ink,
      fillOpacity: 0.18,
      interactive: false,
    }).addTo(map);
    markerRef.current = L.circleMarker(center, {
      radius: 7,
      color: surface,
      weight: 2,
      fillColor: ink,
      fillOpacity: 1,
      interactive: false,
    }).addTo(map);
  }, [point, radiusM, boundary]);

  return (
    <div
      ref={containerRef}
      className={styles.map}
      data-disabled={disabled || undefined}
      role="application"
      aria-label={label}
    />
  );
}

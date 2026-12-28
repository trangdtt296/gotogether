import { useId } from "react";

export type StampDifficulty = "EASY" | "MEDIUM" | "HARD";
export interface StampIconRef {
  key: string;
  imageUrl?: string | null;
}

/** Hình khi nhiệm vụ không chọn hình tem: Dễ ghim, Vừa máy ảnh, Khó ngôi sao (như app). */
const MOTIF: Record<StampDifficulty, string> = {
  EASY: "M12 23C8 17.5 4 14 4 9a8 8 0 0 1 16 0c0 5-4 8.5-8 14zM12 5.8a3.2 3.2 0 1 0 0 6.4a3.2 3.2 0 1 0 0-6.4z",
  MEDIUM:
    "M1 7h5.5l2-3.5h7l2 3.5H23v14H1zM12 8.7a4.8 4.8 0 1 0 0 9.6a4.8 4.8 0 1 0 0-9.6zM12 11.1a2.4 2.4 0 1 0 0 4.8a2.4 2.4 0 1 0 0-4.8z",
  HARD: "M12 .5l3.1 7.8 8.3.5-6.4 5.3 2.1 8.1L12 17.7l-7.1 4.5 2.1-8.1L.6 8.8l8.3-.5z",
};

/**
 * Hình ở giữa con tem, tô theo `currentColor` của phần tử cha như app tô theo độ khó (ADM-20 BR-06).
 * Dùng bộ lọc SVG thay cho `mask-image` để ảnh ở kho khác tên miền vẫn hiện được.
 */
export function StampPicture({
  icon,
  difficulty = "EASY",
  size,
  x,
  y,
}: {
  icon: StampIconRef | null;
  difficulty?: StampDifficulty;
  size: number;
  x?: number;
  y?: number;
}) {
  const filter = `ink${useId().replace(/\W/g, "")}`;
  const box = { width: size, height: size, x, y, "aria-hidden": true, focusable: false } as const;
  if (!icon) {
    return (
      <svg {...box} viewBox="0 0 24 24">
        <path d={MOTIF[difficulty]} fill="currentColor" fillRule="evenodd" />
      </svg>
    );
  }
  return (
    <svg {...box} viewBox="0 0 64 64">
      <filter id={filter} x="0" y="0" width="1" height="1" colorInterpolationFilters="sRGB">
        <feFlood floodColor="currentColor" />
        <feComposite in2="SourceAlpha" operator="in" />
      </filter>
      <image
        href={icon.imageUrl ?? `/stamps/${icon.key}.svg`}
        width="64"
        height="64"
        filter={`url(#${filter})`}
      />
    </svg>
  );
}

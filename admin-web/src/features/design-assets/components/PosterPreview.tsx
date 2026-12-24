/* eslint-disable @next/next/no-img-element -- ảnh nền admin vừa chọn hoặc từ kho ảnh, xem trước */
import { Icon } from "@/components/ui";
import type { Frame } from "@/features/design-assets/poster-file";
import type { TextTone } from "@/features/design-assets/types";
import styles from "./assets.module.css";

const PHOTOS: Record<Frame, number> = { portrait: 4, square: 3 };

/**
 * Poster với dữ liệu mẫu, bố cục như `PosterCanvas` của app. Có ảnh nền thì màu chữ lấy từ bộ sáng
 * (chữ tối) hoặc bộ tối (chữ sáng), giống app.
 */
export function PosterPreview({
  frame,
  textTone,
  backgroundUrl,
  label,
}: {
  frame: Frame;
  textTone: TextTone;
  backgroundUrl?: string | null;
  label: string;
}) {
  const light = textTone === "LIGHT";
  return (
    <div
      className={styles.poster}
      data-frame={frame}
      data-design-preview={light ? "night" : "sunset"}
      role="img"
      aria-label={label}
    >
      {backgroundUrl && <img className={styles.background} src={backgroundUrl} alt="" />}
      <div className={styles.posterBody} aria-hidden>
        <div className={styles.posterHead}>
          <img
            src={light ? "/brand/gotogether-mark-dark.svg" : "/brand/gotogether-mark.svg"}
            alt=""
          />
          <span className={styles.season}>Tổng kết mùa 1</span>
        </div>
        <span className={styles.city}>Đà Nẵng</span>
        <div className={styles.photos}>
          {Array.from({ length: PHOTOS[frame] }, (_, i) => (
            <span key={i} className={styles.photo}>
              <Icon name="image" size={16} />
            </span>
          ))}
        </div>
        <div>
          <span className={styles.stat}>
            <strong>12</strong> tem
          </span>
          <span className={styles.line}>Nhóm Đi Là Chụp · Hạng 5</span>
          <span className={styles.owner}>của Minh Anh</span>
        </div>
      </div>
    </div>
  );
}

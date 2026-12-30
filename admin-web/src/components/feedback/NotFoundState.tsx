"use client";

import Link from "next/link";
import { useId, useState } from "react";
import { StampPicture } from "@/components/stamps";
import button from "@/components/ui/Button/Button.module.css";
import { Logo } from "@/components/ui/Logo/Logo";
import styles from "./NotFoundState.module.css";

/** Bấm con tem thì đóng tem kế tiếp, mỗi tem một câu. Hình lấy từ thư viện hình tem (ADM-20). */
const STAMPS = [
  { key: "bicycle", line: "Quay xe thôi!" },
  { key: "coffee", line: "Lỡ lạc rồi, làm ly cà phê đã." },
  { key: "boat", line: "Thuyền cập nhầm bến mất rồi." },
  { key: "mountain", line: "Leo nhầm ngọn núi rồi." },
  { key: "camera", line: "Chụp một tấm kỷ niệm rồi về nhé." },
  { key: "bowl", line: "Lạc đường thì ghé ăn một tô." },
  { key: "lantern", line: "Đèn sáng thế này mà vẫn lạc." },
] as const;

/** Tâm các lỗ răng cưa quanh con tem 100 × 116. */
const HOLES = [
  ...Array.from({ length: 11 }, (_, i) => i * 10).flatMap((x) => [
    [x, 0],
    [x, 116],
  ]),
  ...Array.from({ length: 11 }, (_, i) => 8 + i * 10).flatMap((y) => [
    [0, y],
    [100, y],
  ]),
];

/**
 * Trang 404: số 0 là con tem GoTogether bị đóng dấu "Lạc đường".
 * `fullPage` = ngoài khung quản trị: phủ cả màn hình, có logo.
 */
export function NotFoundState({ fullPage }: { fullPage?: boolean }) {
  const id = useId().replace(/\W/g, "");
  const [count, setCount] = useState(0);
  const stamp = STAMPS[count % STAMPS.length] ?? STAMPS[0];

  return (
    <div className={`${styles.page} ${fullPage ? styles.full : ""}`}>
      {fullPage && (
        <div className={styles.logo}>
          <Logo size={40} suffix="Admin" />
        </div>
      )}
      <div className={styles.scene}>
        <svg className={styles.route} viewBox="0 0 800 300" aria-hidden focusable="false">
          <path d="M40 250C110 300 190 285 250 235" />
          <path d="M480 45C600 -5 650 90 690 122S735 128 750 112" />
          <circle cx="40" cy="250" r="9" />
          <path
            className={styles.pin}
            d="M750 104c-6-12-19-21-19-37a19 19 0 0 1 38 0c0 16-13 25-19 37zM750 59a8 8 0 1 0 0 16 8 8 0 0 0 0-16z"
          />
        </svg>
        <span className={styles.digit} aria-hidden>
          4
        </span>
        <button
          type="button"
          className={styles.stamp}
          aria-label="Đóng con tem khác"
          onClick={() => setCount((n) => n + 1)}
        >
          {/* key đổi để chạy lại hiệu ứng đóng tem */}
          <svg key={count} viewBox="0 0 100 116" aria-hidden focusable="false">
            <mask id={`${id}m`}>
              <rect width="100" height="116" fill="#fff" />
              {HOLES.map(([x, y]) => (
                <circle key={`${x}-${y}`} cx={x} cy={y} r="3.2" fill="#000" />
              ))}
            </mask>
            <rect width="100" height="116" mask={`url(#${id}m)`} className={styles.paper} />
            <rect x="9" y="9" width="82" height="98" rx="2" className={styles.panel} />
            <g className={styles.picture}>
              <StampPicture icon={{ key: stamp.key }} size={58} x={21} y={29} />
            </g>
          </svg>
          <svg className={styles.postmark} viewBox="0 0 100 100" aria-hidden focusable="false">
            <path id={`${id}t`} className={styles.arc} d="M18 50a32 32 0 0 1 64 0" />
            <circle cx="50" cy="50" r="44" />
            <circle cx="50" cy="50" r="26" />
            <text>
              <textPath href={`#${id}t`} startOffset="50%">
                LẠC ĐƯỜNG
              </textPath>
            </text>
            <text x="50" y="57" className={styles.markCode}>
              404
            </text>
          </svg>
        </button>
        <span className={styles.digit} aria-hidden>
          4
        </span>
      </div>
      <p className={styles.line} aria-live="polite">
        {stamp.line}
      </p>
      <h1 className={styles.title}>Không tìm thấy trang</h1>
      <p className={styles.description}>
        Đường dẫn có thể bị sai hoặc trang đã được gỡ. Bạn kiểm tra lại đường dẫn hoặc về trang
        chính nhé.
      </p>
      <Link href="/" className={`${button.btn} ${button.primary} ${button.md} ${styles.home}`}>
        Về trang chính
      </Link>
    </div>
  );
}

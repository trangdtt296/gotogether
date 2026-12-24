/* eslint-disable @next/next/no-img-element -- SVG tĩnh trong public/brand, không cần tối ưu ảnh */
import styles from "./Logo.module.css";

export interface LogoProps {
  /** Cạnh con tem (px), nhỏ nhất 24. */
  size?: number;
  /** "dark" = trên nền tối (sidebar). */
  tone?: "light" | "dark";
  /** Chữ thêm sau wordmark, vd "Admin". */
  suffix?: string;
  showWordmark?: boolean;
  /** Cỡ chữ wordmark (px); bỏ trống thì theo cỡ con tem. */
  textSize?: number;
}

/**
 * Logo GoTogether: con tem (public/brand, sinh từ contracts/design/logos) + wordmark Nunito 900
 * ("Go" màu action, "Together" màu text-primary; nền tối "Together" màu text-on-inverse).
 */
export function Logo({
  size = 32,
  tone = "light",
  suffix,
  showWordmark = true,
  textSize,
}: LogoProps) {
  const src = tone === "dark" ? "/brand/gotogether-mark-dark.svg" : "/brand/gotogether-mark.svg";
  return (
    <span
      className={[styles.logo, styles[tone]].join(" ")}
      style={{ fontSize: textSize ?? Math.round(size * 0.56) }}
    >
      <img src={src} width={size} height={size} alt={showWordmark ? "" : "GoTogether"} />
      {showWordmark && (
        <span className={styles.wordmark}>
          <span className={styles.go}>Go</span>Together
          {suffix && <span className={styles.suffix}>{suffix}</span>}
        </span>
      )}
    </span>
  );
}

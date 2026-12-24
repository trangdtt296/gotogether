import Link from "next/link";
import { Icon, type IconName } from "@/components/ui";
import { useCan } from "@/lib/auth/session-context";
import { requireMsg } from "@/lib/messages";
import styles from "./dashboard.module.css";

export interface KpiCardProps {
  /** Màn liên quan (AC-02); vai trò không vào được thì thẻ chỉ để xem. */
  screen: string;
  href: string;
  icon: IconName;
  label: string;
  /** null: chưa có dữ liệu (E1). */
  value: string | null;
  meta?: string | null;
}

/** Luồng chính 3: một chỉ số phụ, bấm mở màn liên quan. */
export function KpiCard({ screen, href, icon, label, value, meta }: KpiCardProps) {
  const allowed = useCan(screen);
  const body = (
    <>
      <span className={styles.kpiHead}>
        <span className={styles.kpiIcon} aria-hidden>
          <Icon name={icon} size={20} />
        </span>
        {label}
        {allowed && (
          <span className={styles.kpiArrow} aria-hidden>
            <Icon name="chevron-right" size={16} />
          </span>
        )}
      </span>
      {value === null ? (
        <span className={styles.muted}>{requireMsg("MSG-A02-01").body}</span>
      ) : (
        <>
          <span className={styles.kpiValue}>{value}</span>
          {meta && <span className={styles.muted}>{meta}</span>}
        </>
      )}
    </>
  );
  return allowed ? (
    <Link href={href} className={`${styles.kpi} ${styles.kpiLink}`}>
      {body}
    </Link>
  ) : (
    <div className={styles.kpi}>{body}</div>
  );
}

import { Card } from "@/components/ui";
import { formatDay, formatNumber, type Dashboard } from "@/features/dashboard/format";
import { requireMsg } from "@/lib/messages";
import styles from "./dashboard.module.css";

/** Luồng chính 3: số nhóm có từ 1 lượt hoàn thành trong từng tuần. */
export function WeekChart({ weeks }: { weeks: Dashboard["weeks"] }) {
  const max = Math.max(0, ...weeks.map((w) => w.groups));
  return (
    <Card title="Nhóm hoạt động theo tuần">
      {max === 0 ? (
        <p className={styles.empty}>{requireMsg("MSG-A02-01").body}</p>
      ) : (
        <ul className={styles.weeks}>
          {weeks.map((w) => (
            <li key={w.startDate}>
              <span className={styles.weekPlot}>
                <span className={styles.number}>{formatNumber(w.groups)}</span>
                <span
                  className={styles.column}
                  style={{ height: `calc((100% - 24px) * ${w.groups / max})` }}
                />
              </span>
              <span className={styles.weekLabel}>
                {formatDay(w.startDate)} – {formatDay(w.endDate)}
              </span>
            </li>
          ))}
        </ul>
      )}
    </Card>
  );
}

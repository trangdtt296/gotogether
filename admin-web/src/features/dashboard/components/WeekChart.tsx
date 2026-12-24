import { Card } from "@/components/ui";
import { formatDay, formatNumber, type Dashboard } from "@/features/dashboard/format";
import { requireMsg } from "@/lib/messages";
import styles from "./dashboard.module.css";

/** Trục cao ít nhất chừng này nhóm: 1 nhóm không vẽ thành cột kịch trần. */
const MIN_AXIS = 5;

/** Luồng chính 3: số nhóm có từ 1 lượt hoàn thành trong từng tuần; tuần đang chạy tô đậm. */
export function WeekChart({ weeks, today }: { weeks: Dashboard["weeks"]; today: string }) {
  const max = Math.max(0, ...weeks.map((w) => w.groups));
  return (
    <Card title="Nhóm hoạt động theo tuần">
      <p className={styles.muted}>Nhóm có từ 1 lượt hoàn thành trong tuần</p>
      {max === 0 ? (
        <p className={styles.empty}>{requireMsg("MSG-A02-01").body}</p>
      ) : (
        <ul className={styles.weeks}>
          {weeks.map((w) => {
            const current = w.startDate <= today && today <= w.endDate;
            return (
              <li key={w.startDate} className={current ? styles.currentWeek : undefined}>
                <span className={styles.weekPlot}>
                  <span className={styles.number}>{formatNumber(w.groups)}</span>
                  <span
                    className={styles.column}
                    style={{
                      height: `calc((100% - 24px) * ${w.groups / Math.max(max, MIN_AXIS)})`,
                    }}
                  />
                </span>
                <span className={styles.weekLabel}>
                  {formatDay(w.startDate)} – {formatDay(w.endDate)}
                  {current && <strong>Tuần này</strong>}
                </span>
              </li>
            );
          })}
        </ul>
      )}
    </Card>
  );
}

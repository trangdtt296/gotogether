import { Badge, Card, Tooltip } from "@/components/ui";
import {
  formatMonth,
  formatNumber,
  formatRate,
  rateChange,
  type Dashboard,
} from "@/features/dashboard/format";
import { requireMsg } from "@/lib/messages";
import styles from "./dashboard.module.css";

/** Luồng chính 2, BR-01: tỷ lệ go/kill của tháng, xu hướng và bảng số theo tháng (AC-02). */
export function GoKillCard({ data }: { data: Dashboard }) {
  const { trend, targetPercent } = data;
  const now = trend.at(-1);
  const rate = now?.ratePercent;
  const change = rateChange(trend);
  return (
    <Card
      title="Tỷ lệ go/kill"
      actions={
        rate != null && (
          <Badge tone={now?.reached ? "success" : "danger"}>
            {now?.reached ? "Đạt ngưỡng" : "Chưa đạt ngưỡng"}
          </Badge>
        )
      }
    >
      <p className={styles.muted}>
        Nhóm có từ 2 lượt hoàn thành trong tháng, trên tổng số nhóm hoạt động
      </p>
      {now && rate != null ? (
        <>
          <p className={now.reached ? styles.go : styles.kill}>{formatRate(rate)}</p>
          <p className={styles.muted}>
            {formatNumber(now.achievedGroups)} / {formatNumber(now.activeGroups)} nhóm · Ngưỡng tiếp
            tục {targetPercent}%{change && ` · ${change}`}
          </p>
        </>
      ) : (
        <p className={styles.empty}>{requireMsg("MSG-A02-01").body}</p>
      )}
      {trend.some((m) => m.ratePercent != null) && (
        <>
          <TrendChart trend={trend} target={targetPercent} />
          <details className={styles.details}>
            <summary>Xem số liệu theo tháng</summary>
            <table className={styles.table}>
              <thead>
                <tr>
                  <th scope="col">Tháng</th>
                  <th scope="col">Nhóm hoạt động</th>
                  <th scope="col">Từ 2 lượt</th>
                  <th scope="col">Tỷ lệ</th>
                </tr>
              </thead>
              <tbody>
                {trend.map((m) => (
                  <tr key={m.month}>
                    <th scope="row">{formatMonth(m.month)}</th>
                    <td>{formatNumber(m.activeGroups)}</td>
                    <td>{formatNumber(m.achievedGroups)}</td>
                    <td>{m.ratePercent == null ? "Chưa có" : formatRate(m.ratePercent)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </details>
        </>
      )}
    </Card>
  );
}

/** Đường theo tháng, trục cố định 0–100%; tháng chưa có dữ liệu thì đứt đoạn. */
function TrendChart({ trend, target }: { trend: Dashboard["trend"]; target: number }) {
  const x = (i: number) => ((i + 0.5) * 100) / trend.length;
  const lines = trend.slice(1).flatMap((m, i) => {
    const before = trend[i]?.ratePercent;
    return before == null || m.ratePercent == null
      ? []
      : [{ key: m.month, x1: x(i), y1: 100 - before, x2: x(i + 1), y2: 100 - m.ratePercent }];
  });
  return (
    <figure className={styles.trend} aria-label="Tỷ lệ go/kill theo tháng">
      <div className={styles.plot}>
        <svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden>
          <line className={styles.axis} x1="0" y1="100" x2="100" y2="100" />
          <line className={styles.target} x1="0" y1={100 - target} x2="100" y2={100 - target} />
          {lines.map(({ key, ...line }) => (
            <line key={key} className={styles.line} {...line} />
          ))}
        </svg>
        <span className={styles.targetLabel} style={{ bottom: `${target}%` }}>
          Ngưỡng {target}%
        </span>
        {trend.map(
          (m, i) =>
            m.ratePercent != null && (
              <Tooltip
                key={m.month}
                content={`Tháng ${formatMonth(m.month)}: ${formatRate(m.ratePercent)} (${m.achievedGroups} / ${m.activeGroups} nhóm)`}
              >
                <button
                  type="button"
                  className={styles.point}
                  style={{ left: `${x(i)}%`, bottom: `${m.ratePercent}%` }}
                  aria-label={`Tháng ${formatMonth(m.month)}: ${formatRate(m.ratePercent)}`}
                />
              </Tooltip>
            ),
        )}
      </div>
      <div className={styles.months} aria-hidden>
        {trend.map((m) => (
          <span key={m.month}>{formatMonth(m.month)}</span>
        ))}
      </div>
    </figure>
  );
}

import { Badge, Card } from "@/components/ui";
import {
  formatMonth,
  formatNumber,
  formatRate,
  MIN_GROUPS,
  rateChange,
  targetGap,
  type Dashboard,
} from "@/features/dashboard/format";
import { requireMsg } from "@/lib/messages";
import styles from "./dashboard.module.css";

/** Luồng chính 2, BR-01, BR-10: chỉ số chính, khoảng cách tới ngưỡng và số theo tháng. */
export function SteadyGroupsCard({ data }: { data: Dashboard }) {
  const { trend, targetPercent } = data;
  const now = trend.at(-1);
  const rate = now?.ratePercent;
  // BR-10: ít nhóm quá thì tỷ lệ nhảy mạnh theo từng nhóm, chưa kết luận đạt hay không
  const enough = !!now && now.activeGroups >= MIN_GROUPS;
  const verdict = !enough ? "early" : now.reached ? "reached" : "missed";
  const change = rateChange(trend);
  // Bỏ các tháng trống trước tháng đầu tiên có dữ liệu
  const months = trend.slice(trend.findIndex((m) => m.ratePercent != null));

  return (
    <Card
      title="Tỷ lệ nhóm chơi đều"
      className={styles.hero}
      actions={rate != null && <Badge tone={VERDICT[verdict].tone}>{VERDICT[verdict].label}</Badge>}
    >
      <p className={styles.muted}>
        Nhóm có từ 2 lượt hoàn thành trong tháng, trên tổng số nhóm hoạt động
      </p>
      {now && rate != null ? (
        <>
          <div className={styles.heroFigure}>
            <p className={`${styles.heroValue} ${styles[verdict]}`}>{formatRate(rate)}</p>
            <p className={styles.heroFact}>
              <strong>
                {formatNumber(now.achievedGroups)} / {formatNumber(now.activeGroups)} nhóm
              </strong>
              {change && <span>{change}</span>}
            </p>
          </div>
          <div className={styles.progress}>
            <Track rate={rate} target={targetPercent} verdict={verdict} />
            <span className={styles.targetLabel} style={{ left: `${targetPercent}%` }}>
              Ngưỡng {targetPercent}%
            </span>
          </div>
          <p className={styles.takeaway}>
            {enough
              ? targetGap(now, targetPercent)
              : `Mới có ${formatNumber(now.activeGroups)} nhóm hoạt động. Từ ${MIN_GROUPS} nhóm trở lên mới so với ngưỡng.`}
          </p>
          {months.length > 1 && (
            <table className={styles.months}>
              <caption>Theo tháng</caption>
              <thead className={styles.srOnly}>
                <tr>
                  <th scope="col">Tháng</th>
                  <th scope="col">So với ngưỡng</th>
                  <th scope="col">Tỷ lệ</th>
                  <th scope="col">Số nhóm</th>
                </tr>
              </thead>
              <tbody>
                {months.map((m) => (
                  <tr key={m.month}>
                    <th scope="row">{formatMonth(m.month)}</th>
                    <td className={styles.monthTrack}>
                      <Track rate={m.ratePercent ?? 0} target={targetPercent} verdict="early" />
                    </td>
                    <td>{m.ratePercent == null ? "Chưa có" : formatRate(m.ratePercent)}</td>
                    <td className={styles.monthGroups}>
                      {formatNumber(m.achievedGroups)} / {formatNumber(m.activeGroups)}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </>
      ) : (
        <p className={styles.empty}>{requireMsg("MSG-A02-01").body}</p>
      )}
    </Card>
  );
}

const VERDICT = {
  reached: { tone: "success", label: "Đạt ngưỡng" },
  missed: { tone: "danger", label: "Chưa đạt ngưỡng" },
  early: { tone: "neutral", label: "Chưa đủ nhóm để đánh giá" },
} as const;

/** Thanh 0–100% có vạch ngưỡng; số luôn ghi bằng chữ bên cạnh. */
function Track({
  rate,
  target,
  verdict,
}: {
  rate: number;
  target: number;
  verdict: keyof typeof VERDICT;
}) {
  return (
    <span className={styles.track} aria-hidden>
      <span className={`${styles.fill} ${styles[verdict]}`} style={{ width: `${rate}%` }} />
      <span className={styles.tick} style={{ left: `${target}%` }} />
    </span>
  );
}

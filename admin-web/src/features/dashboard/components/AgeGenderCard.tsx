import { Card } from "@/components/ui";
import { formatNumber, type Dashboard } from "@/features/dashboard/format";
import { requireMsg } from "@/lib/messages";
import styles from "./dashboard.module.css";

const GENDERS = [
  { key: "male", label: "Nam" },
  { key: "female", label: "Nữ" },
  { key: "other", label: "Khác / không nói" },
] as const;

/**
 * Phân bổ độ tuổi và giới tính (BR-03). Mỗi giới tính một cột thanh ngang cùng thang đo, cùng màu:
 * không phải phân biệt bằng màu ở các bộ giao diện. Ô `null` là dưới 5 người.
 */
export function AgeGenderCard({ ages }: { ages: Dashboard["ages"] }) {
  const max = Math.max(1, ...ages.flatMap((a) => GENDERS.map((g) => a[g.key] ?? 0)));
  return (
    <Card title="Phân bổ độ tuổi và giới tính">
      {ages.length === 0 ? (
        <p className={styles.empty}>{requireMsg("MSG-A02-01").body}</p>
      ) : (
        <>
          <table className={styles.ages}>
            <thead>
              <tr>
                <th scope="col">Độ tuổi</th>
                {GENDERS.map((g) => (
                  <th key={g.key} scope="col">
                    {g.label}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {ages.map((a) => (
                <tr key={a.label}>
                  <th scope="row">{a.label}</th>
                  {GENDERS.map((g) => {
                    const users = a[g.key];
                    return (
                      <td key={g.key}>
                        <span className={styles.barCell}>
                          {users != null && users > 0 && (
                            <span
                              className={styles.bar}
                              style={{ width: `${(users * 60) / max}%` }}
                            />
                          )}
                          <span className={users == null ? styles.few : styles.number}>
                            {users == null ? "Dưới 5" : formatNumber(users)}
                          </span>
                        </span>
                      </td>
                    );
                  })}
                </tr>
              ))}
            </tbody>
          </table>
          <p className={styles.muted}>
            Người đã có hồ sơ tính đến hết tháng, theo năm sinh. Ô có dưới 5 người không hiện số
            thật.
          </p>
        </>
      )}
    </Card>
  );
}

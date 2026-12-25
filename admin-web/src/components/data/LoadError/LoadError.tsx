import { Button } from "@/components/ui/Button/Button";
import { Icon } from "@/components/ui/Icon/Icon";
import { DATA_TEXT } from "@/components/data/texts";
import styles from "./LoadError.module.css";

/**
 * Khung thay cho nội dung chưa tải được lần nào. Lỗi đã báo bằng toast chung
 * (`lib/query/query-client.ts`), khung này để màn hình không trống khi toast tự đóng.
 * Đã có dữ liệu thì giữ nguyên dữ liệu, không dùng khung này.
 */
export function LoadError({ message, onRetry }: { message: React.ReactNode; onRetry: () => void }) {
  return (
    <div className={styles.box} role="status">
      <span className={styles.art}>
        <Icon name="warning" size={24} />
      </span>
      <strong className={styles.title}>{DATA_TEXT.loadErrorTitle}</strong>
      <span className={styles.text}>{message}</span>
      <Button variant="secondary" onClick={onRetry}>
        {DATA_TEXT.retry}
      </Button>
    </div>
  );
}

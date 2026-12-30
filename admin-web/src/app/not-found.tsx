import { NotFoundState } from "@/components/feedback/NotFoundState";
import styles from "./error.module.css";

export const metadata = { title: "Không tìm thấy trang – GoTogether Admin" };

/** Địa chỉ không có trong Web admin. */
export default function NotFound() {
  return (
    <main className={styles.page}>
      <NotFoundState />
    </main>
  );
}

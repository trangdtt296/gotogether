import { Breadcrumbs } from "@/components/layout/Breadcrumbs/Breadcrumbs";
import { Sidebar } from "@/components/layout/Sidebar/Sidebar";
import styles from "./AdminShell.module.css";

/** Khung chung Web admin: menu trái + nội dung. */
export function AdminShell({ children }: { children: React.ReactNode }) {
  return (
    <div className={styles.shell}>
      <Sidebar />
      <div className={styles.main}>
        <main className={styles.content}>
          <Breadcrumbs />
          {children}
        </main>
      </div>
    </div>
  );
}

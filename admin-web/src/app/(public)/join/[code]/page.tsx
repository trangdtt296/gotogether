// APP-13 BR-05, APP-14: trang mở link mời / QR nhóm. Không hiện thông tin nhóm (chỉ xem được trong app).
import { requireMsg } from "@/lib/messages";
import styles from "./join.module.css";

export const metadata = { title: "Tham gia nhóm – GoTogether" };

/** Đường dẫn mở app (khớp Info.plist và AndroidManifest.xml của mobile). */
const APP_LINK = "gotogether://app/join/";

export default async function JoinPage({ params }: { params: Promise<{ code: string }> }) {
  const code = (await params).code.toUpperCase();
  if (!/^[A-Z0-9]{6}$/.test(code)) {
    const invalid = requireMsg("MSG-14-03");
    return (
      <main className={styles.page} data-brand="app">
        <h1 className={styles.title}>{invalid.title}</h1>
        <p className={styles.muted}>{invalid.body}</p>
      </main>
    );
  }
  return (
    <main className={styles.page} data-brand="app">
      <h1 className={styles.title}>Bạn được mời vào nhóm trên GoTogether</h1>
      <p className={styles.muted}>Mã nhóm</p>
      <p className={styles.code}>{code}</p>
      <a className={styles.button} href={`${APP_LINK}${code}`}>
        Mở trong GoTogether
      </a>
      <p className={styles.muted}>
        Chưa có app? Cài GoTogether rồi mở lại link này, hoặc nhập mã nhóm ở tab Nhóm.
      </p>
    </main>
  );
}

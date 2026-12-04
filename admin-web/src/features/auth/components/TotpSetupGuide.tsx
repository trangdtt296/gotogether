"use client";

import QRCode from "qrcode";
import { useEffect, useState } from "react";
import { Skeleton } from "@/components/ui";
import styles from "./auth.module.css";

/**
 * A2 của ADM-01: hướng dẫn cài xác thực 2 bước lần đầu – quét mã QR bằng ứng dụng xác thực
 * (Google Authenticator, Microsoft Authenticator…), hoặc nhập tay khóa nếu không quét được.
 */
export function TotpSetupGuide({ secret, uri }: { secret: string; uri: string }) {
  const [qr, setQr] = useState<string | null>(null);

  useEffect(() => {
    let active = true;
    // Tạo ảnh QR ngay trên trình duyệt, khóa không gửi tới dịch vụ ngoài
    QRCode.toDataURL(uri, { margin: 1, width: 272, errorCorrectionLevel: "M" })
      .then((url) => active && setQr(url))
      .catch(() => active && setQr(null));
    return () => {
      active = false;
    };
  }, [uri]);

  return (
    <div className={styles.setup}>
      <ol className={styles.steps}>
        <li>Mở ứng dụng xác thực trên điện thoại.</li>
        <li>Quét mã QR bên cạnh, hoặc nhập tay khóa bên dưới.</li>
        <li>Nhập mã 6 số ứng dụng hiện ra.</li>
      </ol>
      <div className={styles.qr}>
        {qr ? (
          // eslint-disable-next-line @next/next/no-img-element -- ảnh data URL tạo tại chỗ
          <img src={qr} width={136} height={136} alt="Mã QR cài xác thực 2 bước" />
        ) : (
          <Skeleton width={136} height={136} />
        )}
      </div>
      <div className={styles.secret}>
        <span className={styles.secretLabel}>Khóa nhập tay</span>
        <code className={styles.secretValue}>{secret.replace(/(.{4})/g, "$1 ").trim()}</code>
      </div>
    </div>
  );
}

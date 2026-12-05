"use client";

import { Banner, Button, Dialog, RichText } from "@/components/ui";
import { fillMsgParams, requireMsg } from "@/lib/messages";
import { formatVnDate } from "@/features/legal/effective-time";
import { LEGAL_MSG } from "@/features/legal/messages";
import styles from "./legal.module.css";

export interface LegalPreview {
  documentLabel: string;
  versionLabel: string;
  /** ISO; chưa nhập thì `undefined`. */
  effectiveAt?: string;
  content: string;
  changeSummary: string;
  requireReconsent: boolean;
}

const SHEET = requireMsg(LEGAL_MSG.consentSheet);
/** Câu mở đầu của MSG-03-13 (phần trước ngoặc). */
const SHEET_INTRO = SHEET.body.split(" (")[0];
/** Câu "Điều khoản đổi" trong MSG-03-13: "Điều khoản đã cập nhật ngày {ngày}. Tóm tắt thay đổi: {tóm tắt}." */
const SHEET_CHANGED = /“([^”]+)”/.exec(SHEET.body)?.[1] ?? "";
/** Nút của MSG-03-13 khi điều khoản đổi: "Đồng ý và tiếp tục" + "Đăng xuất". */
const SHEET_PRIMARY = SHEET.buttons.split(" (")[0];
const SHEET_LOGOUT = /\+\s*([^)]+?)\s+khi/.exec(SHEET.buttons)?.[1] ?? "";

/**
 * AC-02 Xem trước: trang điều khoản công khai `/terms`, `/sensitive-data-policy` (app mở bằng trình
 * duyệt trong app từ APP-49, APP-03, APP-42) và, nếu bắt đồng ý lại,
 * bảng đồng ý A10 của APP-03 (MSG-03-13) với tóm tắt thay đổi. Chỉ để xem, không bấm được.
 */
export function LegalPreviewDialog({
  preview,
  onClose,
}: {
  preview: LegalPreview;
  onClose: () => void;
}) {
  const date = preview.effectiveAt ? formatVnDate(preview.effectiveAt) : "…";
  return (
    <Dialog
      open
      onOpenChange={(open) => !open && onClose()}
      size="lg"
      title={`Xem trước phiên bản ${preview.versionLabel}`}
      description={`${preview.documentLabel} – hiển thị như trên app.`}
      actions={<Button onClick={onClose}>Đóng</Button>}
    >
      <div className={styles.preview}>
        <div className={styles.device}>
          <span className={styles.deviceLabel}>Trang điều khoản (app mở trang web này)</span>
          <div className={styles.screen}>
            <div className={styles.appbar}>{preview.documentLabel}</div>
            <div className={styles.screenBody}>
              {/* Giống app: chỉ hiện ngày cập nhật (= ngày hiệu lực), không hiện số phiên bản */}
              <p className={styles.caption}>Cập nhật ngày {date}</p>
              <RichText content={preview.content || "<p>…</p>"} className={styles.appText} />
            </div>
          </div>
        </div>

        {preview.requireReconsent ? (
          <div className={styles.device}>
            <span className={styles.deviceLabel}>Bảng đồng ý khi mở app (MSG-03-13)</span>
            <div className={styles.screen}>
              <div className={styles.scrim} />
              <div className={styles.sheet}>
                <p className={styles.sheetTitle}>{SHEET.title}</p>
                <p className={styles.sheetText}>{SHEET_INTRO}</p>
                <p className={styles.sheetChange}>
                  {fillMsgParams(SHEET_CHANGED, {
                    ngày: date,
                    "tóm tắt": preview.changeSummary || "…",
                  })}
                </p>
                <span className={styles.sheetCheck}>
                  <span>
                    Tôi đồng ý với <u>Điều khoản sử dụng</u> và <u>Chính sách quyền riêng tư</u>.
                  </span>
                </span>
                <span className={styles.sheetCheck}>
                  <span>
                    Tôi đồng ý cho GoTogether xử lý vị trí GPS khi check-in và ảnh có khuôn mặt (
                    <u>Chính sách dữ liệu nhạy cảm</u>).
                  </span>
                </span>
                <span className={styles.sheetPrimary}>{SHEET_PRIMARY}</span>
                {SHEET_LOGOUT && <span className={styles.sheetSecondary}>{SHEET_LOGOUT}</span>}
              </div>
            </div>
          </div>
        ) : (
          <Banner tone="info" className={styles.noReconsent}>
            Không bắt đồng ý lại: người dùng không bị hỏi, trang điều khoản trong app hiện bản{" "}
            {preview.versionLabel} khi tới giờ hiệu lực.
          </Banner>
        )}
      </div>
    </Dialog>
  );
}

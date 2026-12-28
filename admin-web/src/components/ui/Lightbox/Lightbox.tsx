"use client";

import { Dialog as RadixDialog } from "radix-ui";
import { useState } from "react";
import { Banner } from "@/components/ui/Banner/Banner";
import { Icon } from "@/components/ui/Icon/Icon";
import styles from "./Lightbox.module.css";

/**
 * Phóng to một ảnh vừa khít màn hình, không khung, không cuộn. Đóng bằng nút X, Esc hoặc bấm ra
 * ngoài ảnh. Gắn vào trang là mở.
 */
export function Lightbox({ src, alt, onClose }: { src: string; alt: string; onClose: () => void }) {
  const [failed, setFailed] = useState(false);
  return (
    <RadixDialog.Root open onOpenChange={(open) => !open && onClose()}>
      <RadixDialog.Portal>
        <RadixDialog.Overlay className={styles.overlay} />
        <RadixDialog.Content
          className={styles.content}
          aria-describedby={undefined}
          onClick={(e) => e.target === e.currentTarget && onClose()}
        >
          <RadixDialog.Title className="sr-only">{alt}</RadixDialog.Title>
          {failed ? (
            <div className={styles.message}>
              <Banner tone="warning">Không tải được ảnh. Đóng rồi mở lại để thử.</Banner>
            </div>
          ) : (
            <img className={styles.image} src={src} alt={alt} onError={() => setFailed(true)} />
          )}
          <RadixDialog.Close className={styles.close} aria-label="Đóng">
            <Icon name="close" size={20} />
          </RadixDialog.Close>
        </RadixDialog.Content>
      </RadixDialog.Portal>
    </RadixDialog.Root>
  );
}

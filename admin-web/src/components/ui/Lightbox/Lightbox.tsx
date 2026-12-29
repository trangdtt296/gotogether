"use client";

import { Dialog as RadixDialog } from "radix-ui";
import { useState, type CSSProperties } from "react";
import { Banner } from "@/components/ui/Banner/Banner";
import { Icon } from "@/components/ui/Icon/Icon";
import styles from "./Lightbox.module.css";

/**
 * Phóng to một ảnh vừa khít màn hình, không khung, không cuộn. Đóng bằng nút X ở góc ảnh, Esc
 * hoặc bấm ra ngoài ảnh. Gắn vào trang là mở.
 */
export function Lightbox({ src, alt, onClose }: { src: string; alt: string; onClose: () => void }) {
  const [failed, setFailed] = useState(false);
  const [ratio, setRatio] = useState(3 / 4);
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
          <div
            className={failed ? styles.message : styles.frame}
            style={{ "--ratio": ratio } as CSSProperties}
          >
            {failed ? (
              <Banner tone="warning">Không tải được ảnh. Đóng rồi mở lại để thử.</Banner>
            ) : (
              <img
                className={styles.image}
                src={src}
                alt={alt}
                onLoad={({ currentTarget: i }) =>
                  i.naturalHeight > 0 && setRatio(i.naturalWidth / i.naturalHeight)
                }
                onError={() => setFailed(true)}
              />
            )}
            <RadixDialog.Close className={styles.close} aria-label="Đóng">
              <Icon name="close" size={20} />
            </RadixDialog.Close>
          </div>
        </RadixDialog.Content>
      </RadixDialog.Portal>
    </RadixDialog.Root>
  );
}

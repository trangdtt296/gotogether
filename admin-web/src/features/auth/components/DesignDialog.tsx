"use client";

import { RadioGroup } from "radix-ui";
import { Button, Dialog, Icon } from "@/components/ui";
import { setDesign, useDesign, type DesignId } from "@/lib/design/design";
import { DESIGNS } from "@/lib/design/designs.generated";
import styles from "./DesignDialog.module.css";

const GROUPS = [
  { base: "light", label: "Nền sáng" },
  { base: "dark", label: "Nền tối" },
] as const;

/** Chọn bộ giao diện Web admin (ADM-01 A5): bấm là đổi ngay, nhớ trên trình duyệt này. */
export function DesignDialog({ onClose }: { onClose: () => void }) {
  const design = useDesign();
  return (
    <Dialog
      open
      size="lg"
      onOpenChange={(o) => !o && onClose()}
      title="Giao diện"
      description="Chọn bộ màu và kiểu chữ bạn thích. Lựa chọn được nhớ trên trình duyệt này."
      actions={<Button onClick={onClose}>Xong</Button>}
    >
      <RadioGroup.Root
        className={styles.options}
        aria-label="Bộ giao diện"
        value={design}
        onValueChange={(id) => setDesign(id as DesignId)}
      >
        {GROUPS.map((group) => (
          <section key={group.base} aria-label={group.label}>
            <h3 className={styles.group}>{group.label}</h3>
            <div className={styles.grid}>
              {DESIGNS.filter((d) => d.base === group.base).map((d) => (
                <RadioGroup.Item
                  key={d.id}
                  value={d.id}
                  className={styles.option}
                  aria-label={d.name}
                >
                  {/* Hình thu nhỏ trang admin, vẽ bằng token của chính bộ đó */}
                  <span className={styles.preview} data-design-preview={d.id} aria-hidden>
                    <span className={styles.nav}>
                      <i />
                      <i className={styles.navOn} />
                      <i />
                      <i />
                    </span>
                    <span className={styles.page}>
                      <span className={styles.banner}>Aa</span>
                      <i className={styles.line} />
                      <i className={styles.line} />
                      <span className={styles.row}>
                        <i className={styles.button} />
                        <i className={styles.accent} />
                      </span>
                    </span>
                  </span>
                  <span className={styles.name}>
                    {d.name}
                    {design === d.id && <Icon name="check" size={16} />}
                  </span>
                  <span className={styles.description}>{d.description}</span>
                </RadioGroup.Item>
              ))}
            </div>
          </section>
        ))}
      </RadioGroup.Root>
    </Dialog>
  );
}

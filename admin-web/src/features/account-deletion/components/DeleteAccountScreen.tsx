"use client";

import { useState } from "react";
import { Button, Logo } from "@/components/ui";
import { DataExportFlow } from "./DataExportFlow";
import { DeletionFlow } from "./DeletionFlow";
import { PhotoRemovalForm } from "./PhotoRemovalForm";
import styles from "./delete-account.module.css";

type Mode = "delete" | "data" | "photo";

/** ADM-24: trang công khai xóa tài khoản, kèm yêu cầu bản sao dữ liệu (A2) và gỡ ảnh (A1). */
export function DeleteAccountScreen({ initialMode = "delete" }: { initialMode?: Mode }) {
  const [mode, setMode] = useState<Mode>(initialMode);
  const back = () => setMode("delete");
  return (
    <main className={styles.page} data-brand="app">
      <header className={styles.brand}>
        <Logo size={32} />
      </header>
      {mode === "data" && <DataExportFlow onBack={back} />}
      {mode === "photo" && <PhotoRemovalForm onBack={back} />}
      {mode === "delete" && (
        <DeletionFlow
          footer={
            <div className={styles.actions}>
              <Button variant="ghost" block onClick={() => setMode("data")}>
                Yêu cầu bản sao dữ liệu của tôi
              </Button>
              <Button variant="ghost" block onClick={() => setMode("photo")}>
                Chỉ yêu cầu gỡ ảnh có mặt tôi
              </Button>
            </div>
          }
        />
      )}
    </main>
  );
}

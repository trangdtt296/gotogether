"use client";

import { useState } from "react";
import { Button, Logo } from "@/components/ui";
import { DeletionFlow } from "./DeletionFlow";
import { PhotoRemovalForm } from "./PhotoRemovalForm";
import styles from "./delete-account.module.css";

/** ADM-24: trang công khai xóa tài khoản, kèm lối vào yêu cầu gỡ ảnh có mặt mình (A1). */
export function DeleteAccountScreen() {
  const [mode, setMode] = useState<"delete" | "photo">("delete");
  return (
    <main className={styles.page} data-brand="app">
      <header className={styles.brand}>
        <Logo size={32} />
      </header>
      {mode === "delete" ? (
        <DeletionFlow
          photoLink={
            <Button variant="ghost" block onClick={() => setMode("photo")}>
              Chỉ yêu cầu gỡ ảnh có mặt tôi
            </Button>
          }
        />
      ) : (
        <PhotoRemovalForm onBack={() => setMode("delete")} />
      )}
    </main>
  );
}

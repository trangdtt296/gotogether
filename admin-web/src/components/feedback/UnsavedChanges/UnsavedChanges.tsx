"use client";

import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { ConfirmDialog } from "@/components/ui";
import { msgButtons, requireMsg } from "@/lib/messages";

/** MSG-A26-12: "Bỏ thay đổi?" (cùng nội dung MSG-41-02), dùng chung cho mọi màn có nhập liệu. */
function useLeaveMessage() {
  const msg = requireMsg("MSG-A26-12");
  const [cancel = "", confirm = ""] = msgButtons(msg);
  return { title: msg.title, body: msg.body, cancel, confirm };
}

/**
 * Trang có nội dung nhập dở: khi `dirty`, bấm link trong app (đường dẫn đầu trang, menu trái) thì
 * hỏi MSG-A26-12 trước khi rời; đóng tab hoặc tải lại thì trình duyệt tự hỏi. Nút Back của trình
 * duyệt chưa được chặn.
 */
export function UnsavedChangesGuard({ dirty }: { dirty: boolean }) {
  const router = useRouter();
  const message = useLeaveMessage();
  // Đường dẫn đang muốn mở
  const [leavingTo, setLeavingTo] = useState<string | null>(null);

  useEffect(() => {
    if (!dirty) return;
    const warn = (e: BeforeUnloadEvent) => e.preventDefault();
    window.addEventListener("beforeunload", warn);
    return () => window.removeEventListener("beforeunload", warn);
  }, [dirty]);

  useEffect(() => {
    if (!dirty) return;
    const guard = (e: MouseEvent) => {
      // Mở tab mới thì trang cũ vẫn còn; link trong nội dung đang soạn không điều hướng
      if (e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
      const link = (e.target as Element).closest?.("a[href]") as HTMLAnchorElement | null;
      if (!link || link.target === "_blank" || link.closest("[contenteditable]")) return;
      if (link.origin !== window.location.origin) return;
      e.preventDefault();
      e.stopPropagation();
      setLeavingTo(link.pathname + link.search);
    };
    document.addEventListener("click", guard, true);
    return () => document.removeEventListener("click", guard, true);
  }, [dirty]);

  if (!leavingTo) return null;
  return (
    <ConfirmDialog
      open
      destructive
      onOpenChange={(open) => !open && setLeavingTo(null)}
      title={message.title}
      description={message.body}
      cancelLabel={message.cancel}
      confirmLabel={message.confirm}
      onConfirm={() => {
        setLeavingTo(null);
        router.push(leavingTo);
      }}
    />
  );
}

/**
 * Hộp thoại / ngăn kéo có form: đóng (Esc, bấm nền, nút Hủy, ×) khi `dirty` thì hỏi MSG-A26-12.
 * Dùng `requestClose` thay cho `onClose` ở các chỗ đóng do người dùng bấm; `dialog` đặt trong JSX.
 */
export function useConfirmClose(dirty: boolean, onClose: () => void) {
  const message = useLeaveMessage();
  const [asking, setAsking] = useState(false);
  return {
    requestClose: () => (dirty ? setAsking(true) : onClose()),
    dialog: asking && (
      <ConfirmDialog
        open
        destructive
        onOpenChange={(open) => !open && setAsking(false)}
        title={message.title}
        description={message.body}
        cancelLabel={message.cancel}
        confirmLabel={message.confirm}
        onConfirm={onClose}
      />
    ),
  };
}

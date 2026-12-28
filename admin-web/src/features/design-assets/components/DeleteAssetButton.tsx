"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Button, ConfirmDialog, toast } from "@/components/ui";
import {
  badgesKey,
  deletedMessage,
  deleteBlockedMessage,
  stampIconsKey,
  templatesKey,
} from "@/features/design-assets/types";
import { missionQueryKeys } from "@/features/missions/types";
import { errorMessageOf, isBusinessError } from "@/lib/http";
import { fillMsgParams, msgButtons, requireMsg } from "@/lib/messages";

const CONFIRM = requireMsg("MSG-A20-05");
const [CANCEL, DELETE] = msgButtons(CONFIRM);

/** AC-04, BR-10: xóa mẫu poster, hình tem, huy hiệu admin thêm. Máy chủ kiểm tra lại. */
export function DeleteAssetButton({
  name,
  usage,
  request,
  size = "sm",
  onDeleted,
}: {
  name: string;
  /** Đang dùng ở đâu, vd "3 nhiệm vụ đang dùng"; có thì báo luôn, không hỏi xác nhận. */
  usage?: string;
  request: () => Promise<unknown>;
  size?: "sm" | "md";
  onDeleted?: () => void;
}) {
  const client = useQueryClient();
  const [asking, setAsking] = useState(false);
  const remove = useMutation({
    mutationFn: request,
    onSuccess: () => {
      toast({ tone: "success", title: deletedMessage(name) });
      onDeleted?.();
    },
    onError: (error) => {
      if (isBusinessError(error)) toast({ tone: "danger", title: errorMessageOf(error) });
    },
    onSettled: () => {
      setAsking(false);
      for (const queryKey of [templatesKey, stampIconsKey, badgesKey, missionQueryKeys.options]) {
        void client.invalidateQueries({ queryKey });
      }
    },
  });
  return (
    <>
      <Button
        type="button"
        variant="secondary"
        size={size}
        icon="trash"
        onClick={() =>
          usage
            ? toast({ tone: "danger", title: deleteBlockedMessage(name, usage) })
            : setAsking(true)
        }
      >
        {DELETE}
      </Button>
      {asking && (
        <ConfirmDialog
          open
          destructive
          onOpenChange={(open) => !open && !remove.isPending && setAsking(false)}
          title={fillMsgParams(CONFIRM.title, { tên: name })}
          description={CONFIRM.body}
          cancelLabel={CANCEL}
          confirmLabel={DELETE!}
          loading={remove.isPending}
          onConfirm={() => remove.mutate()}
        />
      )}
    </>
  );
}

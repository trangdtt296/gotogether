"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { StampPreview } from "@/components/stamps";
import { Banner, Button, Dialog, Input, toast } from "@/components/ui";
import { isValidPng, STAMP_ICON_FILE } from "@/features/design-assets/png-file";
import {
  savedMessage,
  STAMP_ICON_NAME_MAX,
  stampIconsKey,
  type StampIcon,
} from "@/features/design-assets/types";
import { missionQueryKeys } from "@/features/missions/types";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf, isBusinessError } from "@/lib/http";
import { requireMsg } from "@/lib/messages";
import { FilePicker, RevokeUrl } from "./FilePicker";
import styles from "./assets.module.css";

/** AC-02: tải hình PNG nền trong suốt, xem trước trên 3 loại dấu. Hình đã có thì chỉ đổi tên. */
export function StampIconDialog({
  icon,
  onClose,
}: {
  icon: StampIcon | null;
  onClose: () => void;
}) {
  const client = useQueryClient();
  const [name, setName] = useState(icon?.name ?? "");
  const [picked, setPicked] = useState<{ file: File; url: string }>();
  const [nameError, setNameError] = useState<string>();
  const [fileError, setFileError] = useState<string>();

  const save = useMutation({
    mutationFn: () => {
      const body = { name: name.trim() };
      if (icon) {
        return unwrap(
          api.PUT("/admin/stamp-icons/{id}", { params: { path: { id: icon.id } }, body }),
        );
      }
      const form = new FormData();
      form.append("name", body.name);
      form.append("image", picked!.file);
      return unwrap(
        api.POST("/admin/stamp-icons", {
          body: { ...body, image: "" },
          bodySerializer: () => form,
        }),
      );
    },
    onSuccess: (saved) => {
      toast({ tone: "success", title: savedMessage(saved.name) });
      void client.invalidateQueries({ queryKey: stampIconsKey });
      void client.invalidateQueries({ queryKey: missionQueryKeys.options });
      onClose();
    },
  });

  // V-03; nền trong suốt do máy chủ kiểm tra (MSG-A20-04)
  const pick = async (file: File) => {
    const valid = await isValidPng(file, STAMP_ICON_FILE);
    save.reset();
    setFileError(valid ? undefined : requireMsg("MSG-A20-01").body);
    if (valid) setPicked({ file, url: URL.createObjectURL(file) });
  };

  const submit = () => {
    const missingName = !name.trim();
    const missingFile = !icon && !picked;
    setNameError(missingName ? "Nhập tên hình." : undefined);
    if (missingFile) setFileError((e) => e ?? "Chọn hình.");
    if (!missingName && !missingFile) save.mutate();
  };

  const preview = picked ? { key: "", imageUrl: picked.url } : icon;
  return (
    <Dialog
      open
      dismissible={false}
      onOpenChange={(open) => !open && onClose()}
      title={icon ? `Sửa hình “${icon.name}”` : "Thêm hình tem"}
      description={
        icon
          ? "Chỉ đổi được tên. Muốn đổi hình thì thêm hình mới rồi tắt hình này."
          : "Hình mới ở trạng thái Tắt. Bật ở danh sách khi muốn dùng cho nhiệm vụ."
      }
      actions={
        <>
          <Button variant="secondary" onClick={onClose} disabled={save.isPending}>
            Hủy
          </Button>
          <Button onClick={submit} loading={save.isPending}>
            Lưu
          </Button>
        </>
      }
    >
      <div className={styles.stack}>
        {isBusinessError(save.error) && <Banner tone="danger">{errorMessageOf(save.error)}</Banner>}
        <Input
          name="name"
          label="Tên hình"
          required
          maxLength={STAMP_ICON_NAME_MAX}
          autoComplete="off"
          hint={`Chỉ admin thấy tên này. Tối đa ${STAMP_ICON_NAME_MAX} ký tự.`}
          error={nameError}
          value={name}
          onChange={(e) => {
            setName(e.target.value);
            setNameError(undefined);
          }}
        />
        {!icon && (
          <FilePicker
            label="Hình tem"
            hint="PNG 512 × 512, nền trong suốt, tối đa 1 MB. App tô cả hình bằng một màu theo độ khó."
            fileName={picked?.file.name}
            error={fileError}
            onPick={pick}
          />
        )}
        {preview && (
          <div className={styles.stamps}>
            <StampPreview icon={preview} difficulty="EASY" />
            <StampPreview icon={preview} difficulty="MEDIUM" />
            <StampPreview icon={preview} difficulty="HARD" />
          </div>
        )}
      </div>
      <RevokeUrl url={picked?.url} />
    </Dialog>
  );
}

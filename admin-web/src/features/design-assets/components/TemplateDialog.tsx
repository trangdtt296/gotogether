"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Banner, Button, Dialog, fieldStyles, Input, RadioGroup, toast } from "@/components/ui";
import { FRAMES, isValidPng, type Frame } from "@/features/design-assets/png-file";
import {
  savedMessage,
  TEMPLATE_NAME_MAX,
  templatesKey,
  TEXT_TONES,
  type PosterTemplate,
  type TextTone,
} from "@/features/design-assets/types";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf, isBusinessError } from "@/lib/http";
import { requireMsg } from "@/lib/messages";
import { FilePicker, RevokeUrl } from "./FilePicker";
import { PosterPreview } from "./PosterPreview";
import styles from "./assets.module.css";

type Picked = Partial<Record<Frame, { file: File; url: string }>>;
const FRAME_KEYS: Frame[] = ["portrait", "square"];

/** AC-01: tải ảnh nền 2 khổ, xem trước với dữ liệu mẫu. Mẫu đã có thì chỉ sửa tên và màu chữ. */
export function TemplateDialog({
  template,
  onClose,
}: {
  template: PosterTemplate | null;
  onClose: () => void;
}) {
  const client = useQueryClient();
  const [name, setName] = useState(template?.name ?? "");
  const [textTone, setTextTone] = useState<TextTone>(template?.textTone ?? "DARK");
  const [picked, setPicked] = useState<Picked>({});
  const [fileErrors, setFileErrors] = useState<Partial<Record<Frame, string>>>({});
  const [nameError, setNameError] = useState<string>();

  const save = useMutation({
    mutationFn: () => {
      const body = { name: name.trim(), textTone };
      if (template) {
        return unwrap(
          api.PUT("/admin/poster-templates/{id}", { params: { path: { id: template.id } }, body }),
        );
      }
      const form = new FormData();
      form.append("name", body.name);
      form.append("textTone", textTone);
      for (const frame of FRAME_KEYS) form.append(frame, picked[frame]!.file);
      return unwrap(
        api.POST("/admin/poster-templates", {
          body: { ...body, portrait: "", square: "" },
          bodySerializer: () => form,
        }),
      );
    },
    onSuccess: (saved) => {
      toast({ tone: "success", title: savedMessage(saved.name) });
      client.invalidateQueries({ queryKey: templatesKey });
      onClose();
    },
  });

  // V-01
  const pick = async (frame: Frame, file: File) => {
    const valid = await isValidPng(file, FRAMES[frame]);
    setFileErrors((e) => ({
      ...e,
      [frame]: valid ? undefined : requireMsg("MSG-A20-01").body,
    }));
    if (valid) setPicked((p) => ({ ...p, [frame]: { file, url: URL.createObjectURL(file) } }));
  };

  const submit = () => {
    const missingName = !name.trim();
    setNameError(missingName ? "Nhập tên mẫu." : undefined);
    const missing = template ? [] : FRAME_KEYS.filter((f) => !picked[f]);
    setFileErrors((e) => ({
      ...e,
      ...Object.fromEntries(missing.map((f) => [f, e[f] ?? "Chọn ảnh nền."])),
    }));
    if (!missingName && missing.length === 0) save.mutate();
  };

  const urls: Record<Frame, string | null | undefined> = {
    portrait: picked.portrait?.url ?? template?.backgroundPortraitUrl,
    square: picked.square?.url ?? template?.backgroundSquareUrl,
  };

  return (
    <Dialog
      open
      size="lg"
      dismissible={false}
      onOpenChange={(open) => !open && onClose()}
      title={template ? `Sửa mẫu “${template.name}”` : "Thêm mẫu poster"}
      description={
        template
          ? "Poster người chơi đã tải về không đổi."
          : "Mẫu mới ở trạng thái Tắt. Bật ở danh sách khi muốn dùng trên app."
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
      <div className={styles.dialog}>
        <div className={styles.stack}>
          {isBusinessError(save.error) && (
            <Banner tone="danger">{errorMessageOf(save.error)}</Banner>
          )}
          <Input
            name="name"
            label="Tên mẫu"
            required
            maxLength={TEMPLATE_NAME_MAX}
            autoComplete="off"
            hint={`Người chơi thấy tên này. Tối đa ${TEMPLATE_NAME_MAX} ký tự.`}
            error={nameError}
            value={name}
            onChange={(e) => {
              setName(e.target.value);
              setNameError(undefined);
            }}
          />
          {!template &&
            FRAME_KEYS.map((frame) => (
              <FilePicker
                key={frame}
                label={`Ảnh nền ${FRAMES[frame].label.toLowerCase()}`}
                hint={`PNG ${FRAMES[frame].width} × ${FRAMES[frame].height}, tối đa ${FRAMES[frame].maxMb} MB.`}
                fileName={picked[frame]?.file.name}
                error={fileErrors[frame]}
                onPick={(file) => pick(frame, file)}
              />
            ))}
          <div className={styles.tone}>
            <span className={fieldStyles.label}>Màu chữ</span>
            <RadioGroup
              aria-label="Màu chữ"
              value={textTone}
              onValueChange={(v) => setTextTone(v as TextTone)}
              options={TEXT_TONES}
            />
          </div>
        </div>
        <div className={styles.previews}>
          {FRAME_KEYS.map((frame) => (
            <PosterPreview
              key={frame}
              frame={frame}
              textTone={textTone}
              backgroundUrl={urls[frame]}
              label={`Xem trước ${FRAMES[frame].label.toLowerCase()}`}
            />
          ))}
        </div>
      </div>
      {FRAME_KEYS.map((frame) => (
        <RevokeUrl key={frame} url={picked[frame]?.url} />
      ))}
    </Dialog>
  );
}

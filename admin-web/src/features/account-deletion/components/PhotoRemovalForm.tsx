"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import { useId, useState } from "react";
import { useForm } from "react-hook-form";
import { z } from "zod";
import { isConnectionError } from "@/lib/http";
import { Banner, Button, fieldStyles, Icon, Input, Textarea } from "@/components/ui";
import { sendPhotoRemoval } from "@/features/account-deletion/api";
import { deletionMsg, errorMessageOf } from "@/features/account-deletion/messages";
import styles from "./delete-account.module.css";

const MAX_PHOTOS = 3;
const MAX_PHOTO_BYTES = 10 * 1024 * 1024;
const PHOTO_TYPES = ["image/jpeg", "image/png"];

// V-01, V-03
const schema = z.object({
  email: z
    .string()
    .trim()
    .min(1, deletionMsg("emailInvalid").body)
    .pipe(z.email(deletionMsg("emailInvalid").body)),
  description: z
    .string()
    .trim()
    .min(10, deletionMsg("descriptionShort").body)
    .max(500, deletionMsg("descriptionLong").body),
});
type Values = z.infer<typeof schema>;

/** ADM-24 A1: yêu cầu gỡ ảnh có mặt mình, vào hàng chờ gỡ ảnh của ADM-15. */
export function PhotoRemovalForm({ onBack }: { onBack: () => void }) {
  const photoId = useId();
  const [requestId] = useState(() => crypto.randomUUID());
  const [photos, setPhotos] = useState<File[]>([]);
  const [photoError, setPhotoError] = useState(false);
  const form = useForm<Values>({
    resolver: zodResolver(schema),
    defaultValues: { email: "", description: "" },
  });
  const { errors } = form.formState;
  const send = useMutation({ mutationFn: sendPhotoRemoval, meta: { connectionErrorOnly: true } });

  // V-04
  const addPhotos = (files: File[]) => {
    const valid = files.every((f) => PHOTO_TYPES.includes(f.type) && f.size <= MAX_PHOTO_BYTES);
    setPhotoError(!valid);
    if (valid) setPhotos((current) => [...current, ...files].slice(0, MAX_PHOTOS));
  };

  if (send.isSuccess) {
    const msg = deletionMsg("removalSent");
    return (
      <section className={styles.card}>
        <h1 className={styles.title}>{msg.title}</h1>
        <p className={styles.text} role="status">
          {msg.body}
        </p>
        <Button variant="secondary" block onClick={onBack}>
          Quay lại
        </Button>
      </section>
    );
  }

  return (
    <section className={styles.card}>
      <h1 className={styles.title}>Yêu cầu gỡ ảnh có mặt tôi</h1>
      <p className={styles.text}>
        Ảnh được ẩn khỏi album và chi tiết tem của mọi thành viên. Bạn không cần có tài khoản
        GoTogether.
      </p>
      <form
        className={styles.form}
        noValidate
        onSubmit={form.handleSubmit((v) => send.mutate({ ...v, requestId, photos }))}
      >
        <Input
          label="Email liên hệ"
          type="email"
          autoComplete="email"
          maxLength={254}
          required
          hint="Chúng tôi trả lời qua email này."
          error={errors.email?.message}
          {...form.register("email")}
        />
        <Textarea
          label="Mô tả ảnh"
          rows={4}
          required
          hint="Tên nhóm, địa điểm, ngày chụp, bạn đứng ở đâu trong ảnh."
          error={errors.description?.message}
          {...form.register("description")}
        />
        <div className={styles.photos}>
          <span className={fieldStyles.label}>Ảnh minh họa (không bắt buộc)</span>
          {photos.map((photo, i) => (
            <span key={`${photo.name}-${i}`} className={styles.photo}>
              <Icon name="image" size={20} />
              <span className={styles.photoName}>{photo.name}</span>
              <Button
                variant="ghost"
                size="sm"
                icon="close"
                iconOnly
                aria-label={`Bỏ ảnh ${photo.name}`}
                onClick={() => setPhotos(photos.filter((_, n) => n !== i))}
              />
            </span>
          ))}
          {photos.length < MAX_PHOTOS && (
            <label htmlFor={photoId} className={styles.addPhoto}>
              <Icon name="plus" size={20} />
              Thêm ảnh
              <input
                id={photoId}
                type="file"
                accept={PHOTO_TYPES.join(",")}
                multiple
                onChange={(e) => {
                  addPhotos([...(e.target.files ?? [])]);
                  e.target.value = "";
                }}
              />
            </label>
          )}
          <span
            className={photoError ? fieldStyles.error : fieldStyles.hint}
            role={photoError ? "alert" : undefined}
          >
            {photoError
              ? deletionMsg("photoInvalid").body
              : `Tối đa ${MAX_PHOTOS} ảnh JPG hoặc PNG, mỗi ảnh không quá 10 MB.`}
          </span>
        </div>
        {send.error && !isConnectionError(send.error) && (
          <Banner tone="danger">{errorMessageOf(send.error)}</Banner>
        )}
        <Button type="submit" block loading={send.isPending}>
          Gửi yêu cầu
        </Button>
        <Button variant="ghost" block disabled={send.isPending} onClick={onBack}>
          Quay lại
        </Button>
      </form>
    </section>
  );
}

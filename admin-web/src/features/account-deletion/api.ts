import { api, unwrap, type Schema } from "@/lib/api/client";
import { shrinkPhoto } from "./shrink-photo";

export type DeletionSummary = Schema<"WebDeletionSummary">;

/** AC-01: gửi mã xác nhận. Kết quả như nhau dù email có tài khoản hay không (E1). */
export const sendDeletionCode = (email: string) =>
  unwrap(api.POST("/public/account-deletion/code", { body: { email } }));

export const verifyDeletionCode = (email: string, code: string) =>
  unwrap(api.POST("/public/account-deletion/verify", { body: { email, code } }));

/** AC-02. */
export const confirmDeletion = (token: string) =>
  unwrap(api.POST("/public/account-deletion/confirm", { body: { token } }));

export interface PhotoRemovalInput {
  /** Gửi lại cùng mã thì máy chủ không tạo thêm yêu cầu. */
  requestId: string;
  email: string;
  description: string;
  photos: File[];
}

/** A1: yêu cầu gỡ ảnh có mặt mình. */
export async function sendPhotoRemoval({
  requestId,
  email,
  description,
  photos,
}: PhotoRemovalInput): Promise<void> {
  const form = new FormData();
  form.append("requestId", requestId);
  form.append("email", email);
  form.append("description", description);
  for (const photo of await Promise.all(photos.map(shrinkPhoto))) form.append("photos", photo);
  await unwrap(
    api.POST("/public/photo-removal-requests", {
      body: { requestId, email, description },
      bodySerializer: () => form,
    }),
  );
}

/** A2: gửi mã để yêu cầu bản sao dữ liệu. */
export const sendExportCode = (email: string) =>
  unwrap(api.POST("/public/data-export/code", { body: { email } }));

/** A2: mã đúng thì nhận yêu cầu ngay, trả hạn gửi link tải. */
export const requestExport = (email: string, code: string) =>
  unwrap(api.POST("/public/data-export/verify", { body: { email, code } }));

/** AC-03: tải tệp bằng mã trong link. */
export const downloadExport = (token: string) =>
  unwrap<Blob>(api.POST("/public/data-export/file", { body: { token }, parseAs: "blob" }));

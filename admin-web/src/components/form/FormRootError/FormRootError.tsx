import type { FieldErrors, FieldValues } from "react-hook-form";
import { Banner } from "@/components/ui";

/**
 * Lỗi chung của form (không thuộc ô nào) do `applyApiErrorToForm` gắn vào `root.server`, đặt ngay
 * trên các nút của form. Không có lỗi thì không chiếm chỗ.
 */
export function FormRootError<T extends FieldValues>({ errors }: { errors: FieldErrors<T> }) {
  const message = errors.root?.server?.message;
  return message ? <Banner tone="danger">{message}</Banner> : null;
}

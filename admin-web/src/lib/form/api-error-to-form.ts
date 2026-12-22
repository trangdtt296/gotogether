import type { FieldPath, FieldValues, UseFormSetError } from "react-hook-form";
import { ApiError } from "@/lib/http";

/** Tên lỗi chung của form (không thuộc ô nào), hiện bằng `<FormRootError>`. */
export const FORM_ROOT_ERROR = "root.server" as const;

export interface ApiErrorToFormOptions<T extends FieldValues> {
  /** Tên các ô của form: lỗi backend trả theo ô (`errors[].field`) chỉ gắn vào ô có trong danh sách. */
  fields: readonly FieldPath<T>[];
  /** Mã MSG thuộc về một ô cụ thể, vd `{ "MSG-A23-02": "email" }` (email đã được dùng). */
  codeToField?: Partial<Record<string, FieldPath<T>>>;
}

/**
 * Đưa lỗi nghiệp vụ (4xx) của mutation vào form react-hook-form, dùng trong `onError`:
 * - lỗi theo ô của backend → dưới đúng ô;
 * - mã MSG khai báo ở `codeToField` → dưới ô đó;
 * - còn lại → lỗi chung của form ({@link FORM_ROOT_ERROR}).
 *
 * Mất mạng, 401, 403, 5xx đã xử lý chung ở `lib/query/query-client.ts` nên trả `false`, không gắn
 * vào form. Trả `true` khi đã gắn ít nhất một lỗi.
 */
export function applyApiErrorToForm<T extends FieldValues>(
  error: unknown,
  setError: UseFormSetError<T>,
  { fields, codeToField = {} }: ApiErrorToFormOptions<T>,
): boolean {
  if (!(error instanceof ApiError) || error.status >= 500 || [401, 403].includes(error.status)) {
    return false;
  }
  const known = new Set<string>(fields);
  let focused = false;
  const setField = (name: FieldPath<T>, message: string) => {
    setError(name, { type: "server", message }, { shouldFocus: !focused });
    focused = true;
  };

  const unmatched: string[] = [];
  for (const e of error.fieldErrors) {
    if (known.has(e.field)) setField(e.field as FieldPath<T>, e.message);
    else unmatched.push(e.message);
  }

  const message = error.displayMessage;
  const codeField = error.code ? codeToField[error.code] : undefined;
  if (codeField && message) setField(codeField, message);
  else if (!focused && message) unmatched.unshift(message);

  if (unmatched.length > 0) {
    setError(FORM_ROOT_ERROR as FieldPath<T>, { type: "server", message: unmatched.join(" ") });
  }
  return focused || unmatched.length > 0;
}

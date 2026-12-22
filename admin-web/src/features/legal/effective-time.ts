/**
 * Ô "Hiệu lực từ" nhập theo giờ Việt Nam (QĐ-50: UTC+7, không đổi giờ mùa hè), bất kể múi giờ máy
 * của admin. Giá trị ô `datetime-local` có dạng `YYYY-MM-DDTHH:mm`.
 */
const VN_OFFSET = "+07:00";
const VN_OFFSET_MS = 7 * 60 * 60 * 1000;

/** `2026-12-15T00:00` (giờ VN) → ISO UTC; sai định dạng thì `undefined`. */
export function vnLocalToIso(value: string): string | undefined {
  if (!/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/.test(value)) return undefined;
  const date = new Date(`${value}:00${VN_OFFSET}`);
  return Number.isNaN(date.getTime()) ? undefined : date.toISOString();
}

/** ISO / Date → giá trị ô `datetime-local` theo giờ VN. */
export function toVnLocal(value: string | Date): string {
  return new Date(new Date(value).getTime() + VN_OFFSET_MS).toISOString().slice(0, 16);
}

/** `dd/MM/yyyy HH:mm` giờ VN, cùng cách máy chủ điền `{thời điểm}` trong MSG-A26-04. */
export function formatVnDateTime(value: string | Date): string {
  const s = toVnLocal(value); // YYYY-MM-DDTHH:mm
  return `${s.slice(8, 10)}/${s.slice(5, 7)}/${s.slice(0, 4)} ${s.slice(11, 16)}`;
}

/** `dd/MM/yyyy` giờ VN. */
export const formatVnDate = (value: string | Date): string => formatVnDateTime(value).slice(0, 10);

/**
 * Gợi ý mặc định cho ô "Hiệu lực từ": 00:00 (giờ VN) ngày hôm sau; nếu phiên bản mới nhất còn chờ
 * hiệu lực thì 00:00 ngày sau ngày hiệu lực của bản đó (MSG-A26-04).
 */
export function suggestEffectiveAt(now: Date, earliest?: string | null): string {
  const base = earliest && new Date(earliest) > now ? new Date(earliest) : now;
  const day = toVnLocal(base).slice(0, 10);
  const next = new Date(`${day}T00:00:00${VN_OFFSET}`);
  next.setUTCDate(next.getUTCDate() + 1);
  return toVnLocal(next);
}

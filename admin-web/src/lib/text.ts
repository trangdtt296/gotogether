const strip = (text: string) =>
  text.normalize("NFD").replace(/\p{M}/gu, "").replace(/đ/gi, "d").toLowerCase();

/** oa, oe, uy mang dấu thanh ở chữ đầu hoặc chữ sau. */
const MOVABLE_TONE = /[òóỏõọ][ae]|o[àáảãạèéẻẽẹ]|[ùúủũụ]y|u[ỳýỷỹỵ]/g;

/** "uỳ" hoặc "ùy" thành `(?:ùy|uỳ)`. */
function bothTonePositions(pair: string): string {
  const [first, second] = strip(pair);
  const tone = pair.normalize("NFD").replace(/\P{M}/gu, "");
  return `(?:${`${first}${tone}${second}|${first}${second}${tone}`.normalize("NFC")})`;
}

/**
 * Tìm theo một phần chữ, không phân biệt hoa thường: từ khóa không dấu ra cả chữ có dấu,
 * từ khóa có dấu phải khớp đúng dấu, trừ hai kiểu đặt dấu của cùng một chữ ("thuỳ", "thùy").
 * Cùng quy tắc với `SearchText` của backend.
 */
export function textMatcher(keyword: string): (text: string) => boolean {
  const exact = keyword.trim().normalize("NFC").toLowerCase();
  const plain = strip(exact);
  if (plain === exact) return (text) => strip(text).includes(plain);

  const literal = exact.replace(/[\\.^$|?*+()[\]{}]/g, "\\$&");
  const pattern = new RegExp(literal.replace(MOVABLE_TONE, bothTonePositions), "u");
  return (text) => pattern.test(text.normalize("NFC").toLowerCase());
}

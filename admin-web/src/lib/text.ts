const strip = (text: string) =>
  text.normalize("NFD").replace(/\p{M}/gu, "").replace(/đ/gi, "d").toLowerCase();

/**
 * Tìm theo một phần chữ, không phân biệt hoa thường: từ khóa không dấu ra cả chữ có dấu,
 * từ khóa có dấu phải khớp đúng dấu. Cùng quy tắc với `SearchText` của backend.
 */
export function textMatcher(keyword: string): (text: string) => boolean {
  const exact = keyword.trim().normalize("NFC").toLowerCase();
  const plain = strip(exact);
  return plain === exact
    ? (text) => strip(text).includes(plain)
    : (text) => text.normalize("NFC").toLowerCase().includes(exact);
}

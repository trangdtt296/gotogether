const strip = (text: string) =>
  text.normalize("NFD").replace(/\p{M}/gu, "").replace(/đ/gi, "d").toLowerCase();

/** oa, oe, uy mang dấu thanh ở chữ đầu hoặc chữ sau. */
const MOVABLE_TONE = "[òóỏõọ][ae]|o[àáảãạèéẻẽẹ]|[ùúủũụ]y|u[ỳýỷỹỵ]";

/** Chữ chưa có dấu thanh và các chữ nó tìm được: "ă" ra "ă", "ằ"…; "a" ra thêm "â", "ấ"… */
const OPEN_LETTERS = new Map<string, string>([["d", "dđ"]]);
for (const family of ["aăâ", "eê", "i", "oôơ", "uư", "y"]) {
  const letters = [...family];
  const tones = letters.map((letter) =>
    ["", "\u0300", "\u0301", "\u0309", "\u0303", "\u0323"]
      .map((tone) => (letter + tone).normalize("NFC"))
      .join(""),
  );
  letters.forEach((letter, i) =>
    OPEN_LETTERS.set(letter, tones.slice(i, i === 0 ? undefined : i + 1).join("")),
  );
}
const OPEN_LETTER = new RegExp(`${MOVABLE_TONE}|[${[...OPEN_LETTERS.keys()].join("")}]`, "g");

/** "uỳ" hoặc "ùy" thành `(?:ùy|uỳ)`. */
function bothTonePositions(pair: string): string {
  const [first, second] = strip(pair);
  const tone = pair.normalize("NFD").replace(/\P{M}/gu, "");
  return `(?:${`${first}${tone}${second}|${first}${second}${tone}`.normalize("NFC")})`;
}

/**
 * Tìm theo một phần chữ, không phân biệt hoa thường: chữ chưa gõ dấu ra cả chữ có dấu
 * ("đăng" ra "Đặng"), chữ đã gõ dấu phải khớp đúng, trừ hai kiểu đặt dấu của cùng một chữ
 * ("thuỳ", "thùy").
 * Cùng quy tắc với `SearchText` của backend.
 */
export function textMatcher(keyword: string): (text: string) => boolean {
  const exact = keyword.trim().normalize("NFC").toLowerCase();
  const plain = strip(exact);
  if (plain === exact) return (text) => strip(text).includes(plain);

  const literal = exact.replace(/[\\.^$|?*+()[\]{}]/g, "\\$&");
  const pattern = new RegExp(
    literal.replace(OPEN_LETTER, (part) => {
      const open = OPEN_LETTERS.get(part);
      return open ? `[${open}]` : bothTonePositions(part);
    }),
    "u",
  );
  return (text) => pattern.test(text.normalize("NFC").toLowerCase());
}

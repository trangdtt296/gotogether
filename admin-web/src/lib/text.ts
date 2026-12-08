/** Chữ để so khớp khi tìm kiếm: bỏ dấu tiếng Việt, không phân biệt hoa thường. */
export const foldText = (text: string) =>
  text.normalize("NFD").replace(/\p{M}/gu, "").replace(/đ/gi, "d").toLowerCase();

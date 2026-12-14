/** Ngày của mùa là ngày lịch (yyyy-MM-dd), tính theo UTC để không lệch múi giờ. */
const DAY = 86_400_000;
const parse = (iso: string) => Date.parse(`${iso}T00:00:00Z`);

export const addDays = (iso: string, days: number) =>
  new Date(parse(iso) + days * DAY).toISOString().slice(0, 10);

/** dd/MM/yyyy */
export const formatDate = (iso: string) => iso.split("-").reverse().join("/");

/** BR-01, QĐ-75: ngày cuối của tuần cuối. */
export const seasonEndDate = (startDate: string, weeks: number) =>
  addDays(startDate, weeks * 7 - 1);

/** Ngày gợi ý cho mùa mới: ngay sau mùa cuối. */
export const suggestedStartDate = (lastEndDate: string) => addDays(lastEndDate, 1);

/** Ngày hôm nay theo giờ Việt Nam, dạng yyyy-MM-dd. */
export const today = () => new Date().toLocaleDateString("en-CA", { timeZone: "Asia/Ho_Chi_Minh" });

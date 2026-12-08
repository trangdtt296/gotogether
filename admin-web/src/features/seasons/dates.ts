/** Ngày của mùa là ngày lịch (yyyy-MM-dd), tính theo UTC để không lệch múi giờ. */
const DAY = 86_400_000;
const parse = (iso: string) => Date.parse(`${iso}T00:00:00Z`);

export const addDays = (iso: string, days: number) =>
  new Date(parse(iso) + days * DAY).toISOString().slice(0, 10);

/** dd/MM/yyyy */
export const formatDate = (iso: string) => iso.split("-").reverse().join("/");

export const isMonday = (iso: string) => new Date(parse(iso)).getUTCDay() === 1;

/** BR-01: kết thúc Chủ nhật tuần 12 (84 ngày). */
export const seasonEndDate = (startDate: string) => addDays(startDate, 83);

/** Thứ Hai gợi ý cho mùa mới: sau Chủ nhật của mùa cuối 1 tuần (BR-02). */
export const suggestedStartDate = (lastEndDate: string) => addDays(lastEndDate, 8);

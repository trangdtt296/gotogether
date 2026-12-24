/** Tính lịch trên chuỗi `YYYY-MM-DD`, dùng UTC nên không lệch ngày theo múi giờ của máy. */
const DAY = 86_400_000;
const parse = (iso: string) => new Date(`${iso}T00:00:00Z`);
const format = (d: Date) => d.toISOString().slice(0, 10);

export const addDays = (iso: string, n: number) => format(new Date(parse(iso).getTime() + n * DAY));

/** Ngày đầu của tháng cách `iso` n tháng. */
export function monthStart(iso: string, n = 0): string {
  const d = parse(iso);
  return format(new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth() + n, 1)));
}

/** Cùng ngày ở tháng cách n tháng; tháng đó ngắn hơn thì lấy ngày cuối tháng. */
export function addMonths(iso: string, n: number): string {
  const first = monthStart(iso, n);
  const last = addDays(monthStart(first, 1), -1);
  const same = addDays(first, Number(iso.slice(8)) - 1);
  return same < last ? same : last;
}

/** Các ô của một tháng, tuần bắt đầu Thứ Hai; `null` là ô trống trước ngày 1. */
export function monthCells(first: string): (string | null)[] {
  const blanks = (parse(first).getUTCDay() + 6) % 7;
  const days = Math.round((parse(monthStart(first, 1)).getTime() - parse(first).getTime()) / DAY);
  return [
    ...Array<null>(blanks).fill(null),
    ...Array.from({ length: days }, (_, i) => addDays(first, i)),
  ];
}

/** `2026-12-24` → `24/12/2026`. */
export const formatIsoDay = (iso: string) => iso.split("-").reverse().join("/");

/** Hôm nay theo giờ Việt Nam. */
export const todayVn = () =>
  new Date().toLocaleDateString("sv-SE", { timeZone: "Asia/Ho_Chi_Minh" });

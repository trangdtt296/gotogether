const dateTime = new Intl.DateTimeFormat("vi-VN", {
  dateStyle: "short",
  timeStyle: "short",
  timeZone: "Asia/Ho_Chi_Minh",
});
const day = new Intl.DateTimeFormat("vi-VN", {
  day: "2-digit",
  month: "2-digit",
  year: "numeric",
  timeZone: "Asia/Ho_Chi_Minh",
});
const number = new Intl.NumberFormat("vi-VN");

export const formatDateTime = (iso: string | Date) => dateTime.format(new Date(iso));
export const formatNumber = (n: number) => number.format(n);
/** dd/MM/yyyy theo giờ Việt Nam. */
const dayMonth = new Intl.DateTimeFormat("vi-VN", {
  day: "2-digit",
  month: "2-digit",
  timeZone: "Asia/Ho_Chi_Minh",
});
/** dd/MM theo giờ Việt Nam. */
export const formatDayMonth = (iso: string | Date) => dayMonth.format(new Date(iso));
export const formatDay = (iso: string | Date) => day.format(new Date(iso));

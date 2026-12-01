const dateTime = new Intl.DateTimeFormat("vi-VN", {
  dateStyle: "short",
  timeStyle: "short",
  timeZone: "Asia/Ho_Chi_Minh",
});
const number = new Intl.NumberFormat("vi-VN");

export const formatDateTime = (iso: string | Date) => dateTime.format(new Date(iso));
export const formatNumber = (n: number) => number.format(n);

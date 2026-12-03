// GENERATED FILE – không sửa tay. Nguồn: contracts/design/. Chạy: node scripts/gen-design-tokens.mjs
// Bộ icon nền tảng: lưới 24×24, nét 2px, đầu bo tròn; màu theo currentColor.

export type IconName = "bell" | "camera" | "check" | "chevron-right" | "clock" | "close" | "eye-off" | "eye" | "group" | "home" | "leaderboard" | "lock" | "mail" | "passport" | "pin" | "plus" | "profile" | "qr" | "search" | "settings" | "star" | "ticket" | "warning";

export const ICON_NAMES: readonly IconName[] = ["bell", "camera", "check", "chevron-right", "clock", "close", "eye-off", "eye", "group", "home", "leaderboard", "lock", "mail", "passport", "pin", "plus", "profile", "qr", "search", "settings", "star", "ticket", "warning"];

export const ICON_SHAPES: Record<IconName, React.ReactNode> = {
  "bell": <><path d="M6.5 10a5.5 5.5 0 0 1 11 0c0 4 1.5 5.5 1.5 5.5H5s1.5-1.5 1.5-5.5z" /><path d="M10 19a2.2 2.2 0 0 0 4 0" /></>,
  "camera": <><path d="M3.5 8.5h3l1.6-2.4h7.8L17.5 8.5h3V19h-17z" /><circle cx="12" cy="13.5" r="3.2" /></>,
  "check": <><path d="M4.5 12.5l4.5 4.5L19.5 6.5" /></>,
  "chevron-right": <><path d="M9.5 5.5 16 12l-6.5 6.5" /></>,
  "clock": <><circle cx="12" cy="12" r="8" /><path d="M12 7.5V12l3.2 2" /></>,
  "close": <><path d="M6 6l12 12M18 6L6 18" /></>,
  "eye-off": <><path d="M10.6 5.6c.46-.07.92-.1 1.4-.1 6 0 9.5 6.5 9.5 6.5a17.4 17.4 0 0 1-2.6 3.4" /><path d="M6.6 6.6C3.9 8.3 2.5 12 2.5 12S6 18.5 12 18.5c2 0 3.8-.7 5.4-1.8" /><path d="M9.9 9.9a3 3 0 0 0 4.2 4.2" /><path d="M3 3l18 18" /></>,
  "eye": <><path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z" /><circle cx="12" cy="12" r="3" /></>,
  "group": <><circle cx="9" cy="8" r="3.2" /><path d="M3 20c0-3.3 2.7-5.5 6-5.5s6 2.2 6 5.5" /><path d="M16 5.3a3.2 3.2 0 0 1 0 5.4" /><path d="M17.5 14.8c2 .7 3.5 2.6 3.5 5.2" /></>,
  "home": <><path d="M3.5 10.5 12 3.5l8.5 7" /><path d="M5.5 9.5V20h13V9.5" /><path d="M9.5 20v-5.5h5V20" /></>,
  "leaderboard": <><path d="M4 20V11h4v9" /><path d="M10 20V5h4v15" /><path d="M16 20v-6h4v6" /></>,
  "lock": <><rect x="5" y="10.5" width="14" height="9.5" rx="2.4" /><path d="M8.5 10.5V7.8a3.5 3.5 0 0 1 7 0v2.7" /><path d="M12 14.5v2" /></>,
  "mail": <><rect x="3" y="5.5" width="18" height="13" rx="2.5" /><path d="M3.5 7l8.5 6 8.5-6" /></>,
  "passport": <><rect x="5" y="3" width="14" height="18" rx="2.5" /><circle cx="12" cy="10" r="3" /><path d="M9 16.5h6" /></>,
  "pin": <><path d="M12 21s6.5-6.2 6.5-11a6.5 6.5 0 1 0-13 0C5.5 14.8 12 21 12 21z" /><circle cx="12" cy="10" r="2.4" /></>,
  "plus": <><path d="M12 5.5v13M5.5 12h13" /></>,
  "profile": <><circle cx="12" cy="8" r="3.5" /><path d="M4.5 20c0-3.6 3.4-6 7.5-6s7.5 2.4 7.5 6" /></>,
  "qr": <><rect x="4" y="4" width="6" height="6" rx="1.4" /><rect x="14" y="4" width="6" height="6" rx="1.4" /><rect x="4" y="14" width="6" height="6" rx="1.4" /><path d="M14 14h2.5v2.5M20 17.5V20h-2.5" /></>,
  "search": <><circle cx="11" cy="11" r="6" /><path d="M15.5 15.5 20 20" /></>,
  "settings": <><circle cx="12" cy="12" r="3" /><path d="M12 3.5v2.2M12 18.3v2.2M4.9 7.8l1.9 1.1M17.2 15.1l1.9 1.1M4.9 16.2l1.9-1.1M17.2 8.9l1.9-1.1" /></>,
  "star": <><path d="M12 3.5l2.7 5.6 6 .9-4.3 4.3 1 6-5.4-2.9-5.4 2.9 1-6L3.3 10l6-.9z" /></>,
  "ticket": <><path d="M3.5 8.5V6.5h17v2a2.5 2.5 0 0 0 0 7v2h-17v-2a2.5 2.5 0 0 0 0-7z" /><path d="M12 7.5v9" strokeDasharray="2 2.4" /></>,
  "warning": <><path d="M12 4.5 21 19.5H3z" /><path d="M12 10v4" /><circle cx="12" cy="17" r=".6" fill="currentColor" stroke="none" /></>,
};

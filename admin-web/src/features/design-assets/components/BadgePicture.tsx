import { StampPicture, type StampIconRef } from "@/components/stamps";
import { Icon, type IconName } from "@/components/ui";
import styles from "./assets.module.css";

/** Biểu tượng có sẵn theo mã, giống app (APP-26). */
const BUILT_IN: Record<string, IconName> = {
  FIRST_TRIP: "flash",
  PATHFINDER: "directions",
  BACKPACKER: "passport",
  FOUR_WEEK_STREAK: "calendar",
  THREE_CITIES: "pin",
  HARD_GOER: "lock",
  FULL_SEASON: "check",
};

export function BuiltInBadgeIcon({ code, size = 24 }: { code?: string; size?: 24 | 32 }) {
  return <Icon name={BUILT_IN[code ?? ""] ?? "star"} size={size} />;
}

/** Huy hiệu tròn như trên app: hình admin chọn, không có thì biểu tượng theo mã (BR-09). */
export function BadgePicture({
  icon,
  code,
  large,
}: {
  icon?: StampIconRef | null;
  code?: string;
  large?: boolean;
}) {
  return (
    <span className={styles.badge} data-large={large || undefined} aria-hidden>
      {icon ? (
        <StampPicture icon={icon} size={large ? 40 : 24} />
      ) : (
        <BuiltInBadgeIcon code={code} size={large ? 32 : 24} />
      )}
    </span>
  );
}

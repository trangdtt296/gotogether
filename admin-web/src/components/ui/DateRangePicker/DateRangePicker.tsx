"use client";

import { Popover } from "radix-ui";
import { useRef, useState } from "react";
import { Button } from "@/components/ui/Button/Button";
import { Icon } from "@/components/ui/Icon/Icon";
import { addDays, addMonths, formatIsoDay, monthCells, monthStart, todayVn } from "./calendar";
import styles from "./DateRangePicker.module.css";

export interface DateRange {
  /** `YYYY-MM-DD`; rỗng là chưa chọn. */
  from: string;
  to: string;
}

export interface DateRangePickerProps {
  id?: string;
  label: string;
  value: DateRange;
  /** Luôn nhận đủ hai ngày, hoặc cả hai rỗng khi bấm "Xóa ngày". */
  onChange: (value: DateRange) => void;
  /** Ngày cuối được chọn. */
  max?: string;
  className?: string;
}

const WEEKDAYS = ["T2", "T3", "T4", "T5", "T6", "T7", "CN"];

/**
 * Ô chọn khoảng ngày: một ô, một lịch 2 tháng. Bấm ngày đầu rồi ngày cuối (thứ tự nào cũng được,
 * bấm hai lần cùng một ngày là chọn đúng ngày đó). Đóng khi mới chọn một ngày thì giữ giá trị cũ.
 */
export function DateRangePicker({
  id,
  label,
  value,
  onChange,
  max,
  className,
}: DateRangePickerProps) {
  const [open, setOpen] = useState(false);
  /** Ngày bấm đầu tiên, đang chờ ngày thứ hai. */
  const [anchor, setAnchor] = useState<string | null>(null);
  /** Ngày đang trỏ tới bằng chuột hoặc bàn phím. */
  const [active, setActive] = useState("");
  /** Tháng bên trái. */
  const [view, setView] = useState(() => monthStart(todayVn(), -1));
  const content = useRef<HTMLDivElement>(null);

  const [from, to] = anchor
    ? [anchor, active || anchor].sort()
    : [value.from || value.to, value.to || value.from];

  const onOpenChange = (next: boolean) => {
    if (next) {
      const today = todayVn();
      const end = value.to || value.from || (max && max < today ? max : today);
      const start = value.from || end;
      setActive(end);
      // Tháng của ngày cuối nằm bên phải; khoảng dài hơn 2 tháng thì mở ở ngày đầu
      setView(start < monthStart(end, -1) ? monthStart(start) : monthStart(end, -1));
      setAnchor(null);
    }
    setOpen(next);
  };

  const pick = (day: string) => {
    if (!anchor) {
      setAnchor(day);
      setActive(day);
      return;
    }
    const [first, last] = [anchor, day].sort();
    onChange({ from: first!, to: last! });
    setOpen(false);
  };

  const focusDay = (day: string) =>
    content.current?.querySelector<HTMLButtonElement>(`[data-day="${day}"]`)?.focus();

  const onKeyDown = (e: React.KeyboardEvent) => {
    const day = (e.target as HTMLElement).dataset.day;
    if (!day) return;
    const moves: Record<string, () => string> = {
      ArrowLeft: () => addDays(day, -1),
      ArrowRight: () => addDays(day, 1),
      ArrowUp: () => addDays(day, -7),
      ArrowDown: () => addDays(day, 7),
      PageUp: () => addMonths(day, -1),
      PageDown: () => addMonths(day, 1),
    };
    const move = moves[e.key];
    if (!move) return;
    e.preventDefault();
    let next = move();
    if (max && next > max) next = max;
    setActive(next);
    if (next < view) setView(monthStart(next));
    else if (next >= monthStart(view, 2)) setView(monthStart(next, -1));
    // Đợi lịch vẽ tháng mới rồi mới đặt focus
    requestAnimationFrame(() => focusDay(next));
  };

  const text =
    value.from && value.to
      ? value.from === value.to
        ? formatIsoDay(value.from)
        : `${formatIsoDay(value.from)} – ${formatIsoDay(value.to)}`
      : value.from
        ? `Từ ${formatIsoDay(value.from)}`
        : value.to
          ? `Đến ${formatIsoDay(value.to)}`
          : "";
  const visible = [view, monthStart(view, 1)];
  // Một ngày trong lịch luôn nhận được Tab, kể cả khi ngày đang trỏ ở tháng khác
  const tabStop = active >= view && active < monthStart(view, 2) ? active : view;

  return (
    <Popover.Root open={open} onOpenChange={onOpenChange}>
      <Popover.Trigger
        id={id}
        type="button"
        className={[styles.trigger, className ?? ""].join(" ")}
        aria-label={`${label}: ${text || "chưa chọn"}`}
        data-placeholder={text ? undefined : ""}
      >
        <span className={styles.value}>{text || "Từ ngày – đến ngày"}</span>
        <Icon name="calendar" size={16} />
      </Popover.Trigger>
      <Popover.Portal>
        <Popover.Content
          ref={content}
          className={styles.content}
          align="start"
          sideOffset={4}
          collisionPadding={16}
          aria-label={label}
          onKeyDown={onKeyDown}
          onOpenAutoFocus={(e) => {
            e.preventDefault();
            focusDay(tabStop);
          }}
        >
          <div className={styles.months}>
            <button
              type="button"
              className={`${styles.nav} ${styles.prev}`}
              aria-label="Tháng trước"
              onClick={() => setView(monthStart(view, -1))}
            >
              <Icon name="chevron-right" size={16} />
            </button>
            <button
              type="button"
              className={`${styles.nav} ${styles.next}`}
              aria-label="Tháng sau"
              disabled={!!max && monthStart(view, 2) > max}
              onClick={() => setView(monthStart(view, 1))}
            >
              <Icon name="chevron-right" size={16} />
            </button>
            {visible.map((first) => (
              <MonthGrid
                key={first}
                first={first}
                from={from ?? ""}
                to={to ?? ""}
                max={max}
                tabStop={tabStop}
                onPick={pick}
                onPoint={setActive}
              />
            ))}
          </div>
          <div className={styles.footer}>
            <span aria-live="polite">{anchor ? "Chọn ngày kết thúc" : "Chọn ngày bắt đầu"}</span>
            {text && (
              <Button
                variant="ghost"
                size="sm"
                onClick={() => {
                  onChange({ from: "", to: "" });
                  setOpen(false);
                }}
              >
                Xóa ngày
              </Button>
            )}
          </div>
        </Popover.Content>
      </Popover.Portal>
    </Popover.Root>
  );
}

function MonthGrid({
  first,
  from,
  to,
  max,
  tabStop,
  onPick,
  onPoint,
}: {
  first: string;
  from: string;
  to: string;
  max?: string;
  tabStop: string;
  onPick: (day: string) => void;
  onPoint: (day: string) => void;
}) {
  const title = `Tháng ${Number(first.slice(5, 7))}/${first.slice(0, 4)}`;
  const today = todayVn();
  return (
    <div role="group" aria-label={title}>
      <p className={styles.title}>{title}</p>
      <div className={styles.grid}>
        {WEEKDAYS.map((d) => (
          <span key={d} className={styles.weekday} aria-hidden>
            {d}
          </span>
        ))}
        {monthCells(first).map((day, i) =>
          day === null ? (
            <span key={`blank-${i}`} />
          ) : (
            <button
              key={day}
              type="button"
              data-day={day}
              className={[
                styles.day,
                from && day >= from && day <= to ? styles.inRange : "",
                day === from ? styles.start : "",
                day === to ? styles.end : "",
                day === today ? styles.today : "",
              ].join(" ")}
              aria-label={formatIsoDay(day)}
              aria-pressed={day === from || day === to}
              tabIndex={day === tabStop ? 0 : -1}
              disabled={!!max && day > max}
              onClick={() => onPick(day)}
              onMouseEnter={() => onPoint(day)}
            >
              <span>{Number(day.slice(8))}</span>
            </button>
          ),
        )}
      </div>
    </div>
  );
}

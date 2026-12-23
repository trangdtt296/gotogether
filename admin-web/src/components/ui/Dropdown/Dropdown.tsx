"use client";

import { Select as RadixSelect } from "radix-ui";
import { useRef, useState } from "react";
import { Icon } from "@/components/ui/Icon/Icon";
import styles from "./Dropdown.module.css";

export interface SelectOption {
  value: string;
  label: string;
  disabled?: boolean;
}

export interface DropdownProps extends Omit<
  React.ButtonHTMLAttributes<HTMLButtonElement>,
  "value" | "onChange"
> {
  options: SelectOption[];
  value: string;
  onValueChange: (value: string) => void;
  /** Chữ khi chưa chọn. */
  placeholder?: string;
  /** Chữ trong danh sách khi không có mục nào (vd đang tải, chưa có dữ liệu). */
  emptyText?: string;
  /** Cho chọn lại "chưa chọn" (vd "Tất cả" ở bộ lọc): placeholder thành một mục trong danh sách. */
  clearable?: boolean;
  /** Chọn xong không trả focus về nút (vd trình soạn thảo giữ con trỏ trong văn bản). */
  keepFocusOutside?: boolean;
  ref?: React.Ref<HTMLButtonElement>;
}

/** Radix không cho mục có giá trị rỗng. */
const EMPTY = "__empty__";
/** Dòng chữ khi danh sách rỗng: không chọn được, chỉ để không mở ra khung trắng. */
const NO_OPTIONS = "__no_options__";

/**
 * Ô chọn của Web admin (thay `<select>` của trình duyệt): Radix Select nên vẫn dùng được bàn phím,
 * gõ chữ để nhảy tới mục, trình đọc màn hình. Có nhãn / lỗi thì dùng `Select`.
 */
export function Dropdown({
  options,
  value,
  onValueChange,
  placeholder,
  emptyText = "Chưa có lựa chọn nào",
  clearable,
  keepFocusOutside,
  className,
  disabled,
  ref,
  ...rest
}: DropdownProps) {
  const [open, setOpen] = useState(false);
  // Đóng bằng chuột thì không trả focus về ô (viền focus ở lại); bàn phím thì trả như thường
  const closedByPointer = useRef(false);
  const markPointer = () => {
    closedByPointer.current = true;
  };
  const markKeyboard = () => {
    closedByPointer.current = false;
  };
  const items =
    clearable && placeholder ? [{ value: EMPTY, label: placeholder }, ...options] : options;
  return (
    <RadixSelect.Root
      open={open}
      onOpenChange={setOpen}
      value={value || (clearable ? EMPTY : "")}
      onValueChange={(v) => onValueChange(v === EMPTY ? "" : v)}
      disabled={disabled}
    >
      <RadixSelect.Trigger ref={ref} className={[styles.trigger, className].join(" ")} {...rest}>
        <span className={styles.value}>
          <RadixSelect.Value placeholder={placeholder} />
        </span>
        <Icon name="chevron-right" size={16} className={styles.chevron} />
      </RadixSelect.Trigger>
      <RadixSelect.Portal>
        <RadixSelect.Content
          className={styles.content}
          position="popper"
          sideOffset={4}
          onPointerDownOutside={(e) => {
            markPointer();
            // Đóng sau khi cú bấm xử lý xong: đóng ngay thì khung chứa (popover, drawer) bỏ qua cú bấm kế
            e.preventDefault();
            setTimeout(() => setOpen(false));
          }}
          onPointerUp={markPointer}
          onKeyDown={markKeyboard}
          onCloseAutoFocus={(e) => {
            if (keepFocusOutside || closedByPointer.current) e.preventDefault();
            markKeyboard();
          }}
        >
          <RadixSelect.Viewport className={styles.viewport}>
            {items.length === 0 && (
              <RadixSelect.Item value={NO_OPTIONS} disabled className={styles.noOptions}>
                <RadixSelect.ItemText>{emptyText}</RadixSelect.ItemText>
              </RadixSelect.Item>
            )}
            {items.map((o) => (
              <RadixSelect.Item
                key={o.value}
                value={o.value}
                disabled={o.disabled}
                className={styles.item}
              >
                <RadixSelect.ItemText>{o.label}</RadixSelect.ItemText>
                <RadixSelect.ItemIndicator>
                  <Icon name="check" size={16} />
                </RadixSelect.ItemIndicator>
              </RadixSelect.Item>
            ))}
          </RadixSelect.Viewport>
        </RadixSelect.Content>
      </RadixSelect.Portal>
    </RadixSelect.Root>
  );
}

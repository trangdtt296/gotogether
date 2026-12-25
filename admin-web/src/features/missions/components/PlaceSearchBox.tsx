"use client";

import { useQuery } from "@tanstack/react-query";
import { useEffect, useId, useRef, useState } from "react";
import { Spinner } from "@/components/ui";
import { fieldStyles } from "@/components/ui";
import { missionQueryKeys } from "@/features/missions/types";
import { api, unwrap, type Schema } from "@/lib/api/client";
import styles from "./missions.module.css";

type Place = Schema<"PlaceResponse">;

export interface PickedPlace {
  latitude: number;
  longitude: number;
  /** Tên và địa chỉ để điền ô "Tên địa điểm". */
  label: string;
  /** Kết quả là đường / khu vực: tọa độ chỉ gần đúng. */
  approximate: boolean;
}

const MIN_CHARS = 3;
const DEBOUNCE_MS = 400;

/**
 * Ô tìm địa điểm theo tên (ADM-04): gõ tên quán / địa chỉ, chọn một gợi ý để đặt tọa độ. Kết quả ưu
 * tiên vùng thành phố đang chọn. Dịch vụ tắt hoặc lỗi thì chỉ còn bấm lên bản đồ.
 */
export function PlaceSearchBox({
  cityId,
  disabled,
  onPick,
}: {
  cityId: number | undefined;
  disabled?: boolean;
  onPick: (place: PickedPlace) => void;
}) {
  const listId = useId();
  const [text, setText] = useState("");
  const [term, setTerm] = useState("");
  const [open, setOpen] = useState(false);
  const [picking, setPicking] = useState(false);
  const [active, setActive] = useState(-1);
  const rootRef = useRef<HTMLDivElement>(null);

  // Chờ người dùng gõ xong rồi mới tìm (tiết kiệm hạn mức của dịch vụ tìm kiếm)
  useEffect(() => {
    const t = setTimeout(() => setTerm(text.trim()), DEBOUNCE_MS);
    return () => clearTimeout(t);
  }, [text]);

  const enabled = term.length >= MIN_CHARS && Boolean(cityId) && !disabled;
  const search = useQuery({
    queryKey: [...missionQueryKeys.all, "places", cityId, term],
    queryFn: () =>
      unwrap(api.GET("/admin/missions/places", { params: { query: { q: term, cityId } } })),
    enabled,
    staleTime: 5 * 60_000,
    retry: false,
  });

  useEffect(() => {
    const close = (e: MouseEvent) => {
      if (!rootRef.current?.contains(e.target as Node)) setOpen(false);
    };
    document.addEventListener("mousedown", close);
    return () => document.removeEventListener("mousedown", close);
  }, []);

  const items = search.data?.items ?? [];

  const pick = async (p: Place) => {
    setPicking(true);
    try {
      let { latitude, longitude } = p;
      if (latitude == null || longitude == null) {
        const detail = await unwrap(
          api.GET("/admin/missions/places/{placeId}", { params: { path: { placeId: p.id } } }),
        );
        latitude = detail.latitude;
        longitude = detail.longitude;
      }
      if (latitude == null || longitude == null) return;
      const label = p.address && !p.address.startsWith(p.name) ? `${p.name}, ${p.address}` : p.name;
      onPick({ latitude, longitude, label: label.slice(0, 255), approximate: p.approximate });
      setOpen(false);
      setText("");
      setTerm("");
    } catch {
      // Không lấy được tọa độ: giữ danh sách, người dùng chọn mục khác hoặc bấm lên bản đồ
    } finally {
      setPicking(false);
    }
  };

  const onKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === "Escape") setOpen(false);
    else if (e.key === "ArrowDown" && items.length) {
      e.preventDefault();
      setOpen(true);
      setActive((i) => Math.min(i + 1, items.length - 1));
    } else if (e.key === "ArrowUp" && items.length) {
      e.preventDefault();
      setActive((i) => Math.max(i - 1, 0));
    } else if (e.key === "Enter") {
      e.preventDefault();
      const item = items[active];
      if (item) void pick(item);
    }
  };

  const unavailable = enabled && search.data && !search.data.available;
  const failed = enabled && search.isError;
  const showEmpty =
    enabled &&
    !search.isFetching &&
    search.data?.available &&
    items.length === 0 &&
    term === text.trim();

  return (
    <div className={styles.placeSearch} ref={rootRef}>
      <label htmlFor={`${listId}-input`} className={fieldStyles.label}>
        Tìm địa điểm
      </label>
      <div className={styles.placeInputWrap}>
        <input
          id={`${listId}-input`}
          className={fieldStyles.control}
          type="search"
          autoComplete="off"
          maxLength={100}
          placeholder={cityId ? "Gõ tên quán hoặc địa chỉ" : "Chọn thành phố trước"}
          disabled={disabled || !cityId}
          value={text}
          role="combobox"
          aria-expanded={open && items.length > 0}
          aria-controls={listId}
          aria-autocomplete="list"
          onChange={(e) => {
            setText(e.target.value);
            setOpen(true);
            setActive(-1);
          }}
          onFocus={() => setOpen(true)}
          onKeyDown={onKeyDown}
        />
        {(search.isFetching || picking) && (
          <span className={styles.placeSpinner}>
            <Spinner size={16} />
          </span>
        )}
      </div>
      {open && items.length > 0 && (
        <ul className={styles.placeList} id={listId} role="listbox">
          {items.map((p, i) => (
            <li key={p.id} role="option" aria-selected={i === active}>
              <button
                type="button"
                className={styles.placeItem}
                data-active={i === active || undefined}
                disabled={picking}
                onMouseEnter={() => setActive(i)}
                onClick={() => void pick(p)}
              >
                <strong>{p.name}</strong>
                {p.address && p.address !== p.name && <span>{p.address}</span>}
              </button>
            </li>
          ))}
        </ul>
      )}
      {(unavailable || failed) && (
        <p className={styles.note}>
          Chưa tìm được địa điểm lúc này. Bấm trực tiếp lên bản đồ để chọn.
        </p>
      )}
      {showEmpty && (
        <p className={styles.note}>
          Không thấy kết quả trong thành phố đã chọn. Thử gõ thêm tên đường hoặc quận.
        </p>
      )}
    </div>
  );
}

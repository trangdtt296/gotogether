import type { Draft } from "@/features/schedule/draft";

const KEY = "gotogether.admin.schedule-draft";

export interface SavedDraft {
  seasonId: number;
  cityId: number;
  draft: Draft;
}

/**
 * Giữ thay đổi chưa lưu của lưới trong tab (sessionStorage) để rời màn (vd sang ADM-04 sửa nhiệm
 * vụ) rồi quay lại không mất. Mất khi đóng tab; xóa khi lưu xong hoặc không còn thay đổi.
 */
export function loadDraft(): SavedDraft | null {
  try {
    const saved = JSON.parse(sessionStorage.getItem(KEY) ?? "null") as SavedDraft | null;
    return saved && saved.seasonId && saved.cityId && saved.draft ? saved : null;
  } catch {
    return null;
  }
}

export function storeDraft(seasonId: number | null, cityId: number | null, draft: Draft) {
  try {
    if (seasonId === null || cityId === null || Object.keys(draft).length === 0) {
      sessionStorage.removeItem(KEY);
    } else {
      sessionStorage.setItem(KEY, JSON.stringify({ seasonId, cityId, draft }));
    }
  } catch {
    // Trình duyệt chặn lưu trữ: chỉ mất khả năng khôi phục, màn vẫn dùng được
  }
}

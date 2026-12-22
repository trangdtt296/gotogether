import type { Schema } from "@/lib/api/client";

/** Số đến hạn hoặc đã dọn từng loại (ADM-22 BR-06). */
export type DueData = Schema<"DueDataResponse">;
/** Ô “Việc cần làm” ở ADM-02 (BR-06). */
export type AdminTodo = Schema<"AdminTodoResponse">;

export const operationsQueryKeys = {
  dueData: ["admin", "due-data"] as const,
  todo: ["admin", "dashboard", "todo"] as const,
};

/** Tab “Dọn dữ liệu” ở ADM-22; ADM-02 mở thẳng tab này. */
export const DUE_DATA_TAB = "DUE_DATA";
export const DUE_DATA_HREF = `/settings?tab=${DUE_DATA_TAB}`;

export const totalOf = (d: DueData) => d.accounts + d.logs + d.checkinLocations + d.notifications;

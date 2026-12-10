import { COMMON_MSG, msgButtons, requireMsg } from "@/lib/messages";

/**
 * Chữ giao diện của bảng / bộ lọc / phân trang dùng chung. Chữ có trong danh mục MSG thì lấy từ
 * MSG; câu "không có kết quả" riêng của từng màn (vd MSG-A16-03, MSG-A25-01) truyền qua
 * `DataTable.noResultMessage`.
 */
export const DATA_TEXT = {
  retry: msgButtons(requireMsg(COMMON_MSG.network))[0] ?? "",
  noResultTitle: "Không có kết quả phù hợp",
  filteringBy: (labels: string[]) => `Đang lọc theo: ${labels.join(", ")}.`,
  clearFilters: "Xóa lọc",
  selectAll: "Chọn tất cả",
  selectRow: "Chọn hàng",
  selected: (count: number) => `Đã chọn ${count}`,
  clearSelection: "Bỏ chọn",
  bulkActions: "Thao tác hàng loạt",
  filters: "Bộ lọc",
  search: "Tìm kiếm",
  moreFilters: "Thêm bộ lọc",
  moreFiltersActive: (count: number) => `Thêm bộ lọc (${count} đang áp dụng)`,
  fewerFilters: "Thu gọn bộ lọc",
  all: "Tất cả",
  actions: "Thao tác",
} as const;

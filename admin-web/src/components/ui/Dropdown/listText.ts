/** Trạng thái tải của danh sách đổ vào ô chọn (dùng thẳng kết quả `useQuery`). */
export interface ListState {
  isPending: boolean;
  isError: boolean;
}

/** `placeholder` của ô chọn lấy danh sách từ máy chủ, vd "Chọn thành phố". */
export const listPlaceholder = (list: ListState, choose: string) =>
  list.isPending ? "Đang tải…" : choose;

/** `emptyText` của ô chọn: chỉ nói "chưa có" khi đã tải xong, không nhầm với đang tải / lỗi. */
export const listEmptyText = (list: ListState, none: string) =>
  list.isPending ? "Đang tải…" : list.isError ? "Không tải được danh sách" : none;

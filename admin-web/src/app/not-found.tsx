import { NotFoundState } from "@/components/feedback/NotFoundState";

export const metadata = { title: "Không tìm thấy trang – GoTogether Admin" };

/** Địa chỉ không có trong Web admin. */
export default function NotFound() {
  return (
    <main>
      <NotFoundState fullPage />
    </main>
  );
}

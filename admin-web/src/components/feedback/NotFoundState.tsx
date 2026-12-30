import Link from "next/link";
import button from "@/components/ui/Button/Button.module.css";
import { EmptyState } from "@/components/ui/EmptyState/EmptyState";

/** Nội dung trang 404: vì sao không thấy và đường quay lại. */
export function NotFoundState() {
  return (
    <EmptyState
      title="Không tìm thấy trang"
      description="Đường dẫn có thể bị sai hoặc trang đã được gỡ. Bạn kiểm tra lại đường dẫn hoặc về trang chính nhé."
      action={
        <Link href="/" className={`${button.btn} ${button.primary} ${button.md}`}>
          Về trang chính
        </Link>
      }
    />
  );
}

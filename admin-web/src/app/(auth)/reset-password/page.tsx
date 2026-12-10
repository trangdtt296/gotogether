// ADM-01 A1, A2 Đặt mật khẩu qua link trong email – docs/srs/ADM-01.md
import { backendFetch } from "@/lib/bff/backend";
import { ResetPasswordForm } from "@/features/auth/components/ResetPasswordForm";

// Link chứa mã dùng 1 lần: không gửi địa chỉ trang (Referer) sang trang khác
export const metadata = {
  title: "Đặt mật khẩu – GoTogether Admin",
  referrer: "no-referrer" as const,
};

type Props = { searchParams: Promise<{ token?: string | string[] }> };

export default async function ResetPasswordPage({ searchParams }: Props) {
  const raw = (await searchParams).token;
  const token = Array.isArray(raw) ? raw[0] : raw;
  // Kiểm tra link ngay ở máy chủ để trang hiện đúng từ lần vẽ đầu, không nháy form rồi đổi sang cảnh báo.
  // Lỗi mạng / máy chủ thì coi như chưa biết: bấm Lưu vẫn kiểm tra lại.
  let linkState: { valid: boolean; invite: boolean } | null = null;
  if (token) {
    try {
      const res = await backendFetch("/auth/admin/password/check", {
        method: "POST",
        body: { token },
      });
      if (res.ok) linkState = (await res.json()) as { valid: boolean; invite: boolean };
    } catch {
      linkState = null;
    }
  }
  return <ResetPasswordForm token={token || null} linkState={linkState} />;
}

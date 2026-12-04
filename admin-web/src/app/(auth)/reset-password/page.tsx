// ADM-01 A1, A2 Đặt mật khẩu qua link trong email – docs/srs/ADM-01.md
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
  return <ResetPasswordForm token={token || null} />;
}

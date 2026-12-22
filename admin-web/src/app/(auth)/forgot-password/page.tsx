// ADM-01 A1 Quên mật khẩu – docs/srs/ADM-01.md
import { ForgotPasswordForm } from "@/features/auth/components/ForgotPasswordForm";

export const metadata = { title: "Quên mật khẩu – GoTogether Admin" };

export default function ForgotPasswordPage() {
  return <ForgotPasswordForm />;
}

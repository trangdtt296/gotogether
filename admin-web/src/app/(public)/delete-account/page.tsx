// ADM-24 Yêu cầu xóa tài khoản và dữ liệu (trang công khai) – docs/srs/ADM-24.md
import { DeleteAccountScreen } from "@/features/account-deletion/components/DeleteAccountScreen";

export const metadata = { title: "Yêu cầu xóa tài khoản và dữ liệu – GoTogether" };

export default function DeleteAccountPage() {
  return <DeleteAccountScreen />;
}

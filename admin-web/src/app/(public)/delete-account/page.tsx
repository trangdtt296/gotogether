// ADM-24 Yêu cầu xóa tài khoản và dữ liệu (trang công khai) – docs/srs/ADM-24.md
import { DeleteAccountScreen } from "@/features/account-deletion/components/DeleteAccountScreen";

export const metadata = { title: "Yêu cầu xóa tài khoản và dữ liệu – GoTogether" };

/** `?request=data`: mở thẳng phần yêu cầu bản sao dữ liệu (A2). */
export default async function DeleteAccountPage({
  searchParams,
}: {
  searchParams: Promise<{ request?: string }>;
}) {
  const { request } = await searchParams;
  return <DeleteAccountScreen initialMode={request === "data" ? "data" : "delete"} />;
}

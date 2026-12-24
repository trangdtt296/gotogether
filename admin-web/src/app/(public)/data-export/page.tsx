// ADM-24 AC-03 Tải bản sao dữ liệu cá nhân (mở từ link trong email) – docs/srs/ADM-24.md
import { DataExportDownload } from "@/features/account-deletion/components/DataExportDownload";

export const metadata = {
  title: "Tải bản sao dữ liệu – GoTogether",
  robots: { index: false },
};

export default function DataExportPage() {
  return <DataExportDownload />;
}

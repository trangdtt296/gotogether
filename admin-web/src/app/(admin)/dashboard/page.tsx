// ADM-02 Dashboard go/kill – docs/srs/ADM-02.md
// Khung tạm của source base. Nội dung thật làm ở task ADM-02 (KAN-84).
import { PageHeader } from "@/components/layout/PageHeader/PageHeader";
import { Card } from "@/components/ui";
import { requireScreen } from "@/lib/auth/session";

export default async function DashboardPage() {
  await requireScreen("ADM-02");
  return (
    <>
      <PageHeader title="Dashboard go/kill" />
      <Card>ADM-02 – đang phát triển.</Card>
    </>
  );
}

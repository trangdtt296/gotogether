// ADM-02 Dashboard go/kill – docs/srs/ADM-02.md
// Khung tạm của source base. Nội dung thật làm ở task ADM-02 (KAN-84).
import { PageHeader } from "@/components/layout";
import { Card } from "@/components/ui";
import { AdminTodoCard } from "@/features/operations/components/AdminTodoCard";
import { requireScreen } from "@/lib/auth/session";

export default async function DashboardPage() {
  await requireScreen("ADM-02");
  return (
    <>
      <PageHeader title="Dashboard go/kill" />
      {/* BR-06, QĐ-82: chỉ vai trò Quản trị, chỉ hiện khi có việc */}
      <AdminTodoCard />
      <Card>ADM-02 – đang phát triển.</Card>
    </>
  );
}

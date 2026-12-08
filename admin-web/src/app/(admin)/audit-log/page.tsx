// ADM-25 Nhật ký quản trị – docs/srs/ADM-25.md
import { requireScreen } from "@/lib/auth/session";
import { AuditLogScreen } from "@/features/audit/components/AuditLogScreen";

export default async function AuditLogPage() {
  await requireScreen("ADM-25");
  return <AuditLogScreen />;
}

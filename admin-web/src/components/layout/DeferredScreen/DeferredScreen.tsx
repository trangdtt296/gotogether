import { PageHeader } from "@/components/layout/PageHeader/PageHeader";
import { Card, EmptyState } from "@/components/ui";
import { ADMIN_MENU } from "@/lib/navigation";

/** Trang giữ chỗ cho mục menu phát triển sau (QĐ-65; nhà tài trợ / voucher: 04/12/2026). */
export function DeferredScreen({ code }: { code: string }) {
  const item = ADMIN_MENU.flatMap((g) => g.items).find((i) => i.code === code);
  return (
    <>
      <PageHeader title={item?.label ?? code} />
      <Card>
        <EmptyState
          icon={item?.icon}
          title="Chức năng này chưa làm ở giai đoạn MVP"
          description="Mục này sẽ được bổ sung ở giai đoạn sau."
        />
      </Card>
    </>
  );
}

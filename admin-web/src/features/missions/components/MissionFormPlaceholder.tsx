import { PageHeader } from "@/components/layout";
import { Card, EmptyState } from "@/components/ui";

/** Chỗ nối của ADM-03 AC-01 sang ADM-04 (ticket riêng). */
export function MissionFormPlaceholder({ title }: { title: string }) {
  return (
    <>
      <PageHeader title={title} />
      <Card>
        <EmptyState
          icon="pin"
          title="Màn soạn nhiệm vụ đang được xây dựng"
          description="Tạo / sửa nhiệm vụ (ADM-04) sẽ có ở bản sau."
        />
      </Card>
    </>
  );
}

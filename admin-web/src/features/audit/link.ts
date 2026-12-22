/** ADM-25 A1: "Xem nhật ký" trên một đối tượng → ADM-25 lọc sẵn theo loại và mã đối tượng. */
export const auditLogHref = (targetType: string, targetId?: string | number) =>
  `/audit-log?${new URLSearchParams({
    targetType,
    ...(targetId === undefined ? {} : { targetId: String(targetId) }),
  })}`;

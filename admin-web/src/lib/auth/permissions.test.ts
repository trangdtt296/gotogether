import { menuForRole } from "@/lib/navigation";
import { hasPermission, isLimitedRole } from "./permissions";

const codes = (role: Parameters<typeof menuForRole>[0]) =>
  menuForRole(role).flatMap((g) => g.items.map((i) => i.code));

describe("Phân quyền Web admin (ADM-23, QĐ-63)", () => {
  it("Quản trị có toàn quyền và thấy đủ menu", () => {
    expect(hasPermission("ADMIN", "ADM-22")).toBe(true);
    expect(codes("ADMIN")).toContain("ADM-25");
  });

  it("Nội dung chỉ xem ADM-18", () => {
    expect(hasPermission("CONTENT", "ADM-18:VIEW")).toBe(true);
    expect(hasPermission("CONTENT", "ADM-18")).toBe(false);
    expect(codes("CONTENT")).toEqual(
      expect.arrayContaining(["ADM-03", "ADM-05", "ADM-06", "ADM-18", "ADM-20", "ADM-21"]),
    );
    expect(codes("CONTENT")).not.toContain("ADM-22");
  });

  it("Tài trợ có cả quét voucher", () => {
    expect(hasPermission("SPONSOR", "ADM-09:SCAN")).toBe(true);
    expect(codes("SPONSOR")).toEqual(["ADM-08", "ADM-09", "ADM-10"]);
  });

  it("Nhân viên quán chỉ thấy Voucher (trang Quét)", () => {
    expect(hasPermission("SHOP_STAFF", "ADM-09:SCAN")).toBe(true);
    expect(hasPermission("SHOP_STAFF", "ADM-09")).toBe(false);
    expect(codes("SHOP_STAFF")).toEqual(["ADM-09"]);
    expect(menuForRole("SHOP_STAFF")).toHaveLength(1);
  });

  it("Nhà tài trợ, Voucher, Báo cáo nhà tài trợ là phát triển sau (quyết định 04/12/2026)", () => {
    const sponsorItems = menuForRole("ADMIN")
      .flatMap((g) => g.items)
      .filter((i) => ["ADM-08", "ADM-09", "ADM-10"].includes(i.code));
    expect(sponsorItems.map((i) => i.deferred)).toEqual([true, true, true]);
  });

  it("ADM-02: Nội dung, Kiểm duyệt chỉ xem Dashboard, không xuất Excel", () => {
    for (const role of ["CONTENT", "MODERATOR"] as const) {
      expect(codes(role)).toContain("ADM-02");
      expect(hasPermission(role, "ADM-02")).toBe(false);
    }
  });

  it("Nhân viên soát vé chỉ thấy Soát vé", () => {
    expect(hasPermission("TICKET_STAFF", "ADM-14:SCAN")).toBe(true);
    expect(hasPermission("TICKET_STAFF", "ADM-14")).toBe(false);
    expect(codes("TICKET_STAFF")).toEqual(["ADM-14"]);
  });

  it("Kiểm duyệt chỉ thấy Dashboard và nhóm Cộng đồng", () => {
    expect(codes("MODERATOR")).toEqual(["ADM-02", "ADM-15", "ADM-16", "ADM-17", "ADM-27"]);
  });

  it("ADM-23 BR-01: nhân viên quán / soát vé là vai trò giới hạn", () => {
    expect(isLimitedRole("SHOP_STAFF")).toBe(true);
    expect(isLimitedRole("TICKET_STAFF")).toBe(true);
    expect(isLimitedRole("ADMIN")).toBe(false);
    expect(isLimitedRole("CONTENT")).toBe(false);
  });
});

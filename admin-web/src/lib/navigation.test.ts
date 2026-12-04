import { ADMIN_ROLES, canSeeScreen } from "@/lib/auth/permissions";
import { DEFAULT_SCREEN_HREF } from "./navigation";

describe("Màn hình mặc định theo vai trò (ADM-01 BR-06)", () => {
  it("đúng màn theo BR-06", () => {
    expect(DEFAULT_SCREEN_HREF).toEqual({
      ADMIN: "/dashboard",
      CONTENT: "/missions",
      MODERATOR: "/moderation",
      SPONSOR: "/sponsors",
      SHOP_STAFF: "/vouchers/scan",
      TICKET_STAFF: "/tickets/scan",
    });
  });

  it("vai trò nào cũng có quyền xem màn mặc định của mình (không chuyển hướng vòng)", () => {
    const screenOf: Record<string, string> = {
      "/dashboard": "ADM-02",
      "/missions": "ADM-03",
      "/moderation": "ADM-15",
      "/sponsors": "ADM-08",
      "/vouchers/scan": "ADM-09",
      "/tickets/scan": "ADM-14",
    };
    for (const role of ADMIN_ROLES) {
      expect(canSeeScreen(role, screenOf[DEFAULT_SCREEN_HREF[role]]!)).toBe(true);
    }
  });
});

import { renderHook } from "@testing-library/react";
import { type AdminSession, SessionProvider, useCan } from "./session-context";

function wrapper(session: AdminSession) {
  return function SessionWrapper({ children }: { children: React.ReactNode }) {
    return <SessionProvider session={session}>{children}</SessionProvider>;
  };
}

describe("useCan", () => {
  it("theo quyền của vai trò trong phiên (ADM-23)", () => {
    const sponsor = wrapper({ email: "a@b.vn", role: "SPONSOR" });
    expect(renderHook(() => useCan("ADM-09"), { wrapper: sponsor }).result.current).toBe(true);
    expect(renderHook(() => useCan("ADM-16"), { wrapper: sponsor }).result.current).toBe(false);
  });

  it("dùng ngoài SessionProvider thì báo lỗi rõ ràng", () => {
    expect(() => renderHook(() => useCan("ADM-02"))).toThrow(/SessionProvider/);
  });
});

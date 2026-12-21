import { addDays, seasonEndDate, suggestedStartDate } from "./dates";

describe("ngày của mùa (ADM-19, QĐ-75)", () => {
  it("AT-01 (ADM-19): mùa 12 tuần bắt đầu 07/09/2026 thì kết thúc 29/11/2026 (84 ngày)", () => {
    expect(seasonEndDate("2026-09-07", 12)).toBe("2026-11-29");
    expect(addDays("2026-09-07", 84)).toBe("2026-11-30");
  });

  it("BR-01 (ADM-19): mùa 4 và 52 tuần tính đúng ngày cuối của tuần cuối", () => {
    expect(seasonEndDate("2026-09-07", 4)).toBe("2026-10-04");
    expect(seasonEndDate("2026-01-05", 52)).toBe("2027-01-03");
  });

  it("AT-02 (ADM-19): ngày gợi ý cho mùa sau là ngay sau ngày kết thúc mùa trước, không chồng", () => {
    expect(suggestedStartDate("2026-11-29")).toBe("2026-11-30");
  });
});

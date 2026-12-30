import { describe, expect, it } from "vitest";
import { textMatcher } from "./text";

describe("textMatcher", () => {
  it.each([
    ["thuy", "Thuỳ Trang", true],
    ["DO", "Đỗ Thuỳ", true],
    ["THUỲ", "Thuỳ Trang", true],
    ["thuỳ".normalize("NFD"), "Thuỳ Trang", true],
    ["thuỳ", "Thuy Trang", false],
    ["thuỳ", "Thuý Trang", false],
    ["đà", "Da Nang", false],
    ["d", "đường", true],
    ["d", "Đường", true],
    ["đ", "Đường", true],
    ["Đ", "đường", true],
    ["đ", "dừa", false],
    ["thuỳ", "Thùy Trang", true],
    ["THÙY", "Thuỳ Trang", true],
    ["hòa", "Khánh Hoà", true],
    ["khoẻ", "Khỏe", true],
    ["thùy", "Thúy", false],
    ["thù", "Thùy", true],
    ["phở (100%)", "Ăn phở (100%)", true],
    ["phở.", "phở bò", false],
    ["đăng", "Trang Đặng", true],
    ["ĐĂNG", "Trang Đặng", true],
    ["đă", "Đặng", true],
    ["đă", "Đăng", true],
    ["đă", "Đăn", true],
    ["đă", "Đang", false],
    ["đang", "Đặng", true],
    ["đằng", "Đặng", false],
    ["đâng", "Đặng", false],
    ["đăng", "Dặng", false],
    ["đô thuy", "Đỗ Thuỳ", true],
    ["", "Thuỳ", true],
  ])("tìm %s trong %s: %s", (keyword, text, expected) => {
    expect(textMatcher(keyword)(text)).toBe(expected);
  });

  it.each([
    ["trân", ["Trân", "Trần", "Trấn", "Trận"], ["Tran", "Trăn"]],
    ["nguyên", ["Nguyên", "Nguyễn", "Nguyện"], ["Nguyen"]],
    ["lê", ["Lê", "Lễ", "Lệ"], ["Le", "Lẻ"]],
    ["hô", ["Hồ", "Hổ", "Hộ"], ["Ho", "Hơ", "Hò"]],
    ["phơ", ["Phở"], ["Phố", "Pho"]],
    ["pho", ["Phở", "Phố", "Pho"], ["Phu"]],
    ["phở", ["Phở"], ["Phố", "Pho", "Phơ"]],
    ["hương", ["Hương", "Hường", "Hưởng"], ["Huong", "Hướn"]],
    ["linh", ["Linh", "Lĩnh"], ["Lan"]],
    ["my", ["Mỹ", "Mỵ"], ["Mi"]],
  ])("từ khóa %s ra %j, không ra %j", (keyword, found, missed) => {
    const matches = textMatcher(keyword);
    for (const text of [keyword, ...found]) {
      expect([text, matches(text)]).toEqual([text, true]);
      expect([text, matches(text.toUpperCase())]).toEqual([text, true]);
    }
    for (const text of missed) expect([text, matches(text)]).toEqual([text, false]);
  });
});

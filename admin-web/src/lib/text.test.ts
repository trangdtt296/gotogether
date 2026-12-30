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
    ["", "Thuỳ", true],
  ])("tìm %s trong %s: %s", (keyword, text, expected) => {
    expect(textMatcher(keyword)(text)).toBe(expected);
  });
});

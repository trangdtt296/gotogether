import { http, HttpResponse } from "msw/http";
import { ApiError, NetworkError } from "@/lib/http";
import { server } from "@/test/msw/server";
import { downloadFile, saveFile } from "./download";

describe("tải tệp", () => {
  const revoke = vi.fn();
  let saved: { name: string; href: string }[] = [];
  let files: Blob[] = [];

  beforeEach(() => {
    saved = [];
    files = [];
    revoke.mockClear();
    URL.createObjectURL = vi.fn((file: Blob) => {
      files.push(file);
      return "blob:x";
    }) as typeof URL.createObjectURL;
    URL.revokeObjectURL = revoke;
    vi.spyOn(HTMLAnchorElement.prototype, "click").mockImplementation(function (
      this: HTMLAnchorElement,
    ) {
      saved.push({ name: this.download, href: this.href });
    });
  });
  afterEach(() => {
    vi.useRealTimers();
    vi.restoreAllMocks();
  });

  it("lưu đúng tên, giải phóng địa chỉ tạm sau khi trình duyệt đã bắt đầu tải", () => {
    vi.useFakeTimers();
    saveFile(new Blob(["<p>"]), "a.html");
    expect(saved).toEqual([{ name: "a.html", href: "blob:x" }]);
    expect(revoke).not.toHaveBeenCalled();
    vi.advanceTimersByTime(10_000);
    expect(revoke).toHaveBeenCalledExactlyOnceWith("blob:x");
  });

  it("tải từ API giữ nguyên từng byte của tệp nhị phân (xlsx) và BOM của csv", async () => {
    const bytes = new Uint8Array([0xef, 0xbb, 0xbf, 0x50, 0x4b, 0x00, 0xff]);
    server.use(http.get("*/api/admin/x/export", () => HttpResponse.arrayBuffer(bytes.buffer)));
    await downloadFile("/admin/x/export?a=1", "b.xlsx");
    expect(saved[0]?.name).toBe("b.xlsx");
    expect(new Uint8Array(await files[0]!.arrayBuffer())).toEqual(bytes);
  });

  it("lỗi HTTP là ApiError có mã MSG, mất mạng là NetworkError, đều không lưu tệp", async () => {
    server.use(
      http.get("*/api/admin/x/export", () =>
        HttpResponse.json({ code: "MSG-A25-03" }, { status: 400 }),
      ),
    );
    const error = await downloadFile("/admin/x/export", "b.csv").catch((e: unknown) => e);
    expect(error).toBeInstanceOf(ApiError);
    expect(error).toMatchObject({ status: 400, code: "MSG-A25-03" });

    server.use(http.get("*/api/admin/x/export", () => HttpResponse.error()));
    await expect(downloadFile("/admin/x/export", "b.csv")).rejects.toBeInstanceOf(NetworkError);
    expect(saved).toEqual([]);
  });
});

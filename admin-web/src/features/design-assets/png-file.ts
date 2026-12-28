/** Khung chuẩn của ảnh nền, bằng kích thước ảnh app xuất ra. */
export const FRAMES = {
  portrait: { label: "Khổ 9:16", width: 1080, height: 1920, maxMb: 5 },
  square: { label: "Khổ 1:1", width: 1080, height: 1080, maxMb: 5 },
} as const;
export type Frame = keyof typeof FRAMES;

/** Hình tem (ADM-20 V-03). */
export const STAMP_ICON_FILE = { width: 512, height: 512, maxMb: 1 } as const;

const PNG_SIGNATURE = [0x89, 0x50, 0x4e, 0x47];

/** V-01, V-03: PNG đúng khung, không quá dung lượng. Kích thước nằm ở byte 16–23 của tệp PNG. */
export async function isValidPng(
  file: File,
  spec: { width: number; height: number; maxMb: number },
): Promise<boolean> {
  if (file.size > spec.maxMb * 1024 * 1024 || file.size < 24) return false;
  const head = new DataView(await file.slice(0, 24).arrayBuffer());
  return (
    PNG_SIGNATURE.every((byte, i) => head.getUint8(i) === byte) &&
    head.getUint32(16) === spec.width &&
    head.getUint32(20) === spec.height
  );
}

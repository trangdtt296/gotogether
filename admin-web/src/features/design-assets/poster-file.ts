/** Khung chuẩn của ảnh nền, bằng kích thước ảnh app xuất ra. */
export const FRAMES = {
  portrait: { label: "Khổ 9:16", width: 1080, height: 1920 },
  square: { label: "Khổ 1:1", width: 1080, height: 1080 },
} as const;
export type Frame = keyof typeof FRAMES;

const MAX_BYTES = 5 * 1024 * 1024;
const PNG_SIGNATURE = [0x89, 0x50, 0x4e, 0x47];

/** V-01: PNG tối đa 5 MB, đúng khung. Kích thước nằm ở byte 16–23 của tệp PNG. */
export async function isValidPosterFile(file: File, frame: Frame): Promise<boolean> {
  if (file.size > MAX_BYTES || file.size < 24) return false;
  const head = new DataView(await file.slice(0, 24).arrayBuffer());
  return (
    PNG_SIGNATURE.every((byte, i) => head.getUint8(i) === byte) &&
    head.getUint32(16) === FRAMES[frame].width &&
    head.getUint32(20) === FRAMES[frame].height
  );
}

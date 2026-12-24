/** Ảnh nhỏ hơn mức này gửi nguyên bản. */
const KEEP_BYTES = 1024 * 1024;
const MAX_EDGE = 1600;

/**
 * Thu nhỏ ảnh minh họa trước khi gửi: tải nhanh trên điện thoại và không vượt giới hạn dung lượng
 * mỗi yêu cầu của nơi chạy web (Vercel 4,5 MB). Trình duyệt không xử lý được thì gửi ảnh gốc.
 */
export async function shrinkPhoto(file: File): Promise<File> {
  if (file.size <= KEEP_BYTES) return file;
  try {
    const bitmap = await createImageBitmap(file);
    const scale = Math.min(1, MAX_EDGE / Math.max(bitmap.width, bitmap.height));
    const canvas = document.createElement("canvas");
    canvas.width = Math.round(bitmap.width * scale);
    canvas.height = Math.round(bitmap.height * scale);
    canvas.getContext("2d")?.drawImage(bitmap, 0, 0, canvas.width, canvas.height);
    bitmap.close();
    const blob = await new Promise<Blob | null>((done) => canvas.toBlob(done, "image/jpeg", 0.85));
    return blob && blob.size < file.size ? new File([blob], "anh.jpg", { type: blob.type }) : file;
  } catch {
    return file;
  }
}

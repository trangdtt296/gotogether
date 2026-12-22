package vn.gotogether.shared.storage;

/** File vượt dung lượng tối đa của kho ({@code app.storage.max-object-size}). */
public class FileTooLargeException extends RuntimeException {

  public FileTooLargeException(long size, long maxBytes) {
    super("File " + size + " byte vượt giới hạn " + maxBytes + " byte");
  }
}

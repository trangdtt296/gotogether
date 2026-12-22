package vn.gotogether.proposals.dto.response;

/**
 * Điểm dưới ghim (APP-30 bước 2).
 *
 * @param insideCity {@code false} thì app hiện MSG-30-01 và khóa nút (V-01)
 * @param name {@code null} khi ngoài thành phố hoặc bản đồ không có địa chỉ ở đó
 */
public record AppPin(boolean insideCity, String name, String address) {}

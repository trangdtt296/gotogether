// APP-25 AT-01 → AT-16: poster cuối mùa. Màn hình chưa làm (KAN-61): route `/groups/:id/poster` là
// màn giữ chỗ và máy chủ chưa có API poster, nên mọi tiêu chí để `skip` kèm lý do. Khi làm APP-25
// thì bỏ `skip` và viết thân test theo đúng Given / When / Then trong docs/srs/APP-25.md.
import 'package:flutter_test/flutter_test.dart';

const _reason =
    'Chưa làm APP-25 (KAN-61): màn Poster cuối mùa còn là màn giữ chỗ, chưa có API poster.';

void main() {
  const criteria = <String, String>{
    'AT-01': 'chỉ có 1 tem trong mùa thì poster bị khóa, "Còn 1 nhiệm vụ nữa", thanh tiến độ, nút "Xem nhiệm vụ tuần này"',
    'AT-02': 'có từ 2 tem thì mở poster khổ 9:16, mẫu "Cơ bản", dòng MSG-25-05',
    'AT-03': 'mùa đang chạy thì ghi "Mùa x, đang diễn ra" và cập nhật theo thời gian thực',
    'AT-04': 'mùa đã chốt thì ghi "Tổng kết mùa x", số liệu cố định, có thông báo đẩy MSG-25-02',
    'AT-05':
        'nội dung poster: nhóm đạt điểm cao nhất kể cả đã rời, không có thông tin thành viên khác',
    'AT-06': 'nhóm đã giải tán thì lấy hạng ở bảng đã chốt',
    'AT-07': 'ảnh tự chọn ưu tiên nhiệm vụ khó, mỗi tuần tối đa 1 ảnh',
    'AT-08': 'đổi khổ 9:16 (4 ảnh) và 1:1 (3 ảnh), dựng lại trong 1 giây',
    'AT-09': 'thiếu ảnh thì dùng ít ảnh hơn, phần trống thay bằng con tem',
    'AT-10': 'đổi ảnh: chọn đủ số ảnh, ảnh thừa báo MSG-25-04, "Xong" khóa tới khi đủ',
    'AT-11': '"Xong" áp dụng thứ tự đã chọn, "Tự chọn lại" về ảnh app chọn',
    'AT-12': 'bảng chọn ảnh gồm cả ảnh của tem ở nhóm đã rời',
    'AT-13': 'MVP chỉ có mẫu "Cơ bản", không hiện mẫu Premium bị khóa',
    'AT-14': 'tải về (MSG-25-01) và chia sẻ',
    'AT-15': 'tạo ảnh lỗi thì popup MSG-25-03 và "Thử lại"',
    'AT-16': 'poster mỗi người một bản, không ảnh hưởng thành viên khác',
  };

  criteria.forEach((code, text) {
    test('$code (APP-25): $text', () {}, skip: _reason);
  });
}

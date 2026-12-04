/// Kết quả các thao tác của `App03LoginController` – màn hình `switch` trên [LoginEffect].
library;

import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';

/// Việc màn hình phải làm sau một lần gọi controller (hộp thoại, chuyển màn hình).
sealed class LoginEffect {
  const LoginEffect();
}

/// Không cần làm gì thêm (lỗi đã hiện trong state, hoặc người dùng hủy).
class LoginNoEffect extends LoginEffect {
  const LoginNoEffect({this.clearPassword = false});

  /// E2: xóa trống ô mật khẩu sau khi sai thông tin.
  final bool clearPassword;
}

/// Đăng nhập xong: chuyển màn hình theo BR-08, kèm toast (MSG-03-14) nếu có.
class LoginNavigate extends LoginEffect {
  const LoginNavigate(this.path, {this.toastMsgCode});

  final String path;
  final String? toastMsgCode;
}

/// Popup MSG-01-05, MSG-03-04, MSG-03-07, MSG-03-11.
class LoginShowDialog extends LoginEffect {
  const LoginShowDialog(this.msgCode, {this.params = const {}, this.provider});

  final String msgCode;
  final Map<String, dynamic> params;

  /// MSG-03-07 của Apple đổi chữ "Google" thành "Apple" (A9 bước 4).
  final SocialProvider? provider;
}

/// A8: hỏi khôi phục tài khoản đang chờ xóa (MSG-03-12).
class LoginAskRestore extends LoginEffect {
  const LoginAskRestore(this.purgeAfter);

  final DateTime? purgeAfter;
}

/// A10: bảng đồng ý điều khoản khi tạo tài khoản qua Google / Apple (MSG-03-13).
class LoginAskConsent extends LoginEffect {
  const LoginAskConsent(this.documents);

  final List<ConsentDocument> documents;
}

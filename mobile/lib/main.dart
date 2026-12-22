import 'package:gotogether/app/bootstrap.dart';
import 'package:gotogether/app/env/app_env.dart';

/// Điểm vào duy nhất cho mọi flavor; môi trường lấy từ file env và đối chiếu với --flavor.
///   flutter run --flavor dev --dart-define-from-file=env/dev.json
///   flutter build appbundle --flavor prod --dart-define-from-file=env/prod.json
void main() => bootstrap(AppEnv.fromDefines());

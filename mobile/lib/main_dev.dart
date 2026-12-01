import 'package:gotogether/app/bootstrap.dart';
import 'package:gotogether/app/env/app_env.dart';

/// Điểm vào flavor dev.
/// flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
void main() => bootstrap(AppEnv.fromDefines(expected: AppFlavor.dev));

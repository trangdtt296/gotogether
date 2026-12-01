import 'package:gotogether/app/bootstrap.dart';
import 'package:gotogether/app/env/app_env.dart';

/// Điểm vào flavor prod.
/// flutter build appbundle --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
void main() => bootstrap(AppEnv.fromDefines(expected: AppFlavor.prod));

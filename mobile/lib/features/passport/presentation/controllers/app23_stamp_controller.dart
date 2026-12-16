import 'dart:typed_data';

import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/passport/data/passport_api.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app23_stamp_controller.g.dart';

/// APP-23: thông tin một con tem.
@riverpod
Future<StampDetail> stampDetail(Ref ref, int missionId) =>
    guardApi(() => ref.watch(passportApiProvider).getStamp(missionId));

/// Ảnh kép của tem, giữ trong bộ nhớ khi còn mở màn hình.
@riverpod
Future<Uint8List> stampPhoto(Ref ref, int missionId) async {
  final bytes = await guardApi(() => ref.watch(passportApiProvider).getStampPhoto(missionId));
  return Uint8List.fromList(bytes);
}

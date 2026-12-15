/// Dữ liệu và quy tắc của APP-21 (docs/srs/APP-21.md): lý do, biểu tượng, nút theo BR-01.
library;

import 'package:flutter/foundation.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';

/// Tham số mở APP-21 từ APP-17, APP-18, APP-19 (mục 9: mã lý do và thông tin điền vào nội dung).
@immutable
class App21Args {
  const App21Args({
    required this.missionId,
    required this.groupId,
    required this.code,
    this.params = const {},
  });

  final int missionId;
  final int groupId;
  final String code;
  final Map<String, dynamic> params;
}

/// Việc nút bấm làm (BR-01, BR-02).
enum FailAction {
  /// "Thử lại", "Làm lại từ đầu": mở lại APP-17, cùng nhiệm vụ và nhóm (BR-02).
  retry,
  openMap,
  later,
  home,
  viewStamp,
  invite,
}

/// Một lý do không hoàn thành: biểu tượng, màu và nút (nhãn nút lấy từ bảng MSG, theo thứ tự).
@immutable
class FailSpec {
  const FailSpec(this.icon, this.tone, this.actions);

  final GtIconName icon;
  final GtTone tone;

  /// Nút chính rồi nút phụ.
  final List<FailAction> actions;
}

/// BR-01. MSG-21-13 (Premium) chưa dùng ở MVP (BR-05, QĐ-65); mã lạ coi như lỗi hệ thống.
FailSpec failSpecOf(String code) => switch (code) {
  MsgCode.MSG_21_01 => const FailSpec(GtIconName.pin, GtTone.danger, [
    FailAction.retry,
    FailAction.openMap,
  ]),
  MsgCode.MSG_21_03 => const FailSpec(GtIconName.warning, GtTone.danger, [
    FailAction.retry,
    FailAction.later,
  ]),
  MsgCode.MSG_21_04 => const FailSpec(GtIconName.clock, GtTone.danger, [
    FailAction.retry,
    FailAction.later,
  ]),
  MsgCode.MSG_21_05 => const FailSpec(GtIconName.calendar, GtTone.danger, [FailAction.home]),
  MsgCode.MSG_21_06 => const FailSpec(GtIconName.check, GtTone.info, [
    FailAction.viewStamp,
    FailAction.home,
  ]),
  MsgCode.MSG_21_07 => const FailSpec(GtIconName.group, GtTone.danger, [FailAction.home]),
  MsgCode.MSG_21_10 => const FailSpec(GtIconName.groupAdd, GtTone.danger, [
    FailAction.invite,
    FailAction.home,
  ]),
  MsgCode.MSG_21_12 => const FailSpec(GtIconName.clock, GtTone.danger, [FailAction.home]),
  _ => const FailSpec(GtIconName.warning, GtTone.danger, [FailAction.retry, FailAction.later]),
};

/// Mã đang dùng ở APP-21; mã khác quy về MSG-21-09.
String failCodeOf(String code) => switch (code) {
  MsgCode.MSG_21_01 ||
  MsgCode.MSG_21_03 ||
  MsgCode.MSG_21_04 ||
  MsgCode.MSG_21_05 ||
  MsgCode.MSG_21_06 ||
  MsgCode.MSG_21_07 ||
  MsgCode.MSG_21_10 ||
  MsgCode.MSG_21_12 => code,
  _ => MsgCode.MSG_21_09,
};

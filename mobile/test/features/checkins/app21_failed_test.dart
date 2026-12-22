import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/features/checkins/domain/fail_models.dart';

void main() {
  test('BR-01 (APP-21): nút chính và nút phụ của từng lý do', () {
    expect(failSpecOf(MsgCode.MSG_21_01).actions, [FailAction.retry, FailAction.openMap]);
    expect(failSpecOf(MsgCode.MSG_21_03).actions, [FailAction.retry, FailAction.later]);
    expect(failSpecOf(MsgCode.MSG_21_04).actions, [FailAction.retry, FailAction.later]);
    expect(failSpecOf(MsgCode.MSG_21_05).actions, [FailAction.home]);
    expect(failSpecOf(MsgCode.MSG_21_06).actions, [FailAction.viewStamp, FailAction.home]);
    expect(failSpecOf(MsgCode.MSG_21_07).actions, [FailAction.home]);
    expect(failSpecOf(MsgCode.MSG_21_09).actions, [FailAction.retry, FailAction.later]);
    expect(failSpecOf(MsgCode.MSG_21_10).actions, [FailAction.invite, FailAction.home]);
    expect(failSpecOf(MsgCode.MSG_21_12).actions, [FailAction.home]);
  });

  test('BR-01 (APP-21): số nút khớp nhãn nút trong bảng MSG', () {
    for (final code in [
      MsgCode.MSG_21_01,
      MsgCode.MSG_21_03,
      MsgCode.MSG_21_04,
      MsgCode.MSG_21_05,
      MsgCode.MSG_21_06,
      MsgCode.MSG_21_07,
      MsgCode.MSG_21_09,
      MsgCode.MSG_21_10,
      MsgCode.MSG_21_12,
    ]) {
      expect(msgInfo(code).buttonLabels.length, failSpecOf(code).actions.length, reason: code);
    }
  });

  test('BR-05 (APP-21): MSG-21-13 (Premium) và mã lạ quy về lỗi hệ thống MSG-21-09', () {
    expect(failCodeOf(MsgCode.MSG_21_13), MsgCode.MSG_21_09);
    expect(failCodeOf('MSG-99-99'), MsgCode.MSG_21_09);
    expect(failCodeOf(MsgCode.MSG_21_06), MsgCode.MSG_21_06);
  });
}

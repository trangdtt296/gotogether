import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';

void main() {
  test('BR-03 (APP-22): ô chưa có tem là trống, lỡ hoặc chưa tới theo tuần', () {
    const slot = PassportSlot(difficulty: PassportDifficulty.easy);
    expect(passportCellOf(PassportWeekStatus.current, slot), PassportCell.open);
    expect(passportCellOf(PassportWeekStatus.past, slot), PassportCell.missed);
    expect(passportCellOf(PassportWeekStatus.future, slot), PassportCell.upcoming);
  });

  test('BR-03 (APP-22): đọc dữ liệu máy chủ, ô có tem', () {
    final week = PassportWeek.fromJson({
      'weekNo': 2,
      'status': 'PAST',
      'slots': [
        {
          'difficulty': 'HARD',
          'missionId': null,
          'stamp': {'missionId': 7, 'awardedAt': '2026-12-10T03:00:00Z'},
        },
      ],
    });
    expect(passportCellOf(week.status, week.slots.single), PassportCell.stamped);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';

void main() {
  test('BR-06 (APP-20): dòng nhóm có nháy kép, kể cả khi tên nhóm đã có chữ Nhóm', () {
    expect(completionGroupLine('Nhóm Đi Đâu Đó'), 'Nhóm “Nhóm Đi Đâu Đó” đã hoàn thành nhiệm vụ');
    expect(completionGroupLine('Team Bánh Mì'), 'Nhóm “Team Bánh Mì” đã hoàn thành nhiệm vụ');
  });

  test('BR-01 (APP-20): con tem ghi ngày hoàn thành dạng dd.MM.yyyy', () {
    expect(stampDateLabel(DateTime(2026, 11, 23, 9)), '23.11.2026');
    expect(stampDateLabel(DateTime(2026, 1, 5)), '05.01.2026');
  });
}

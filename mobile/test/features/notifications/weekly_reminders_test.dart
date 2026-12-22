import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/notifications/data/weekly_reminders.dart';
import 'package:gotogether/features/notifications/domain/weekly_reminder_plan.dart';

/// Giờ Việt Nam (UTC+7) đổi sang UTC.
DateTime vn(int y, int m, int d, [int h = 0, int min = 0, int s = 0]) =>
    DateTime.utc(y, m, d, h, min, s).subtract(const Duration(hours: 7));

class _FakeScheduler implements LocalReminderScheduler {
  List<WeeklyReminder> scheduled = [];
  int cancels = 0;

  @override
  Future<void> replace(List<WeeklyReminder> reminders) async => scheduled = [...reminders];

  @override
  Future<void> cancelAll() async {
    cancels++;
    scheduled = [];
  }

  @override
  Stream<void> get opened => const Stream.empty();

  @override
  Future<bool> launchedFromReminder() async => false;
}

HomeData _home({
  DateTime? weekEndsAt,
  DateTime? nextWeekStartsAt,
  bool hasGroup = true,
  bool completed = false,
}) => HomeData(
  displayName: 'An',
  city: const HomeCity(id: 1, name: 'Hà Nội'),
  groups: [
    if (hasGroup)
      const HomeGroup(
        id: 7,
        name: 'Đi Đâu Đó',
        city: HomeCity(id: 1, name: 'Hà Nội'),
        memberCount: 3,
      ),
  ],
  selectedGroupId: hasGroup ? 7 : null,
  maxMembers: 6,
  missions: [
    HomeMission(
      id: 1,
      difficulty: GtDifficulty.easy,
      points: 10,
      title: 'X',
      place: 'Hồ Gươm',
      completed: completed,
    ),
  ],
  missionAreaStatus: MissionAreaStatus.ready,
  missionPoints: const HomeMissionPoints(easy: 10, medium: 20, hard: 30),
  weekPoints: 0,
  serverTime: DateTime.utc(2026, 12, 22),
  unreadNotifications: 0,
  weekEndsAt: weekEndsAt,
  nextWeekStartsAt: nextWeekStartsAt,
);

void main() {
  // Tuần này: thứ Tư 16/12 – thứ Ba 22/12/2026 (QĐ-75); tuần sau bắt đầu thứ Tư 23/12
  final weekEndsAt = vn(2026, 12, 22, 23, 59, 59);
  final nextWeekStartsAt = vn(2026, 12, 23);
  final now = vn(2026, 12, 21, 9);

  group('planWeeklyReminders (APP-39 BR-03, QĐ-82)', () {
    test(
      'AT-18 (APP-39): tuần sau bắt đầu thứ Tư thì đặt MSG-39-03 lúc 07:00 thứ Tư giờ Việt Nam',
      () {
        final plan = planWeeklyReminders(
          now: now,
          cityName: 'Hà Nội',
          nextWeekStartsAt: nextWeekStartsAt,
        );

        expect(plan, [
          WeeklyReminder(
            id: newWeekReminderId,
            code: MsgCode.MSG_39_03,
            at: vn(2026, 12, 23, 7),
            body: 'Tuần mới ở Hà Nội đã có 3 nhiệm vụ.',
          ),
        ]);
        // Không theo múi giờ của máy: 00:00 UTC ngày 23/12
        expect(plan.single.at, DateTime.utc(2026, 12, 23));
      },
    );

    test('AT-19 (APP-39): nhóm chưa hoàn thành nhiệm vụ nào thì đặt MSG-39-04 lúc 18:00 ngày cuối tuần', () {
      final plan = planWeeklyReminders(
        now: now,
        cityName: 'Hà Nội',
        weekEndsAt: weekEndsAt,
        groupName: 'Đi Đâu Đó',
      );

      expect(plan, [
        WeeklyReminder(
          id: weekDeadlineReminderId,
          code: MsgCode.MSG_39_04,
          at: vn(2026, 12, 22, 18),
          body: 'Sắp hết tuần ở Hà Nội, đừng quên nhiệm vụ của nhóm Đi Đâu Đó.',
        ),
      ]);
    });

    test(
      'AT-19 (APP-39): nhóm đã có nhiệm vụ hoàn thành, hoặc chưa có nhóm thì không đặt MSG-39-04',
      () {
        expect(
          planWeeklyReminders(
            now: now,
            cityName: 'Hà Nội',
            weekEndsAt: weekEndsAt,
            groupName: 'Đi Đâu Đó',
            completedCount: 1,
          ),
          isEmpty,
        );
        expect(planWeeklyReminders(now: now, cityName: 'Hà Nội', weekEndsAt: weekEndsAt), isEmpty);
      },
    );

    test('AT-21 (APP-39): tuần cuối mùa, chưa có mùa sau thì không đặt MSG-39-03', () {
      final plan = planWeeklyReminders(
        now: now,
        cityName: 'Hà Nội',
        weekEndsAt: weekEndsAt,
        groupName: 'Đi Đâu Đó',
      );

      expect(plan.map((r) => r.code), [MsgCode.MSG_39_04]);
    });

    test('BR-03 (APP-39): giờ nhắc đã qua thì không đặt', () {
      final plan = planWeeklyReminders(
        now: vn(2026, 12, 22, 19),
        cityName: 'Hà Nội',
        weekEndsAt: weekEndsAt,
        groupName: 'Đi Đâu Đó',
        nextWeekStartsAt: nextWeekStartsAt,
      );

      expect(plan.map((r) => r.code), [MsgCode.MSG_39_03]);
    });
  });

  group('WeeklyReminders (APP-39 BR-03)', () {
    late _FakeScheduler scheduler;
    var enabled = true;
    var granted = true;

    WeeklyReminders reminders() => WeeklyReminders(
      scheduler: scheduler,
      remindersEnabled: () async => enabled,
      permissionGranted: () async => granted,
      clock: () => now,
    );

    setUp(() {
      scheduler = _FakeScheduler();
      enabled = true;
      granted = true;
    });

    test('AT-18 (APP-39): mở app thì đặt cả 2 nhắc theo dữ liệu Trang chủ', () async {
      await reminders().sync(_home(weekEndsAt: weekEndsAt, nextWeekStartsAt: nextWeekStartsAt));

      expect(scheduler.scheduled.map((r) => r.code), [MsgCode.MSG_39_03, MsgCode.MSG_39_04]);
    });

    test(
      'AT-19 (APP-39): nhóm đã có nhiệm vụ hoàn thành khi mở app thì chỉ đặt MSG-39-03',
      () async {
        await reminders().sync(
          _home(weekEndsAt: weekEndsAt, nextWeekStartsAt: nextWeekStartsAt, completed: true),
        );

        expect(scheduler.scheduled.map((r) => r.code), [MsgCode.MSG_39_03]);
      },
    );

    test('AT-20 (APP-39): tắt công tắc thì hủy lịch đã đặt, bật lại thì đặt lại', () async {
      final r = reminders();
      await r.sync(_home(weekEndsAt: weekEndsAt, nextWeekStartsAt: nextWeekStartsAt));

      await r.toggled(enabled: false);
      expect(scheduler.scheduled, isEmpty);

      await r.toggled(enabled: true);
      expect(scheduler.scheduled, hasLength(2));
    });

    test('AT-20 (APP-39): đăng xuất thì hủy lịch đã đặt', () async {
      final r = reminders();
      await r.sync(_home(weekEndsAt: weekEndsAt, nextWeekStartsAt: nextWeekStartsAt));

      await r.clear();

      expect(scheduler.scheduled, isEmpty);
      // Không còn dữ liệu tài khoản cũ để đặt lại
      await r.toggled(enabled: true);
      expect(scheduler.scheduled, isEmpty);
    });

    test('BR-03 (APP-39): công tắc tắt hoặc chưa cho phép thông báo thì không đặt', () async {
      enabled = false;
      await reminders().sync(_home(weekEndsAt: weekEndsAt, nextWeekStartsAt: nextWeekStartsAt));
      expect(scheduler.scheduled, isEmpty);

      enabled = true;
      granted = false;
      await reminders().sync(_home(weekEndsAt: weekEndsAt, nextWeekStartsAt: nextWeekStartsAt));
      expect(scheduler.scheduled, isEmpty);
      expect(scheduler.cancels, 2);
    });
  });
}

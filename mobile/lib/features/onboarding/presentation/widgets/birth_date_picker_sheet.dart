import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/profile/domain/profile_rules.dart';
import 'package:material_ui/material_ui.dart';

/// STT 13 của APP-05: bảng chọn ngày sinh trượt từ dưới lên, 3 cột cuộn ngày / tháng / năm, dòng đang
/// chọn nằm giữa trên nền nổi bật. Chọn bằng vuốt, con lăn chuột hoặc bấm thẳng vào số. Số ngày tự
/// đổi theo tháng, năm; không chọn được ngày trong tương lai; năm từ hiện tại lùi 100 năm.
///
/// Trả ngày đã chọn khi bấm "Xong"; `null` khi bấm "Hủy" hoặc bấm ra ngoài (AC-06).
Future<DateTime?> showBirthDatePickerSheet(
  BuildContext context, {
  required DateTime today,
  DateTime? initial,
}) {
  final c = context.gt;
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: c.surfaceCard,
    barrierColor: c.surfaceScrim,
    sheetAnimationStyle: const AnimationStyle(
      duration: GtDurations.base,
      curve: GtEasing.decelerate,
      reverseCurve: GtEasing.accelerate,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(GtRadius.xl)),
    ),
    // Lần đầu mở: 01/01 của năm hiện tại trừ 18 (STT 13)
    builder: (_) =>
        _BirthDatePicker(today: dateOnly(today), initial: initial ?? DateTime(today.year - 18)),
  );
}

class _BirthDatePicker extends StatefulWidget {
  const _BirthDatePicker({required this.today, required this.initial});

  final DateTime today;
  final DateTime initial;

  @override
  State<_BirthDatePicker> createState() => _BirthDatePickerState();
}

class _BirthDatePickerState extends State<_BirthDatePicker> {
  static const _itemExtent = 44.0;
  static const _visibleItems = 5;

  late final int _minYear = widget.today.year - maxAge;
  late int _day = widget.initial.day;
  late int _month = widget.initial.month;
  late int _year = widget.initial.year.clamp(_minYear, widget.today.year);

  late final _dayController = FixedExtentScrollController(initialItem: _day - 1);
  late final _monthController = FixedExtentScrollController(initialItem: _month - 1);
  late final _yearController = FixedExtentScrollController(initialItem: _year - _minYear);

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

  /// Số ngày theo tháng, năm (tháng 2 năm nhuận có 29 ngày); không vượt quá hôm nay.
  void _normalize() {
    final maxDay = _daysIn(_year, _month);
    if (_day > maxDay) _day = maxDay;
    final picked = DateTime(_year, _month, _day);
    if (picked.isAfter(widget.today)) {
      _month = widget.today.month;
      _day = widget.today.day;
    }
    _jump(_dayController, _day - 1);
    _jump(_monthController, _month - 1);
  }

  void _jump(FixedExtentScrollController controller, int index) {
    if (controller.hasClients && controller.selectedItem != index) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && controller.hasClients) {
          controller.animateToItem(index, duration: GtDurations.micro, curve: GtEasing.decelerate);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final years = [for (var y = _minYear; y <= widget.today.year; y++) y];
    return Padding(
      padding: const EdgeInsets.fromLTRB(GtSpace.s4, GtSpace.s3, GtSpace.s4, GtSpace.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: c.borderDefault,
                borderRadius: BorderRadius.circular(GtRadius.pill),
              ),
            ),
          ),
          const SizedBox(height: GtSpace.s3),
          Row(
            children: [
              GtButton.ghost(label: 'Hủy', onPressed: () => Navigator.of(context).pop()),
              Expanded(
                child: Text(
                  'Chọn ngày sinh',
                  textAlign: TextAlign.center,
                  style: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
                ),
              ),
              GtButton.ghost(
                label: 'Xong',
                onPressed: () => Navigator.of(context).pop(DateTime(_year, _month, _day)),
              ),
            ],
          ),
          const SizedBox(height: GtSpace.s3),
          SizedBox(
            height: _itemExtent * _visibleItems,
            child: Stack(
              children: [
                // Nền nổi bật của dòng đang chọn
                Center(
                  child: Container(
                    height: _itemExtent,
                    decoration: BoxDecoration(
                      color: c.surfaceSunken,
                      borderRadius: BorderRadius.circular(GtRadius.md),
                    ),
                  ),
                ),
                Row(
                  children: [
                    _wheel(
                      label: 'Ngày',
                      controller: _dayController,
                      values: [for (var d = 1; d <= _daysIn(_year, _month); d++) d],
                      selected: _day,
                      text: (d) => '$d',
                      onSelected: (d) => setState(() {
                        _day = d;
                        _normalize();
                      }),
                    ),
                    _wheel(
                      label: 'Tháng',
                      controller: _monthController,
                      values: [for (var m = 1; m <= 12; m++) m],
                      selected: _month,
                      text: (m) => 'Tháng $m',
                      flex: 3,
                      onSelected: (m) => setState(() {
                        _month = m;
                        _normalize();
                      }),
                    ),
                    _wheel(
                      label: 'Năm',
                      controller: _yearController,
                      values: years,
                      selected: _year,
                      text: (y) => '$y',
                      onSelected: (y) => setState(() {
                        _year = y;
                        _normalize();
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: GtSpace.s4),
          Text(
            'Ngày sinh không hiển thị công khai.',
            textAlign: TextAlign.center,
            style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _wheel({
    required String label,
    required FixedExtentScrollController controller,
    required List<int> values,
    required int selected,
    required String Function(int) text,
    required ValueChanged<int> onSelected,
    int flex = 2,
  }) {
    final c = context.gt;
    return Expanded(
      flex: flex,
      child: Semantics(
        label: label,
        value: text(selected),
        child: ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: _itemExtent,
          physics: const FixedExtentScrollPhysics(),
          diameterRatio: 3,
          overAndUnderCenterOpacity: 0.6,
          onSelectedItemChanged: (i) {
            if (i >= 0 && i < values.length && values[i] != selected) onSelected(values[i]);
          },
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: values.length,
            builder: (context, i) {
              final isSelected = values[i] == selected;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                // Bấm thẳng vào số để chọn
                onTap: () => controller.animateToItem(
                  i,
                  duration: GtDurations.base,
                  curve: GtEasing.decelerate,
                ),
                child: Center(
                  child: Text(
                    text(values[i]),
                    style: isSelected
                        ? GtTextStyles.labelLg.copyWith(color: c.textPrimary)
                        : GtTextStyles.bodyMd.copyWith(color: c.textMuted),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

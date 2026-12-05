import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Thanh tiến độ luồng làm quen 2 bước (APP-05 STT 1, APP-06) kèm tiêu đề và mô tả.
class OnboardingStepHeader extends StatelessWidget {
  const OnboardingStepHeader({
    super.key,
    required this.step,
    required this.title,
    required this.description,
    this.totalSteps = 2,
  });

  final int step;
  final int totalSteps;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Bước $step trên $totalSteps',
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (var i = 1; i <= totalSteps; i++) ...[
                    if (i > 1) const SizedBox(width: GtSpace.s2),
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: i <= step ? c.action : c.borderDefault,
                          borderRadius: BorderRadius.circular(GtRadius.pill),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: GtSpace.s2),
              Text(
                'Bước $step trên $totalSteps',
                style: GtTextStyles.labelMd.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: GtSpace.s5),
        Semantics(
          header: true,
          child: Text(title, style: GtTextStyles.displayLg.copyWith(color: c.textPrimary)),
        ),
        const SizedBox(height: GtSpace.s2),
        Text(description, style: GtTextStyles.bodyLg.copyWith(color: c.textSecondary)),
      ],
    );
  }
}

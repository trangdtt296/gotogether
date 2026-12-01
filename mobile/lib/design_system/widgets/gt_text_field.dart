import 'package:gotogether/design_system/tokens/gt_colors.dart';
import 'package:gotogether/design_system/tokens/gt_radius.dart';
import 'package:material_ui/material_ui.dart';

/// Trạng thái viền ô nhập theo wireframe: bình thường / đang nhập / lỗi / hợp lệ.
enum GtFieldState { normal, focused, error, valid }

/// Ô nhập chuẩn: cao 56, bo 16, viền 2 px đổi màu theo trạng thái.
class GtTextField extends StatelessWidget {
  const GtTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.isValid = false,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final bool isValid;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  static Color borderColor(GtFieldState state) => switch (state) {
        GtFieldState.normal => GtColors.line,
        GtFieldState.focused => GtColors.ink,
        GtFieldState.error => GtColors.red,
        GtFieldState.valid => GtColors.mint,
      };

  OutlineInputBorder _border(GtFieldState state) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(GtRadius.input),
        borderSide: BorderSide(color: borderColor(state), width: 2),
      );

  @override
  Widget build(BuildContext context) {
    final idle = errorText != null
        ? GtFieldState.error
        : (isValid ? GtFieldState.valid : GtFieldState.normal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            errorStyle: const TextStyle(color: GtColors.redText, fontWeight: FontWeight.w700),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
            enabledBorder: _border(idle),
            focusedBorder: _border(errorText != null ? GtFieldState.error : GtFieldState.focused),
            errorBorder: _border(GtFieldState.error),
            focusedErrorBorder: _border(GtFieldState.error),
          ),
        ),
      ],
    );
  }
}

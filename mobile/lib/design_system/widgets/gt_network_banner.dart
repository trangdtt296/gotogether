import 'package:gotogether/design_system/tokens/gt_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Banner lỗi mạng đầu màn hình, không khóa app (QĐ-22).
class GtNetworkBanner extends StatelessWidget {
  const GtNetworkBanner({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GtColors.ink,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ),
              if (onRetry != null)
                TextButton(
                  onPressed: onRetry,
                  child: const Text('Thử lại', style: TextStyle(color: GtColors.mustard)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

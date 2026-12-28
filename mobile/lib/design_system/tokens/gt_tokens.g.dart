// GENERATED FILE – không sửa tay. Nguồn: contracts/design/. Chạy: node scripts/gen-design-tokens.mjs
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs

import 'package:material_ui/material_ui.dart';

/// Tên họ font khai báo trong pubspec.yaml (nhúng .ttf để chạy được khi không có mạng).
abstract final class GtFonts {
  static const display = 'Nunito';
  static const body = 'Be Vietnam Pro';
  static const mono = 'monospace';
}

/// Màu theo theme (58 token). Đọc trong widget: `context.gt.surfacePage`.
@immutable
class GtColors extends ThemeExtension<GtColors> {
  const GtColors({
    required this.surfacePage,
    required this.surfaceApp,
    required this.surfaceCard,
    required this.surfaceSunken,
    required this.surfaceInverse,
    required this.surfaceScrim,
    required this.borderHairline,
    required this.borderDefault,
    required this.borderStrong,
    required this.borderFocus,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textDisabled,
    required this.textOnBrand,
    required this.textOnAccent,
    required this.textOnInverse,
    required this.brandCoral,
    required this.brandMustard,
    required this.brandMint,
    required this.brandSky,
    required this.brandInk,
    required this.brandCream,
    required this.action,
    required this.actionHover,
    required this.actionPressed,
    required this.actionStrong,
    required this.actionText,
    required this.actionTint,
    required this.accent,
    required this.accentTint,
    required this.success,
    required this.successText,
    required this.successTint,
    required this.warning,
    required this.warningText,
    required this.warningTint,
    required this.danger,
    required this.dangerText,
    required this.dangerTint,
    required this.info,
    required this.infoText,
    required this.infoTint,
    required this.premium,
    required this.premiumText,
    required this.premiumTint,
    required this.diffEasy,
    required this.diffEasyText,
    required this.diffMedium,
    required this.diffMediumText,
    required this.diffHard,
    required this.diffHardText,
    required this.diffHardTint,
    required this.data1,
    required this.data2,
    required this.data3,
    required this.data4,
    required this.data5,
  });

  /// Nền trang / Scaffold background. Mobile: giấy kem. Admin: #f6f7fa ở light (xem surface-app).
  final Color surfacePage;

  /// Nền vùng làm việc Web Admin (dày dữ liệu, trung tính hơn giấy kem).
  final Color surfaceApp;

  /// Thẻ, popup, sheet, hàng bảng.
  final Color surfaceCard;

  /// Vùng lõm: ô trống hộ chiếu, skeleton, nền input chỉ đọc.
  final Color surfaceSunken;

  /// Sidebar admin, snackbar, tooltip; chữ dùng text-on-inverse.
  final Color surfaceInverse;

  /// Lớp mờ sau dialog và bottom sheet.
  final Color surfaceScrim;

  /// Đường kẻ trang trí, phân cách danh sách. KHÔNG dùng làm viền control.
  final Color borderHairline;

  /// Viền thẻ, viền bảng.
  final Color borderDefault;

  /// Viền control (input, checkbox, nút phụ): ≥ 3:1 trên mọi surface.
  final Color borderStrong;

  /// Vòng focus, luôn vẽ với offset 2px bằng màu surface nền.
  final Color borderFocus;

  /// Chữ chính.
  final Color textPrimary;

  /// Mô tả, chú thích, nhãn. Thay cho #6A7390 cũ (chỉ đạt 4,46:1).
  final Color textSecondary;

  /// Chữ phụ cỡ ≥ 18px/700 hoặc ≥ 24px; không dùng cho chữ nhỏ trên giấy kem.
  final Color textMuted;

  /// Chữ của control disabled (miễn kiểm tra tương phản, luôn kèm dấu hiệu khác).
  final Color textDisabled;

  /// Chữ trên nền action/danger đặc.
  final Color textOnBrand;

  /// Chữ trên nền mustard / mint / sky đặc — luôn là mực, không bao giờ trắng.
  final Color textOnAccent;

  /// Chữ trên surface-inverse.
  final Color textOnInverse;

  /// Đỏ san hô: logo, nhận diện, nhiệm vụ Khó.
  final Color brandCoral;

  /// Vàng nắng: chữ T trong logo, tem hiếm, Premium.
  final Color brandMustard;

  /// Xanh bạc hà: hoàn thành, nhiệm vụ Dễ, cây xanh.
  final Color brandMint;

  /// Xanh trời: hồ nước, bầu trời, họa tiết phụ.
  final Color brandSky;

  /// Mực: chữ chính, nét ngang trong logo, nút phụ.
  final Color brandInk;

  /// Kem sáng: nền giấy, hai con đường trong logo.
  final Color brandCream;

  /// Màu nhấn: viền, icon, chấm báo, tab đang chọn. Không đặt chữ lên nền này (text-on-brand ở light = 3,09:1).
  final Color action;

  /// Hover trên web; mobile không có hover.
  final Color actionHover;

  /// Trạng thái nhấn.
  final Color actionPressed;

  /// Nền nút chính của app, nút admin và icon-button: trắng trên nền này đạt 5,35:1.
  final Color actionStrong;

  /// Chữ và icon màu đỏ trên nền sáng (≥ 4,5:1). Thay #E0402F ở cỡ chữ nhỏ.
  final Color actionText;

  /// Nền nhạt màu chính: hàng được chọn, chip, quầng nền trang.
  final Color actionTint;

  /// Màu phụ đi cùng action: cuối vạch tab, điểm nhấn trang trí. Không dùng cho chữ.
  final Color accent;

  /// Quầng màu phụ ở nền trang và khối tiêu đề.
  final Color accentTint;

  /// Nền đặc trạng thái thành công (chữ text-on-accent).
  final Color success;

  /// Chữ, icon, viền trạng thái thành công.
  final Color successText;

  /// Nền nhạt thành công.
  final Color successTint;

  /// Nền đặc cảnh báo (chữ text-on-accent).
  final Color warning;

  /// Chữ, icon, viền cảnh báo.
  final Color warningText;

  /// Nền nhạt cảnh báo.
  final Color warningTint;

  /// Nền đặc hành động phá hủy (xóa, giải tán nhóm).
  final Color danger;

  /// Chữ, icon, viền lỗi và hành động phá hủy.
  final Color dangerText;

  /// Nền nhạt lỗi.
  final Color dangerTint;

  /// Nền đặc thông tin (chữ text-on-accent).
  final Color info;

  /// Chữ, icon, viền thông tin.
  final Color infoText;

  /// Nền nhạt thông tin.
  final Color infoTint;

  /// Nền đặc Premium / tem hiếm (chữ text-on-accent).
  final Color premium;

  /// Chữ và icon Premium, viền vương miện.
  final Color premiumText;

  /// Nền nhạt Premium, ô bí mật bị khóa.
  final Color premiumTint;

  /// Nhiệm vụ Dễ (1 điểm). Luôn kèm chữ 'Dễ' (vd 'Dễ +1').
  final Color diffEasy;

  /// Chữ và viền nhãn Dễ.
  final Color diffEasyText;

  /// Nhiệm vụ Vừa (2 điểm). Luôn kèm chữ 'Vừa'.
  final Color diffMedium;

  /// Chữ và viền nhãn Vừa.
  final Color diffMediumText;

  /// Nhiệm vụ Khó (3 điểm). Luôn kèm chữ 'Khó'.
  final Color diffHard;

  /// Chữ và viền nhãn Khó.
  final Color diffHardText;

  /// Nền nhạt nhãn Khó.
  final Color diffHardTint;

  /// Chuỗi 1 trong biểu đồ admin (ADM-02).
  final Color data1;

  /// Chuỗi 2.
  final Color data2;

  /// Chuỗi 3.
  final Color data3;

  /// Chuỗi 4.
  final Color data4;

  /// Chuỗi 5.
  final Color data5;

  static const light = GtColors(
    surfacePage: Color(0xFFFFF8EE),
    surfaceApp: Color(0xFFF6F7FA),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFF6EEE2),
    surfaceInverse: Color(0xFF1E2A4A),
    surfaceScrim: Color(0xCC1E2A4A),
    borderHairline: Color(0xFFF0E4D2),
    borderDefault: Color(0xFFE3D5BF),
    borderStrong: Color(0xFF8A7556),
    borderFocus: Color(0xFF1E2A4A),
    textPrimary: Color(0xFF1E2A4A),
    textSecondary: Color(0xFF5F6884),
    textMuted: Color(0xFF6A7390),
    textDisabled: Color(0xFF9AA2B8),
    textOnBrand: Color(0xFFFFFFFF),
    textOnAccent: Color(0xFF1E2A4A),
    textOnInverse: Color(0xFFF7EFE3),
    brandCoral: Color(0xFFFF5A47),
    brandMustard: Color(0xFFFFC83A),
    brandMint: Color(0xFF2ED3A0),
    brandSky: Color(0xFF4CB8FF),
    brandInk: Color(0xFF1E2A4A),
    brandCream: Color(0xFFFFF8EE),
    action: Color(0xFFFF5A47),
    actionHover: Color(0xFFF24C38),
    actionPressed: Color(0xFFE0402F),
    actionStrong: Color(0xFFC9301C),
    actionText: Color(0xFFC9301C),
    actionTint: Color(0xFFFFE8E3),
    accent: Color(0xFFFFC83A),
    accentTint: Color(0xFFFFF0CC),
    success: Color(0xFF2ED3A0),
    successText: Color(0xFF0B6B4D),
    successTint: Color(0xFFD9F7EC),
    warning: Color(0xFFFFC83A),
    warningText: Color(0xFF7A4E00),
    warningTint: Color(0xFFFFF0CC),
    danger: Color(0xFFD93A28),
    dangerText: Color(0xFFB32A17),
    dangerTint: Color(0xFFFFE8E3),
    info: Color(0xFF4CB8FF),
    infoText: Color(0xFF175E90),
    infoTint: Color(0xFFE1F2FF),
    premium: Color(0xFFFFC83A),
    premiumText: Color(0xFF8A5A00),
    premiumTint: Color(0xFFFFF0CC),
    diffEasy: Color(0xFF2ED3A0),
    diffEasyText: Color(0xFF0B6B4D),
    diffMedium: Color(0xFFFFC83A),
    diffMediumText: Color(0xFF7A4E00),
    diffHard: Color(0xFFFF5A47),
    diffHardText: Color(0xFFC9301C),
    diffHardTint: Color(0xFFFFE8E3),
    data1: Color(0xFF2F6FEB),
    data2: Color(0xFFFF5A47),
    data3: Color(0xFFFFC83A),
    data4: Color(0xFF2ED3A0),
    data5: Color(0xFF7A5AA8),
  );

  static const dark = GtColors(
    surfacePage: Color(0xFF141A2E),
    surfaceApp: Color(0xFF0F1424),
    surfaceCard: Color(0xFF1E2A4A),
    surfaceSunken: Color(0xFF0F1424),
    surfaceInverse: Color(0xFFF7EFE3),
    surfaceScrim: Color(0xE60A0F1A),
    borderHairline: Color(0xFF2E3B5A),
    borderDefault: Color(0xFF3A4768),
    borderStrong: Color(0xFF6B7796),
    borderFocus: Color(0xFFFFC83A),
    textPrimary: Color(0xFFF7EFE3),
    textSecondary: Color(0xFFAEB7CF),
    textMuted: Color(0xFF8F99B5),
    textDisabled: Color(0xFF5C6888),
    textOnBrand: Color(0xFF1E2A4A),
    textOnAccent: Color(0xFF1E2A4A),
    textOnInverse: Color(0xFF1E2A4A),
    brandCoral: Color(0xFFFF7A6B),
    brandMustard: Color(0xFFFFC83A),
    brandMint: Color(0xFF2ED3A0),
    brandSky: Color(0xFF4CB8FF),
    brandInk: Color(0xFF1E2A4A),
    brandCream: Color(0xFFFFF8EE),
    action: Color(0xFFFF7A6B),
    actionHover: Color(0xFFFF8F82),
    actionPressed: Color(0xFFF27567),
    actionStrong: Color(0xFFFF8A7A),
    actionText: Color(0xFFFF8A7A),
    actionTint: Color(0xFF3A1E1A),
    accent: Color(0xFFFFC83A),
    accentTint: Color(0xFF3A2C12),
    success: Color(0xFF2ED3A0),
    successText: Color(0xFF5CD6A8),
    successTint: Color(0xFF15372C),
    warning: Color(0xFFFFC83A),
    warningText: Color(0xFFF5C86B),
    warningTint: Color(0xFF3A2C12),
    danger: Color(0xFFFF7A6B),
    dangerText: Color(0xFFFF9A8C),
    dangerTint: Color(0xFF3A1E1A),
    info: Color(0xFF4CB8FF),
    infoText: Color(0xFF7FC9FF),
    infoTint: Color(0xFF13293C),
    premium: Color(0xFFFFC83A),
    premiumText: Color(0xFFFFD166),
    premiumTint: Color(0xFF3A2C12),
    diffEasy: Color(0xFF2ED3A0),
    diffEasyText: Color(0xFF5CD6A8),
    diffMedium: Color(0xFFFFC83A),
    diffMediumText: Color(0xFFF5C86B),
    diffHard: Color(0xFFFF7A6B),
    diffHardText: Color(0xFFFF8A7A),
    diffHardTint: Color(0xFF3A1E1A),
    data1: Color(0xFF7FA8FF),
    data2: Color(0xFFFF8A7A),
    data3: Color(0xFFFFC83A),
    data4: Color(0xFF2ED3A0),
    data5: Color(0xFFB79CE0),
  );

  /// Soda chanh
  static const soda = GtColors(
    surfacePage: Color(0xFFFFFFFF),
    surfaceApp: Color(0xFFFAFCFF),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFEBF2FF),
    surfaceInverse: Color(0xFF0A1F5C),
    surfaceScrim: Color(0xCC0A1F5C),
    borderHairline: Color(0xFFDFE9FC),
    borderDefault: Color(0xFFC5D7FA),
    borderStrong: Color(0xFF5F78B8),
    borderFocus: Color(0xFF0A1F5C),
    textPrimary: Color(0xFF0A1F5C),
    textSecondary: Color(0xFF46557F),
    textMuted: Color(0xFF56658F),
    textDisabled: Color(0xFF98A4C4),
    textOnBrand: Color(0xFFFFFFFF),
    textOnAccent: Color(0xFF1E2A4A),
    textOnInverse: Color(0xFFF2F6FF),
    brandCoral: Color(0xFFFF5A47),
    brandMustard: Color(0xFFFFC83A),
    brandMint: Color(0xFF2ED3A0),
    brandSky: Color(0xFF4CB8FF),
    brandInk: Color(0xFF1E2A4A),
    brandCream: Color(0xFFFFF8EE),
    action: Color(0xFF1466FF),
    actionHover: Color(0xFF0F57E0),
    actionPressed: Color(0xFF0B47BD),
    actionStrong: Color(0xFF0F57E0),
    actionText: Color(0xFF0F57E0),
    actionTint: Color(0xFFD6E6FF),
    accent: Color(0xFFFFE100),
    accentTint: Color(0xFFFFF6A3),
    success: Color(0xFF2ED3A0),
    successText: Color(0xFF0B6B4D),
    successTint: Color(0xFFD9F7EC),
    warning: Color(0xFFFFC83A),
    warningText: Color(0xFF7A4E00),
    warningTint: Color(0xFFFFF0CC),
    danger: Color(0xFFD93A28),
    dangerText: Color(0xFFB32A17),
    dangerTint: Color(0xFFFFE8E3),
    info: Color(0xFF4CB8FF),
    infoText: Color(0xFF175E90),
    infoTint: Color(0xFFE1F2FF),
    premium: Color(0xFFFFC83A),
    premiumText: Color(0xFF8A5A00),
    premiumTint: Color(0xFFFFF0CC),
    diffEasy: Color(0xFF2ED3A0),
    diffEasyText: Color(0xFF0B6B4D),
    diffMedium: Color(0xFFFFC83A),
    diffMediumText: Color(0xFF7A4E00),
    diffHard: Color(0xFFFF5A47),
    diffHardText: Color(0xFFC9301C),
    diffHardTint: Color(0xFFFFE8E3),
    data1: Color(0xFF2F6FEB),
    data2: Color(0xFFFF5A47),
    data3: Color(0xFFFFC83A),
    data4: Color(0xFF2ED3A0),
    data5: Color(0xFF7A5AA8),
  );

  /// Matcha dâu
  static const matcha = GtColors(
    surfacePage: Color(0xFFF7F9EE),
    surfaceApp: Color(0xFFF7F8F3),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFECF0DC),
    surfaceInverse: Color(0xFF23301A),
    surfaceScrim: Color(0xCC23301A),
    borderHairline: Color(0xFFE2E8CF),
    borderDefault: Color(0xFFD0D9B6),
    borderStrong: Color(0xFF75834F),
    borderFocus: Color(0xFF23301A),
    textPrimary: Color(0xFF23301A),
    textSecondary: Color(0xFF566049),
    textMuted: Color(0xFF667057),
    textDisabled: Color(0xFFA0A893),
    textOnBrand: Color(0xFFFFFFFF),
    textOnAccent: Color(0xFF1E2A4A),
    textOnInverse: Color(0xFFF5F8EA),
    brandCoral: Color(0xFFFF5A47),
    brandMustard: Color(0xFFFFC83A),
    brandMint: Color(0xFF2ED3A0),
    brandSky: Color(0xFF4CB8FF),
    brandInk: Color(0xFF1E2A4A),
    brandCream: Color(0xFFFFF8EE),
    action: Color(0xFF5F8F2F),
    actionHover: Color(0xFF527D27),
    actionPressed: Color(0xFF456A20),
    actionStrong: Color(0xFF456A20),
    actionText: Color(0xFF456A20),
    actionTint: Color(0xFFE4F0CF),
    accent: Color(0xFFFF8FAB),
    accentTint: Color(0xFFFFE6EC),
    success: Color(0xFF2ED3A0),
    successText: Color(0xFF0B6B4D),
    successTint: Color(0xFFD9F7EC),
    warning: Color(0xFFFFC83A),
    warningText: Color(0xFF7A4E00),
    warningTint: Color(0xFFFFF0CC),
    danger: Color(0xFFD93A28),
    dangerText: Color(0xFFB32A17),
    dangerTint: Color(0xFFFFE8E3),
    info: Color(0xFF4CB8FF),
    infoText: Color(0xFF175E90),
    infoTint: Color(0xFFE1F2FF),
    premium: Color(0xFFFFC83A),
    premiumText: Color(0xFF8A5A00),
    premiumTint: Color(0xFFFFF0CC),
    diffEasy: Color(0xFF2ED3A0),
    diffEasyText: Color(0xFF0B6B4D),
    diffMedium: Color(0xFFFFC83A),
    diffMediumText: Color(0xFF7A4E00),
    diffHard: Color(0xFFFF5A47),
    diffHardText: Color(0xFFC9301C),
    diffHardTint: Color(0xFFFFE8E3),
    data1: Color(0xFF2F6FEB),
    data2: Color(0xFFFF5A47),
    data3: Color(0xFFFFC83A),
    data4: Color(0xFF2ED3A0),
    data5: Color(0xFF7A5AA8),
  );

  /// Đêm neon
  static const night = GtColors(
    surfacePage: Color(0xFF0E1430),
    surfaceApp: Color(0xFF0E1430),
    surfaceCard: Color(0xFF1A2247),
    surfaceSunken: Color(0xFF232D58),
    surfaceInverse: Color(0xFF33407F),
    surfaceScrim: Color(0xD9050818),
    borderHairline: Color(0xFF2B3563),
    borderDefault: Color(0xFF3A4678),
    borderStrong: Color(0xFF7480B3),
    borderFocus: Color(0xFFFF7AD9),
    textPrimary: Color(0xFFF1F4FF),
    textSecondary: Color(0xFFB4BDDE),
    textMuted: Color(0xFF97A2CA),
    textDisabled: Color(0xFF626D95),
    textOnBrand: Color(0xFF0B1130),
    textOnAccent: Color(0xFF0B1130),
    textOnInverse: Color(0xFFFFFFFF),
    brandCoral: Color(0xFFFF7A6B),
    brandMustard: Color(0xFFFFC83A),
    brandMint: Color(0xFF2ED3A0),
    brandSky: Color(0xFF4CB8FF),
    brandInk: Color(0xFF1E2A4A),
    brandCream: Color(0xFFFFF8EE),
    action: Color(0xFF35D6FF),
    actionHover: Color(0xFF5FDFFF),
    actionPressed: Color(0xFF1FBCE4),
    actionStrong: Color(0xFF35D6FF),
    actionText: Color(0xFF5FDFFF),
    actionTint: Color(0xFF123A57),
    accent: Color(0xFFFF7AD9),
    accentTint: Color(0xFF41204D),
    success: Color(0xFF2ED3A0),
    successText: Color(0xFF5CD6A8),
    successTint: Color(0xFF15372C),
    warning: Color(0xFFFFC83A),
    warningText: Color(0xFFF5C86B),
    warningTint: Color(0xFF3A2C12),
    danger: Color(0xFFFF7A6B),
    dangerText: Color(0xFFFF9A8C),
    dangerTint: Color(0xFF3A1E1A),
    info: Color(0xFF4CB8FF),
    infoText: Color(0xFF7FC9FF),
    infoTint: Color(0xFF13293C),
    premium: Color(0xFFFFC83A),
    premiumText: Color(0xFFFFD166),
    premiumTint: Color(0xFF3A2C12),
    diffEasy: Color(0xFF2ED3A0),
    diffEasyText: Color(0xFF5CD6A8),
    diffMedium: Color(0xFFFFC83A),
    diffMediumText: Color(0xFFF5C86B),
    diffHard: Color(0xFFFF7A6B),
    diffHardText: Color(0xFFFF8A7A),
    diffHardTint: Color(0xFF3A1E1A),
    data1: Color(0xFF7FA8FF),
    data2: Color(0xFFFF8A7A),
    data3: Color(0xFFFFC83A),
    data4: Color(0xFF2ED3A0),
    data5: Color(0xFFB79CE0),
  );

  /// Tím neon
  static const violet = GtColors(
    surfacePage: Color(0xFF150E26),
    surfaceApp: Color(0xFF150E26),
    surfaceCard: Color(0xFF231839),
    surfaceSunken: Color(0xFF30224D),
    surfaceInverse: Color(0xFF5A3D99),
    surfaceScrim: Color(0xD9080410),
    borderHairline: Color(0xFF372A55),
    borderDefault: Color(0xFF483869),
    borderStrong: Color(0xFF8674B3),
    borderFocus: Color(0xFFC6F432),
    textPrimary: Color(0xFFF5F0FF),
    textSecondary: Color(0xFFC3B6E0),
    textMuted: Color(0xFFA596C9),
    textDisabled: Color(0xFF6D6090),
    textOnBrand: Color(0xFF1B0F33),
    textOnAccent: Color(0xFF1B0F33),
    textOnInverse: Color(0xFFFFFFFF),
    brandCoral: Color(0xFFFF7A6B),
    brandMustard: Color(0xFFFFC83A),
    brandMint: Color(0xFF2ED3A0),
    brandSky: Color(0xFF4CB8FF),
    brandInk: Color(0xFF1E2A4A),
    brandCream: Color(0xFFFFF8EE),
    action: Color(0xFFB48CFF),
    actionHover: Color(0xFFC6A6FF),
    actionPressed: Color(0xFF9D70F0),
    actionStrong: Color(0xFFB48CFF),
    actionText: Color(0xFFC6A6FF),
    actionTint: Color(0xFF38225F),
    accent: Color(0xFFC6F432),
    accentTint: Color(0xFF2F3D14),
    success: Color(0xFF2ED3A0),
    successText: Color(0xFF5CD6A8),
    successTint: Color(0xFF15372C),
    warning: Color(0xFFFFC83A),
    warningText: Color(0xFFF5C86B),
    warningTint: Color(0xFF3A2C12),
    danger: Color(0xFFFF7A6B),
    dangerText: Color(0xFFFF9A8C),
    dangerTint: Color(0xFF3A1E1A),
    info: Color(0xFF4CB8FF),
    infoText: Color(0xFF7FC9FF),
    infoTint: Color(0xFF13293C),
    premium: Color(0xFFFFC83A),
    premiumText: Color(0xFFFFD166),
    premiumTint: Color(0xFF3A2C12),
    diffEasy: Color(0xFF2ED3A0),
    diffEasyText: Color(0xFF5CD6A8),
    diffMedium: Color(0xFFFFC83A),
    diffMediumText: Color(0xFFF5C86B),
    diffHard: Color(0xFFFF7A6B),
    diffHardText: Color(0xFFFF8A7A),
    diffHardTint: Color(0xFF3A1E1A),
    data1: Color(0xFF7FA8FF),
    data2: Color(0xFFFF8A7A),
    data3: Color(0xFFFFC83A),
    data4: Color(0xFF2ED3A0),
    data5: Color(0xFFB79CE0),
  );

  /// Hoàng hôn
  static const dusk = GtColors(
    surfacePage: Color(0xFF1A1311),
    surfaceApp: Color(0xFF1A1311),
    surfaceCard: Color(0xFF2A1F1B),
    surfaceSunken: Color(0xFF382A24),
    surfaceInverse: Color(0xFF7A4226),
    surfaceScrim: Color(0xD90A0605),
    borderHairline: Color(0xFF40312A),
    borderDefault: Color(0xFF524038),
    borderStrong: Color(0xFF96796A),
    borderFocus: Color(0xFFFFD166),
    textPrimary: Color(0xFFFFF3EA),
    textSecondary: Color(0xFFD6BFB1),
    textMuted: Color(0xFFB59C8D),
    textDisabled: Color(0xFF7B675C),
    textOnBrand: Color(0xFF2A1208),
    textOnAccent: Color(0xFF2A1208),
    textOnInverse: Color(0xFFFFFFFF),
    brandCoral: Color(0xFFFF7A6B),
    brandMustard: Color(0xFFFFC83A),
    brandMint: Color(0xFF2ED3A0),
    brandSky: Color(0xFF4CB8FF),
    brandInk: Color(0xFF1E2A4A),
    brandCream: Color(0xFFFFF8EE),
    action: Color(0xFFFF9248),
    actionHover: Color(0xFFFFA869),
    actionPressed: Color(0xFFEB7A2C),
    actionStrong: Color(0xFFFF9248),
    actionText: Color(0xFFFFA869),
    actionTint: Color(0xFF4A2714),
    accent: Color(0xFFFFD166),
    accentTint: Color(0xFF40320F),
    success: Color(0xFF2ED3A0),
    successText: Color(0xFF5CD6A8),
    successTint: Color(0xFF15372C),
    warning: Color(0xFFFFC83A),
    warningText: Color(0xFFF5C86B),
    warningTint: Color(0xFF3A2C12),
    danger: Color(0xFFFF7A6B),
    dangerText: Color(0xFFFF9A8C),
    dangerTint: Color(0xFF3A1E1A),
    info: Color(0xFF4CB8FF),
    infoText: Color(0xFF7FC9FF),
    infoTint: Color(0xFF13293C),
    premium: Color(0xFFFFC83A),
    premiumText: Color(0xFFFFD166),
    premiumTint: Color(0xFF3A2C12),
    diffEasy: Color(0xFF2ED3A0),
    diffEasyText: Color(0xFF5CD6A8),
    diffMedium: Color(0xFFFFC83A),
    diffMediumText: Color(0xFFF5C86B),
    diffHard: Color(0xFFFF7A6B),
    diffHardText: Color(0xFFFF8A7A),
    diffHardTint: Color(0xFF3A1E1A),
    data1: Color(0xFF7FA8FF),
    data2: Color(0xFFFF8A7A),
    data3: Color(0xFFFFC83A),
    data4: Color(0xFF2ED3A0),
    data5: Color(0xFFB79CE0),
  );

  @override
  GtColors copyWith({
    Color? surfacePage,
    Color? surfaceApp,
    Color? surfaceCard,
    Color? surfaceSunken,
    Color? surfaceInverse,
    Color? surfaceScrim,
    Color? borderHairline,
    Color? borderDefault,
    Color? borderStrong,
    Color? borderFocus,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textDisabled,
    Color? textOnBrand,
    Color? textOnAccent,
    Color? textOnInverse,
    Color? brandCoral,
    Color? brandMustard,
    Color? brandMint,
    Color? brandSky,
    Color? brandInk,
    Color? brandCream,
    Color? action,
    Color? actionHover,
    Color? actionPressed,
    Color? actionStrong,
    Color? actionText,
    Color? actionTint,
    Color? accent,
    Color? accentTint,
    Color? success,
    Color? successText,
    Color? successTint,
    Color? warning,
    Color? warningText,
    Color? warningTint,
    Color? danger,
    Color? dangerText,
    Color? dangerTint,
    Color? info,
    Color? infoText,
    Color? infoTint,
    Color? premium,
    Color? premiumText,
    Color? premiumTint,
    Color? diffEasy,
    Color? diffEasyText,
    Color? diffMedium,
    Color? diffMediumText,
    Color? diffHard,
    Color? diffHardText,
    Color? diffHardTint,
    Color? data1,
    Color? data2,
    Color? data3,
    Color? data4,
    Color? data5,
  }) => GtColors(
    surfacePage: surfacePage ?? this.surfacePage,
    surfaceApp: surfaceApp ?? this.surfaceApp,
    surfaceCard: surfaceCard ?? this.surfaceCard,
    surfaceSunken: surfaceSunken ?? this.surfaceSunken,
    surfaceInverse: surfaceInverse ?? this.surfaceInverse,
    surfaceScrim: surfaceScrim ?? this.surfaceScrim,
    borderHairline: borderHairline ?? this.borderHairline,
    borderDefault: borderDefault ?? this.borderDefault,
    borderStrong: borderStrong ?? this.borderStrong,
    borderFocus: borderFocus ?? this.borderFocus,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textMuted: textMuted ?? this.textMuted,
    textDisabled: textDisabled ?? this.textDisabled,
    textOnBrand: textOnBrand ?? this.textOnBrand,
    textOnAccent: textOnAccent ?? this.textOnAccent,
    textOnInverse: textOnInverse ?? this.textOnInverse,
    brandCoral: brandCoral ?? this.brandCoral,
    brandMustard: brandMustard ?? this.brandMustard,
    brandMint: brandMint ?? this.brandMint,
    brandSky: brandSky ?? this.brandSky,
    brandInk: brandInk ?? this.brandInk,
    brandCream: brandCream ?? this.brandCream,
    action: action ?? this.action,
    actionHover: actionHover ?? this.actionHover,
    actionPressed: actionPressed ?? this.actionPressed,
    actionStrong: actionStrong ?? this.actionStrong,
    actionText: actionText ?? this.actionText,
    actionTint: actionTint ?? this.actionTint,
    accent: accent ?? this.accent,
    accentTint: accentTint ?? this.accentTint,
    success: success ?? this.success,
    successText: successText ?? this.successText,
    successTint: successTint ?? this.successTint,
    warning: warning ?? this.warning,
    warningText: warningText ?? this.warningText,
    warningTint: warningTint ?? this.warningTint,
    danger: danger ?? this.danger,
    dangerText: dangerText ?? this.dangerText,
    dangerTint: dangerTint ?? this.dangerTint,
    info: info ?? this.info,
    infoText: infoText ?? this.infoText,
    infoTint: infoTint ?? this.infoTint,
    premium: premium ?? this.premium,
    premiumText: premiumText ?? this.premiumText,
    premiumTint: premiumTint ?? this.premiumTint,
    diffEasy: diffEasy ?? this.diffEasy,
    diffEasyText: diffEasyText ?? this.diffEasyText,
    diffMedium: diffMedium ?? this.diffMedium,
    diffMediumText: diffMediumText ?? this.diffMediumText,
    diffHard: diffHard ?? this.diffHard,
    diffHardText: diffHardText ?? this.diffHardText,
    diffHardTint: diffHardTint ?? this.diffHardTint,
    data1: data1 ?? this.data1,
    data2: data2 ?? this.data2,
    data3: data3 ?? this.data3,
    data4: data4 ?? this.data4,
    data5: data5 ?? this.data5,
  );

  @override
  GtColors lerp(GtColors? other, double t) {
    if (other == null) return this;
    return GtColors(
      surfacePage: Color.lerp(surfacePage, other.surfacePage, t)!,
      surfaceApp: Color.lerp(surfaceApp, other.surfaceApp, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      surfaceInverse: Color.lerp(surfaceInverse, other.surfaceInverse, t)!,
      surfaceScrim: Color.lerp(surfaceScrim, other.surfaceScrim, t)!,
      borderHairline: Color.lerp(borderHairline, other.borderHairline, t)!,
      borderDefault: Color.lerp(borderDefault, other.borderDefault, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      borderFocus: Color.lerp(borderFocus, other.borderFocus, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      textOnBrand: Color.lerp(textOnBrand, other.textOnBrand, t)!,
      textOnAccent: Color.lerp(textOnAccent, other.textOnAccent, t)!,
      textOnInverse: Color.lerp(textOnInverse, other.textOnInverse, t)!,
      brandCoral: Color.lerp(brandCoral, other.brandCoral, t)!,
      brandMustard: Color.lerp(brandMustard, other.brandMustard, t)!,
      brandMint: Color.lerp(brandMint, other.brandMint, t)!,
      brandSky: Color.lerp(brandSky, other.brandSky, t)!,
      brandInk: Color.lerp(brandInk, other.brandInk, t)!,
      brandCream: Color.lerp(brandCream, other.brandCream, t)!,
      action: Color.lerp(action, other.action, t)!,
      actionHover: Color.lerp(actionHover, other.actionHover, t)!,
      actionPressed: Color.lerp(actionPressed, other.actionPressed, t)!,
      actionStrong: Color.lerp(actionStrong, other.actionStrong, t)!,
      actionText: Color.lerp(actionText, other.actionText, t)!,
      actionTint: Color.lerp(actionTint, other.actionTint, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentTint: Color.lerp(accentTint, other.accentTint, t)!,
      success: Color.lerp(success, other.success, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      successTint: Color.lerp(successTint, other.successTint, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningText: Color.lerp(warningText, other.warningText, t)!,
      warningTint: Color.lerp(warningTint, other.warningTint, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerText: Color.lerp(dangerText, other.dangerText, t)!,
      dangerTint: Color.lerp(dangerTint, other.dangerTint, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoText: Color.lerp(infoText, other.infoText, t)!,
      infoTint: Color.lerp(infoTint, other.infoTint, t)!,
      premium: Color.lerp(premium, other.premium, t)!,
      premiumText: Color.lerp(premiumText, other.premiumText, t)!,
      premiumTint: Color.lerp(premiumTint, other.premiumTint, t)!,
      diffEasy: Color.lerp(diffEasy, other.diffEasy, t)!,
      diffEasyText: Color.lerp(diffEasyText, other.diffEasyText, t)!,
      diffMedium: Color.lerp(diffMedium, other.diffMedium, t)!,
      diffMediumText: Color.lerp(diffMediumText, other.diffMediumText, t)!,
      diffHard: Color.lerp(diffHard, other.diffHard, t)!,
      diffHardText: Color.lerp(diffHardText, other.diffHardText, t)!,
      diffHardTint: Color.lerp(diffHardTint, other.diffHardTint, t)!,
      data1: Color.lerp(data1, other.data1, t)!,
      data2: Color.lerp(data2, other.data2, t)!,
      data3: Color.lerp(data3, other.data3, t)!,
      data4: Color.lerp(data4, other.data4, t)!,
      data5: Color.lerp(data5, other.data5, t)!,
    );
  }
}

/// Bóng đổ theo theme. Đọc trong widget: `context.gtShadows.card`.
@immutable
class GtShadows extends ThemeExtension<GtShadows> {
  const GtShadows({
    required this.none,
    required this.card,
    required this.raised,
    required this.sheet,
    required this.stamp,
  });

  /// Mặc định của hầu hết thẻ trên nền kem (dùng viền).
  final List<BoxShadow> none;

  /// Thẻ nổi nhẹ trên surface-app (admin), thẻ nhiệm vụ.
  final List<BoxShadow> card;

  /// Dropdown, popover, thẻ đang kéo (ADM-05).
  final List<BoxShadow> raised;

  /// Bottom sheet, dialog, drawer admin.
  final List<BoxShadow> sheet;

  /// Con tem vừa được đóng (chỉ 1 lớp, cảm giác in).
  final List<BoxShadow> stamp;

  static const light = GtShadows(
    none: <BoxShadow>[],
    card: [BoxShadow(color: Color(0x0F1E2A4A), offset: Offset(0.0, 1.0), blurRadius: 2.0), BoxShadow(color: Color(0x0D1E2A4A), offset: Offset(0.0, 2.0), blurRadius: 8.0)],
    raised: [BoxShadow(color: Color(0x1A1E2A4A), offset: Offset(0.0, 4.0), blurRadius: 16.0)],
    sheet: [BoxShadow(color: Color(0x291E2A4A), offset: Offset(0.0, -8.0), blurRadius: 32.0)],
    stamp: [BoxShadow(color: Color(0x1F1E2A4A), offset: Offset(0.0, 2.0), blurRadius: 0.0)],
  );

  static const dark = GtShadows(
    none: <BoxShadow>[],
    card: [BoxShadow(color: Color(0x80000000), offset: Offset(0.0, 1.0), blurRadius: 2.0)],
    raised: [BoxShadow(color: Color(0x8C000000), offset: Offset(0.0, 4.0), blurRadius: 16.0)],
    sheet: [BoxShadow(color: Color(0x99000000), offset: Offset(0.0, -8.0), blurRadius: 32.0)],
    stamp: [BoxShadow(color: Color(0x73000000), offset: Offset(0.0, 2.0), blurRadius: 0.0)],
  );

  /// Soda chanh
  static const soda = GtShadows(
    none: <BoxShadow>[],
    card: [BoxShadow(color: Color(0x0F0A1F5C), offset: Offset(0.0, 1.0), blurRadius: 2.0), BoxShadow(color: Color(0x0D0A1F5C), offset: Offset(0.0, 2.0), blurRadius: 8.0)],
    raised: [BoxShadow(color: Color(0x1A0A1F5C), offset: Offset(0.0, 4.0), blurRadius: 16.0)],
    sheet: [BoxShadow(color: Color(0x290A1F5C), offset: Offset(0.0, -8.0), blurRadius: 32.0)],
    stamp: [BoxShadow(color: Color(0x1F0A1F5C), offset: Offset(0.0, 2.0), blurRadius: 0.0)],
  );

  /// Matcha dâu
  static const matcha = GtShadows(
    none: <BoxShadow>[],
    card: [BoxShadow(color: Color(0x0F23301A), offset: Offset(0.0, 1.0), blurRadius: 2.0), BoxShadow(color: Color(0x0D23301A), offset: Offset(0.0, 2.0), blurRadius: 8.0)],
    raised: [BoxShadow(color: Color(0x1A23301A), offset: Offset(0.0, 4.0), blurRadius: 16.0)],
    sheet: [BoxShadow(color: Color(0x2923301A), offset: Offset(0.0, -8.0), blurRadius: 32.0)],
    stamp: [BoxShadow(color: Color(0x1F23301A), offset: Offset(0.0, 2.0), blurRadius: 0.0)],
  );

  /// Đêm neon
  static const night = GtShadows(
    none: <BoxShadow>[],
    card: [BoxShadow(color: Color(0x80000000), offset: Offset(0.0, 1.0), blurRadius: 2.0)],
    raised: [BoxShadow(color: Color(0x8C000000), offset: Offset(0.0, 4.0), blurRadius: 16.0)],
    sheet: [BoxShadow(color: Color(0x99000000), offset: Offset(0.0, -8.0), blurRadius: 32.0)],
    stamp: [BoxShadow(color: Color(0x73000000), offset: Offset(0.0, 2.0), blurRadius: 0.0)],
  );

  /// Tím neon
  static const violet = GtShadows(
    none: <BoxShadow>[],
    card: [BoxShadow(color: Color(0x80000000), offset: Offset(0.0, 1.0), blurRadius: 2.0)],
    raised: [BoxShadow(color: Color(0x8C000000), offset: Offset(0.0, 4.0), blurRadius: 16.0)],
    sheet: [BoxShadow(color: Color(0x99000000), offset: Offset(0.0, -8.0), blurRadius: 32.0)],
    stamp: [BoxShadow(color: Color(0x73000000), offset: Offset(0.0, 2.0), blurRadius: 0.0)],
  );

  /// Hoàng hôn
  static const dusk = GtShadows(
    none: <BoxShadow>[],
    card: [BoxShadow(color: Color(0x80000000), offset: Offset(0.0, 1.0), blurRadius: 2.0)],
    raised: [BoxShadow(color: Color(0x8C000000), offset: Offset(0.0, 4.0), blurRadius: 16.0)],
    sheet: [BoxShadow(color: Color(0x99000000), offset: Offset(0.0, -8.0), blurRadius: 32.0)],
    stamp: [BoxShadow(color: Color(0x73000000), offset: Offset(0.0, 2.0), blurRadius: 0.0)],
  );

  @override
  GtShadows copyWith() => this;

  @override
  GtShadows lerp(GtShadows? other, double t) => t < 0.5 ? this : (other ?? this);
}

/// Bộ giao diện của app (contracts/design/themes.json). Dùng: `GtTheme.of(GtDesign.violet)`.
enum GtDesign {
  /// Nền sáng, cam cháy và vàng nắng: ấm áp, năng động.
  sunset('Cam nắng', 'Nền sáng, cam cháy và vàng nắng: ấm áp, năng động.', GtColors.light, GtShadows.light, Brightness.light),

  /// Nền trắng, xanh điện và vàng chanh: tươi mới, đầy năng lượng.
  soda('Soda chanh', 'Nền trắng, xanh điện và vàng chanh: tươi mới, đầy năng lượng.', GtColors.soda, GtShadows.soda, Brightness.light),

  /// Nền sáng, xanh matcha và hồng dâu: dịu mắt, gần thiên nhiên.
  matcha('Matcha dâu', 'Nền sáng, xanh matcha và hồng dâu: dịu mắt, gần thiên nhiên.', GtColors.matcha, GtShadows.matcha, Brightness.light),

  /// Nền tối, xanh neon và hồng neon: rực rỡ, dịu mắt ban đêm.
  night('Đêm neon', 'Nền tối, xanh neon và hồng neon: rực rỡ, dịu mắt ban đêm.', GtColors.night, GtShadows.night, Brightness.dark),

  /// Nền tối, tím điện và xanh chanh: cá tính, nổi bật.
  violet('Tím neon', 'Nền tối, tím điện và xanh chanh: cá tính, nổi bật.', GtColors.violet, GtShadows.violet, Brightness.dark),

  /// Nền than ấm, cam rực và vàng nắng: ấm áp, dễ chịu ban đêm.
  dusk('Hoàng hôn', 'Nền than ấm, cam rực và vàng nắng: ấm áp, dễ chịu ban đêm.', GtColors.dusk, GtShadows.dusk, Brightness.dark);

  const GtDesign(this.label, this.description, this.colors, this.shadows, this.brightness);

  final String label;
  final String description;
  final GtColors colors;
  final GtShadows shadows;
  final Brightness brightness;
}

/// Khoảng cách, thang 4pt.
abstract final class GtSpace {
  /// Không khoảng cách.
  static const double s0 = 0.0;

  /// Khe giữa icon và chữ trong badge; padding admin nén.
  static const double s1 = 4.0;

  /// Khe giữa 2 phần tử liên quan; padding dọc chip.
  static const double s2 = 8.0;

  /// Khe trong control, padding ô bảng.
  static const double s3 = 12.0;

  /// Lề ngang màn hình mobile, padding thẻ.
  static const double s4 = 16.0;

  /// Padding thẻ lớn, padding dialog mobile.
  static const double s5 = 20.0;

  /// Khe giữa các nhóm nội dung; padding admin content.
  static const double s6 = 24.0;

  /// Khe giữa các khối lớn.
  static const double s8 = 32.0;

  /// Khoảng trên tiêu đề màn hình.
  static const double s10 = 40.0;

  /// Khe trước vùng hành động dưới đáy.
  static const double s12 = 48.0;

  /// Khoảng trống của trạng thái trống và màn hình chờ.
  static const double s16 = 64.0;
}

/// Bo góc.
abstract final class GtRadius {
  /// Góc con tem (giữ đúng hình tem bưu chính).
  static const double stamp = 2.0;

  /// Badge, chip, ô OTP, checkbox.
  static const double xs = 8.0;

  /// Control Web Admin (input, nút, ô bảng chọn).
  static const double sm = 10.0;

  /// Thẻ mobile, ảnh trong thẻ, thẻ admin (12→16 thống nhất).
  static const double md = 16.0;

  /// Nút chính mobile, input mobile, thẻ nhiệm vụ.
  static const double lg = 20.0;

  /// Dialog, bottom sheet, thẻ lớn.
  static const double xl = 28.0;

  /// Chip lọc, nhãn tròn, avatar.
  static const double pill = 999.0;
}

/// Chiều cao control, cỡ icon, khung.
abstract final class GtSize {
  /// Vùng chạm nhỏ nhất trên mobile (iOS 44, Android 48 → dùng 48 cho icon-button hàng dưới).
  static const double touchMin = 44.0;

  /// Nút chính và input mobile.
  static const double controlLg = 56.0;

  /// Nút phụ mobile, icon-button trên AppBar.
  static const double controlMd = 48.0;

  /// Nút nhỏ mobile, chip có thao tác.
  static const double controlSm = 44.0;

  /// Nút và input Web Admin.
  static const double adminControl = 40.0;

  /// Nút trong ô bảng, nút phân trang.
  static const double adminControlSm = 32.0;

  /// Icon trong chip, badge, ô bảng.
  static const double iconSm = 20.0;

  /// Icon tiêu chuẩn (lưới 24, nét 2).
  static const double icon = 24.0;

  /// Icon trong trạng thái trống nhỏ, tab đang chọn.
  static const double iconLg = 32.0;

  /// Avatar trong danh sách admin.
  static const double avatarSm = 32.0;

  /// Avatar thành viên nhóm.
  static const double avatar = 40.0;

  /// Chiều cao AppBar mobile (chưa tính safe area).
  static const double appbar = 56.0;

  /// Chiều cao BottomNav (chưa tính safe area).
  static const double bottomnav = 64.0;

  /// Topbar Web Admin.
  static const double adminTopbar = 56.0;

  /// Sidebar Web Admin.
  static const double adminSidebar = 232.0;

  /// Ô nhập mobile.
  static const double fieldMobile = 56.0;

  /// Độ dày đường kẻ.
  static const double hairline = 1.0;

  /// Độ dày vòng focus (offset 2px).
  static const double focusRing = 2.0;
}

/// Thời lượng chuyển động.
abstract final class GtDurations {
  /// Đổi màu khi nhấn.
  static const instant = Duration(milliseconds: 80);

  /// Hover, focus, tick checkbox.
  static const micro = Duration(milliseconds: 120);

  /// Mở sheet, đổi tab, hiện toast.
  static const base = Duration(milliseconds: 220);

  /// Chuyển màn hình, mở dialog.
  static const slow = Duration(milliseconds: 320);

  /// Hiệu ứng đóng tem ở APP-20.
  static const stamp = Duration(milliseconds: 600);
}

/// Đường cong chuyển động.
abstract final class GtEasing {
  /// Mặc định cho mọi chuyển động UI.
  static const standard = Cubic(0.2, 0.0, 0.0, 1.0);

  /// Phần tử đi vào màn hình.
  static const decelerate = Cubic(0.0, 0.0, 0.0, 1.0);

  /// Phần tử rời màn hình.
  static const accelerate = Cubic(0.3, 0.0, 1.0, 1.0);

  /// Nảy nhẹ của con tem và huy hiệu. Chỉ dùng cho tem.
  static const stamp = Cubic(0.34, 1.56, 0.64, 1.0);
}

/// Độ mờ.
abstract final class GtOpacity {
  /// Control disabled (kèm viền mảnh và không có bóng).
  static const double disabled = 0.4;

  /// Biên độ nhịp của skeleton.
  static const double skeleton = 0.55;

  /// Họa tiết trang trí trên nền kem.
  static const double pattern = 0.12;
}

/// Kiểu chữ (Nunito cho tiêu đề / nhãn nút / số, Be Vietnam Pro cho nội dung). Màu lấy từ GtColors.
abstract final class GtTextStyles {
  /// 32px/38px · 900. Tiêu đề lớn: poster, trang trống, onboarding.
  static const displayXl = TextStyle(fontFamily: GtFonts.display, fontSize: 32.0, height: 1.1875, fontWeight: FontWeight.w900, letterSpacing: -0.64);

  /// 26px/32px · 900. Tiêu đề màn hình (APP, 26/900 theo tài liệu BA).
  static const displayLg = TextStyle(fontFamily: GtFonts.display, fontSize: 26.0, height: 1.2308, fontWeight: FontWeight.w900, letterSpacing: -0.26);

  /// 22px/28px · 900. Tiêu đề dialog và bottom sheet.
  static const displayMd = TextStyle(fontFamily: GtFonts.display, fontSize: 22.0, height: 1.2727, fontWeight: FontWeight.w900);

  /// 19px/25px · 900. Tiêu đề thẻ, tiêu đề mục.
  static const displaySm = TextStyle(fontFamily: GtFonts.display, fontSize: 19.0, height: 1.3158, fontWeight: FontWeight.w900);

  /// 40px/44px · 900. Đồng hồ đếm ngược 2 phút (APP-18), điểm lớn.
  static const numeralXl = TextStyle(fontFamily: GtFonts.display, fontSize: 40.0, height: 1.1, fontWeight: FontWeight.w900);

  /// 18px/24px · 900. Nhãn nút chính mobile (56px). Cỡ chữ lớn + đậm nên trắng-trên-coral đủ 3:1.
  static const labelLg = TextStyle(fontFamily: GtFonts.display, fontSize: 18.0, height: 1.3333, fontWeight: FontWeight.w900);

  /// 16px/22px · 900. Nhãn nút phụ mobile (44px).
  static const labelMd = TextStyle(fontFamily: GtFonts.display, fontSize: 16.0, height: 1.375, fontWeight: FontWeight.w900);

  /// 17px/26px · 600. Nội dung chính, nội dung dialog.
  static const bodyLg = TextStyle(fontFamily: GtFonts.body, fontSize: 17.0, height: 1.5294, fontWeight: FontWeight.w600);

  /// 16px/24px · 500. Nội dung danh sách, mô tả.
  static const bodyMd = TextStyle(fontFamily: GtFonts.body, fontSize: 16.0, height: 1.5, fontWeight: FontWeight.w500);

  /// 14px/20px · 500. Chữ phụ trong thẻ. Dùng text-secondary, không dùng text-muted.
  static const bodySm = TextStyle(fontFamily: GtFonts.body, fontSize: 14.0, height: 1.4286, fontWeight: FontWeight.w500);

  /// 13px/18px · 700. Chú thích, số phiên bản, nhãn ảnh.
  static const caption = TextStyle(fontFamily: GtFonts.body, fontSize: 13.0, height: 1.3846, fontWeight: FontWeight.w700);

  /// 12px/16px · 700. Nhãn chữ hoa trên thẻ và tem.
  static const overline = TextStyle(fontFamily: GtFonts.body, fontSize: 12.0, height: 1.3333, fontWeight: FontWeight.w700, letterSpacing: 0.96);

  /// 20px/26px · 800. Tiêu đề trang admin.
  static const adminH1 = TextStyle(fontFamily: GtFonts.display, fontSize: 20.0, height: 1.3, fontWeight: FontWeight.w800);

  /// 16px/22px · 800. Tiêu đề thẻ, tiêu đề drawer.
  static const adminH2 = TextStyle(fontFamily: GtFonts.display, fontSize: 16.0, height: 1.375, fontWeight: FontWeight.w800);

  /// 14px/20px · 500. Nội dung và nhãn control admin (tăng từ 13,5px để đạt 4,5:1 ổn định).
  static const adminBody = TextStyle(fontFamily: GtFonts.body, fontSize: 14.0, height: 1.4286, fontWeight: FontWeight.w500);

  /// 13px/18px · 500. Ô bảng dữ liệu. Cỡ nhỏ nhất được phép trong hệ.
  static const adminTable = TextStyle(fontFamily: GtFonts.body, fontSize: 13.0, height: 1.3846, fontWeight: FontWeight.w500);

  /// 12px/16px · 700. Nhãn cột, nhãn nhóm trong sidebar.
  static const adminLabel = TextStyle(fontFamily: GtFonts.body, fontSize: 12.0, height: 1.3333, fontWeight: FontWeight.w700, letterSpacing: 0.48);

  /// 13px/18px · 500. ID, mã nhiệm vụ, nhật ký.
  static const adminMono = TextStyle(fontFamily: GtFonts.mono, fontSize: 13.0, height: 1.3846, fontWeight: FontWeight.w500);
}

/// Bộ icon nền tảng (lưới 24, nét 2px). Vẽ bằng `GtIcon(GtIconName.home)`.
enum GtIconName {
  arrowLeft('assets/design/icons/arrow-left.svg'),
  bell('assets/design/icons/bell.svg'),
  bold('assets/design/icons/bold.svg'),
  calendar('assets/design/icons/calendar.svg'),
  camera('assets/design/icons/camera.svg'),
  check('assets/design/icons/check.svg'),
  chevronRight('assets/design/icons/chevron-right.svg'),
  chevronsLeft('assets/design/icons/chevrons-left.svg'),
  chevronsRight('assets/design/icons/chevrons-right.svg'),
  clock('assets/design/icons/clock.svg'),
  close('assets/design/icons/close.svg'),
  collection('assets/design/icons/collection.svg'),
  copy('assets/design/icons/copy.svg'),
  directions('assets/design/icons/directions.svg'),
  divider('assets/design/icons/divider.svg'),
  edit('assets/design/icons/edit.svg'),
  externalLink('assets/design/icons/external-link.svg'),
  eyeOff('assets/design/icons/eye-off.svg'),
  eye('assets/design/icons/eye.svg'),
  filter('assets/design/icons/filter.svg'),
  flag('assets/design/icons/flag.svg'),
  flash('assets/design/icons/flash.svg'),
  groupAdd('assets/design/icons/group-add.svg'),
  group('assets/design/icons/group.svg'),
  home('assets/design/icons/home.svg'),
  image('assets/design/icons/image.svg'),
  italic('assets/design/icons/italic.svg'),
  leaderboard('assets/design/icons/leaderboard.svg'),
  link('assets/design/icons/link.svg'),
  listBullet('assets/design/icons/list-bullet.svg'),
  listNumber('assets/design/icons/list-number.svg'),
  locate('assets/design/icons/locate.svg'),
  lock('assets/design/icons/lock.svg'),
  mail('assets/design/icons/mail.svg'),
  passport('assets/design/icons/passport.svg'),
  pin('assets/design/icons/pin.svg'),
  plus('assets/design/icons/plus.svg'),
  profile('assets/design/icons/profile.svg'),
  qr('assets/design/icons/qr.svg'),
  quote('assets/design/icons/quote.svg'),
  redo('assets/design/icons/redo.svg'),
  search('assets/design/icons/search.svg'),
  settings('assets/design/icons/settings.svg'),
  share('assets/design/icons/share.svg'),
  star('assets/design/icons/star.svg'),
  strikethrough('assets/design/icons/strikethrough.svg'),
  swap('assets/design/icons/swap.svg'),
  ticket('assets/design/icons/ticket.svg'),
  trash('assets/design/icons/trash.svg'),
  underline('assets/design/icons/underline.svg'),
  undo('assets/design/icons/undo.svg'),
  warning('assets/design/icons/warning.svg');

  const GtIconName(this.asset);

  final String asset;
}

/// Tệp logo (con tem GoTogether). Dùng qua widget GtLogo.
abstract final class GtLogoAssets {
  static const appIconDark = 'assets/design/logos/app-icon-dark.svg';
  static const appIconLight = 'assets/design/logos/app-icon-light.svg';
  static const gotogetherMarkDark = 'assets/design/logos/gotogether-mark-dark.svg';
  static const gotogetherMarkMono = 'assets/design/logos/gotogether-mark-mono.svg';
  static const gotogetherMark = 'assets/design/logos/gotogether-mark.svg';
}

/// Hình tem có sẵn theo khóa máy chủ trả (ADM-20 BR-06).
abstract final class GtStampAssets {
  static const byKey = <String, String>{
    'banh-mi': 'assets/design/stamps/banh-mi.svg',
    'bicycle': 'assets/design/stamps/bicycle.svg',
    'boat': 'assets/design/stamps/boat.svg',
    'book': 'assets/design/stamps/book.svg',
    'bowl': 'assets/design/stamps/bowl.svg',
    'bridge': 'assets/design/stamps/bridge.svg',
    'camera': 'assets/design/stamps/camera.svg',
    'camping': 'assets/design/stamps/camping.svg',
    'church': 'assets/design/stamps/church.svg',
    'citadel': 'assets/design/stamps/citadel.svg',
    'coffee': 'assets/design/stamps/coffee.svg',
    'dessert': 'assets/design/stamps/dessert.svg',
    'dragon-bridge': 'assets/design/stamps/dragon-bridge.svg',
    'drink': 'assets/design/stamps/drink.svg',
    'flower': 'assets/design/stamps/flower.svg',
    'food': 'assets/design/stamps/food.svg',
    'lantern': 'assets/design/stamps/lantern.svg',
    'market': 'assets/design/stamps/market.svg',
    'mountain': 'assets/design/stamps/mountain.svg',
    'museum': 'assets/design/stamps/museum.svg',
    'music': 'assets/design/stamps/music.svg',
    'pagoda': 'assets/design/stamps/pagoda.svg',
    'park': 'assets/design/stamps/park.svg',
    'running': 'assets/design/stamps/running.svg',
    'sea': 'assets/design/stamps/sea.svg',
    'seafood': 'assets/design/stamps/seafood.svg',
    'shopping': 'assets/design/stamps/shopping.svg',
    'skyscraper': 'assets/design/stamps/skyscraper.svg',
    'tower': 'assets/design/stamps/tower.svg',
    'walking-street': 'assets/design/stamps/walking-street.svg',
  };
}

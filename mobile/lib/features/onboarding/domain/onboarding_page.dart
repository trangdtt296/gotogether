/// Nội dung 3 trang giới thiệu APP-02 (bảng "Nội dung từng trang").
///
/// BR-05: chữ và ảnh cố định trong app, admin không chỉnh được ở MVP.
/// V-02 / BR-08: tiêu đề ≤ 30 ký tự, mô tả ≤ 110 ký tự (kiểm tra khi thiết kế, không kiểm tra lúc chạy).
library;

/// Cách mở APP-02: 1 = tự mở khi mở app lần đầu (launch, QĐ-72), 2 = mở lại từ Cài đặt APP-42 (settings).
enum OnboardingSource {
  launch,
  settings;

  /// Giá trị query `?source=` trên route.
  static OnboardingSource parse(String? raw) =>
      raw == OnboardingSource.settings.name ? OnboardingSource.settings : OnboardingSource.launch;
}

class OnboardingPage {
  const OnboardingPage({
    required this.illustration,
    required this.illustrationLabel,
    required this.title,
    required this.description,
  });

  /// Ảnh minh họa đóng gói trong app (vector, dung lượng nhẹ).
  final String illustration;

  /// Mô tả thay thế cho trình đọc màn hình (Mô tả thành phần STT 2).
  final String illustrationLabel;
  final String title;
  final String description;
}

/// BR-01: đúng 3 trang, thứ tự cố định.
const onboardingPages = <OnboardingPage>[
  OnboardingPage(
    illustration: 'assets/onboarding/page1.svg',
    illustrationLabel:
        'Bản đồ khu phố với đường đi nối 3 điểm hẹn tuần này, '
        'kèm 3 vé nhiệm vụ: Dễ cộng 1 điểm, Vừa cộng 2 điểm, Khó cộng 3 điểm',
    title: 'Mỗi tuần, 3 nhiệm vụ mới',
    description: 'Đầu mỗi tuần có 3 nhiệm vụ mới, từ dễ tới khó, ngay tại thành phố bạn đang ở.',
  ),
  OnboardingPage(
    illustration: 'assets/onboarding/page2.svg',
    illustrationLabel:
        'Ảnh kép của 3 người bạn, ảnh camera trước ở góc trên, '
        'đồng hồ đếm ngược 01:42 và nhãn Đã check-in',
    title: 'Rủ bạn bè, đi cùng nhau',
    description: 'Rủ bạn bè lập nhóm cùng đi. Đến nơi, chụp một ảnh kép trong 2 phút là xong.',
  ),
  OnboardingPage(
    illustration: 'assets/onboarding/page3.svg',
    illustrationLabel: 'Hộ chiếu Mùa 1 mở ra với các con tem đã sưu tầm và bục xếp hạng 1, 2, 3',
    title: 'Sưu tầm tem, đua top',
    description:
        'Mỗi nhiệm vụ là một con tem trong hộ chiếu thành phố. '
        'Cuối mùa, bạn nhận poster của riêng mình để khoe bạn bè.',
  ),
];

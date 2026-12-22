/// Tắt tự động gọi lại provider bị lỗi của Riverpod 3.
///
/// SRS yêu cầu lỗi mạng hiện banner MSG-47-01 có nút "Thử lại" do người dùng bấm (APP-47 BR-02,
/// BR-12), không âm thầm gọi lại. Dùng cho `ProviderScope` và `ProviderContainer.test`.
Duration? noProviderRetry(int retryCount, Object error) => null;

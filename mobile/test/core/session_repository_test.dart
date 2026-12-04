import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/storage/token_storage.dart';

class _MemoryTokens extends TokenStorage {
  _MemoryTokens() : super(const FlutterSecureStorage());

  String? access;
  String? refresh;

  @override
  Future<String?> readAccessToken() async => access;

  @override
  Future<String?> readRefreshToken() async => refresh;

  @override
  Future<void> save({required String access, required String refresh}) async {
    this.access = access;
    this.refresh = refresh;
  }

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
  }
}

void main() {
  test('Báº¯t Ä‘áº§u phiÃªn lÆ°u cáº·p token; xÃ³a phiÃªn thÃ¬ háº¿t phiÃªn trÃªn mÃ¡y', () async {
    final tokens = _MemoryTokens();
    final repo = SessionRepository(tokens);

    expect(await repo.hasSession(), isFalse);
    await repo.start(accessToken: 'a', refreshToken: 'r');
    expect((tokens.access, tokens.refresh), ('a', 'r'));
    expect(await repo.hasSession(), isTrue);
    await repo.clear();
    expect(await repo.hasSession(), isFalse);
  });

  test('TÃ­n hiá»‡u háº¿t phiÃªn Ä‘á»•i giÃ¡ trá»‹ má»—i láº§n bÃ¡o', () {
    final container = ProviderContainer.test();
    final seen = <int>[];
    container.listen(sessionExpiryProvider, (_, next) => seen.add(next));

    container.read(sessionExpiryProvider.notifier).expired();
    container.read(sessionExpiryProvider.notifier).expired();

    expect(seen, [1, 2]);
  });
}

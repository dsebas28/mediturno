import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediturno/core/storage/token_storage.dart';
import 'package:mediturno/features/authentication/domain/session.dart';
import 'package:mediturno/features/authentication/presentation/session_controller.dart';

import '../../support/fakes.dart';

void main() {
  late InMemoryTokenStorage storage;
  late ProviderContainer container;

  setUp(() {
    storage = InMemoryTokenStorage();
    container = ProviderContainer(
      overrides: [tokenStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
  });

  SessionController controller() =>
      container.read(sessionControllerProvider.notifier);

  test('inicia en estado desconocido', () {
    expect(container.read(sessionControllerProvider), isA<SessionUnknown>());
  });

  test('sin tokens guardados queda sin sesión', () async {
    await controller().restore();
    expect(
      container.read(sessionControllerProvider),
      isA<SessionUnauthenticated>(),
    );
  });

  test('restaura la sesión aunque el access token haya expirado', () async {
    storage.tokens = AuthTokens(
      accessToken: buildJwt(
        roles: ['ROLE_DOCTOR'],
        expiresAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      refreshToken: 'r1',
    );

    await controller().restore();

    final state = container.read(sessionControllerProvider);
    expect(state, isA<SessionAuthenticated>());
    expect((state as SessionAuthenticated).user.primaryRole, UserRole.doctor);
  });

  test('un token corrupto limpia el almacenamiento', () async {
    storage.tokens = const AuthTokens(
      accessToken: 'basura',
      refreshToken: 'r1',
    );

    await controller().restore();

    expect(
      container.read(sessionControllerProvider),
      isA<SessionUnauthenticated>(),
    );
    expect(storage.tokens, isNull);
  });

  test('start guarda los tokens y end los borra', () async {
    final tokens = AuthTokens(accessToken: buildJwt(), refreshToken: 'r1');

    await controller().start(tokens);
    expect(storage.tokens, tokens);
    expect(
      container.read(sessionControllerProvider),
      isA<SessionAuthenticated>(),
    );

    await controller().end();
    expect(storage.tokens, isNull);
    expect(
      container.read(sessionControllerProvider),
      isA<SessionUnauthenticated>(),
    );
  });
}

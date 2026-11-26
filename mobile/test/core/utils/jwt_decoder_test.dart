import 'package:flutter_test/flutter_test.dart';
import 'package:mediturno/core/utils/jwt_decoder.dart';
import 'package:mediturno/features/authentication/domain/session.dart';

import '../../support/fakes.dart';

void main() {
  group('JwtDecoder', () {
    test('lee los claims del payload', () {
      final token = buildJwt(sub: 42, email: 'a@b.co', roles: ['ROLE_DOCTOR']);

      final claims = JwtDecoder.claims(token)!;

      expect(claims['sub'], '42');
      expect(claims['email'], 'a@b.co');
      expect(claims['roles'], ['ROLE_DOCTOR']);
    });

    test('devuelve null con tokens mal formados', () {
      expect(JwtDecoder.claims('no-es-un-jwt'), isNull);
      expect(JwtDecoder.claims('a.%%%.c'), isNull);
    });

    test('detecta expiración con margen', () {
      final now = DateTime.utc(2030, 1, 1, 12);
      final token = buildJwt(expiresAt: now.add(const Duration(seconds: 20)));

      expect(JwtDecoder.isExpired(token, now: now), isTrue); // margen de 30 s
      expect(
        JwtDecoder.isExpired(token, now: now, leeway: Duration.zero),
        isFalse,
      );
    });
  });

  group('SessionUser.fromAccessToken', () {
    test('construye el usuario y su rol principal', () {
      final user = SessionUser.fromAccessToken(
        buildJwt(sub: 7, roles: ['ROLE_PATIENT', 'ROLE_ADMIN']),
      )!;

      expect(user.id, 7);
      expect(user.primaryRole, UserRole.admin);
    });

    test('ignora roles desconocidos y rechaza tokens sin roles válidos', () {
      expect(
        SessionUser.fromAccessToken(buildJwt(roles: ['ROLE_HACKER'])),
        isNull,
      );
    });

    test('rechaza tokens sin sub numérico', () {
      final token = buildJwt(
        overrideClaims: {
          'sub': 'abc',
          'email': 'x@y.z',
          'roles': ['ROLE_PATIENT'],
        },
      );
      expect(SessionUser.fromAccessToken(token), isNull);
    });
  });
}

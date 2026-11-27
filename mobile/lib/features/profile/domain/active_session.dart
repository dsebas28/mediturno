import 'package:freezed_annotation/freezed_annotation.dart';

part 'active_session.freezed.dart';
part 'active_session.g.dart';

/// Sesión abierta del usuario en un dispositivo.
@freezed
abstract class ActiveSession with _$ActiveSession {
  const factory ActiveSession({
    required String id,
    String? device,
    String? ipAddress,
    required DateTime lastActivityAt,
    required DateTime expiresAt,
  }) = _ActiveSession;

  factory ActiveSession.fromJson(Map<String, dynamic> json) =>
      _$ActiveSessionFromJson(json);
}

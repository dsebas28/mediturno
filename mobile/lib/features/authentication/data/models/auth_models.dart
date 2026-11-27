import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/document_type.dart';

part 'auth_models.freezed.dart';
part 'auth_models.g.dart';

/// Cuerpo de `POST /auth/register`.
@freezed
abstract class RegisterRequest with _$RegisterRequest {
  @JsonSerializable(includeIfNull: false)
  const factory RegisterRequest({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required DocumentType documentType,
    required String documentNumber,
    String? phone,

    /// Formato `yyyy-MM-dd` (LocalDate en el backend).
    String? birthDate,
    required bool acceptPrivacyPolicy,
  }) = _RegisterRequest;

  factory RegisterRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestFromJson(json);
}

/// Respuesta de login, registro y refresh.
@freezed
abstract class TokenResponse with _$TokenResponse {
  const factory TokenResponse({
    required String accessToken,
    required String refreshToken,
    @Default('Bearer') String tokenType,
    @Default(900) int expiresIn,
  }) = _TokenResponse;

  factory TokenResponse.fromJson(Map<String, dynamic> json) =>
      _$TokenResponseFromJson(json);
}

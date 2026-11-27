import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_error_mapper.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/auth_repository.dart';
import 'models/auth_models.dart';

/// Implementación HTTP. Usa el Dio sin interceptor de sesión: estos endpoints son públicos.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthTokens> login({
    required String email,
    required String password,
    String? deviceName,
  }) => _tokens(ApiPaths.login, {
    'email': email.trim(),
    'password': password,
    'deviceName': ?deviceName,
  });

  @override
  Future<AuthTokens> register(RegisterRequest request) =>
      _tokens(ApiPaths.register, request.toJson());

  @override
  Future<void> requestPasswordReset(String email) =>
      _send(ApiPaths.forgotPassword, {'email': email.trim()});

  @override
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  }) => _send(ApiPaths.resetPassword, {
    'code': code.trim(),
    'newPassword': newPassword,
  });

  @override
  Future<void> logout(String refreshToken) =>
      _send(ApiPaths.logout, {'refreshToken': refreshToken});

  Future<AuthTokens> _tokens(String path, Map<String, dynamic> body) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path, data: body);
      final data = response.data;
      if (data == null) {
        throw const UnexpectedException();
      }
      final tokens = TokenResponse.fromJson(data);
      return AuthTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
    } on DioException catch (e) {
      throw ApiErrorMapper.fromDio(e);
    } on TypeError {
      throw const UnexpectedException();
    }
  }

  Future<void> _send(String path, Map<String, dynamic> body) async {
    try {
      await _dio.post<void>(path, data: body);
    } on DioException catch (e) {
      throw ApiErrorMapper.fromDio(e);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(plainDioProvider)),
);

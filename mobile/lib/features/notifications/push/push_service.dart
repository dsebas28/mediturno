import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';

/// Mensaje push recibido (solo los datos que la app necesita para navegar).
class PushMessage {
  const PushMessage({this.title, this.body, this.appointmentId});

  final String? title;
  final String? body;
  final int? appointmentId;
}

/// Abstracción del push para que la app funcione (y se pruebe) sin Firebase.
abstract interface class PushService {
  /// Pide permiso al usuario y devuelve el token del dispositivo (o null si no hay push).
  Future<String?> obtainToken();

  Stream<String> get tokenRefresh;

  /// Mensajes que llegan con la app abierta.
  Stream<PushMessage> get foregroundMessages;

  /// El usuario tocó una notificación con la app en segundo plano.
  Stream<PushMessage> get openedMessages;

  /// La app se abrió desde una notificación estando cerrada.
  Future<PushMessage?> initialMessage();

  /// `ANDROID` o `IOS` (como lo espera el backend).
  String get platform;
}

/// Sin Firebase: no hay push; las notificaciones llegan al centro de notificaciones.
class NoopPushService implements PushService {
  const NoopPushService();

  @override
  Future<String?> obtainToken() async => null;

  @override
  Stream<String> get tokenRefresh => const Stream.empty();

  @override
  Stream<PushMessage> get foregroundMessages => const Stream.empty();

  @override
  Stream<PushMessage> get openedMessages => const Stream.empty();

  @override
  Future<PushMessage?> initialMessage() async => null;

  @override
  String get platform => _platform();
}

/// Push real con Firebase Cloud Messaging.
class FirebasePushService implements PushService {
  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  @override
  Future<String?> obtainToken() async {
    final settings = await _fcm.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return null;
    }
    // getToken (token de registro clásico) sigue siendo el formato que acepta firebase-admin
    // en el backend; la API nueva register()/onRegistered entrega un Installation ID.
    // ignore: deprecated_member_use
    return _fcm.getToken();
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenRefresh => _fcm.onTokenRefresh;

  @override
  Stream<PushMessage> get foregroundMessages =>
      FirebaseMessaging.onMessage.map(_toMessage);

  @override
  Stream<PushMessage> get openedMessages =>
      FirebaseMessaging.onMessageOpenedApp.map(_toMessage);

  @override
  Future<PushMessage?> initialMessage() async {
    final message = await _fcm.getInitialMessage();
    return message == null ? null : _toMessage(message);
  }

  @override
  String get platform => _platform();

  static PushMessage _toMessage(RemoteMessage m) => PushMessage(
    title: m.notification?.title,
    body: m.notification?.body,
    appointmentId: int.tryParse(m.data['appointmentId']?.toString() ?? ''),
  );
}

String _platform() =>
    defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';

/// Inicializa Firebase si está habilitado. Si falla (p. ej. falta el archivo de configuración),
/// la app sigue funcionando sin push.
Future<PushService> initPushService() async {
  if (!AppConfig.firebaseEnabled) {
    return const NoopPushService();
  }
  try {
    await Firebase.initializeApp();
    return FirebasePushService();
  } catch (e) {
    debugPrint('[push] Firebase no disponible, se continúa sin push: $e');
    return const NoopPushService();
  }
}

final pushServiceProvider = Provider<PushService>(
  (ref) => const NoopPushService(),
);

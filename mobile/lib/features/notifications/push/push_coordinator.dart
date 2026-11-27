import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../authentication/domain/session.dart';
import '../../authentication/presentation/session_controller.dart';
import '../data/notifications_repository.dart';
import 'push_service.dart';

/// Clave global para mostrar avisos (SnackBar) desde fuera del árbol de una pantalla.
final rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Conecta el push con la sesión: registra el dispositivo al iniciar sesión, lo da de baja al
/// cerrarla, refresca el centro de notificaciones y abre la cita al tocar un push.
class PushCoordinator {
  PushCoordinator(this._ref);

  final Ref _ref;
  final List<StreamSubscription<Object>> _subscriptions = [];
  String? _token;

  PushService get _push => _ref.read(pushServiceProvider);
  NotificationsRepository get _repo =>
      _ref.read(notificationsRepositoryProvider);

  void start() {
    _ref.listen<SessionState>(sessionControllerProvider, (previous, next) {
      if (next is SessionAuthenticated && previous is! SessionAuthenticated) {
        unawaited(_register());
      }
    }, fireImmediately: true);

    _subscriptions
      ..add(_push.tokenRefresh.listen((token) => unawaited(_register(token))))
      ..add(_push.foregroundMessages.listen(_onForeground))
      ..add(_push.openedMessages.listen(_open));
    unawaited(
      _push.initialMessage().then((m) {
        if (m != null) _open(m);
      }),
    );
  }

  Future<void> _register([String? refreshed]) async {
    try {
      final token = refreshed ?? await _push.obtainToken();
      if (token == null) return;
      await _repo.registerDevice(token, _push.platform);
      _token = token;
    } catch (e) {
      debugPrint('[push] No se pudo registrar el dispositivo: $e');
    }
  }

  /// Se llama ANTES de borrar los tokens de sesión (requiere autenticación).
  Future<void> unregister() async {
    final token = _token;
    if (token == null) return;
    try {
      await _repo.unregisterDevice(token, _push.platform);
    } catch (_) {
      // El backend también elimina tokens inválidos al enviar; no se bloquea el logout.
    }
    _token = null;
  }

  void _onForeground(PushMessage message) {
    _ref
      ..invalidate(unreadCountProvider)
      ..invalidate(notificationsProvider);
    if (message.title != null) {
      rootMessengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text('${message.title}\n${message.body ?? ''}'.trim()),
        ),
      );
    }
  }

  void _open(PushMessage message) {
    final id = message.appointmentId;
    final session = _ref.read(sessionControllerProvider);
    if (id == null || session is! SessionAuthenticated) return;
    final route = session.user.primaryRole == UserRole.doctor
        ? AppRoutes.doctorAppointmentDetail(id)
        : AppRoutes.patientAppointmentDetail(id);
    _ref.read(_routerAccessor)?.push(route);
  }

  void dispose() {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
  }
}

/// Acceso perezoso al router (se inyecta desde app_router para evitar dependencias circulares).
final _routerAccessor = Provider<GoRouter?>((ref) => routerForPush);

/// Lo asigna app_router al crear el router.
GoRouter? routerForPush;

final pushCoordinatorProvider = Provider<PushCoordinator>((ref) {
  final coordinator = PushCoordinator(ref)..start();
  ref.onDispose(coordinator.dispose);
  return coordinator;
});

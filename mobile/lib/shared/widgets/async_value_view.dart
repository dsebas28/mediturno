import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_call.dart';
import 'skeleton.dart';
import 'state_views.dart';

/// Pinta un [AsyncValue] con estados de carga y error consistentes en toda la app.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
    this.loading,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    // Transición suave entre esqueleto, datos y error (sin saltos al llegar la respuesta).
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: KeyedSubtree(
        key: ValueKey(
          value.isLoading && !value.hasValue
              ? 'loading'
              : value.hasError
              ? 'error'
              : 'data',
        ),
        child: value.when(
          // Al refrescar (pull to refresh) se conservan los datos visibles en vez de vaciar la lista.
          skipLoadingOnRefresh: true,
          data: data,
          loading: () => loading ?? const SkeletonList(),
          error: (error, _) =>
              ErrorView(message: errorMessage(error), onRetry: onRetry),
        ),
      ),
    );
  }
}

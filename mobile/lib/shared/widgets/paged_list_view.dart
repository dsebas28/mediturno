import 'package:material_ui/material_ui.dart';

import '../../core/network/api_call.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/doctors/domain/doctor_models.dart' show PageResult;
import 'skeleton.dart';
import 'state_views.dart';

/// Lista paginada con desplazamiento infinito: pide la página siguiente al acercarse al
/// final, en vez de cargar todos los registros de una vez. Incluye "deslizar para
/// actualizar", esqueleto de carga, estado vacío y reintento ante errores.
///
/// Para reiniciarla (cambio de filtros o tras guardar un cambio) basta con darle otra `key`.
class PagedListView<T> extends StatefulWidget {
  const PagedListView({
    super.key,
    required this.fetch,
    required this.itemBuilder,
    required this.empty,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.screen,
      AppSpacing.sm,
      AppSpacing.screen,
      AppSpacing.xl,
    ),
  });

  final Future<PageResult<T>> Function(int page) fetch;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Widget empty;
  final EdgeInsets padding;

  @override
  State<PagedListView<T>> createState() => _PagedListViewState<T>();
}

class _PagedListViewState<T> extends State<PagedListView<T>> {
  final _items = <T>[];
  int _nextPage = 0;
  bool _last = false;
  bool _loading = false;
  Object? _error;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) {
      _generation++;
      _nextPage = 0;
      _last = false;
      _loading = false;
    }
    if (_loading || _last) return;
    final generation = _generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.fetch(_nextPage);
      // Una respuesta de una búsqueda anterior (ya reiniciada) se descarta.
      if (!mounted || generation != _generation) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(page.content);
        _nextPage = page.page + 1;
        _last = page.last;
      });
    } catch (e) {
      if (mounted && generation == _generation) setState(() => _error = e);
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loading = false);
      }
    }
  }

  /// El pie solo se construye cuando está por aparecer en pantalla (la lista es perezosa):
  /// ese es el momento de pedir la página siguiente. Funciona también si la primera página no
  /// alcanza a llenar la pantalla (no hace falta desplazarse para que cargue más).
  void _onFooterVisible() {
    if (!_loading && !_last && _error == null) _load();
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (_items.isEmpty && _loading) {
      content = const SkeletonList(key: ValueKey('loading'));
    } else if (_items.isEmpty && _error != null) {
      content = ErrorView(
        key: const ValueKey('error'),
        message: errorMessage(_error!),
        onRetry: _load,
      );
    } else if (_items.isEmpty) {
      // Desplazable para que "deslizar para actualizar" funcione también en vacío.
      content = LayoutBuilder(
        key: const ValueKey('empty'),
        builder: (context, c) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(height: c.maxHeight, child: widget.empty),
        ),
      );
    } else {
      final footer = !_last || _error != null;
      content = ListView.separated(
        key: const ValueKey('data'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: widget.padding,
        itemCount: _items.length + (footer ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, i) => i < _items.length
            ? widget.itemBuilder(context, _items[i])
            : _Footer(
                // Una key por página: al llegar la siguiente, el pie es un widget nuevo.
                key: ValueKey(_nextPage),
                error: _error,
                onRetry: _load,
                onVisible: _onFooterVisible,
              ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: content,
      ),
    );
  }
}

class _Footer extends StatefulWidget {
  const _Footer({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onVisible,
  });

  final Object? error;
  final VoidCallback onRetry;
  final VoidCallback onVisible;

  @override
  State<_Footer> createState() => _FooterState();
}

class _FooterState extends State<_Footer> {
  @override
  void initState() {
    super.initState();
    // Después del cuadro actual: no se puede cambiar el estado de la lista mientras se construye.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onVisible();
    });
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.error;
    final onRetry = widget.onRetry;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Center(
        child: error == null
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              )
            : TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('No se pudo cargar más. Reintentar'),
              ),
      ),
    );
  }
}

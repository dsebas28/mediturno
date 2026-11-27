import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_call.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/state_views.dart';
import '../../specialties/data/specialties_repository.dart';
import '../data/doctors_repository.dart';
import '../domain/doctor_models.dart';
import 'widgets/doctor_card.dart';

/// Buscador de médicos: texto libre (con espera de 400 ms) + filtro por especialidad + paginación.
class DoctorSearchScreen extends ConsumerStatefulWidget {
  const DoctorSearchScreen({super.key, this.initialSpecialtyId});

  final int? initialSpecialtyId;

  @override
  ConsumerState<DoctorSearchScreen> createState() => _DoctorSearchScreenState();
}

class _DoctorSearchScreenState extends ConsumerState<DoctorSearchScreen> {
  static const _pageSize = 20;

  final _query = TextEditingController();
  final _scroll = ScrollController();
  Timer? _debounce;

  late int? _specialtyId = widget.initialSpecialtyId;
  final List<DoctorSummary> _items = [];
  int _page = 0;
  bool _last = false;
  bool _loading = false;
  String? _error;

  /// Descarta respuestas de búsquedas anteriores que lleguen tarde.
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _reload();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  void _onQueryChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  void _selectSpecialty(int? id) {
    setState(() => _specialtyId = id);
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _items.clear();
      _page = 0;
      _last = false;
      _error = null;
    });
    await _fetch();
  }

  Future<void> _loadMore() async {
    if (_loading || _last || _error != null) return;
    _page++;
    await _fetch();
  }

  Future<void> _fetch() async {
    final request = ++_requestId;
    setState(() => _loading = true);
    try {
      final result = await ref
          .read(doctorsRepositoryProvider)
          .search(
            specialtyId: _specialtyId,
            query: _query.text,
            page: _page,
            size: _pageSize,
          );
      if (!mounted || request != _requestId) return;
      setState(() {
        _items.addAll(result.content);
        _last = result.last;
      });
    } catch (e) {
      if (!mounted || request != _requestId) return;
      setState(() => _error = errorMessage(e));
    } finally {
      if (mounted && request == _requestId) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final specialties = ref.watch(specialtiesProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar médico')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.sm,
              AppSpacing.screen,
              AppSpacing.sm,
            ),
            child: TextField(
              controller: _query,
              onChanged: _onQueryChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Nombre o apellido del médico',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _query.clear();
                          _reload();
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
              ),
              children: [
                _FilterChip(
                  label: 'Todas',
                  selected: _specialtyId == null,
                  onSelected: () => _selectSpecialty(null),
                ),
                for (final s in specialties.where((s) => s.doctorCount > 0))
                  _FilterChip(
                    label: s.name,
                    selected: _specialtyId == s.id,
                    onSelected: () => _selectSpecialty(s.id),
                  ),
              ],
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_error != null && _items.isEmpty) {
      return ErrorView(message: _error!, onRetry: _reload);
    }
    if (_items.isEmpty && _loading) {
      return const LoadingView();
    }
    if (_items.isEmpty) {
      return const MessageView(
        icon: Icons.person_search_rounded,
        title: 'No encontramos médicos',
        message: 'Prueba con otro nombre o cambia la especialidad.',
      );
    }
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView.separated(
        controller: _scroll,
        padding: const EdgeInsets.all(AppSpacing.screen),
        itemCount: _items.length + (_last ? 0 : 1),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, i) {
          if (i == _items.length) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return DoctorCard(doctor: _items[i]);
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

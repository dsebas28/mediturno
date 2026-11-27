import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_call.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/components/specialty_icon.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/state_views.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';
import 'widgets/admin_widgets.dart';

/// Íconos disponibles para especialidades (claves que la app sabe dibujar).
const _iconKeys = {
  'stethoscope': 'General',
  'child': 'Niños',
  'female': 'Mujer',
  'heart': 'Corazón',
  'skin': 'Piel',
  'eye': 'Ojos',
  'bone': 'Huesos',
  'brain': 'Cerebro',
  'psychology': 'Mente',
  'tooth': 'Dientes',
};

/// Catálogo de especialidades: crear, editar y activar/desactivar.
class AdminSpecialtiesScreen extends ConsumerWidget {
  const AdminSpecialtiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final specialties = ref.watch(adminSpecialtiesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Especialidades')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva'),
      ),
      body: AsyncValueView(
        value: specialties,
        onRetry: () => ref.invalidate(adminSpecialtiesProvider),
        data: (list) => list.isEmpty
            ? const MessageView(
                icon: Icons.category_outlined,
                title: 'Sin especialidades',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.md,
                  AppSpacing.screen,
                  96,
                ),
                itemCount: list.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (_, i) {
                  final s = list[i];
                  return Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      onTap: () => _openEditor(context, s),
                      leading: Opacity(
                        opacity: s.active ? 1 : 0.4,
                        child: SpecialtyBadge(id: s.id, icon: s.icon, size: 44),
                      ),
                      title: Text(
                        s.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${s.doctorCount} '
                        '${s.doctorCount == 1 ? 'médico' : 'médicos'}',
                      ),
                      trailing: s.active
                          ? const StatePill.active(label: 'Activa')
                          : const StatePill.inactive(label: 'Inactiva'),
                    ),
                  );
                },
              ),
      ),
    );
  }

  static Future<void> _openEditor(
    BuildContext context, [
    AdminSpecialty? specialty,
  ]) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useRootNavigator: true,
    builder: (_) => _SpecialtyEditor(specialty: specialty),
  );
}

class _SpecialtyEditor extends ConsumerStatefulWidget {
  const _SpecialtyEditor({this.specialty});

  final AdminSpecialty? specialty;

  @override
  ConsumerState<_SpecialtyEditor> createState() => _SpecialtyEditorState();
}

class _SpecialtyEditorState extends ConsumerState<_SpecialtyEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.specialty?.name);
  late final _description = TextEditingController(
    text: widget.specialty?.description,
  );
  late String? _icon = widget.specialty?.icon;
  late bool _active = widget.specialty?.active ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(adminRepositoryProvider)
          .saveSpecialty(
            id: widget.specialty?.id,
            name: _name.text.trim(),
            description: _description.text.trim(),
            icon: _icon,
            active: _active,
          );
      invalidateAdmin(ref);
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Especialidad guardada.')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewId = widget.specialty?.id ?? 0;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.screen,
        right: AppSpacing.screen,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.specialty == null
                    ? 'Nueva especialidad'
                    : 'Editar especialidad',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _name,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? 'El nombre es obligatorio'
                    : null,
              ),
              TextFormField(
                controller: _description,
                maxLength: 500,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                ),
              ),
              Text('Ícono', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final MapEntry(:key, :value) in _iconKeys.entries)
                    Tooltip(
                      message: value,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        onTap: () => setState(() => _icon = key),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              width: 2,
                              color: _icon == key
                                  ? AppColors.primary
                                  : Colors.transparent,
                            ),
                          ),
                          child: SpecialtyBadge(
                            id: previewId,
                            icon: key,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _active,
                onChanged: (v) => setState(() => _active = v),
                title: const Text('Disponible para reservar'),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

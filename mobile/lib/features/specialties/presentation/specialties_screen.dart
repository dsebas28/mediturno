import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/components/specialty_icon.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../data/specialties_repository.dart';
import '../domain/specialty.dart';

/// Catálogo de especialidades. Al elegir una, abre el buscador filtrado.
class SpecialtiesScreen extends ConsumerWidget {
  const SpecialtiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final specialties = ref.watch(specialtiesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Especialidades')),
      body: AsyncValueView(
        value: specialties,
        onRetry: () => ref.invalidate(specialtiesProvider),
        data: (items) => RefreshIndicator(
          onRefresh: () => ref.refresh(specialtiesProvider.future),
          child: GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.screen),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 150,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => SpecialtyCard(specialty: items[i]),
          ),
        ),
      ),
    );
  }
}

class SpecialtyCard extends StatelessWidget {
  const SpecialtyCard({
    super.key,
    required this.specialty,
    this.compact = false,
  });

  final Specialty specialty;

  /// Variante para el carrusel horizontal del dashboard.
  final bool compact;

  void _open(BuildContext context) => context.push(
    AppRoutes.patientDoctorsBySpecialty(specialty.id, specialty.name),
  );

  @override
  Widget build(BuildContext context) {
    final count = specialty.doctorCount;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SpecialtyBadge(
                id: specialty.id,
                icon: specialty.icon,
                size: compact ? 40 : 48,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    specialty.name,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    count == 0
                        ? 'Sin médicos aún'
                        : '$count ${count == 1 ? 'médico' : 'médicos'}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

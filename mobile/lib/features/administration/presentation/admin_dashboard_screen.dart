import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/components/brand_header.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../appointments/domain/appointment_models.dart';
import '../../appointments/presentation/widgets/appointment_widgets.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

/// Panel del administrador: indicadores, gráficas y accesos a la gestión.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(adminDashboardProvider);
    final data = dashboard.value;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(adminDashboardProvider);
          await ref.read(adminDashboardProvider.future);
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            BrandHeader(
              overline: Formatters.greeting(),
              title: 'Panel administrativo',
              subtitle: 'Así va MediTurno hoy',
              trailing: HeaderIconButton(
                icon: Icons.campaign_outlined,
                tooltip: 'Enviar aviso',
                onPressed: () => context.push(AppRoutes.adminBroadcast),
              ),
              bottom: Row(
                children: [
                  _HeaderStat(
                    value: _n(data?.appointmentsToday),
                    label: 'Citas hoy',
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _HeaderStat(
                    value: _n(data?.totals.patients),
                    label: 'Pacientes',
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _HeaderStat(
                    value: _n(data?.totals.doctors),
                    label: 'Médicos activos',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: switch (dashboard) {
                AsyncData(:final value) => _Body(data: value),
                AsyncError() => ErrorView(
                  message: 'No fue posible cargar los indicadores.',
                  onRetry: () => ref.invalidate(adminDashboardProvider),
                ),
                _ => const Padding(
                  padding: EdgeInsets.all(AppSpacing.xxl),
                  child: Center(child: CircularProgressIndicator()),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }

  static String _n(int? v) => v == null ? '—' : '$v';
}

class _Body extends StatelessWidget {
  const _Body({required this.data});

  final AdminDashboard data;

  @override
  Widget build(BuildContext context) {
    final status = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: 'Citas por estado · ${data.totals.appointments}'),
        _ChartCard(
          child: _StatusBreakdown(byStatus: data.appointmentsByStatus),
        ),
      ],
    );
    final top = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Especialidades más solicitadas'),
        _ChartCard(child: _TopSpecialties(items: data.topSpecialties)),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // En tablet o computador las dos tarjetas inferiores van lado a lado.
        final wide = constraints.maxWidth >= 760;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(title: 'Gestión'),
            _manageGrid(),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'Citas de los últimos 6 meses'),
            _ChartCard(child: _MonthlyChart(months: data.monthly)),
            const SizedBox(height: AppSpacing.xl),
            if (wide)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: status),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(child: top),
                  ],
                ),
              )
            else ...[
              status,
              const SizedBox(height: AppSpacing.xl),
              top,
            ],
            const SizedBox(height: AppSpacing.xl),
          ],
        );
      },
    );
  }

  /// Accesos de tamaño fijo: 2 por fila en celular y hasta 4 en pantallas anchas
  /// (antes se estiraban hasta volverse tarjetas enormes en un computador).
  Widget _manageGrid() {
    return GridView(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisExtent: 112,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
      ),
      children: [
        _ManageTile(
          icon: Icons.medical_services_rounded,
          title: 'Médicos',
          count: data.totals.doctors,
          color: AppColors.brandBlue,
          route: AppRoutes.adminDoctors,
        ),
        _ManageTile(
          icon: Icons.people_alt_rounded,
          title: 'Pacientes',
          count: data.totals.patients,
          color: AppColors.teal,
          route: AppRoutes.adminPatients,
        ),
        _ManageTile(
          icon: Icons.category_rounded,
          title: 'Especialidades',
          count: data.totals.specialties,
          color: const Color(0xFF7B61FF),
          route: AppRoutes.adminSpecialties,
        ),
        const _ManageTile(
          icon: Icons.campaign_rounded,
          title: 'Enviar aviso',
          color: Color(0xFFE5675C),
          route: AppRoutes.adminBroadcast,
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ tarjetas

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          children: [
            FittedBox(
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ManageTile extends StatelessWidget {
  const _ManageTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.route,
    this.count,
  });

  final IconData icon;
  final String title;
  final int? count;
  final Color color;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(route),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const Spacer(),
                  if (count != null)
                    Text(
                      '$count',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                    size: 20,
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

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: child,
      ),
    );
  }
}

// ------------------------------------------------------------------ gráficas

/// Barras mensuales (una sola serie: total de citas). Al tocar una barra se ve el detalle.
class _MonthlyChart extends StatelessWidget {
  const _MonthlyChart({required this.months});

  final List<MonthlyStat> months;

  @override
  Widget build(BuildContext context) {
    if (months.every((m) => m.total == 0)) {
      return const _EmptyChart('Aún no hay citas en este periodo.');
    }
    final maxY = months.map((m) => m.total).reduce(math.max).toDouble();
    final step = _niceStep(maxY);
    const labelStyle = TextStyle(color: AppColors.textMuted, fontSize: 11);

    return SizedBox(
      height: 190,
      child: BarChart(
        BarChartData(
          maxY: (maxY / step).ceil() * step,
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: step,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: AppColors.border, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: step,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(value.toInt().toString(), style: labelStyle),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 26,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  final label = i >= 0 && i < months.length
                      ? months[i].label
                      : '';
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      label,
                      style: labelStyle.copyWith(
                        fontWeight: i == months.length - 1
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppColors.navy,
              tooltipBorderRadius: BorderRadius.circular(AppRadius.sm),
              getTooltipItem: (group, _, rod, _) {
                final m = months[group.x];
                return BarTooltipItem(
                  '${m.label}: ${m.total} citas\n',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  children: [
                    TextSpan(
                      text:
                          '${m.completed} atendidas · ${m.cancelled} canceladas',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                        fontSize: 11,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          barGroups: [
            for (var i = 0; i < months.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: months[i].total.toDouble(),
                    width: 18,
                    color: i == months.length - 1
                        ? AppColors.primary
                        : AppColors.brandBlue.withValues(alpha: 0.55),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// Intervalo "redondo" para el eje (1, 2, 5, 10, 20, 50…), con unas 4 líneas.
  static double _niceStep(double max) {
    if (max <= 4) return 1;
    final raw = max / 4;
    final magnitude = math
        .pow(10, (math.log(raw) / math.ln10).floor())
        .toDouble();
    for (final m in [1, 2, 5, 10]) {
      if (raw <= m * magnitude) return m * magnitude;
    }
    return 10 * magnitude;
  }
}

/// Proporción de cada estado. Cada color va acompañado de su nombre y su número.
class _StatusBreakdown extends StatelessWidget {
  const _StatusBreakdown({required this.byStatus});

  final Map<String, int> byStatus;

  static const _order = {
    'PENDING': AppointmentStatus.pending,
    'CONFIRMED': AppointmentStatus.confirmed,
    'COMPLETED': AppointmentStatus.completed,
    'CANCELLED': AppointmentStatus.cancelled,
    'NO_SHOW': AppointmentStatus.noShow,
  };

  @override
  Widget build(BuildContext context) {
    final total = byStatus.values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return const _EmptyChart('Aún no hay citas registradas.');
    return Column(
      children: [
        for (final MapEntry(:key, :value) in _order.entries)
          _MeterRow(
            label: value.label,
            count: byStatus[key] ?? 0,
            fraction: (byStatus[key] ?? 0) / total,
            color: statusColor(value),
          ),
      ],
    );
  }
}

class _TopSpecialties extends StatelessWidget {
  const _TopSpecialties({required this.items});

  final List<SpecialtyStat> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyChart('Aún no hay citas registradas.');
    }
    final max = items.map((s) => s.appointments).reduce(math.max);
    return Column(
      children: [
        for (final (i, s) in items.indexed)
          _MeterRow(
            label: '${i + 1}. ${s.name}',
            count: s.appointments,
            fraction: max == 0 ? 0 : s.appointments / max,
            color: AppColors.teal,
          ),
      ],
    );
  }
}

class _MeterRow extends StatelessWidget {
  const _MeterRow({
    required this.label,
    required this.count,
    required this.fraction,
    required this.color,
  });

  final String label;
  final int count;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(height: 8, color: AppColors.border),
                FractionallySizedBox(
                  widthFactor: fraction.clamp(0, 1),
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(color: AppColors.textMuted),
        ),
      ),
    );
  }
}

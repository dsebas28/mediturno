import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_call.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/primary_button.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

/// Envía un aviso a pacientes, médicos o a todos (centro de notificaciones + push).
class BroadcastScreen extends ConsumerStatefulWidget {
  const BroadcastScreen({super.key});

  @override
  ConsumerState<BroadcastScreen> createState() => _BroadcastScreenState();
}

class _BroadcastScreenState extends ConsumerState<BroadcastScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  BroadcastAudience _audience = BroadcastAudience.all;
  bool _sending = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Enviar aviso?'),
        content: Text(
          'Se enviará a: ${_audience.label.toLowerCase()}. '
          'No se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => _sending = true);
    try {
      final recipients = await ref
          .read(adminRepositoryProvider)
          .broadcast(
            title: _title.text.trim(),
            body: _body.text.trim(),
            audience: _audience,
          );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Aviso enviado a $recipients '
            '${recipients == 1 ? 'persona' : 'personas'}.',
          ),
        ),
      );
      router.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enviar aviso')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            Text(
              'Destinatarios',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<BroadcastAudience>(
              segments: [
                for (final a in BroadcastAudience.values)
                  ButtonSegment(value: a, label: Text(a.label)),
              ],
              selected: {_audience},
              onSelectionChanged: (s) => setState(() => _audience = s.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _title,
              maxLength: 150,
              decoration: const InputDecoration(
                labelText: 'Título',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'El título es obligatorio' : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _body,
              maxLength: 1000,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Mensaje',
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'El mensaje es obligatorio' : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Row(
              children: [
                Icon(Icons.privacy_tip_outlined, color: AppColors.textMuted),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'No incluyas datos de salud ni información personal: '
                    'el aviso puede verse en la pantalla bloqueada.',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Enviar aviso',
              icon: Icons.send_rounded,
              loading: _sending,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}

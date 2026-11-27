import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// Política de tratamiento de datos personales (versión 1.0).
///
/// Texto base para un proyecto académico/portafolio. Un despliegue real debe ajustarlo con
/// asesoría jurídica e identificar al responsable del tratamiento.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = <(String, String)>[
    (
      'Responsable',
      'MediTurno es un proyecto de portafolio académico. Los datos se tratan únicamente para '
          'prestar el servicio de agendamiento de citas médicas descrito en la aplicación.',
    ),
    (
      'Datos que tratamos',
      'Datos de identificación y contacto (nombre, documento, correo, teléfono, fecha de nacimiento), '
          'datos de uso de la plataforma y, cuando un médico registra una atención, datos de salud, '
          'que son datos sensibles según la ley.',
    ),
    (
      'Finalidades',
      'Crear y administrar tu cuenta, agendar, reprogramar y cancelar citas, enviarte confirmaciones '
          'y recordatorios, y permitir que el médico tratante consulte la información necesaria para tu atención.',
    ),
    (
      'Datos sensibles',
      'No estás obligado a autorizar el tratamiento de datos sensibles. La información clínica solo es '
          'visible para ti y para el médico que te atendió; el personal administrativo no accede a su contenido.',
    ),
    (
      'Tus derechos (Ley 1581 de 2012)',
      'Conocer, actualizar y rectificar tus datos; solicitar prueba de esta autorización; ser informado '
          'del uso dado a tus datos; revocar la autorización o solicitar la supresión cuando no exista un deber '
          'legal de conservarlos; y presentar quejas ante la Superintendencia de Industria y Comercio.',
    ),
    (
      'Seguridad',
      'Las contraseñas se almacenan cifradas con BCrypt, las sesiones usan tokens de corta duración, '
          'la comunicación viaja cifrada y las operaciones sensibles quedan registradas en auditoría.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Tratamiento de datos')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          Text(
            'Política de tratamiento de datos personales',
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Versión 1.0',
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final (title, body) in _sections) ...[
            Text(title, style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(body, style: textTheme.bodyMedium?.copyWith(height: 1.45)),
            const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }
}

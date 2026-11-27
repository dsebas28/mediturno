// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';

/// Puente de compatibilidad para paquetes que aún usan `package:flutter/material.dart`.
///
/// Desde Flutter 3.47 Material vive en `package:material_ui`, pero la biblioteca antigua sigue
/// existiendo como implementación separada. Paquetes no migrados (p. ej. `table_calendar`)
/// crean `InkWell` antiguos que exigen un `Material` antiguo como ancestro; sin este puente
/// fallan con "No Material widget found". Eliminar cuando esos paquetes migren.
class LegacyMaterialBridge extends StatelessWidget {
  const LegacyMaterialBridge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return legacy.Material(
      type: legacy.MaterialType.transparency,
      child: child,
    );
  }
}

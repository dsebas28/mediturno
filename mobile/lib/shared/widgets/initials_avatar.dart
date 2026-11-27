import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Avatar con iniciales (no se cargan fotos externas sin un almacenamiento controlado).
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.firstName,
    required this.lastName,
    this.radius = 26,
  });

  final String firstName;
  final String lastName;
  final double radius;

  String get _initials {
    String first(String s) => s.trim().isEmpty ? '' : s.trim()[0].toUpperCase();
    return '${first(firstName)}${first(lastName)}';
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primarySoft,
      child: Text(
        _initials,
        style: TextStyle(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.7,
        ),
      ),
    );
  }
}

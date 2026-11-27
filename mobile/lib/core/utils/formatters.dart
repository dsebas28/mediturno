import 'package:intl/intl.dart';

/// Formatos de presentación en español (Colombia).
abstract final class Formatters {
  static const List<String> _days = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  /// 1 = lunes … 7 = domingo (ISO-8601, igual que el backend).
  static String dayName(int isoDay) => _days[(isoDay - 1).clamp(0, 6)];

  static String dayShort(int isoDay) => dayName(isoDay).substring(0, 3);

  /// `"14:30"` → `"2:30 p. m."`
  static String time(String hhmm) {
    final parts = hhmm.split(':');
    final dt = DateTime(2000, 1, 1, int.parse(parts[0]), int.parse(parts[1]));
    return DateFormat.jm('es_CO').format(dt);
  }

  static String timeRange(String start, String end) =>
      '${time(start)} – ${time(end)}';

  /// `"2030-03-04"` → `"lunes, 4 de marzo de 2030"`
  static String longDate(String isoDate) =>
      DateFormat.yMMMMEEEEd('es_CO').format(DateTime.parse(isoDate));

  /// Fecha corta: `"4 mar 2030"`.
  static String shortDate(DateTime date) =>
      DateFormat.yMMMd('es_CO').format(date);

  static String isoDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  static String hhmm(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  static String dateTime(DateTime value) =>
      DateFormat('d MMM yyyy, h:mm a', 'es_CO').format(value.toLocal());

  /// Saludo según la hora del día.
  static String greeting([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return 'Buenos días';
    if (hour < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }
}

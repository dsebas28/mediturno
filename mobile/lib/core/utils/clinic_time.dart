/// Fechas de la API con desfase horario (p. ej. `2030-03-04T08:00:00-05:00`).
///
/// La agenda se expresa en la hora del consultorio, no en la zona del teléfono: un paciente de
/// viaje debe ver "8:00 a. m." igual que el médico. Por eso se conserva el texto ISO original
/// (que se reenvía tal cual al reservar) y se extrae la hora "de reloj" sin convertir.
abstract final class ClinicTime {
  static final RegExp _offset = RegExp(r'(Z|[+-]\d{2}:\d{2})$');

  /// Hora local del consultorio (DateTime "ingenuo", sin conversión de zona).
  static DateTime wallClock(String iso) =>
      DateTime.parse(iso.replaceFirst(_offset, ''));

  /// Instante absoluto (para comparar con "ahora").
  static DateTime instant(String iso) => DateTime.parse(iso);

  /// Día local del consultorio, sin hora.
  static DateTime day(String iso) {
    final w = wallClock(iso);
    return DateTime(w.year, w.month, w.day);
  }
}

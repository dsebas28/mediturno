import 'package:json_annotation/json_annotation.dart';

/// Tipos de documento de identidad en Colombia (mismos valores que el backend).
enum DocumentType {
  @JsonValue('CC')
  cc('CC', 'Cédula de ciudadanía'),
  @JsonValue('CE')
  ce('CE', 'Cédula de extranjería'),
  @JsonValue('TI')
  ti('TI', 'Tarjeta de identidad'),
  @JsonValue('RC')
  rc('RC', 'Registro civil'),
  @JsonValue('PA')
  pa('PA', 'Pasaporte'),
  @JsonValue('PPT')
  ppt('PPT', 'Permiso por protección temporal');

  const DocumentType(this.code, this.label);

  final String code;
  final String label;
}

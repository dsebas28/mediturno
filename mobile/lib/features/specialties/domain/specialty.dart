import 'package:freezed_annotation/freezed_annotation.dart';

part 'specialty.freezed.dart';
part 'specialty.g.dart';

@freezed
abstract class Specialty with _$Specialty {
  const factory Specialty({
    required int id,
    required String name,
    String? description,
    String? icon,
    @Default(0) int doctorCount,
  }) = _Specialty;

  factory Specialty.fromJson(Map<String, dynamic> json) =>
      _$SpecialtyFromJson(json);
}

/// Referencia compacta (dentro de un médico).
@freezed
abstract class SpecialtyRef with _$SpecialtyRef {
  const factory SpecialtyRef({
    required int id,
    required String name,
    String? icon,
  }) = _SpecialtyRef;

  factory SpecialtyRef.fromJson(Map<String, dynamic> json) =>
      _$SpecialtyRefFromJson(json);
}

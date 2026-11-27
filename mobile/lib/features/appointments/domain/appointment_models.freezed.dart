// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appointment_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppointmentDoctor {

 int get id; String get firstName; String get lastName;
/// Create a copy of AppointmentDoctor
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentDoctorCopyWith<AppointmentDoctor> get copyWith => _$AppointmentDoctorCopyWithImpl<AppointmentDoctor>(this as AppointmentDoctor, _$identity);

  /// Serializes this AppointmentDoctor to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppointmentDoctor;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentDoctor&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppointmentDoctor;
  return Object.hash(runtimeType,_this.id,_this.firstName,_this.lastName);
}

@override
String toString() {
  final _this = this as AppointmentDoctor;
  return 'AppointmentDoctor(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName})';
}


}

/// @nodoc
abstract mixin class $AppointmentDoctorCopyWith<$Res>  {
  factory $AppointmentDoctorCopyWith(AppointmentDoctor value, $Res Function(AppointmentDoctor) _then) = _$AppointmentDoctorCopyWithImpl;
@useResult
$Res call({
 int id, String firstName, String lastName
});




}
/// @nodoc
class _$AppointmentDoctorCopyWithImpl<$Res>
    implements $AppointmentDoctorCopyWith<$Res> {
  _$AppointmentDoctorCopyWithImpl(this._self, this._then);

  final AppointmentDoctor _self;
  final $Res Function(AppointmentDoctor) _then;

/// Create a copy of AppointmentDoctor
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,}) {
  return _then(AppointmentDoctor(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentDoctor].
extension AppointmentDoctorPatterns on AppointmentDoctor {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentDoctor value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentDoctor() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentDoctor value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentDoctor():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentDoctor value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentDoctor() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentDoctor() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName)  $default,) {final _that = this;
switch (_that) {
case _AppointmentDoctor():
return $default(_that.id,_that.firstName,_that.lastName);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String firstName,  String lastName)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentDoctor() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppointmentDoctor extends AppointmentDoctor {
  const _AppointmentDoctor({required this.id, required this.firstName, required this.lastName}): super._();
  factory _AppointmentDoctor.fromJson(Map<String, dynamic> json) => _$AppointmentDoctorFromJson(json);

@override final  int id;
@override final  String firstName;
@override final  String lastName;

/// Create a copy of AppointmentDoctor
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentDoctorCopyWith<_AppointmentDoctor> get copyWith => __$AppointmentDoctorCopyWithImpl<_AppointmentDoctor>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppointmentDoctorToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentDoctor&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,lastName);
}

@override
String toString() {
    return 'AppointmentDoctor(id: $id, firstName: $firstName, lastName: $lastName)';
}


}

/// @nodoc
abstract mixin class _$AppointmentDoctorCopyWith<$Res> implements $AppointmentDoctorCopyWith<$Res> {
  factory _$AppointmentDoctorCopyWith(_AppointmentDoctor value, $Res Function(_AppointmentDoctor) _then) = __$AppointmentDoctorCopyWithImpl;
@override @useResult
$Res call({
 int id, String firstName, String lastName
});




}
/// @nodoc
class __$AppointmentDoctorCopyWithImpl<$Res>
    implements _$AppointmentDoctorCopyWith<$Res> {
  __$AppointmentDoctorCopyWithImpl(this._self, this._then);

  final _AppointmentDoctor _self;
  final $Res Function(_AppointmentDoctor) _then;

/// Create a copy of AppointmentDoctor
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,}) {
  return _then(_AppointmentDoctor(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AppointmentSpecialty {

 int get id; String get name; String? get icon;
/// Create a copy of AppointmentSpecialty
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentSpecialtyCopyWith<AppointmentSpecialty> get copyWith => _$AppointmentSpecialtyCopyWithImpl<AppointmentSpecialty>(this as AppointmentSpecialty, _$identity);

  /// Serializes this AppointmentSpecialty to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppointmentSpecialty;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentSpecialty&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppointmentSpecialty;
  return Object.hash(runtimeType,_this.id,_this.name,_this.icon);
}

@override
String toString() {
  final _this = this as AppointmentSpecialty;
  return 'AppointmentSpecialty(id: ${_this.id}, name: ${_this.name}, icon: ${_this.icon})';
}


}

/// @nodoc
abstract mixin class $AppointmentSpecialtyCopyWith<$Res>  {
  factory $AppointmentSpecialtyCopyWith(AppointmentSpecialty value, $Res Function(AppointmentSpecialty) _then) = _$AppointmentSpecialtyCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? icon
});




}
/// @nodoc
class _$AppointmentSpecialtyCopyWithImpl<$Res>
    implements $AppointmentSpecialtyCopyWith<$Res> {
  _$AppointmentSpecialtyCopyWithImpl(this._self, this._then);

  final AppointmentSpecialty _self;
  final $Res Function(AppointmentSpecialty) _then;

/// Create a copy of AppointmentSpecialty
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? icon = freezed,}) {
  return _then(AppointmentSpecialty(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentSpecialty].
extension AppointmentSpecialtyPatterns on AppointmentSpecialty {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentSpecialty value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentSpecialty() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentSpecialty value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentSpecialty():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentSpecialty value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentSpecialty() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? icon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentSpecialty() when $default != null:
return $default(_that.id,_that.name,_that.icon);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? icon)  $default,) {final _that = this;
switch (_that) {
case _AppointmentSpecialty():
return $default(_that.id,_that.name,_that.icon);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? icon)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentSpecialty() when $default != null:
return $default(_that.id,_that.name,_that.icon);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppointmentSpecialty implements AppointmentSpecialty {
  const _AppointmentSpecialty({required this.id, required this.name, this.icon});
  factory _AppointmentSpecialty.fromJson(Map<String, dynamic> json) => _$AppointmentSpecialtyFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? icon;

/// Create a copy of AppointmentSpecialty
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentSpecialtyCopyWith<_AppointmentSpecialty> get copyWith => __$AppointmentSpecialtyCopyWithImpl<_AppointmentSpecialty>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppointmentSpecialtyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentSpecialty&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,icon);
}

@override
String toString() {
    return 'AppointmentSpecialty(id: $id, name: $name, icon: $icon)';
}


}

/// @nodoc
abstract mixin class _$AppointmentSpecialtyCopyWith<$Res> implements $AppointmentSpecialtyCopyWith<$Res> {
  factory _$AppointmentSpecialtyCopyWith(_AppointmentSpecialty value, $Res Function(_AppointmentSpecialty) _then) = __$AppointmentSpecialtyCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? icon
});




}
/// @nodoc
class __$AppointmentSpecialtyCopyWithImpl<$Res>
    implements _$AppointmentSpecialtyCopyWith<$Res> {
  __$AppointmentSpecialtyCopyWithImpl(this._self, this._then);

  final _AppointmentSpecialty _self;
  final $Res Function(_AppointmentSpecialty) _then;

/// Create a copy of AppointmentSpecialty
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? icon = freezed,}) {
  return _then(_AppointmentSpecialty(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AppointmentPatient {

 int get id; String get firstName; String get lastName; DocumentType? get documentType; String? get documentNumber; String? get birthDate; String? get phone; String? get eps;
/// Create a copy of AppointmentPatient
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentPatientCopyWith<AppointmentPatient> get copyWith => _$AppointmentPatientCopyWithImpl<AppointmentPatient>(this as AppointmentPatient, _$identity);

  /// Serializes this AppointmentPatient to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppointmentPatient;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentPatient&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.documentType, _this.documentType) || other.documentType == _this.documentType)&&(identical(other.documentNumber, _this.documentNumber) || other.documentNumber == _this.documentNumber)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.eps, _this.eps) || other.eps == _this.eps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppointmentPatient;
  return Object.hash(runtimeType,_this.id,_this.firstName,_this.lastName,_this.documentType,_this.documentNumber,_this.birthDate,_this.phone,_this.eps);
}

@override
String toString() {
  final _this = this as AppointmentPatient;
  return 'AppointmentPatient(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, documentType: ${_this.documentType}, documentNumber: ${_this.documentNumber}, birthDate: ${_this.birthDate}, phone: ${_this.phone}, eps: ${_this.eps})';
}


}

/// @nodoc
abstract mixin class $AppointmentPatientCopyWith<$Res>  {
  factory $AppointmentPatientCopyWith(AppointmentPatient value, $Res Function(AppointmentPatient) _then) = _$AppointmentPatientCopyWithImpl;
@useResult
$Res call({
 int id, String firstName, String lastName, DocumentType? documentType, String? documentNumber, String? birthDate, String? phone, String? eps
});




}
/// @nodoc
class _$AppointmentPatientCopyWithImpl<$Res>
    implements $AppointmentPatientCopyWith<$Res> {
  _$AppointmentPatientCopyWithImpl(this._self, this._then);

  final AppointmentPatient _self;
  final $Res Function(AppointmentPatient) _then;

/// Create a copy of AppointmentPatient
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? documentType = freezed,Object? documentNumber = freezed,Object? birthDate = freezed,Object? phone = freezed,Object? eps = freezed,}) {
  return _then(AppointmentPatient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,documentType: freezed == documentType ? _self.documentType : documentType // ignore: cast_nullable_to_non_nullable
as DocumentType?,documentNumber: freezed == documentNumber ? _self.documentNumber : documentNumber // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,eps: freezed == eps ? _self.eps : eps // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentPatient].
extension AppointmentPatientPatterns on AppointmentPatient {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentPatient value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentPatient() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentPatient value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentPatient():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentPatient value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentPatient() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName,  DocumentType? documentType,  String? documentNumber,  String? birthDate,  String? phone,  String? eps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentPatient() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.birthDate,_that.phone,_that.eps);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName,  DocumentType? documentType,  String? documentNumber,  String? birthDate,  String? phone,  String? eps)  $default,) {final _that = this;
switch (_that) {
case _AppointmentPatient():
return $default(_that.id,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.birthDate,_that.phone,_that.eps);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String firstName,  String lastName,  DocumentType? documentType,  String? documentNumber,  String? birthDate,  String? phone,  String? eps)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentPatient() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.birthDate,_that.phone,_that.eps);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppointmentPatient extends AppointmentPatient {
  const _AppointmentPatient({required this.id, required this.firstName, required this.lastName, this.documentType, this.documentNumber, this.birthDate, this.phone, this.eps}): super._();
  factory _AppointmentPatient.fromJson(Map<String, dynamic> json) => _$AppointmentPatientFromJson(json);

@override final  int id;
@override final  String firstName;
@override final  String lastName;
@override final  DocumentType? documentType;
@override final  String? documentNumber;
@override final  String? birthDate;
@override final  String? phone;
@override final  String? eps;

/// Create a copy of AppointmentPatient
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentPatientCopyWith<_AppointmentPatient> get copyWith => __$AppointmentPatientCopyWithImpl<_AppointmentPatient>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppointmentPatientToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentPatient&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.documentType, documentType) || other.documentType == documentType)&&(identical(other.documentNumber, documentNumber) || other.documentNumber == documentNumber)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.eps, eps) || other.eps == eps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,lastName,documentType,documentNumber,birthDate,phone,eps);
}

@override
String toString() {
    return 'AppointmentPatient(id: $id, firstName: $firstName, lastName: $lastName, documentType: $documentType, documentNumber: $documentNumber, birthDate: $birthDate, phone: $phone, eps: $eps)';
}


}

/// @nodoc
abstract mixin class _$AppointmentPatientCopyWith<$Res> implements $AppointmentPatientCopyWith<$Res> {
  factory _$AppointmentPatientCopyWith(_AppointmentPatient value, $Res Function(_AppointmentPatient) _then) = __$AppointmentPatientCopyWithImpl;
@override @useResult
$Res call({
 int id, String firstName, String lastName, DocumentType? documentType, String? documentNumber, String? birthDate, String? phone, String? eps
});




}
/// @nodoc
class __$AppointmentPatientCopyWithImpl<$Res>
    implements _$AppointmentPatientCopyWith<$Res> {
  __$AppointmentPatientCopyWithImpl(this._self, this._then);

  final _AppointmentPatient _self;
  final $Res Function(_AppointmentPatient) _then;

/// Create a copy of AppointmentPatient
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? documentType = freezed,Object? documentNumber = freezed,Object? birthDate = freezed,Object? phone = freezed,Object? eps = freezed,}) {
  return _then(_AppointmentPatient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,documentType: freezed == documentType ? _self.documentType : documentType // ignore: cast_nullable_to_non_nullable
as DocumentType?,documentNumber: freezed == documentNumber ? _self.documentNumber : documentNumber // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,eps: freezed == eps ? _self.eps : eps // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AppointmentActions {

 bool get canCancel; bool get canReschedule; bool get canConfirm; bool get canComplete; bool get canMarkNoShow;
/// Create a copy of AppointmentActions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentActionsCopyWith<AppointmentActions> get copyWith => _$AppointmentActionsCopyWithImpl<AppointmentActions>(this as AppointmentActions, _$identity);

  /// Serializes this AppointmentActions to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppointmentActions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppointmentActions&&(identical(other.canCancel, _this.canCancel) || other.canCancel == _this.canCancel)&&(identical(other.canReschedule, _this.canReschedule) || other.canReschedule == _this.canReschedule)&&(identical(other.canConfirm, _this.canConfirm) || other.canConfirm == _this.canConfirm)&&(identical(other.canComplete, _this.canComplete) || other.canComplete == _this.canComplete)&&(identical(other.canMarkNoShow, _this.canMarkNoShow) || other.canMarkNoShow == _this.canMarkNoShow));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppointmentActions;
  return Object.hash(runtimeType,_this.canCancel,_this.canReschedule,_this.canConfirm,_this.canComplete,_this.canMarkNoShow);
}

@override
String toString() {
  final _this = this as AppointmentActions;
  return 'AppointmentActions(canCancel: ${_this.canCancel}, canReschedule: ${_this.canReschedule}, canConfirm: ${_this.canConfirm}, canComplete: ${_this.canComplete}, canMarkNoShow: ${_this.canMarkNoShow})';
}


}

/// @nodoc
abstract mixin class $AppointmentActionsCopyWith<$Res>  {
  factory $AppointmentActionsCopyWith(AppointmentActions value, $Res Function(AppointmentActions) _then) = _$AppointmentActionsCopyWithImpl;
@useResult
$Res call({
 bool canCancel, bool canReschedule, bool canConfirm, bool canComplete, bool canMarkNoShow
});




}
/// @nodoc
class _$AppointmentActionsCopyWithImpl<$Res>
    implements $AppointmentActionsCopyWith<$Res> {
  _$AppointmentActionsCopyWithImpl(this._self, this._then);

  final AppointmentActions _self;
  final $Res Function(AppointmentActions) _then;

/// Create a copy of AppointmentActions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canCancel = null,Object? canReschedule = null,Object? canConfirm = null,Object? canComplete = null,Object? canMarkNoShow = null,}) {
  return _then(AppointmentActions(
canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canReschedule: null == canReschedule ? _self.canReschedule : canReschedule // ignore: cast_nullable_to_non_nullable
as bool,canConfirm: null == canConfirm ? _self.canConfirm : canConfirm // ignore: cast_nullable_to_non_nullable
as bool,canComplete: null == canComplete ? _self.canComplete : canComplete // ignore: cast_nullable_to_non_nullable
as bool,canMarkNoShow: null == canMarkNoShow ? _self.canMarkNoShow : canMarkNoShow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AppointmentActions].
extension AppointmentActionsPatterns on AppointmentActions {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppointmentActions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppointmentActions() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppointmentActions value)  $default,){
final _that = this;
switch (_that) {
case _AppointmentActions():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppointmentActions value)?  $default,){
final _that = this;
switch (_that) {
case _AppointmentActions() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool canCancel,  bool canReschedule,  bool canConfirm,  bool canComplete,  bool canMarkNoShow)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppointmentActions() when $default != null:
return $default(_that.canCancel,_that.canReschedule,_that.canConfirm,_that.canComplete,_that.canMarkNoShow);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool canCancel,  bool canReschedule,  bool canConfirm,  bool canComplete,  bool canMarkNoShow)  $default,) {final _that = this;
switch (_that) {
case _AppointmentActions():
return $default(_that.canCancel,_that.canReschedule,_that.canConfirm,_that.canComplete,_that.canMarkNoShow);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool canCancel,  bool canReschedule,  bool canConfirm,  bool canComplete,  bool canMarkNoShow)?  $default,) {final _that = this;
switch (_that) {
case _AppointmentActions() when $default != null:
return $default(_that.canCancel,_that.canReschedule,_that.canConfirm,_that.canComplete,_that.canMarkNoShow);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppointmentActions implements AppointmentActions {
  const _AppointmentActions({this.canCancel = false, this.canReschedule = false, this.canConfirm = false, this.canComplete = false, this.canMarkNoShow = false});
  factory _AppointmentActions.fromJson(Map<String, dynamic> json) => _$AppointmentActionsFromJson(json);

@override@JsonKey() final  bool canCancel;
@override@JsonKey() final  bool canReschedule;
@override@JsonKey() final  bool canConfirm;
@override@JsonKey() final  bool canComplete;
@override@JsonKey() final  bool canMarkNoShow;

/// Create a copy of AppointmentActions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentActionsCopyWith<_AppointmentActions> get copyWith => __$AppointmentActionsCopyWithImpl<_AppointmentActions>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppointmentActionsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppointmentActions&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.canReschedule, canReschedule) || other.canReschedule == canReschedule)&&(identical(other.canConfirm, canConfirm) || other.canConfirm == canConfirm)&&(identical(other.canComplete, canComplete) || other.canComplete == canComplete)&&(identical(other.canMarkNoShow, canMarkNoShow) || other.canMarkNoShow == canMarkNoShow));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,canCancel,canReschedule,canConfirm,canComplete,canMarkNoShow);
}

@override
String toString() {
    return 'AppointmentActions(canCancel: $canCancel, canReschedule: $canReschedule, canConfirm: $canConfirm, canComplete: $canComplete, canMarkNoShow: $canMarkNoShow)';
}


}

/// @nodoc
abstract mixin class _$AppointmentActionsCopyWith<$Res> implements $AppointmentActionsCopyWith<$Res> {
  factory _$AppointmentActionsCopyWith(_AppointmentActions value, $Res Function(_AppointmentActions) _then) = __$AppointmentActionsCopyWithImpl;
@override @useResult
$Res call({
 bool canCancel, bool canReschedule, bool canConfirm, bool canComplete, bool canMarkNoShow
});




}
/// @nodoc
class __$AppointmentActionsCopyWithImpl<$Res>
    implements _$AppointmentActionsCopyWith<$Res> {
  __$AppointmentActionsCopyWithImpl(this._self, this._then);

  final _AppointmentActions _self;
  final $Res Function(_AppointmentActions) _then;

/// Create a copy of AppointmentActions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canCancel = null,Object? canReschedule = null,Object? canConfirm = null,Object? canComplete = null,Object? canMarkNoShow = null,}) {
  return _then(_AppointmentActions(
canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canReschedule: null == canReschedule ? _self.canReschedule : canReschedule // ignore: cast_nullable_to_non_nullable
as bool,canConfirm: null == canConfirm ? _self.canConfirm : canConfirm // ignore: cast_nullable_to_non_nullable
as bool,canComplete: null == canComplete ? _self.canComplete : canComplete // ignore: cast_nullable_to_non_nullable
as bool,canMarkNoShow: null == canMarkNoShow ? _self.canMarkNoShow : canMarkNoShow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Appointment {

 int get id; AppointmentStatus get status;/// ISO-8601 con desfase del consultorio, p. ej. `2030-03-04T08:00:00-05:00`.
 String get startAt; String get endAt; String? get reason; String? get cancellationReason; String? get cancelledBy; int? get rescheduledFromId; bool get hasMedicalRecord; AppointmentDoctor get doctor; AppointmentSpecialty get specialty; AppointmentPatient get patient; AppointmentActions get actions;
/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppointmentCopyWith<Appointment> get copyWith => _$AppointmentCopyWithImpl<Appointment>(this as Appointment, _$identity);

  /// Serializes this Appointment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Appointment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Appointment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.startAt, _this.startAt) || other.startAt == _this.startAt)&&(identical(other.endAt, _this.endAt) || other.endAt == _this.endAt)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.cancellationReason, _this.cancellationReason) || other.cancellationReason == _this.cancellationReason)&&(identical(other.cancelledBy, _this.cancelledBy) || other.cancelledBy == _this.cancelledBy)&&(identical(other.rescheduledFromId, _this.rescheduledFromId) || other.rescheduledFromId == _this.rescheduledFromId)&&(identical(other.hasMedicalRecord, _this.hasMedicalRecord) || other.hasMedicalRecord == _this.hasMedicalRecord)&&(identical(other.doctor, _this.doctor) || other.doctor == _this.doctor)&&(identical(other.specialty, _this.specialty) || other.specialty == _this.specialty)&&(identical(other.patient, _this.patient) || other.patient == _this.patient)&&(identical(other.actions, _this.actions) || other.actions == _this.actions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Appointment;
  return Object.hash(runtimeType,_this.id,_this.status,_this.startAt,_this.endAt,_this.reason,_this.cancellationReason,_this.cancelledBy,_this.rescheduledFromId,_this.hasMedicalRecord,_this.doctor,_this.specialty,_this.patient,_this.actions);
}

@override
String toString() {
  final _this = this as Appointment;
  return 'Appointment(id: ${_this.id}, status: ${_this.status}, startAt: ${_this.startAt}, endAt: ${_this.endAt}, reason: ${_this.reason}, cancellationReason: ${_this.cancellationReason}, cancelledBy: ${_this.cancelledBy}, rescheduledFromId: ${_this.rescheduledFromId}, hasMedicalRecord: ${_this.hasMedicalRecord}, doctor: ${_this.doctor}, specialty: ${_this.specialty}, patient: ${_this.patient}, actions: ${_this.actions})';
}


}

/// @nodoc
abstract mixin class $AppointmentCopyWith<$Res>  {
  factory $AppointmentCopyWith(Appointment value, $Res Function(Appointment) _then) = _$AppointmentCopyWithImpl;
@useResult
$Res call({
 int id, AppointmentStatus status, String startAt, String endAt, String? reason, String? cancellationReason, String? cancelledBy, int? rescheduledFromId, bool hasMedicalRecord, AppointmentDoctor doctor, AppointmentSpecialty specialty, AppointmentPatient patient, AppointmentActions actions
});


$AppointmentDoctorCopyWith<$Res> get doctor;$AppointmentSpecialtyCopyWith<$Res> get specialty;$AppointmentPatientCopyWith<$Res> get patient;$AppointmentActionsCopyWith<$Res> get actions;

}
/// @nodoc
class _$AppointmentCopyWithImpl<$Res>
    implements $AppointmentCopyWith<$Res> {
  _$AppointmentCopyWithImpl(this._self, this._then);

  final Appointment _self;
  final $Res Function(Appointment) _then;

/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? startAt = null,Object? endAt = null,Object? reason = freezed,Object? cancellationReason = freezed,Object? cancelledBy = freezed,Object? rescheduledFromId = freezed,Object? hasMedicalRecord = null,Object? doctor = null,Object? specialty = null,Object? patient = null,Object? actions = null,}) {
  return _then(Appointment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppointmentStatus,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as String,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,cancelledBy: freezed == cancelledBy ? _self.cancelledBy : cancelledBy // ignore: cast_nullable_to_non_nullable
as String?,rescheduledFromId: freezed == rescheduledFromId ? _self.rescheduledFromId : rescheduledFromId // ignore: cast_nullable_to_non_nullable
as int?,hasMedicalRecord: null == hasMedicalRecord ? _self.hasMedicalRecord : hasMedicalRecord // ignore: cast_nullable_to_non_nullable
as bool,doctor: null == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as AppointmentDoctor,specialty: null == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as AppointmentSpecialty,patient: null == patient ? _self.patient : patient // ignore: cast_nullable_to_non_nullable
as AppointmentPatient,actions: null == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as AppointmentActions,
  ));
}
/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentDoctorCopyWith<$Res> get doctor {
  
  return $AppointmentDoctorCopyWith<$Res>(_self.doctor, (value) {
    return _then(_self.copyWith(doctor: value));
  });
}/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentSpecialtyCopyWith<$Res> get specialty {
  
  return $AppointmentSpecialtyCopyWith<$Res>(_self.specialty, (value) {
    return _then(_self.copyWith(specialty: value));
  });
}/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentPatientCopyWith<$Res> get patient {
  
  return $AppointmentPatientCopyWith<$Res>(_self.patient, (value) {
    return _then(_self.copyWith(patient: value));
  });
}/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentActionsCopyWith<$Res> get actions {
  
  return $AppointmentActionsCopyWith<$Res>(_self.actions, (value) {
    return _then(_self.copyWith(actions: value));
  });
}
}


/// Adds pattern-matching-related methods to [Appointment].
extension AppointmentPatterns on Appointment {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Appointment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Appointment() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Appointment value)  $default,){
final _that = this;
switch (_that) {
case _Appointment():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Appointment value)?  $default,){
final _that = this;
switch (_that) {
case _Appointment() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  AppointmentStatus status,  String startAt,  String endAt,  String? reason,  String? cancellationReason,  String? cancelledBy,  int? rescheduledFromId,  bool hasMedicalRecord,  AppointmentDoctor doctor,  AppointmentSpecialty specialty,  AppointmentPatient patient,  AppointmentActions actions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Appointment() when $default != null:
return $default(_that.id,_that.status,_that.startAt,_that.endAt,_that.reason,_that.cancellationReason,_that.cancelledBy,_that.rescheduledFromId,_that.hasMedicalRecord,_that.doctor,_that.specialty,_that.patient,_that.actions);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  AppointmentStatus status,  String startAt,  String endAt,  String? reason,  String? cancellationReason,  String? cancelledBy,  int? rescheduledFromId,  bool hasMedicalRecord,  AppointmentDoctor doctor,  AppointmentSpecialty specialty,  AppointmentPatient patient,  AppointmentActions actions)  $default,) {final _that = this;
switch (_that) {
case _Appointment():
return $default(_that.id,_that.status,_that.startAt,_that.endAt,_that.reason,_that.cancellationReason,_that.cancelledBy,_that.rescheduledFromId,_that.hasMedicalRecord,_that.doctor,_that.specialty,_that.patient,_that.actions);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  AppointmentStatus status,  String startAt,  String endAt,  String? reason,  String? cancellationReason,  String? cancelledBy,  int? rescheduledFromId,  bool hasMedicalRecord,  AppointmentDoctor doctor,  AppointmentSpecialty specialty,  AppointmentPatient patient,  AppointmentActions actions)?  $default,) {final _that = this;
switch (_that) {
case _Appointment() when $default != null:
return $default(_that.id,_that.status,_that.startAt,_that.endAt,_that.reason,_that.cancellationReason,_that.cancelledBy,_that.rescheduledFromId,_that.hasMedicalRecord,_that.doctor,_that.specialty,_that.patient,_that.actions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Appointment extends Appointment {
  const _Appointment({required this.id, required this.status, required this.startAt, required this.endAt, this.reason, this.cancellationReason, this.cancelledBy, this.rescheduledFromId, this.hasMedicalRecord = false, required this.doctor, required this.specialty, required this.patient, this.actions = const AppointmentActions()}): super._();
  factory _Appointment.fromJson(Map<String, dynamic> json) => _$AppointmentFromJson(json);

@override final  int id;
@override final  AppointmentStatus status;
/// ISO-8601 con desfase del consultorio, p. ej. `2030-03-04T08:00:00-05:00`.
@override final  String startAt;
@override final  String endAt;
@override final  String? reason;
@override final  String? cancellationReason;
@override final  String? cancelledBy;
@override final  int? rescheduledFromId;
@override@JsonKey() final  bool hasMedicalRecord;
@override final  AppointmentDoctor doctor;
@override final  AppointmentSpecialty specialty;
@override final  AppointmentPatient patient;
@override@JsonKey() final  AppointmentActions actions;

/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppointmentCopyWith<_Appointment> get copyWith => __$AppointmentCopyWithImpl<_Appointment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppointmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Appointment&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.cancellationReason, cancellationReason) || other.cancellationReason == cancellationReason)&&(identical(other.cancelledBy, cancelledBy) || other.cancelledBy == cancelledBy)&&(identical(other.rescheduledFromId, rescheduledFromId) || other.rescheduledFromId == rescheduledFromId)&&(identical(other.hasMedicalRecord, hasMedicalRecord) || other.hasMedicalRecord == hasMedicalRecord)&&(identical(other.doctor, doctor) || other.doctor == doctor)&&(identical(other.specialty, specialty) || other.specialty == specialty)&&(identical(other.patient, patient) || other.patient == patient)&&(identical(other.actions, actions) || other.actions == actions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,status,startAt,endAt,reason,cancellationReason,cancelledBy,rescheduledFromId,hasMedicalRecord,doctor,specialty,patient,actions);
}

@override
String toString() {
    return 'Appointment(id: $id, status: $status, startAt: $startAt, endAt: $endAt, reason: $reason, cancellationReason: $cancellationReason, cancelledBy: $cancelledBy, rescheduledFromId: $rescheduledFromId, hasMedicalRecord: $hasMedicalRecord, doctor: $doctor, specialty: $specialty, patient: $patient, actions: $actions)';
}


}

/// @nodoc
abstract mixin class _$AppointmentCopyWith<$Res> implements $AppointmentCopyWith<$Res> {
  factory _$AppointmentCopyWith(_Appointment value, $Res Function(_Appointment) _then) = __$AppointmentCopyWithImpl;
@override @useResult
$Res call({
 int id, AppointmentStatus status, String startAt, String endAt, String? reason, String? cancellationReason, String? cancelledBy, int? rescheduledFromId, bool hasMedicalRecord, AppointmentDoctor doctor, AppointmentSpecialty specialty, AppointmentPatient patient, AppointmentActions actions
});


@override $AppointmentDoctorCopyWith<$Res> get doctor;@override $AppointmentSpecialtyCopyWith<$Res> get specialty;@override $AppointmentPatientCopyWith<$Res> get patient;@override $AppointmentActionsCopyWith<$Res> get actions;

}
/// @nodoc
class __$AppointmentCopyWithImpl<$Res>
    implements _$AppointmentCopyWith<$Res> {
  __$AppointmentCopyWithImpl(this._self, this._then);

  final _Appointment _self;
  final $Res Function(_Appointment) _then;

/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? startAt = null,Object? endAt = null,Object? reason = freezed,Object? cancellationReason = freezed,Object? cancelledBy = freezed,Object? rescheduledFromId = freezed,Object? hasMedicalRecord = null,Object? doctor = null,Object? specialty = null,Object? patient = null,Object? actions = null,}) {
  return _then(_Appointment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppointmentStatus,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as String,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as String,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,cancelledBy: freezed == cancelledBy ? _self.cancelledBy : cancelledBy // ignore: cast_nullable_to_non_nullable
as String?,rescheduledFromId: freezed == rescheduledFromId ? _self.rescheduledFromId : rescheduledFromId // ignore: cast_nullable_to_non_nullable
as int?,hasMedicalRecord: null == hasMedicalRecord ? _self.hasMedicalRecord : hasMedicalRecord // ignore: cast_nullable_to_non_nullable
as bool,doctor: null == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as AppointmentDoctor,specialty: null == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as AppointmentSpecialty,patient: null == patient ? _self.patient : patient // ignore: cast_nullable_to_non_nullable
as AppointmentPatient,actions: null == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as AppointmentActions,
  ));
}

/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentDoctorCopyWith<$Res> get doctor {
  
  return $AppointmentDoctorCopyWith<$Res>(_self.doctor, (value) {
    return _then(_self.copyWith(doctor: value));
  });
}/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentSpecialtyCopyWith<$Res> get specialty {
  
  return $AppointmentSpecialtyCopyWith<$Res>(_self.specialty, (value) {
    return _then(_self.copyWith(specialty: value));
  });
}/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentPatientCopyWith<$Res> get patient {
  
  return $AppointmentPatientCopyWith<$Res>(_self.patient, (value) {
    return _then(_self.copyWith(patient: value));
  });
}/// Create a copy of Appointment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppointmentActionsCopyWith<$Res> get actions {
  
  return $AppointmentActionsCopyWith<$Res>(_self.actions, (value) {
    return _then(_self.copyWith(actions: value));
  });
}
}


/// @nodoc
mixin _$TimeSlot {

 String get startAt; String get endAt;
/// Create a copy of TimeSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimeSlotCopyWith<TimeSlot> get copyWith => _$TimeSlotCopyWithImpl<TimeSlot>(this as TimeSlot, _$identity);

  /// Serializes this TimeSlot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TimeSlot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeSlot&&(identical(other.startAt, _this.startAt) || other.startAt == _this.startAt)&&(identical(other.endAt, _this.endAt) || other.endAt == _this.endAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TimeSlot;
  return Object.hash(runtimeType,_this.startAt,_this.endAt);
}

@override
String toString() {
  final _this = this as TimeSlot;
  return 'TimeSlot(startAt: ${_this.startAt}, endAt: ${_this.endAt})';
}


}

/// @nodoc
abstract mixin class $TimeSlotCopyWith<$Res>  {
  factory $TimeSlotCopyWith(TimeSlot value, $Res Function(TimeSlot) _then) = _$TimeSlotCopyWithImpl;
@useResult
$Res call({
 String startAt, String endAt
});




}
/// @nodoc
class _$TimeSlotCopyWithImpl<$Res>
    implements $TimeSlotCopyWith<$Res> {
  _$TimeSlotCopyWithImpl(this._self, this._then);

  final TimeSlot _self;
  final $Res Function(TimeSlot) _then;

/// Create a copy of TimeSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startAt = null,Object? endAt = null,}) {
  return _then(TimeSlot(
startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as String,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TimeSlot].
extension TimeSlotPatterns on TimeSlot {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimeSlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimeSlot() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimeSlot value)  $default,){
final _that = this;
switch (_that) {
case _TimeSlot():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimeSlot value)?  $default,){
final _that = this;
switch (_that) {
case _TimeSlot() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String startAt,  String endAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimeSlot() when $default != null:
return $default(_that.startAt,_that.endAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String startAt,  String endAt)  $default,) {final _that = this;
switch (_that) {
case _TimeSlot():
return $default(_that.startAt,_that.endAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String startAt,  String endAt)?  $default,) {final _that = this;
switch (_that) {
case _TimeSlot() when $default != null:
return $default(_that.startAt,_that.endAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TimeSlot extends TimeSlot {
  const _TimeSlot({required this.startAt, required this.endAt}): super._();
  factory _TimeSlot.fromJson(Map<String, dynamic> json) => _$TimeSlotFromJson(json);

@override final  String startAt;
@override final  String endAt;

/// Create a copy of TimeSlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimeSlotCopyWith<_TimeSlot> get copyWith => __$TimeSlotCopyWithImpl<_TimeSlot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TimeSlotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimeSlot&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,startAt,endAt);
}

@override
String toString() {
    return 'TimeSlot(startAt: $startAt, endAt: $endAt)';
}


}

/// @nodoc
abstract mixin class _$TimeSlotCopyWith<$Res> implements $TimeSlotCopyWith<$Res> {
  factory _$TimeSlotCopyWith(_TimeSlot value, $Res Function(_TimeSlot) _then) = __$TimeSlotCopyWithImpl;
@override @useResult
$Res call({
 String startAt, String endAt
});




}
/// @nodoc
class __$TimeSlotCopyWithImpl<$Res>
    implements _$TimeSlotCopyWith<$Res> {
  __$TimeSlotCopyWithImpl(this._self, this._then);

  final _TimeSlot _self;
  final $Res Function(_TimeSlot) _then;

/// Create a copy of TimeSlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startAt = null,Object? endAt = null,}) {
  return _then(_TimeSlot(
startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as String,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AvailabilityDay {

 String get date; List<TimeSlot> get slots;
/// Create a copy of AvailabilityDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AvailabilityDayCopyWith<AvailabilityDay> get copyWith => _$AvailabilityDayCopyWithImpl<AvailabilityDay>(this as AvailabilityDay, _$identity);

  /// Serializes this AvailabilityDay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AvailabilityDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AvailabilityDay&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.slots, _this.slots));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AvailabilityDay;
  return Object.hash(runtimeType,_this.date,const DeepCollectionEquality().hash(_this.slots));
}

@override
String toString() {
  final _this = this as AvailabilityDay;
  return 'AvailabilityDay(date: ${_this.date}, slots: ${_this.slots})';
}


}

/// @nodoc
abstract mixin class $AvailabilityDayCopyWith<$Res>  {
  factory $AvailabilityDayCopyWith(AvailabilityDay value, $Res Function(AvailabilityDay) _then) = _$AvailabilityDayCopyWithImpl;
@useResult
$Res call({
 String date, List<TimeSlot> slots
});




}
/// @nodoc
class _$AvailabilityDayCopyWithImpl<$Res>
    implements $AvailabilityDayCopyWith<$Res> {
  _$AvailabilityDayCopyWithImpl(this._self, this._then);

  final AvailabilityDay _self;
  final $Res Function(AvailabilityDay) _then;

/// Create a copy of AvailabilityDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? slots = null,}) {
  return _then(AvailabilityDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,slots: null == slots ? _self.slots : slots // ignore: cast_nullable_to_non_nullable
as List<TimeSlot>,
  ));
}

}


/// Adds pattern-matching-related methods to [AvailabilityDay].
extension AvailabilityDayPatterns on AvailabilityDay {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AvailabilityDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AvailabilityDay() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AvailabilityDay value)  $default,){
final _that = this;
switch (_that) {
case _AvailabilityDay():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AvailabilityDay value)?  $default,){
final _that = this;
switch (_that) {
case _AvailabilityDay() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  List<TimeSlot> slots)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AvailabilityDay() when $default != null:
return $default(_that.date,_that.slots);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  List<TimeSlot> slots)  $default,) {final _that = this;
switch (_that) {
case _AvailabilityDay():
return $default(_that.date,_that.slots);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  List<TimeSlot> slots)?  $default,) {final _that = this;
switch (_that) {
case _AvailabilityDay() when $default != null:
return $default(_that.date,_that.slots);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AvailabilityDay extends AvailabilityDay {
  const _AvailabilityDay({required this.date,  List<TimeSlot> slots = const []}): _slots = slots,super._();
  factory _AvailabilityDay.fromJson(Map<String, dynamic> json) => _$AvailabilityDayFromJson(json);

@override final  String date;
 final  List<TimeSlot> _slots;
@override@JsonKey() List<TimeSlot> get slots {
  if (_slots is EqualUnmodifiableListView) return _slots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_slots);
}


/// Create a copy of AvailabilityDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AvailabilityDayCopyWith<_AvailabilityDay> get copyWith => __$AvailabilityDayCopyWithImpl<_AvailabilityDay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AvailabilityDayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AvailabilityDay&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.slots, _slots));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_slots));
}

@override
String toString() {
    return 'AvailabilityDay(date: $date, slots: $slots)';
}


}

/// @nodoc
abstract mixin class _$AvailabilityDayCopyWith<$Res> implements $AvailabilityDayCopyWith<$Res> {
  factory _$AvailabilityDayCopyWith(_AvailabilityDay value, $Res Function(_AvailabilityDay) _then) = __$AvailabilityDayCopyWithImpl;
@override @useResult
$Res call({
 String date, List<TimeSlot> slots
});




}
/// @nodoc
class __$AvailabilityDayCopyWithImpl<$Res>
    implements _$AvailabilityDayCopyWith<$Res> {
  __$AvailabilityDayCopyWithImpl(this._self, this._then);

  final _AvailabilityDay _self;
  final $Res Function(_AvailabilityDay) _then;

/// Create a copy of AvailabilityDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? slots = null,}) {
  return _then(_AvailabilityDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,slots: null == slots ? _self._slots : slots // ignore: cast_nullable_to_non_nullable
as List<TimeSlot>,
  ));
}


}


/// @nodoc
mixin _$MedicalRecord {

 int get id; int get appointmentId; String get doctorName; String? get chiefComplaint; String get diagnosis; String? get notes; String? get prescription; DateTime? get createdAt;
/// Create a copy of MedicalRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicalRecordCopyWith<MedicalRecord> get copyWith => _$MedicalRecordCopyWithImpl<MedicalRecord>(this as MedicalRecord, _$identity);

  /// Serializes this MedicalRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MedicalRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MedicalRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.appointmentId, _this.appointmentId) || other.appointmentId == _this.appointmentId)&&(identical(other.doctorName, _this.doctorName) || other.doctorName == _this.doctorName)&&(identical(other.chiefComplaint, _this.chiefComplaint) || other.chiefComplaint == _this.chiefComplaint)&&(identical(other.diagnosis, _this.diagnosis) || other.diagnosis == _this.diagnosis)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.prescription, _this.prescription) || other.prescription == _this.prescription)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MedicalRecord;
  return Object.hash(runtimeType,_this.id,_this.appointmentId,_this.doctorName,_this.chiefComplaint,_this.diagnosis,_this.notes,_this.prescription,_this.createdAt);
}

@override
String toString() {
  final _this = this as MedicalRecord;
  return 'MedicalRecord(id: ${_this.id}, appointmentId: ${_this.appointmentId}, doctorName: ${_this.doctorName}, chiefComplaint: ${_this.chiefComplaint}, diagnosis: ${_this.diagnosis}, notes: ${_this.notes}, prescription: ${_this.prescription}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $MedicalRecordCopyWith<$Res>  {
  factory $MedicalRecordCopyWith(MedicalRecord value, $Res Function(MedicalRecord) _then) = _$MedicalRecordCopyWithImpl;
@useResult
$Res call({
 int id, int appointmentId, String doctorName, String? chiefComplaint, String diagnosis, String? notes, String? prescription, DateTime? createdAt
});




}
/// @nodoc
class _$MedicalRecordCopyWithImpl<$Res>
    implements $MedicalRecordCopyWith<$Res> {
  _$MedicalRecordCopyWithImpl(this._self, this._then);

  final MedicalRecord _self;
  final $Res Function(MedicalRecord) _then;

/// Create a copy of MedicalRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? appointmentId = null,Object? doctorName = null,Object? chiefComplaint = freezed,Object? diagnosis = null,Object? notes = freezed,Object? prescription = freezed,Object? createdAt = freezed,}) {
  return _then(MedicalRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as int,doctorName: null == doctorName ? _self.doctorName : doctorName // ignore: cast_nullable_to_non_nullable
as String,chiefComplaint: freezed == chiefComplaint ? _self.chiefComplaint : chiefComplaint // ignore: cast_nullable_to_non_nullable
as String?,diagnosis: null == diagnosis ? _self.diagnosis : diagnosis // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,prescription: freezed == prescription ? _self.prescription : prescription // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [MedicalRecord].
extension MedicalRecordPatterns on MedicalRecord {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MedicalRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MedicalRecord() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MedicalRecord value)  $default,){
final _that = this;
switch (_that) {
case _MedicalRecord():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MedicalRecord value)?  $default,){
final _that = this;
switch (_that) {
case _MedicalRecord() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int appointmentId,  String doctorName,  String? chiefComplaint,  String diagnosis,  String? notes,  String? prescription,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MedicalRecord() when $default != null:
return $default(_that.id,_that.appointmentId,_that.doctorName,_that.chiefComplaint,_that.diagnosis,_that.notes,_that.prescription,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int appointmentId,  String doctorName,  String? chiefComplaint,  String diagnosis,  String? notes,  String? prescription,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _MedicalRecord():
return $default(_that.id,_that.appointmentId,_that.doctorName,_that.chiefComplaint,_that.diagnosis,_that.notes,_that.prescription,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int appointmentId,  String doctorName,  String? chiefComplaint,  String diagnosis,  String? notes,  String? prescription,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _MedicalRecord() when $default != null:
return $default(_that.id,_that.appointmentId,_that.doctorName,_that.chiefComplaint,_that.diagnosis,_that.notes,_that.prescription,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MedicalRecord implements MedicalRecord {
  const _MedicalRecord({required this.id, required this.appointmentId, required this.doctorName, this.chiefComplaint, required this.diagnosis, this.notes, this.prescription, this.createdAt});
  factory _MedicalRecord.fromJson(Map<String, dynamic> json) => _$MedicalRecordFromJson(json);

@override final  int id;
@override final  int appointmentId;
@override final  String doctorName;
@override final  String? chiefComplaint;
@override final  String diagnosis;
@override final  String? notes;
@override final  String? prescription;
@override final  DateTime? createdAt;

/// Create a copy of MedicalRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedicalRecordCopyWith<_MedicalRecord> get copyWith => __$MedicalRecordCopyWithImpl<_MedicalRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MedicalRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MedicalRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.appointmentId, appointmentId) || other.appointmentId == appointmentId)&&(identical(other.doctorName, doctorName) || other.doctorName == doctorName)&&(identical(other.chiefComplaint, chiefComplaint) || other.chiefComplaint == chiefComplaint)&&(identical(other.diagnosis, diagnosis) || other.diagnosis == diagnosis)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.prescription, prescription) || other.prescription == prescription)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,appointmentId,doctorName,chiefComplaint,diagnosis,notes,prescription,createdAt);
}

@override
String toString() {
    return 'MedicalRecord(id: $id, appointmentId: $appointmentId, doctorName: $doctorName, chiefComplaint: $chiefComplaint, diagnosis: $diagnosis, notes: $notes, prescription: $prescription, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$MedicalRecordCopyWith<$Res> implements $MedicalRecordCopyWith<$Res> {
  factory _$MedicalRecordCopyWith(_MedicalRecord value, $Res Function(_MedicalRecord) _then) = __$MedicalRecordCopyWithImpl;
@override @useResult
$Res call({
 int id, int appointmentId, String doctorName, String? chiefComplaint, String diagnosis, String? notes, String? prescription, DateTime? createdAt
});




}
/// @nodoc
class __$MedicalRecordCopyWithImpl<$Res>
    implements _$MedicalRecordCopyWith<$Res> {
  __$MedicalRecordCopyWithImpl(this._self, this._then);

  final _MedicalRecord _self;
  final $Res Function(_MedicalRecord) _then;

/// Create a copy of MedicalRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? appointmentId = null,Object? doctorName = null,Object? chiefComplaint = freezed,Object? diagnosis = null,Object? notes = freezed,Object? prescription = freezed,Object? createdAt = freezed,}) {
  return _then(_MedicalRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,appointmentId: null == appointmentId ? _self.appointmentId : appointmentId // ignore: cast_nullable_to_non_nullable
as int,doctorName: null == doctorName ? _self.doctorName : doctorName // ignore: cast_nullable_to_non_nullable
as String,chiefComplaint: freezed == chiefComplaint ? _self.chiefComplaint : chiefComplaint // ignore: cast_nullable_to_non_nullable
as String?,diagnosis: null == diagnosis ? _self.diagnosis : diagnosis // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,prescription: freezed == prescription ? _self.prescription : prescription // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$DoctorPatient {

 int get id; String get firstName; String get lastName; DocumentType? get documentType; String? get documentNumber; String? get phone; int get appointments; DateTime? get lastAppointmentAt;
/// Create a copy of DoctorPatient
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoctorPatientCopyWith<DoctorPatient> get copyWith => _$DoctorPatientCopyWithImpl<DoctorPatient>(this as DoctorPatient, _$identity);

  /// Serializes this DoctorPatient to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DoctorPatient;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DoctorPatient&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.documentType, _this.documentType) || other.documentType == _this.documentType)&&(identical(other.documentNumber, _this.documentNumber) || other.documentNumber == _this.documentNumber)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.appointments, _this.appointments) || other.appointments == _this.appointments)&&(identical(other.lastAppointmentAt, _this.lastAppointmentAt) || other.lastAppointmentAt == _this.lastAppointmentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DoctorPatient;
  return Object.hash(runtimeType,_this.id,_this.firstName,_this.lastName,_this.documentType,_this.documentNumber,_this.phone,_this.appointments,_this.lastAppointmentAt);
}

@override
String toString() {
  final _this = this as DoctorPatient;
  return 'DoctorPatient(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, documentType: ${_this.documentType}, documentNumber: ${_this.documentNumber}, phone: ${_this.phone}, appointments: ${_this.appointments}, lastAppointmentAt: ${_this.lastAppointmentAt})';
}


}

/// @nodoc
abstract mixin class $DoctorPatientCopyWith<$Res>  {
  factory $DoctorPatientCopyWith(DoctorPatient value, $Res Function(DoctorPatient) _then) = _$DoctorPatientCopyWithImpl;
@useResult
$Res call({
 int id, String firstName, String lastName, DocumentType? documentType, String? documentNumber, String? phone, int appointments, DateTime? lastAppointmentAt
});




}
/// @nodoc
class _$DoctorPatientCopyWithImpl<$Res>
    implements $DoctorPatientCopyWith<$Res> {
  _$DoctorPatientCopyWithImpl(this._self, this._then);

  final DoctorPatient _self;
  final $Res Function(DoctorPatient) _then;

/// Create a copy of DoctorPatient
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? documentType = freezed,Object? documentNumber = freezed,Object? phone = freezed,Object? appointments = null,Object? lastAppointmentAt = freezed,}) {
  return _then(DoctorPatient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,documentType: freezed == documentType ? _self.documentType : documentType // ignore: cast_nullable_to_non_nullable
as DocumentType?,documentNumber: freezed == documentNumber ? _self.documentNumber : documentNumber // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,appointments: null == appointments ? _self.appointments : appointments // ignore: cast_nullable_to_non_nullable
as int,lastAppointmentAt: freezed == lastAppointmentAt ? _self.lastAppointmentAt : lastAppointmentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [DoctorPatient].
extension DoctorPatientPatterns on DoctorPatient {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DoctorPatient value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DoctorPatient() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DoctorPatient value)  $default,){
final _that = this;
switch (_that) {
case _DoctorPatient():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DoctorPatient value)?  $default,){
final _that = this;
switch (_that) {
case _DoctorPatient() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName,  DocumentType? documentType,  String? documentNumber,  String? phone,  int appointments,  DateTime? lastAppointmentAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DoctorPatient() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.phone,_that.appointments,_that.lastAppointmentAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String firstName,  String lastName,  DocumentType? documentType,  String? documentNumber,  String? phone,  int appointments,  DateTime? lastAppointmentAt)  $default,) {final _that = this;
switch (_that) {
case _DoctorPatient():
return $default(_that.id,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.phone,_that.appointments,_that.lastAppointmentAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String firstName,  String lastName,  DocumentType? documentType,  String? documentNumber,  String? phone,  int appointments,  DateTime? lastAppointmentAt)?  $default,) {final _that = this;
switch (_that) {
case _DoctorPatient() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.phone,_that.appointments,_that.lastAppointmentAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DoctorPatient extends DoctorPatient {
  const _DoctorPatient({required this.id, required this.firstName, required this.lastName, this.documentType, this.documentNumber, this.phone, this.appointments = 0, this.lastAppointmentAt}): super._();
  factory _DoctorPatient.fromJson(Map<String, dynamic> json) => _$DoctorPatientFromJson(json);

@override final  int id;
@override final  String firstName;
@override final  String lastName;
@override final  DocumentType? documentType;
@override final  String? documentNumber;
@override final  String? phone;
@override@JsonKey() final  int appointments;
@override final  DateTime? lastAppointmentAt;

/// Create a copy of DoctorPatient
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoctorPatientCopyWith<_DoctorPatient> get copyWith => __$DoctorPatientCopyWithImpl<_DoctorPatient>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DoctorPatientToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DoctorPatient&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.documentType, documentType) || other.documentType == documentType)&&(identical(other.documentNumber, documentNumber) || other.documentNumber == documentNumber)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.appointments, appointments) || other.appointments == appointments)&&(identical(other.lastAppointmentAt, lastAppointmentAt) || other.lastAppointmentAt == lastAppointmentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,lastName,documentType,documentNumber,phone,appointments,lastAppointmentAt);
}

@override
String toString() {
    return 'DoctorPatient(id: $id, firstName: $firstName, lastName: $lastName, documentType: $documentType, documentNumber: $documentNumber, phone: $phone, appointments: $appointments, lastAppointmentAt: $lastAppointmentAt)';
}


}

/// @nodoc
abstract mixin class _$DoctorPatientCopyWith<$Res> implements $DoctorPatientCopyWith<$Res> {
  factory _$DoctorPatientCopyWith(_DoctorPatient value, $Res Function(_DoctorPatient) _then) = __$DoctorPatientCopyWithImpl;
@override @useResult
$Res call({
 int id, String firstName, String lastName, DocumentType? documentType, String? documentNumber, String? phone, int appointments, DateTime? lastAppointmentAt
});




}
/// @nodoc
class __$DoctorPatientCopyWithImpl<$Res>
    implements _$DoctorPatientCopyWith<$Res> {
  __$DoctorPatientCopyWithImpl(this._self, this._then);

  final _DoctorPatient _self;
  final $Res Function(_DoctorPatient) _then;

/// Create a copy of DoctorPatient
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? documentType = freezed,Object? documentNumber = freezed,Object? phone = freezed,Object? appointments = null,Object? lastAppointmentAt = freezed,}) {
  return _then(_DoctorPatient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,documentType: freezed == documentType ? _self.documentType : documentType // ignore: cast_nullable_to_non_nullable
as DocumentType?,documentNumber: freezed == documentNumber ? _self.documentNumber : documentNumber // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,appointments: null == appointments ? _self.appointments : appointments // ignore: cast_nullable_to_non_nullable
as int,lastAppointmentAt: freezed == lastAppointmentAt ? _self.lastAppointmentAt : lastAppointmentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$CompleteAppointment {

 String? get chiefComplaint; String? get diagnosis; String? get notes; String? get prescription;
/// Create a copy of CompleteAppointment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompleteAppointmentCopyWith<CompleteAppointment> get copyWith => _$CompleteAppointmentCopyWithImpl<CompleteAppointment>(this as CompleteAppointment, _$identity);

  /// Serializes this CompleteAppointment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CompleteAppointment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompleteAppointment&&(identical(other.chiefComplaint, _this.chiefComplaint) || other.chiefComplaint == _this.chiefComplaint)&&(identical(other.diagnosis, _this.diagnosis) || other.diagnosis == _this.diagnosis)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.prescription, _this.prescription) || other.prescription == _this.prescription));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CompleteAppointment;
  return Object.hash(runtimeType,_this.chiefComplaint,_this.diagnosis,_this.notes,_this.prescription);
}

@override
String toString() {
  final _this = this as CompleteAppointment;
  return 'CompleteAppointment(chiefComplaint: ${_this.chiefComplaint}, diagnosis: ${_this.diagnosis}, notes: ${_this.notes}, prescription: ${_this.prescription})';
}


}

/// @nodoc
abstract mixin class $CompleteAppointmentCopyWith<$Res>  {
  factory $CompleteAppointmentCopyWith(CompleteAppointment value, $Res Function(CompleteAppointment) _then) = _$CompleteAppointmentCopyWithImpl;
@useResult
$Res call({
 String? chiefComplaint, String? diagnosis, String? notes, String? prescription
});




}
/// @nodoc
class _$CompleteAppointmentCopyWithImpl<$Res>
    implements $CompleteAppointmentCopyWith<$Res> {
  _$CompleteAppointmentCopyWithImpl(this._self, this._then);

  final CompleteAppointment _self;
  final $Res Function(CompleteAppointment) _then;

/// Create a copy of CompleteAppointment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chiefComplaint = freezed,Object? diagnosis = freezed,Object? notes = freezed,Object? prescription = freezed,}) {
  return _then(CompleteAppointment(
chiefComplaint: freezed == chiefComplaint ? _self.chiefComplaint : chiefComplaint // ignore: cast_nullable_to_non_nullable
as String?,diagnosis: freezed == diagnosis ? _self.diagnosis : diagnosis // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,prescription: freezed == prescription ? _self.prescription : prescription // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CompleteAppointment].
extension CompleteAppointmentPatterns on CompleteAppointment {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompleteAppointment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompleteAppointment() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompleteAppointment value)  $default,){
final _that = this;
switch (_that) {
case _CompleteAppointment():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompleteAppointment value)?  $default,){
final _that = this;
switch (_that) {
case _CompleteAppointment() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? chiefComplaint,  String? diagnosis,  String? notes,  String? prescription)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompleteAppointment() when $default != null:
return $default(_that.chiefComplaint,_that.diagnosis,_that.notes,_that.prescription);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? chiefComplaint,  String? diagnosis,  String? notes,  String? prescription)  $default,) {final _that = this;
switch (_that) {
case _CompleteAppointment():
return $default(_that.chiefComplaint,_that.diagnosis,_that.notes,_that.prescription);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? chiefComplaint,  String? diagnosis,  String? notes,  String? prescription)?  $default,) {final _that = this;
switch (_that) {
case _CompleteAppointment() when $default != null:
return $default(_that.chiefComplaint,_that.diagnosis,_that.notes,_that.prescription);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _CompleteAppointment implements CompleteAppointment {
  const _CompleteAppointment({this.chiefComplaint, this.diagnosis, this.notes, this.prescription});
  factory _CompleteAppointment.fromJson(Map<String, dynamic> json) => _$CompleteAppointmentFromJson(json);

@override final  String? chiefComplaint;
@override final  String? diagnosis;
@override final  String? notes;
@override final  String? prescription;

/// Create a copy of CompleteAppointment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompleteAppointmentCopyWith<_CompleteAppointment> get copyWith => __$CompleteAppointmentCopyWithImpl<_CompleteAppointment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompleteAppointmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompleteAppointment&&(identical(other.chiefComplaint, chiefComplaint) || other.chiefComplaint == chiefComplaint)&&(identical(other.diagnosis, diagnosis) || other.diagnosis == diagnosis)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.prescription, prescription) || other.prescription == prescription));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,chiefComplaint,diagnosis,notes,prescription);
}

@override
String toString() {
    return 'CompleteAppointment(chiefComplaint: $chiefComplaint, diagnosis: $diagnosis, notes: $notes, prescription: $prescription)';
}


}

/// @nodoc
abstract mixin class _$CompleteAppointmentCopyWith<$Res> implements $CompleteAppointmentCopyWith<$Res> {
  factory _$CompleteAppointmentCopyWith(_CompleteAppointment value, $Res Function(_CompleteAppointment) _then) = __$CompleteAppointmentCopyWithImpl;
@override @useResult
$Res call({
 String? chiefComplaint, String? diagnosis, String? notes, String? prescription
});




}
/// @nodoc
class __$CompleteAppointmentCopyWithImpl<$Res>
    implements _$CompleteAppointmentCopyWith<$Res> {
  __$CompleteAppointmentCopyWithImpl(this._self, this._then);

  final _CompleteAppointment _self;
  final $Res Function(_CompleteAppointment) _then;

/// Create a copy of CompleteAppointment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chiefComplaint = freezed,Object? diagnosis = freezed,Object? notes = freezed,Object? prescription = freezed,}) {
  return _then(_CompleteAppointment(
chiefComplaint: freezed == chiefComplaint ? _self.chiefComplaint : chiefComplaint // ignore: cast_nullable_to_non_nullable
as String?,diagnosis: freezed == diagnosis ? _self.diagnosis : diagnosis // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,prescription: freezed == prescription ? _self.prescription : prescription // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

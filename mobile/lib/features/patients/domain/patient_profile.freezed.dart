// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'patient_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PatientProfile {

 int get id; String get email; String get firstName; String get lastName; DocumentType get documentType; String get documentNumber; String? get birthDate; String? get phone; Gender? get gender; String? get eps; String? get emergencyContactName; String? get emergencyContactPhone;
/// Create a copy of PatientProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PatientProfileCopyWith<PatientProfile> get copyWith => _$PatientProfileCopyWithImpl<PatientProfile>(this as PatientProfile, _$identity);

  /// Serializes this PatientProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PatientProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PatientProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.documentType, _this.documentType) || other.documentType == _this.documentType)&&(identical(other.documentNumber, _this.documentNumber) || other.documentNumber == _this.documentNumber)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.eps, _this.eps) || other.eps == _this.eps)&&(identical(other.emergencyContactName, _this.emergencyContactName) || other.emergencyContactName == _this.emergencyContactName)&&(identical(other.emergencyContactPhone, _this.emergencyContactPhone) || other.emergencyContactPhone == _this.emergencyContactPhone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PatientProfile;
  return Object.hash(runtimeType,_this.id,_this.email,_this.firstName,_this.lastName,_this.documentType,_this.documentNumber,_this.birthDate,_this.phone,_this.gender,_this.eps,_this.emergencyContactName,_this.emergencyContactPhone);
}

@override
String toString() {
  final _this = this as PatientProfile;
  return 'PatientProfile(id: ${_this.id}, email: ${_this.email}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, documentType: ${_this.documentType}, documentNumber: ${_this.documentNumber}, birthDate: ${_this.birthDate}, phone: ${_this.phone}, gender: ${_this.gender}, eps: ${_this.eps}, emergencyContactName: ${_this.emergencyContactName}, emergencyContactPhone: ${_this.emergencyContactPhone})';
}


}

/// @nodoc
abstract mixin class $PatientProfileCopyWith<$Res>  {
  factory $PatientProfileCopyWith(PatientProfile value, $Res Function(PatientProfile) _then) = _$PatientProfileCopyWithImpl;
@useResult
$Res call({
 int id, String email, String firstName, String lastName, DocumentType documentType, String documentNumber, String? birthDate, String? phone, Gender? gender, String? eps, String? emergencyContactName, String? emergencyContactPhone
});




}
/// @nodoc
class _$PatientProfileCopyWithImpl<$Res>
    implements $PatientProfileCopyWith<$Res> {
  _$PatientProfileCopyWithImpl(this._self, this._then);

  final PatientProfile _self;
  final $Res Function(PatientProfile) _then;

/// Create a copy of PatientProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? email = null,Object? firstName = null,Object? lastName = null,Object? documentType = null,Object? documentNumber = null,Object? birthDate = freezed,Object? phone = freezed,Object? gender = freezed,Object? eps = freezed,Object? emergencyContactName = freezed,Object? emergencyContactPhone = freezed,}) {
  return _then(PatientProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,documentType: null == documentType ? _self.documentType : documentType // ignore: cast_nullable_to_non_nullable
as DocumentType,documentNumber: null == documentNumber ? _self.documentNumber : documentNumber // ignore: cast_nullable_to_non_nullable
as String,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,eps: freezed == eps ? _self.eps : eps // ignore: cast_nullable_to_non_nullable
as String?,emergencyContactName: freezed == emergencyContactName ? _self.emergencyContactName : emergencyContactName // ignore: cast_nullable_to_non_nullable
as String?,emergencyContactPhone: freezed == emergencyContactPhone ? _self.emergencyContactPhone : emergencyContactPhone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PatientProfile].
extension PatientProfilePatterns on PatientProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PatientProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PatientProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PatientProfile value)  $default,){
final _that = this;
switch (_that) {
case _PatientProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PatientProfile value)?  $default,){
final _that = this;
switch (_that) {
case _PatientProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String email,  String firstName,  String lastName,  DocumentType documentType,  String documentNumber,  String? birthDate,  String? phone,  Gender? gender,  String? eps,  String? emergencyContactName,  String? emergencyContactPhone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PatientProfile() when $default != null:
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.birthDate,_that.phone,_that.gender,_that.eps,_that.emergencyContactName,_that.emergencyContactPhone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String email,  String firstName,  String lastName,  DocumentType documentType,  String documentNumber,  String? birthDate,  String? phone,  Gender? gender,  String? eps,  String? emergencyContactName,  String? emergencyContactPhone)  $default,) {final _that = this;
switch (_that) {
case _PatientProfile():
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.birthDate,_that.phone,_that.gender,_that.eps,_that.emergencyContactName,_that.emergencyContactPhone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String email,  String firstName,  String lastName,  DocumentType documentType,  String documentNumber,  String? birthDate,  String? phone,  Gender? gender,  String? eps,  String? emergencyContactName,  String? emergencyContactPhone)?  $default,) {final _that = this;
switch (_that) {
case _PatientProfile() when $default != null:
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.documentType,_that.documentNumber,_that.birthDate,_that.phone,_that.gender,_that.eps,_that.emergencyContactName,_that.emergencyContactPhone);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _PatientProfile extends PatientProfile {
  const _PatientProfile({required this.id, required this.email, required this.firstName, required this.lastName, required this.documentType, required this.documentNumber, this.birthDate, this.phone, this.gender, this.eps, this.emergencyContactName, this.emergencyContactPhone}): super._();
  factory _PatientProfile.fromJson(Map<String, dynamic> json) => _$PatientProfileFromJson(json);

@override final  int id;
@override final  String email;
@override final  String firstName;
@override final  String lastName;
@override final  DocumentType documentType;
@override final  String documentNumber;
@override final  String? birthDate;
@override final  String? phone;
@override final  Gender? gender;
@override final  String? eps;
@override final  String? emergencyContactName;
@override final  String? emergencyContactPhone;

/// Create a copy of PatientProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PatientProfileCopyWith<_PatientProfile> get copyWith => __$PatientProfileCopyWithImpl<_PatientProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PatientProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PatientProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.documentType, documentType) || other.documentType == documentType)&&(identical(other.documentNumber, documentNumber) || other.documentNumber == documentNumber)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.eps, eps) || other.eps == eps)&&(identical(other.emergencyContactName, emergencyContactName) || other.emergencyContactName == emergencyContactName)&&(identical(other.emergencyContactPhone, emergencyContactPhone) || other.emergencyContactPhone == emergencyContactPhone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,email,firstName,lastName,documentType,documentNumber,birthDate,phone,gender,eps,emergencyContactName,emergencyContactPhone);
}

@override
String toString() {
    return 'PatientProfile(id: $id, email: $email, firstName: $firstName, lastName: $lastName, documentType: $documentType, documentNumber: $documentNumber, birthDate: $birthDate, phone: $phone, gender: $gender, eps: $eps, emergencyContactName: $emergencyContactName, emergencyContactPhone: $emergencyContactPhone)';
}


}

/// @nodoc
abstract mixin class _$PatientProfileCopyWith<$Res> implements $PatientProfileCopyWith<$Res> {
  factory _$PatientProfileCopyWith(_PatientProfile value, $Res Function(_PatientProfile) _then) = __$PatientProfileCopyWithImpl;
@override @useResult
$Res call({
 int id, String email, String firstName, String lastName, DocumentType documentType, String documentNumber, String? birthDate, String? phone, Gender? gender, String? eps, String? emergencyContactName, String? emergencyContactPhone
});




}
/// @nodoc
class __$PatientProfileCopyWithImpl<$Res>
    implements _$PatientProfileCopyWith<$Res> {
  __$PatientProfileCopyWithImpl(this._self, this._then);

  final _PatientProfile _self;
  final $Res Function(_PatientProfile) _then;

/// Create a copy of PatientProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? email = null,Object? firstName = null,Object? lastName = null,Object? documentType = null,Object? documentNumber = null,Object? birthDate = freezed,Object? phone = freezed,Object? gender = freezed,Object? eps = freezed,Object? emergencyContactName = freezed,Object? emergencyContactPhone = freezed,}) {
  return _then(_PatientProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,documentType: null == documentType ? _self.documentType : documentType // ignore: cast_nullable_to_non_nullable
as DocumentType,documentNumber: null == documentNumber ? _self.documentNumber : documentNumber // ignore: cast_nullable_to_non_nullable
as String,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,eps: freezed == eps ? _self.eps : eps // ignore: cast_nullable_to_non_nullable
as String?,emergencyContactName: freezed == emergencyContactName ? _self.emergencyContactName : emergencyContactName // ignore: cast_nullable_to_non_nullable
as String?,emergencyContactPhone: freezed == emergencyContactPhone ? _self.emergencyContactPhone : emergencyContactPhone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$UpdatePatientProfile {

 String get firstName; String get lastName; String? get phone; String? get birthDate; Gender? get gender; String? get eps; String? get emergencyContactName; String? get emergencyContactPhone;
/// Create a copy of UpdatePatientProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdatePatientProfileCopyWith<UpdatePatientProfile> get copyWith => _$UpdatePatientProfileCopyWithImpl<UpdatePatientProfile>(this as UpdatePatientProfile, _$identity);

  /// Serializes this UpdatePatientProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdatePatientProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdatePatientProfile&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.eps, _this.eps) || other.eps == _this.eps)&&(identical(other.emergencyContactName, _this.emergencyContactName) || other.emergencyContactName == _this.emergencyContactName)&&(identical(other.emergencyContactPhone, _this.emergencyContactPhone) || other.emergencyContactPhone == _this.emergencyContactPhone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdatePatientProfile;
  return Object.hash(runtimeType,_this.firstName,_this.lastName,_this.phone,_this.birthDate,_this.gender,_this.eps,_this.emergencyContactName,_this.emergencyContactPhone);
}

@override
String toString() {
  final _this = this as UpdatePatientProfile;
  return 'UpdatePatientProfile(firstName: ${_this.firstName}, lastName: ${_this.lastName}, phone: ${_this.phone}, birthDate: ${_this.birthDate}, gender: ${_this.gender}, eps: ${_this.eps}, emergencyContactName: ${_this.emergencyContactName}, emergencyContactPhone: ${_this.emergencyContactPhone})';
}


}

/// @nodoc
abstract mixin class $UpdatePatientProfileCopyWith<$Res>  {
  factory $UpdatePatientProfileCopyWith(UpdatePatientProfile value, $Res Function(UpdatePatientProfile) _then) = _$UpdatePatientProfileCopyWithImpl;
@useResult
$Res call({
 String firstName, String lastName, String? phone, String? birthDate, Gender? gender, String? eps, String? emergencyContactName, String? emergencyContactPhone
});




}
/// @nodoc
class _$UpdatePatientProfileCopyWithImpl<$Res>
    implements $UpdatePatientProfileCopyWith<$Res> {
  _$UpdatePatientProfileCopyWithImpl(this._self, this._then);

  final UpdatePatientProfile _self;
  final $Res Function(UpdatePatientProfile) _then;

/// Create a copy of UpdatePatientProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? lastName = null,Object? phone = freezed,Object? birthDate = freezed,Object? gender = freezed,Object? eps = freezed,Object? emergencyContactName = freezed,Object? emergencyContactPhone = freezed,}) {
  return _then(UpdatePatientProfile(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,eps: freezed == eps ? _self.eps : eps // ignore: cast_nullable_to_non_nullable
as String?,emergencyContactName: freezed == emergencyContactName ? _self.emergencyContactName : emergencyContactName // ignore: cast_nullable_to_non_nullable
as String?,emergencyContactPhone: freezed == emergencyContactPhone ? _self.emergencyContactPhone : emergencyContactPhone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdatePatientProfile].
extension UpdatePatientProfilePatterns on UpdatePatientProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdatePatientProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdatePatientProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdatePatientProfile value)  $default,){
final _that = this;
switch (_that) {
case _UpdatePatientProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdatePatientProfile value)?  $default,){
final _that = this;
switch (_that) {
case _UpdatePatientProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String firstName,  String lastName,  String? phone,  String? birthDate,  Gender? gender,  String? eps,  String? emergencyContactName,  String? emergencyContactPhone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdatePatientProfile() when $default != null:
return $default(_that.firstName,_that.lastName,_that.phone,_that.birthDate,_that.gender,_that.eps,_that.emergencyContactName,_that.emergencyContactPhone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String firstName,  String lastName,  String? phone,  String? birthDate,  Gender? gender,  String? eps,  String? emergencyContactName,  String? emergencyContactPhone)  $default,) {final _that = this;
switch (_that) {
case _UpdatePatientProfile():
return $default(_that.firstName,_that.lastName,_that.phone,_that.birthDate,_that.gender,_that.eps,_that.emergencyContactName,_that.emergencyContactPhone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String firstName,  String lastName,  String? phone,  String? birthDate,  Gender? gender,  String? eps,  String? emergencyContactName,  String? emergencyContactPhone)?  $default,) {final _that = this;
switch (_that) {
case _UpdatePatientProfile() when $default != null:
return $default(_that.firstName,_that.lastName,_that.phone,_that.birthDate,_that.gender,_that.eps,_that.emergencyContactName,_that.emergencyContactPhone);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _UpdatePatientProfile implements UpdatePatientProfile {
  const _UpdatePatientProfile({required this.firstName, required this.lastName, this.phone, this.birthDate, this.gender, this.eps, this.emergencyContactName, this.emergencyContactPhone});
  factory _UpdatePatientProfile.fromJson(Map<String, dynamic> json) => _$UpdatePatientProfileFromJson(json);

@override final  String firstName;
@override final  String lastName;
@override final  String? phone;
@override final  String? birthDate;
@override final  Gender? gender;
@override final  String? eps;
@override final  String? emergencyContactName;
@override final  String? emergencyContactPhone;

/// Create a copy of UpdatePatientProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdatePatientProfileCopyWith<_UpdatePatientProfile> get copyWith => __$UpdatePatientProfileCopyWithImpl<_UpdatePatientProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdatePatientProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdatePatientProfile&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.eps, eps) || other.eps == eps)&&(identical(other.emergencyContactName, emergencyContactName) || other.emergencyContactName == emergencyContactName)&&(identical(other.emergencyContactPhone, emergencyContactPhone) || other.emergencyContactPhone == emergencyContactPhone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,firstName,lastName,phone,birthDate,gender,eps,emergencyContactName,emergencyContactPhone);
}

@override
String toString() {
    return 'UpdatePatientProfile(firstName: $firstName, lastName: $lastName, phone: $phone, birthDate: $birthDate, gender: $gender, eps: $eps, emergencyContactName: $emergencyContactName, emergencyContactPhone: $emergencyContactPhone)';
}


}

/// @nodoc
abstract mixin class _$UpdatePatientProfileCopyWith<$Res> implements $UpdatePatientProfileCopyWith<$Res> {
  factory _$UpdatePatientProfileCopyWith(_UpdatePatientProfile value, $Res Function(_UpdatePatientProfile) _then) = __$UpdatePatientProfileCopyWithImpl;
@override @useResult
$Res call({
 String firstName, String lastName, String? phone, String? birthDate, Gender? gender, String? eps, String? emergencyContactName, String? emergencyContactPhone
});




}
/// @nodoc
class __$UpdatePatientProfileCopyWithImpl<$Res>
    implements _$UpdatePatientProfileCopyWith<$Res> {
  __$UpdatePatientProfileCopyWithImpl(this._self, this._then);

  final _UpdatePatientProfile _self;
  final $Res Function(_UpdatePatientProfile) _then;

/// Create a copy of UpdatePatientProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? lastName = null,Object? phone = freezed,Object? birthDate = freezed,Object? gender = freezed,Object? eps = freezed,Object? emergencyContactName = freezed,Object? emergencyContactPhone = freezed,}) {
  return _then(_UpdatePatientProfile(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,eps: freezed == eps ? _self.eps : eps // ignore: cast_nullable_to_non_nullable
as String?,emergencyContactName: freezed == emergencyContactName ? _self.emergencyContactName : emergencyContactName // ignore: cast_nullable_to_non_nullable
as String?,emergencyContactPhone: freezed == emergencyContactPhone ? _self.emergencyContactPhone : emergencyContactPhone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
